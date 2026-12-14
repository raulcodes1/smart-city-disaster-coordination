/* SUNUM VERISI SONRASI DOGRULAMA - SALT OKUNUR */
USE SmartCityDisasterDB;
GO

SELECT N'Kullanici' AS Tablo,COUNT(*) AS KayitSayisi FROM dbo.Kullanici UNION ALL
SELECT N'Rol',COUNT(*) FROM dbo.Rol UNION ALL SELECT N'Bolge',COUNT(*) FROM dbo.Bolge UNION ALL
SELECT N'OlayTuru',COUNT(*) FROM dbo.OlayTuru UNION ALL SELECT N'OlayDurumu',COUNT(*) FROM dbo.OlayDurumu UNION ALL
SELECT N'Olay',COUNT(*) FROM dbo.Olay UNION ALL SELECT N'Ekip',COUNT(*) FROM dbo.Ekip UNION ALL
SELECT N'EkipUyesi',COUNT(*) FROM dbo.EkipUyesi UNION ALL SELECT N'MudahaleAtama',COUNT(*) FROM dbo.MudahaleAtama UNION ALL
SELECT N'DurumGecmisi',COUNT(*) FROM dbo.DurumGecmisi UNION ALL SELECT N'ToplanmaAlani',COUNT(*) FROM dbo.ToplanmaAlani UNION ALL
SELECT N'Uzmanlik',COUNT(*) FROM dbo.Uzmanlik UNION ALL SELECT N'EkipUzmanlik',COUNT(*) FROM dbo.EkipUzmanlik;
GO

/* Elif Yildirim'in 6 olayini ve guncel durumlarini dogrula */
SELECT o.OlayId,o.Baslik,b.BolgeAdi,t.TurAdi,d.DurumAdi,o.Seviye,o.BaslangicTarihi,o.BitisTarihi
FROM dbo.Olay o INNER JOIN dbo.Kullanici k ON k.KullaniciId=o.OlusturanKullaniciId
INNER JOIN dbo.Bolge b ON b.BolgeId=o.BolgeId INNER JOIN dbo.OlayTuru t ON t.OlayTuruId=o.OlayTuruId
INNER JOIN dbo.OlayDurumu d ON d.OlayDurumuId=o.OlayDurumuId
WHERE k.KullaniciAdi=N'elif.yildirim' ORDER BY o.BaslangicTarihi;

/* Atama ve durum gecmisi iliskilerini dogrula */
SELECT o.Baslik,e.EkipAdi,ma.AtamaDurumu,ma.AtamaTarihi,ma.GorevBaslamaTarihi,ma.GorevBitisTarihi,ma.Notlar
FROM dbo.MudahaleAtama ma INNER JOIN dbo.Olay o ON o.OlayId=ma.OlayId INNER JOIN dbo.Ekip e ON e.EkipId=ma.EkipId
WHERE o.OlusturanKullaniciId=(SELECT KullaniciId FROM dbo.Kullanici WHERE KullaniciAdi=N'elif.yildirim')
ORDER BY ma.AtamaTarihi;

SELECT o.Baslik,dg.DegisiklikTarihi,onceki.DurumAdi AS OncekiDurum,yeni.DurumAdi AS YeniDurum,dg.Aciklama,
       CONCAT(k.Ad,N' ',k.Soyad) AS Degistiren
FROM dbo.DurumGecmisi dg INNER JOIN dbo.Olay o ON o.OlayId=dg.OlayId
LEFT JOIN dbo.OlayDurumu onceki ON onceki.OlayDurumuId=dg.OncekiOlayDurumuId
INNER JOIN dbo.OlayDurumu yeni ON yeni.OlayDurumuId=dg.YeniOlayDurumuId
INNER JOIN dbo.Kullanici k ON k.KullaniciId=dg.DegistirenKullaniciId
WHERE o.OlusturanKullaniciId=(SELECT KullaniciId FROM dbo.Kullanici WHERE KullaniciAdi=N'elif.yildirim')
ORDER BY o.Baslik,dg.DegisiklikTarihi;

/* Sunumda gosterilecek ekip, uye, uzmanlik ve toplanma alani bilgileri */
SELECT e.EkipKodu,e.EkipAdi,e.Durum,CONCAT(k.Ad,N' ',k.Soyad) AS BagliKullanici,eu.GorevUnvani,u.UzmanlikAdi
FROM dbo.Ekip e LEFT JOIN dbo.EkipUyesi eu ON eu.EkipId=e.EkipId AND eu.AktifMi=1
LEFT JOIN dbo.Kullanici k ON k.KullaniciId=eu.KullaniciId
LEFT JOIN dbo.EkipUzmanlik ez ON ez.EkipId=e.EkipId LEFT JOIN dbo.Uzmanlik u ON u.UzmanlikId=ez.UzmanlikId
ORDER BY e.EkipKodu,u.UzmanlikAdi;

SELECT ta.ToplanmaAlaniId,ta.AlanAdi,b.BolgeAdi,ta.Adres,ta.Kapasite,ta.Enlem,ta.Boylam,ta.AktifMi
FROM dbo.ToplanmaAlani ta INNER JOIN dbo.Bolge b ON b.BolgeId=ta.BolgeId ORDER BY b.BolgeAdi,ta.AlanAdi;
GO
