/* Calistirma sirasi: 6 - VTYS dersi sorgu ornekleri */

USE SmartCityDisasterDB;
GO

-- 1. WHERE ve ORDER BY: aktif olaylari oncelige gore listeleme
SELECT *
FROM dbo.vw_OlayDetay
WHERE OlayDurumu IN (N'Yeni', N'Aktif', N'Kontrol Altinda')
ORDER BY Seviye DESC, BaslangicTarihi DESC;
GO

-- 2. JOIN: olay, ekip ve atama bilgileri
SELECT o.Baslik, e.EkipAdi, ma.AtamaDurumu, ma.AtamaTarihi
FROM dbo.MudahaleAtama ma
INNER JOIN dbo.Olay o ON o.OlayId = ma.OlayId
INNER JOIN dbo.Ekip e ON e.EkipId = ma.EkipId
ORDER BY ma.AtamaTarihi DESC;
GO

-- 3. GROUP BY ve aggregate function: olay turune gore olay sayisi
SELECT ot.TurAdi, COUNT(o.OlayId) AS OlaySayisi, AVG(CAST(o.Seviye AS DECIMAL(5,2))) AS OrtalamaSeviye
FROM dbo.OlayTuru ot
LEFT JOIN dbo.Olay o ON o.OlayTuruId = ot.OlayTuruId
GROUP BY ot.TurAdi
ORDER BY OlaySayisi DESC;
GO

-- 4. HAVING: birden fazla olay kaydi bulunan bolgeler
SELECT b.BolgeAdi, COUNT(o.OlayId) AS OlaySayisi
FROM dbo.Bolge b
INNER JOIN dbo.Olay o ON o.BolgeId = b.BolgeId
GROUP BY b.BolgeAdi
HAVING COUNT(o.OlayId) > 1;
GO

-- 5. Subquery: en yuksek olay seviyesindeki olaylar
SELECT Baslik, Seviye, BaslangicTarihi
FROM dbo.Olay
WHERE Seviye = (SELECT MAX(Seviye) FROM dbo.Olay);
GO

-- 6. VIEW kullanimi: ekip gorev ozeti
SELECT *
FROM dbo.vw_EkipGorevDurumu
ORDER BY AktifAtamaSayisi DESC, EkipAdi;
GO

-- 7. UPDATE ornegi (calistirmadan once hedef kaydi kontrol et)
-- UPDATE dbo.Olay SET OlayDurumuId = (SELECT OlayDurumuId FROM dbo.OlayDurumu WHERE DurumAdi = N'Kapandi') WHERE OlayId = 1;

-- 8. DELETE ornegi (gecmis kaydi kaybetmemek icin uygulamada tercih edilmez)
-- DELETE FROM dbo.MudahaleAtama WHERE MudahaleAtamaId = 1;
