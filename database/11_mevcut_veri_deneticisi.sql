/*
  SUNUM VERISI ON DENETIMI - SALT OKUNUR
  Bu dosya INSERT, UPDATE, DELETE veya DDL komutu icermez.
  SSMS'te calistir; sonuc setlerini kaydet veya ekran goruntusu al.
*/
USE SmartCityDisasterDB;
GO

/* 1. Tum tablolardaki kayit sayilari */
SELECT N'Kullanici' AS Tablo, COUNT(*) AS KayitSayisi FROM dbo.Kullanici
UNION ALL SELECT N'Rol', COUNT(*) FROM dbo.Rol
UNION ALL SELECT N'Bolge', COUNT(*) FROM dbo.Bolge
UNION ALL SELECT N'OlayTuru', COUNT(*) FROM dbo.OlayTuru
UNION ALL SELECT N'OlayDurumu', COUNT(*) FROM dbo.OlayDurumu
UNION ALL SELECT N'Olay', COUNT(*) FROM dbo.Olay
UNION ALL SELECT N'Ekip', COUNT(*) FROM dbo.Ekip
UNION ALL SELECT N'EkipUyesi', COUNT(*) FROM dbo.EkipUyesi
UNION ALL SELECT N'MudahaleAtama', COUNT(*) FROM dbo.MudahaleAtama
UNION ALL SELECT N'DurumGecmisi', COUNT(*) FROM dbo.DurumGecmisi
UNION ALL SELECT N'ToplanmaAlani', COUNT(*) FROM dbo.ToplanmaAlani
UNION ALL SELECT N'Uzmanlik', COUNT(*) FROM dbo.Uzmanlik
UNION ALL SELECT N'EkipUzmanlik', COUNT(*) FROM dbo.EkipUzmanlik;
GO

/* 2. Tum tablolardaki tum sutunlar ve veri tipleri */
SELECT t.name AS TabloAdi, c.column_id AS SutunSirasi, c.name AS SutunAdi,
       TYPE_NAME(c.user_type_id) AS VeriTipi, c.max_length AS Uzunluk,
       c.is_nullable AS NullOlabilir
FROM sys.tables t
INNER JOIN sys.columns c ON c.object_id=t.object_id
WHERE t.schema_id=SCHEMA_ID(N'dbo')
  AND t.name IN (N'Kullanici',N'Rol',N'Bolge',N'OlayTuru',N'OlayDurumu',N'Olay',N'Ekip',N'EkipUyesi',N'MudahaleAtama',N'DurumGecmisi',N'ToplanmaAlani',N'Uzmanlik',N'EkipUzmanlik')
ORDER BY t.name,c.column_id;
GO

/* 2b. View, stored procedure ve trigger envanteri */
SELECT N'VIEW' AS NesneTuru, s.name AS Semasi, v.name AS NesneAdi
FROM sys.views v INNER JOIN sys.schemas s ON s.schema_id=v.schema_id
WHERE s.name=N'dbo'
UNION ALL
SELECT N'STORED_PROCEDURE', s.name, p.name
FROM sys.procedures p INNER JOIN sys.schemas s ON s.schema_id=p.schema_id
WHERE s.name=N'dbo'
UNION ALL
SELECT N'TRIGGER', s.name, tr.name
FROM sys.triggers tr INNER JOIN sys.schemas s ON s.schema_id=tr.schema_id
WHERE tr.parent_class_desc=N'OBJECT_OR_COLUMN'
ORDER BY NesneTuru,NesneAdi;
GO

/* 3. Tum satirlar: her SELECT tum sutunlari getirir */
SELECT * FROM dbo.Rol ORDER BY RolId;
SELECT * FROM dbo.Kullanici ORDER BY KullaniciId;
SELECT * FROM dbo.Bolge ORDER BY BolgeId;
SELECT * FROM dbo.OlayTuru ORDER BY OlayTuruId;
SELECT * FROM dbo.OlayDurumu ORDER BY Siralama, OlayDurumuId;
SELECT * FROM dbo.Olay ORDER BY OlayId;
SELECT * FROM dbo.Ekip ORDER BY EkipId;
SELECT * FROM dbo.EkipUyesi ORDER BY EkipUyesiId;
SELECT * FROM dbo.MudahaleAtama ORDER BY MudahaleAtamaId;
SELECT * FROM dbo.DurumGecmisi ORDER BY OlayId, DegisiklikTarihi;
SELECT * FROM dbo.ToplanmaAlani ORDER BY ToplanmaAlaniId;
SELECT * FROM dbo.Uzmanlik ORDER BY UzmanlikId;
SELECT * FROM dbo.EkipUzmanlik ORDER BY EkipId, UzmanlikId;
GO

/* 4. Sunum acisindan incelenmesi gereken eski ornek/test ifadeleri */
SELECT N'Kullanici' AS Kaynak, KullaniciId AS KayitId, KullaniciAdi AS Deger
FROM dbo.Kullanici WHERE KullaniciAdi LIKE N'%seed.%' OR KullaniciAdi LIKE N'%test%' OR KullaniciAdi LIKE N'%ornek%'
UNION ALL
SELECT N'Olay', OlayId, Baslik FROM dbo.Olay
WHERE Baslik LIKE N'%Ornek%' OR Baslik LIKE N'%Test%' OR Baslik LIKE N'%Deneme%'
UNION ALL
SELECT N'Bolge', BolgeId, BolgeAdi FROM dbo.Bolge
WHERE BolgeAdi LIKE N'%Ornek%' OR BolgeAdi LIKE N'%Test%' OR BolgeAdi LIKE N'%Deneme%'
UNION ALL
SELECT N'ToplanmaAlani', ToplanmaAlaniId, AlanAdi FROM dbo.ToplanmaAlani
WHERE AlanAdi LIKE N'%Ornek%' OR AlanAdi LIKE N'%Test%' OR AlanAdi LIKE N'%Deneme%'
ORDER BY Kaynak, KayitId;
GO

/* 5. Iliski ve is mantigi kontrolu */
SELECT ma.MudahaleAtamaId,o.Baslik,e.EkipKodu,e.EkipAdi,e.Durum AS EkipDurumu,
       ma.AtamaDurumu,ma.AtamaTarihi,ma.GorevBaslamaTarihi,ma.GorevBitisTarihi
FROM dbo.MudahaleAtama ma
INNER JOIN dbo.Olay o ON o.OlayId=ma.OlayId
INNER JOIN dbo.Ekip e ON e.EkipId=ma.EkipId
ORDER BY ma.AtamaTarihi DESC;

SELECT o.OlayId,o.Baslik,od.DurumAdi AS GuncelDurum,
       dg.DegisiklikTarihi,yeni.DurumAdi AS GecmisYeniDurum,dg.Aciklama
FROM dbo.Olay o
LEFT JOIN dbo.DurumGecmisi dg ON dg.OlayId=o.OlayId
LEFT JOIN dbo.OlayDurumu od ON od.OlayDurumuId=o.OlayDurumuId
LEFT JOIN dbo.OlayDurumu yeni ON yeni.OlayDurumuId=dg.YeniOlayDurumuId
ORDER BY o.OlayId,dg.DegisiklikTarihi;
GO
