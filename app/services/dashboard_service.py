"""Dashboard icin dogrudan SQL sorgulari."""
from app.database import get_db_connection


def get_dashboard_data():
    """Kartlar, son kayitlar ve grafik verilerini getirir."""
    connection = get_db_connection()
    try:
        cursor = connection.cursor()
        cursor.execute("""
            SELECT
                COUNT(*) AS ToplamOlay,
                SUM(CASE WHEN od.DurumAdi = N'Yeni' THEN 1 ELSE 0 END) AS BekleyenOlay,
                SUM(CASE WHEN od.DurumAdi = N'Aktif' THEN 1 ELSE 0 END) AS AktifOlay
            FROM dbo.Olay o
            INNER JOIN dbo.OlayDurumu od ON od.OlayDurumuId = o.OlayDurumuId;
        """)
        counts = cursor.fetchone()

        cursor.execute("""
            SELECT
                SUM(CASE WHEN Durum = N'Gorevde' THEN 1 ELSE 0 END) AS GorevdekiEkip,
                SUM(CASE WHEN Durum = N'Musait' THEN 1 ELSE 0 END) AS MusaitEkip
            FROM dbo.Ekip WHERE AktifMi = 1;
        """)
        team_counts = cursor.fetchone()

        cursor.execute("""
            SELECT TOP 5 o.OlayId, o.Baslik, od.DurumAdi, o.Seviye, o.BaslangicTarihi
            FROM dbo.Olay o
            INNER JOIN dbo.OlayDurumu od ON od.OlayDurumuId = o.OlayDurumuId
            ORDER BY o.OlusturmaTarihi DESC;
        """)
        recent_reports = cursor.fetchall()

        cursor.execute("""
            SELECT ot.TurAdi, COUNT(o.OlayId) AS OlaySayisi
            FROM dbo.OlayTuru ot
            LEFT JOIN dbo.Olay o ON o.OlayTuruId = ot.OlayTuruId
            GROUP BY ot.TurAdi
            ORDER BY OlaySayisi DESC, ot.TurAdi;
        """)
        event_type_chart = cursor.fetchall()

        cursor.execute("""
            SELECT b.BolgeAdi, COUNT(o.OlayId) AS IhbarSayisi
            FROM dbo.Bolge b
            LEFT JOIN dbo.Olay o ON o.BolgeId = b.BolgeId
            GROUP BY b.BolgeAdi
            ORDER BY IhbarSayisi DESC, b.BolgeAdi;
        """)
        region_chart = cursor.fetchall()
        return {
            "counts": counts,
            "team_counts": team_counts,
            "recent_reports": recent_reports,
            "event_type_summary": event_type_chart,
            "region_summary": region_chart,
            "chart_labels": [row.TurAdi for row in event_type_chart],
            "chart_values": [row.OlaySayisi for row in event_type_chart],
            "region_labels": [row.BolgeAdi for row in region_chart],
            "region_values": [row.IhbarSayisi for row in region_chart],
        }
    finally:
        connection.close()
