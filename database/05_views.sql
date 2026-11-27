/* Calistirma sirasi: 5 - Raporlama gorunumleri */

USE SmartCityDisasterDB;
GO

CREATE OR ALTER VIEW dbo.vw_OlayDetay
AS
SELECT
    o.OlayId,
    o.Baslik,
    ot.TurAdi AS OlayTuru,
    od.DurumAdi AS OlayDurumu,
    b.BolgeAdi,
    o.Adres,
    o.Seviye,
    o.BaslangicTarihi,
    o.BitisTarihi,
    CONCAT(k.Ad, N' ', k.Soyad) AS OlusturanKullanici
FROM dbo.Olay o
INNER JOIN dbo.Bolge b ON b.BolgeId = o.BolgeId
INNER JOIN dbo.OlayTuru ot ON ot.OlayTuruId = o.OlayTuruId
INNER JOIN dbo.OlayDurumu od ON od.OlayDurumuId = o.OlayDurumuId
INNER JOIN dbo.Kullanici k ON k.KullaniciId = o.OlusturanKullaniciId;
GO

CREATE OR ALTER VIEW dbo.vw_EkipGorevDurumu
AS
SELECT
    e.EkipId,
    e.EkipKodu,
    e.EkipAdi,
    e.Durum AS EkipDurumu,
    COUNT(ma.MudahaleAtamaId) AS ToplamAtamaSayisi,
    SUM(CASE WHEN ma.AtamaDurumu IN (N'Atandi', N'Yolda', N'Gorevde') THEN 1 ELSE 0 END) AS AktifAtamaSayisi
FROM dbo.Ekip e
LEFT JOIN dbo.MudahaleAtama ma ON ma.EkipId = e.EkipId
GROUP BY e.EkipId, e.EkipKodu, e.EkipAdi, e.Durum;
GO

CREATE OR ALTER VIEW dbo.vw_BolgeOlayIstatistik
AS
SELECT
    b.BolgeId,
    b.BolgeKodu,
    b.BolgeAdi,
    COUNT(o.OlayId) AS ToplamOlaySayisi,
    SUM(CASE WHEN od.SonlandiriciMi = 0 THEN 1 ELSE 0 END) AS AcikOlaySayisi
FROM dbo.Bolge b
LEFT JOIN dbo.Olay o ON o.BolgeId = b.BolgeId
LEFT JOIN dbo.OlayDurumu od ON od.OlayDurumuId = o.OlayDurumuId
GROUP BY b.BolgeId, b.BolgeKodu, b.BolgeAdi;
GO
