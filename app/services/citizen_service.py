"""Vatandas arayuzu icin dogrudan, parametreli SQL sorgulari."""
from app.database import get_db_connection


def get_reference_data():
    connection = get_db_connection()
    try:
        cursor = connection.cursor()
        cursor.execute("SELECT BolgeId, BolgeAdi FROM dbo.Bolge WHERE AktifMi = 1 ORDER BY BolgeAdi;")
        regions = cursor.fetchall()
        cursor.execute("SELECT OlayTuruId, TurAdi FROM dbo.OlayTuru ORDER BY TurAdi;")
        types = cursor.fetchall()
        return regions, types
    finally:
        connection.close()


def get_dashboard(user_id):
    connection = get_db_connection()
    try:
        cursor = connection.cursor()
        cursor.execute("""SELECT COUNT(*) AS Toplam, SUM(CASE WHEN od.DurumAdi = N'Yeni' THEN 1 ELSE 0 END) AS Yeni,
                          SUM(CASE WHEN od.SonlandiriciMi = 0 THEN 1 ELSE 0 END) AS Acik
                          FROM dbo.Olay o INNER JOIN dbo.OlayDurumu od ON od.OlayDurumuId=o.OlayDurumuId
                          WHERE o.OlusturanKullaniciId=?;""", (user_id,))
        counts = cursor.fetchone()
        cursor.execute("""SELECT TOP 5 o.OlayId, o.Baslik, od.DurumAdi, o.BaslangicTarihi
                          FROM dbo.Olay o INNER JOIN dbo.OlayDurumu od ON od.OlayDurumuId=o.OlayDurumuId
                          WHERE o.OlusturanKullaniciId=? ORDER BY o.OlusturmaTarihi DESC;""", (user_id,))
        events = cursor.fetchall()
        return counts, events
    finally:
        connection.close()


def list_own_events(user_id):
    connection = get_db_connection()
    try:
        cursor = connection.cursor()
        cursor.execute("""SELECT o.OlayId,o.Baslik,b.BolgeAdi,ot.TurAdi,od.DurumAdi,o.Seviye,o.BaslangicTarihi
                          FROM dbo.Olay o INNER JOIN dbo.Bolge b ON b.BolgeId=o.BolgeId
                          INNER JOIN dbo.OlayTuru ot ON ot.OlayTuruId=o.OlayTuruId
                          INNER JOIN dbo.OlayDurumu od ON od.OlayDurumuId=o.OlayDurumuId
                          WHERE o.OlusturanKullaniciId=? ORDER BY o.BaslangicTarihi DESC;""", (user_id,))
        return cursor.fetchall()
    finally:
        connection.close()


def get_owned_event(event_id, user_id):
    connection = get_db_connection()
    try:
        cursor = connection.cursor()
        cursor.execute("""SELECT o.OlayId,o.Baslik,o.Aciklama,o.Adres,o.Seviye,o.BaslangicTarihi,o.BitisTarihi,
                          b.BolgeAdi,ot.TurAdi,od.DurumAdi FROM dbo.Olay o
                          INNER JOIN dbo.Bolge b ON b.BolgeId=o.BolgeId INNER JOIN dbo.OlayTuru ot ON ot.OlayTuruId=o.OlayTuruId
                          INNER JOIN dbo.OlayDurumu od ON od.OlayDurumuId=o.OlayDurumuId
                          WHERE o.OlayId=? AND o.OlusturanKullaniciId=?;""", (event_id, user_id))
        event = cursor.fetchone()
        if not event:
            return None, []
        cursor.execute("""SELECT dg.DegisiklikTarihi, onceki.DurumAdi AS OncekiDurum, yeni.DurumAdi AS YeniDurum,
                          dg.Aciklama, CONCAT(k.Ad,N' ',k.Soyad) AS Degistiren
                          FROM dbo.DurumGecmisi dg INNER JOIN dbo.OlayDurumu yeni ON yeni.OlayDurumuId=dg.YeniOlayDurumuId
                          LEFT JOIN dbo.OlayDurumu onceki ON onceki.OlayDurumuId=dg.OncekiOlayDurumuId
                          INNER JOIN dbo.Kullanici k ON k.KullaniciId=dg.DegistirenKullaniciId
                          WHERE dg.OlayId=? ORDER BY dg.DegisiklikTarihi;""", (event_id,))
        return event, cursor.fetchall()
    finally:
        connection.close()


def create_event(data, user_id):
    """Olay ve baslangic durum gecmisini tek transaction'da olusturur."""
    connection = get_db_connection()
    try:
        cursor = connection.cursor()
        cursor.execute("SELECT OlayDurumuId FROM dbo.OlayDurumu WHERE DurumAdi=N'Yeni';")
        status = cursor.fetchone()
        if not status:
            raise ValueError("Yeni olay durumu bulunamadi.")
        cursor.execute("""INSERT INTO dbo.Olay (BolgeId,OlayTuruId,OlayDurumuId,OlusturanKullaniciId,Baslik,Aciklama,Adres,Seviye,BaslangicTarihi)
                          OUTPUT INSERTED.OlayId VALUES (?,?,?,?,?,?,?,?,?);""",
                       (data["bolge_id"],data["olay_turu_id"],status.OlayDurumuId,user_id,data["baslik"],data["aciklama"],data["adres"],2,data["olay_zamani"]))
        event_id = cursor.fetchone().OlayId
        cursor.execute("""INSERT INTO dbo.DurumGecmisi (OlayId,OncekiOlayDurumuId,YeniOlayDurumuId,DegistirenKullaniciId,Aciklama)
                          VALUES (?,NULL,?,?,N'Vatandas bildirimi olusturuldu.');""", (event_id,status.OlayDurumuId,user_id))
        connection.commit()
        return event_id
    except Exception:
        connection.rollback()
        raise
    finally:
        connection.close()


def list_assembly_areas(region_id=None):
    query = """SELECT ta.ToplanmaAlaniId,ta.AlanAdi,ta.Adres,ta.Kapasite,ta.Enlem,ta.Boylam,b.BolgeAdi
               FROM dbo.ToplanmaAlani ta INNER JOIN dbo.Bolge b ON b.BolgeId=ta.BolgeId WHERE ta.AktifMi=1"""
    params = []
    if region_id:
        query += " AND ta.BolgeId=?"
        params.append(region_id)
    query += " ORDER BY b.BolgeAdi,ta.AlanAdi;"
    connection = get_db_connection()
    try:
        cursor = connection.cursor()
        cursor.execute(query, *params)
        return cursor.fetchall()
    finally:
        connection.close()


def get_profile(user_id):
    connection = get_db_connection()
    try:
        cursor = connection.cursor()
        cursor.execute("SELECT KullaniciId,Ad,Soyad,KullaniciAdi,Eposta,Telefon FROM dbo.Kullanici WHERE KullaniciId=?;", (user_id,))
        return cursor.fetchone()
    finally:
        connection.close()


def update_profile(user_id, ad, soyad, telefon):
    connection = get_db_connection()
    try:
        cursor = connection.cursor()
        cursor.execute("UPDATE dbo.Kullanici SET Ad=?, Soyad=?, Telefon=? WHERE KullaniciId=?;", (ad, soyad, telefon or None, user_id))
        connection.commit()
    finally:
        connection.close()
