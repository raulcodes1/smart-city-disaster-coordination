"""Rapor ekrani icin ORM'siz, dogrudan SQL Server sorgulari."""
from app.database import get_db_connection


def get_report_data():
    """Rapor kartlari, tablolar ve Chart.js verilerini SQL Server'dan getirir."""
    connection = get_db_connection()
    try:
        cursor = connection.cursor()

        cursor.execute("""
            SELECT ot.TurAdi, COUNT(o.OlayId) AS OlaySayisi
            FROM dbo.OlayTuru ot
            LEFT JOIN dbo.Olay o ON o.OlayTuruId = ot.OlayTuruId
            GROUP BY ot.TurAdi
            ORDER BY OlaySayisi DESC, ot.TurAdi;
        """)
        by_event_type = cursor.fetchall()

        cursor.execute("""
            SELECT b.BolgeAdi, COUNT(o.OlayId) AS IhbarSayisi
            FROM dbo.Bolge b
            LEFT JOIN dbo.Olay o ON o.BolgeId = b.BolgeId
            GROUP BY b.BolgeAdi
            ORDER BY IhbarSayisi DESC, b.BolgeAdi;
        """)
        by_region = cursor.fetchall()

        cursor.execute("""
            SELECT e.Durum, COUNT(*) AS EkipSayisi
            FROM dbo.Ekip e
            WHERE e.AktifMi = 1
            GROUP BY e.Durum
            ORDER BY e.Durum;
        """)
        team_statuses = cursor.fetchall()

        cursor.execute("""
            SELECT e.EkipKodu, e.EkipAdi, e.Durum,
                   COUNT(ma.MudahaleAtamaId) AS ToplamGorevlendirme,
                   SUM(CASE WHEN ma.AtamaDurumu IN (N'Atandi', N'Yolda', N'Gorevde') THEN 1 ELSE 0 END) AS AktifGorevlendirme
            FROM dbo.Ekip e
            LEFT JOIN dbo.MudahaleAtama ma ON ma.EkipId = e.EkipId
            WHERE e.AktifMi = 1
            GROUP BY e.EkipKodu, e.EkipAdi, e.Durum
            ORDER BY ToplamGorevlendirme DESC, e.EkipAdi;
        """)
        assignments = cursor.fetchall()

        cursor.execute("SELECT OBJECT_ID(N'dbo.Ekipman', N'U') AS EkipmanTablosu;")
        equipment_available = cursor.fetchone().EkipmanTablosu is not None
        return {
            "by_event_type": by_event_type,
            "by_region": by_region,
            "team_statuses": team_statuses,
            "assignments": assignments,
            "equipment_available": equipment_available,
            "event_type_chart": {"labels": [row.TurAdi for row in by_event_type], "values": [row.OlaySayisi for row in by_event_type]},
            "region_chart": {"labels": [row.BolgeAdi for row in by_region], "values": [row.IhbarSayisi for row in by_region]},
        }
    finally:
        connection.close()
