"""Olay tabanli ihbar ekrani icin dogrudan SQL sorgulari."""
import pyodbc

from app.database import get_db_connection


class ReportNotFoundError(Exception):
    """Istenen ihbar bulunamadiginda kullanilir."""


class ReportDependencyError(Exception):
    """Bagli kayitlar silmeye engel oldugunda kullanilir."""


def get_reference_data():
    connection = get_db_connection()
    try:
        cursor = connection.cursor()
        cursor.execute("SELECT BolgeId, BolgeAdi FROM dbo.Bolge WHERE AktifMi = 1 ORDER BY BolgeAdi;")
        regions = cursor.fetchall()
        cursor.execute("SELECT OlayTuruId, TurAdi FROM dbo.OlayTuru ORDER BY TurAdi;")
        event_types = cursor.fetchall()
        cursor.execute("SELECT OlayDurumuId, DurumAdi FROM dbo.OlayDurumu ORDER BY Siralama;")
        statuses = cursor.fetchall()
        return regions, event_types, statuses
    finally:
        connection.close()


def get_reports(status_id=None, event_type_id=None, region_id=None, search_term=None, sort_order="newest"):
    query = """
        SELECT o.OlayId, o.Baslik, b.BolgeAdi, ot.TurAdi, od.DurumAdi,
               o.Seviye, o.BaslangicTarihi, CONCAT(k.Ad, N' ', k.Soyad) AS Bildiren
        FROM dbo.Olay o
        INNER JOIN dbo.Bolge b ON b.BolgeId = o.BolgeId
        INNER JOIN dbo.OlayTuru ot ON ot.OlayTuruId = o.OlayTuruId
        INNER JOIN dbo.OlayDurumu od ON od.OlayDurumuId = o.OlayDurumuId
        INNER JOIN dbo.Kullanici k ON k.KullaniciId = o.OlusturanKullaniciId
        WHERE 1 = 1
    """
    params = []
    if status_id:
        query += " AND o.OlayDurumuId = ?"
        params.append(status_id)
    if event_type_id:
        query += " AND o.OlayTuruId = ?"
        params.append(event_type_id)
    if region_id:
        query += " AND o.BolgeId = ?"
        params.append(region_id)
    if search_term:
        query += " AND (o.Baslik LIKE ? OR b.BolgeAdi LIKE ? OR ot.TurAdi LIKE ?)"
        pattern = f"%{search_term}%"
        params.extend([pattern, pattern, pattern])
    sort_sql = "o.BaslangicTarihi ASC" if sort_order == "oldest" else "o.BaslangicTarihi DESC"
    query += f" ORDER BY {sort_sql};"

    connection = get_db_connection()
    try:
        cursor = connection.cursor()
        cursor.execute(query, *params)
        return cursor.fetchall()
    finally:
        connection.close()


def create_report(data, user_id):
    """Yeni bildirimi onaylanan modelde Olay kaydi olarak ekler."""
    connection = get_db_connection()
    try:
        cursor = connection.cursor()
        cursor.execute("""
            INSERT INTO dbo.Olay
                (BolgeId, OlayTuruId, OlayDurumuId, OlusturanKullaniciId,
                 Baslik, Aciklama, Adres, Seviye, BaslangicTarihi)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, SYSDATETIME());
        """, (
            data["bolge_id"], data["olay_turu_id"], data["olay_durumu_id"], user_id,
            data["baslik"], data["aciklama"], data["adres"], data["seviye"],
        ))
        connection.commit()
    finally:
        connection.close()


def get_report_by_id(report_id):
    """Duzenleme formu icin tek ihbar kaydini getirir."""
    connection = get_db_connection()
    try:
        cursor = connection.cursor()
        cursor.execute("""
            SELECT OlayId, BolgeId, OlayTuruId, OlayDurumuId, Baslik, Aciklama,
                   Adres, Seviye, BaslangicTarihi
            FROM dbo.Olay WHERE OlayId = ?;
        """, (report_id,))
        report = cursor.fetchone()
        if not report:
            raise ReportNotFoundError()
        return report
    finally:
        connection.close()


def update_report(report_id, data, changed_by_user_id):
    """Ihbar bilgilerini parametreli UPDATE sorgusuyla gunceller."""
    connection = get_db_connection()
    try:
        cursor = connection.cursor()
        cursor.execute("SELECT OlayDurumuId FROM dbo.Olay WHERE OlayId = ?;", (report_id,))
        current = cursor.fetchone()
        if not current:
            raise ReportNotFoundError()
        cursor.execute("""
            UPDATE dbo.Olay
            SET BolgeId = ?, OlayTuruId = ?, OlayDurumuId = ?, Baslik = ?,
                Aciklama = ?, Adres = ?, Seviye = ?
            WHERE OlayId = ?;
        """, (
            data["bolge_id"], data["olay_turu_id"], data["olay_durumu_id"],
            data["baslik"], data["aciklama"], data["adres"], data["seviye"], report_id,
        ))
        if current.OlayDurumuId != data["olay_durumu_id"]:
            cursor.execute("""
                INSERT INTO dbo.DurumGecmisi
                    (OlayId, OncekiOlayDurumuId, YeniOlayDurumuId, DegistirenKullaniciId, Aciklama)
                VALUES (?, ?, ?, ?, N'Yonetici tarafindan olay durumu guncellendi.');
            """, (report_id, current.OlayDurumuId, data["olay_durumu_id"], changed_by_user_id))
        connection.commit()
    finally:
        connection.close()


def delete_report(report_id):
    """Bagli gecmis ya da atama yoksa ihbari siler."""
    connection = get_db_connection()
    try:
        cursor = connection.cursor()
        cursor.execute("SELECT COUNT(*) FROM dbo.DurumGecmisi WHERE OlayId = ?;", (report_id,))
        history_count = cursor.fetchone()[0]
        cursor.execute("SELECT COUNT(*) FROM dbo.MudahaleAtama WHERE OlayId = ?;", (report_id,))
        assignment_count = cursor.fetchone()[0]
        if history_count or assignment_count:
            raise ReportDependencyError()

        cursor.execute("DELETE FROM dbo.Olay WHERE OlayId = ?;", (report_id,))
        if cursor.rowcount == 0:
            raise ReportNotFoundError()
        connection.commit()
    finally:
        connection.close()
