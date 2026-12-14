/*
    Akilli Sehir Afet ve Acil Durum Koordinasyon Sistemi
    Ek ve iliskili ornek veri seti

    ONEMLI:
    - Bu dosya mevcut kayitlari GUNCELLEMEZ veya SILMEZ.
    - Kimlik degerleri (IDENTITY ID) tahmin edilmez; iliskiler kod/ad ile cozulur.
    - Her INSERT NOT EXISTS ile korundugu icin tekrar calistirilabilir.
    - Koordinatlar GERCEK KONUM OLCUMU DEGILDIR; yalnizca test verisidir.
    - Tum kullanicilar anonim ornek kisilerdir. ParolaHash, mevcut test verisiyle
      ayni guvenli scrypt bicimindeki hash ornegidir; acik metin parola yoktur.

    Planlanan yeni kayitlar:
      Rol             : 0  (referans tablo; Citizen ve Admin yeterli)
      Bolge           : 10
      OlayTuru        : 6  (gereksiz tekrar uretmemek icin 10 degil)
      OlayDurumu      : 0  (mevcut bes durum eksiksiz is akisi saglar)
      Kullanici       : 10
      Ekip            : 10
      EkipUyesi       : 10
      Uzmanlik        : 10
      EkipUzmanlik    : 10
      ToplanmaAlani   : 10
      Olay            : 10
      MudahaleAtama   : 10
      DurumGecmisi    : 19 (her yeni olay icin kronolojik akis gostermek icin)
*/

USE SmartCityDisasterDB;
GO

/* A. Calistirmadan once mevcut veri ve referanslari goruntuleyin. */
SELECT N'Rol' AS Tablo, COUNT(*) AS KayitSayisi FROM dbo.Rol
UNION ALL SELECT N'Bolge', COUNT(*) FROM dbo.Bolge
UNION ALL SELECT N'OlayTuru', COUNT(*) FROM dbo.OlayTuru
UNION ALL SELECT N'OlayDurumu', COUNT(*) FROM dbo.OlayDurumu
UNION ALL SELECT N'Kullanici', COUNT(*) FROM dbo.Kullanici
UNION ALL SELECT N'ToplanmaAlani', COUNT(*) FROM dbo.ToplanmaAlani
UNION ALL SELECT N'Olay', COUNT(*) FROM dbo.Olay
UNION ALL SELECT N'DurumGecmisi', COUNT(*) FROM dbo.DurumGecmisi
UNION ALL SELECT N'Ekip', COUNT(*) FROM dbo.Ekip
UNION ALL SELECT N'EkipUyesi', COUNT(*) FROM dbo.EkipUyesi
UNION ALL SELECT N'Uzmanlik', COUNT(*) FROM dbo.Uzmanlik
UNION ALL SELECT N'EkipUzmanlik', COUNT(*) FROM dbo.EkipUzmanlik
UNION ALL SELECT N'MudahaleAtama', COUNT(*) FROM dbo.MudahaleAtama;

SELECT RolId, RolAdi FROM dbo.Rol ORDER BY RolId;
SELECT BolgeId, BolgeKodu, BolgeAdi FROM dbo.Bolge ORDER BY BolgeId;
SELECT OlayTuruId, TurAdi FROM dbo.OlayTuru ORDER BY OlayTuruId;
SELECT OlayDurumuId, DurumAdi, Siralama FROM dbo.OlayDurumu ORDER BY Siralama;
SELECT KullaniciId, KullaniciAdi, Eposta FROM dbo.Kullanici ORDER BY KullaniciId;
SELECT EkipId, EkipKodu, EkipAdi FROM dbo.Ekip ORDER BY EkipId;
SELECT UzmanlikId, UzmanlikAdi FROM dbo.Uzmanlik ORDER BY UzmanlikId;
GO

/* B. Tablolarin ve temel rollerin varligini dogrula. */
IF NOT EXISTS (SELECT 1 FROM dbo.Rol WHERE RolAdi = N'Citizen')
    THROW 51001, N'Citizen rolu bulunamadi. Once 03_insert_data.sql dosyasini calistirin.', 1;
IF NOT EXISTS (SELECT 1 FROM dbo.Rol WHERE RolAdi = N'Admin')
    THROW 51002, N'Admin rolu bulunamadi. Once 03_insert_data.sql dosyasini calistirin.', 1;
GO

SET XACT_ABORT ON;
BEGIN TRY
    BEGIN TRANSACTION;

    /* 1. Referans verileri: yeni bolgeler ve gercek ihtiyaca uygun olay turleri. */
    DECLARE @Bolgeler TABLE (BolgeKodu NVARCHAR(20), BolgeAdi NVARCHAR(100), Aciklama NVARCHAR(250));
    INSERT INTO @Bolgeler VALUES
    (N'BSK-01', N'Besiktas Operasyon Bolgesi', N'Ornek operasyon bolgesi'),
    (N'FTH-01', N'Fatih Operasyon Bolgesi', N'Ornek operasyon bolgesi'),
    (N'MLT-01', N'Maltepe Operasyon Bolgesi', N'Ornek operasyon bolgesi'),
    (N'PND-01', N'Pendik Operasyon Bolgesi', N'Ornek operasyon bolgesi'),
    (N'SNC-01', N'Sancaktepe Operasyon Bolgesi', N'Ornek operasyon bolgesi'),
    (N'SSL-01', N'Sisli Operasyon Bolgesi', N'Ornek operasyon bolgesi'),
    (N'BKR-01', N'Bakirkoy Operasyon Bolgesi', N'Ornek operasyon bolgesi'),
    (N'ESY-01', N'Esenyurt Operasyon Bolgesi', N'Ornek operasyon bolgesi'),
    (N'BYZ-01', N'Beykoz Operasyon Bolgesi', N'Ornek operasyon bolgesi'),
    (N'TZL-01', N'Tuzla Operasyon Bolgesi', N'Ornek operasyon bolgesi');

    INSERT INTO dbo.Bolge (BolgeKodu, BolgeAdi, Aciklama)
    SELECT s.BolgeKodu, s.BolgeAdi, s.Aciklama FROM @Bolgeler s
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Bolge b WHERE b.BolgeKodu = s.BolgeKodu OR b.BolgeAdi = s.BolgeAdi);

    DECLARE @OlayTurleri TABLE (TurAdi NVARCHAR(60), Aciklama NVARCHAR(200));
    INSERT INTO @OlayTurleri VALUES
    (N'Heyelan', N'Toprak veya kaya kaymasi bildirimi'),
    (N'Gaz Sizintisi', N'Dogal gaz veya endustriyel gaz sizintisi bildirimi'),
    (N'Endustriyel Kaza', N'Tesis veya uretim alani kazasi bildirimi'),
    (N'Altyapi Arizasi', N'Kritik su, enerji veya iletisim altyapisi arizasi'),
    (N'Yapisal Hasar Riski', N'Yapida hasar veya cokme riski bildirimi'),
    (N'Tehlikeli Madde Olayi', N'Tehlikeli madde yayilimi veya supheli madde bildirimi');

    INSERT INTO dbo.OlayTuru (TurAdi, Aciklama)
    SELECT s.TurAdi, s.Aciklama FROM @OlayTurleri s
    WHERE NOT EXISTS (SELECT 1 FROM dbo.OlayTuru ot WHERE ot.TurAdi = s.TurAdi);

    /* 2. Anonim kullanicilar; roller ad uzerinden cozulur. */
    DECLARE @Kullanicilar TABLE (RolAdi NVARCHAR(30), Ad NVARCHAR(50), Soyad NVARCHAR(50), KullaniciAdi NVARCHAR(50), Eposta NVARCHAR(120), Telefon NVARCHAR(20));
    INSERT INTO @Kullanicilar VALUES
    (N'Citizen', N'OrnekVatandas01', N'Demo', N'seed.vatandas01', N'seed.vatandas01@example.test', N'05000000011'),
    (N'Citizen', N'OrnekVatandas02', N'Demo', N'seed.vatandas02', N'seed.vatandas02@example.test', N'05000000012'),
    (N'Citizen', N'OrnekVatandas03', N'Demo', N'seed.vatandas03', N'seed.vatandas03@example.test', N'05000000013'),
    (N'Citizen', N'OrnekVatandas04', N'Demo', N'seed.vatandas04', N'seed.vatandas04@example.test', N'05000000014'),
    (N'Citizen', N'OrnekVatandas05', N'Demo', N'seed.vatandas05', N'seed.vatandas05@example.test', N'05000000015'),
    (N'Citizen', N'OrnekVatandas06', N'Demo', N'seed.vatandas06', N'seed.vatandas06@example.test', N'05000000016'),
    (N'Admin', N'OrnekYonetici01', N'Demo', N'seed.yonetici01', N'seed.yonetici01@example.test', N'05000000021'),
    (N'Admin', N'OrnekYonetici02', N'Demo', N'seed.yonetici02', N'seed.yonetici02@example.test', N'05000000022'),
    (N'Admin', N'OrnekYonetici03', N'Demo', N'seed.yonetici03', N'seed.yonetici03@example.test', N'05000000023'),
    (N'Admin', N'OrnekYonetici01', N'Demo', N'seed.yonetici01', N'seed.yonetici01@example.test', N'05000000031');

    INSERT INTO dbo.Kullanici (RolId, Ad, Soyad, KullaniciAdi, Eposta, ParolaHash, Telefon)
    SELECT r.RolId, s.Ad, s.Soyad, s.KullaniciAdi, s.Eposta,
           N'scrypt:32768:8:1$LQso9hUkkKj9A0Sj$75a46160fd2f6b55600c53816c1535aa11a48513c5a1b381ce8e2b34ed125332895f1d637d50d98c69660ffaff4eb4da5649ef9c8bf986a11b7ffb676a7a61e7',
           s.Telefon
    FROM @Kullanicilar s INNER JOIN dbo.Rol r ON r.RolAdi = s.RolAdi
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Kullanici k WHERE k.KullaniciAdi = s.KullaniciAdi OR k.Eposta = s.Eposta);

    /* 3. Ekipler ve uzmanliklar. */
    DECLARE @Ekipler TABLE (EkipKodu NVARCHAR(20), EkipAdi NVARCHAR(100), Durum NVARCHAR(20), Telefon NVARCHAR(20));
    INSERT INTO @Ekipler VALUES
    (N'AK-02', N'Arama Kurtarma Ekibi 2', N'Musait', N'02160000101'),
    (N'SB-02', N'Saglik Destek Ekibi 2', N'Gorevde', N'02160000102'),
    (N'YM-02', N'Yangin Mudahale Ekibi 2', N'Gorevde', N'02160000103'),
    (N'LJ-01', N'Lojistik Destek Ekibi', N'Musait', N'02160000104'),
    (N'TK-01', N'Teknik Altyapi Ekibi', N'Gorevde', N'02160000105'),
    (N'HB-01', N'Tehlikeli Madde Ekibi', N'Gorevde', N'02160000106'),
    (N'TH-01', N'Tahliye ve Barinma Ekibi', N'Musait', N'02160000107'),
    (N'PS-01', N'Psikososyal Destek Ekibi', N'Musait', N'02160000108'),
    (N'ST-01', N'Su Tahliye Ekibi', N'Gorevde', N'02160000109'),
    (N'TY-01', N'Trafik Yonlendirme Ekibi', N'Musait', N'02160000110');
    INSERT INTO dbo.Ekip (EkipKodu, EkipAdi, Durum, Telefon)
    SELECT s.EkipKodu, s.EkipAdi, s.Durum, s.Telefon FROM @Ekipler s
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Ekip e WHERE e.EkipKodu = s.EkipKodu);

    DECLARE @Uzmanliklar TABLE (UzmanlikAdi NVARCHAR(100), Aciklama NVARCHAR(250));
    INSERT INTO @Uzmanliklar VALUES
    (N'Lojistik Destek', N'Malzeme ve dagitim koordinasyonu'),
    (N'Teknik Altyapi Onarimi', N'Enerji, su ve iletisim altyapisi teknik destegi'),
    (N'Tahliye Koordinasyonu', N'Guvenli tahliye yonlendirmesi'),
    (N'Psikososyal Destek', N'Afet sonrasi psikososyal destek'),
    (N'Tehlikeli Madde Mudahalesi', N'Tehlikeli madde risklerinin yonetimi'),
    (N'Su Tahliye', N'Su baskini tahliyesi ve pompalama'),
    (N'Haberlesme Koordinasyonu', N'Saha haberlesme destegi'),
    (N'Yapisal Hasar Degerlendirmesi', N'Yapi guvenligi ilk degerlendirmesi'),
    (N'Trafik Yonlendirme', N'Acil durum trafik akisi yonetimi'),
    (N'Acil Barinma', N'Gecici barinma alani kurulumu');
    INSERT INTO dbo.Uzmanlik (UzmanlikAdi, Aciklama)
    SELECT s.UzmanlikAdi, s.Aciklama FROM @Uzmanliklar s
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Uzmanlik u WHERE u.UzmanlikAdi = s.UzmanlikAdi);

    /* 4. Yeni bolgelere bagli, koordinatlari ornek olarak belirtilmis toplanma alanlari. */
    DECLARE @Alanlar TABLE (BolgeKodu NVARCHAR(20), AlanAdi NVARCHAR(120), Adres NVARCHAR(250), Kapasite INT, Enlem DECIMAL(9,6), Boylam DECIMAL(9,6));
    INSERT INTO @Alanlar VALUES
    (N'BSK-01', N'Besiktas Ornek Toplanma Alani', N'Ornek mahalle, Besiktas', 900, 41.042100, 29.006500),
    (N'FTH-01', N'Fatih Ornek Toplanma Alani', N'Ornek mahalle, Fatih', 1100, 41.018900, 28.949800),
    (N'MLT-01', N'Maltepe Ornek Toplanma Alani', N'Ornek mahalle, Maltepe', 800, 40.932400, 29.131100),
    (N'PND-01', N'Pendik Ornek Toplanma Alani', N'Ornek mahalle, Pendik', 950, 40.874500, 29.235800),
    (N'SNC-01', N'Sancaktepe Ornek Toplanma Alani', N'Ornek mahalle, Sancaktepe', 750, 41.002800, 29.231500),
    (N'SSL-01', N'Sisli Ornek Toplanma Alani', N'Ornek mahalle, Sisli', 700, 41.061400, 28.987600),
    (N'BKR-01', N'Bakirkoy Ornek Toplanma Alani', N'Ornek mahalle, Bakirkoy', 1000, 40.978700, 28.872400),
    (N'ESY-01', N'Esenyurt Ornek Toplanma Alani', N'Ornek mahalle, Esenyurt', 1200, 41.034100, 28.680900),
    (N'BYZ-01', N'Beykoz Ornek Toplanma Alani', N'Ornek mahalle, Beykoz', 650, 41.134600, 29.095300),
    (N'TZL-01', N'Tuzla Ornek Toplanma Alani', N'Ornek mahalle, Tuzla', 850, 40.821200, 29.300600);
    INSERT INTO dbo.ToplanmaAlani (BolgeId, AlanAdi, Adres, Kapasite, Enlem, Boylam)
    SELECT b.BolgeId, s.AlanAdi, s.Adres, s.Kapasite, s.Enlem, s.Boylam
    FROM @Alanlar s INNER JOIN dbo.Bolge b ON b.BolgeKodu = s.BolgeKodu
    WHERE NOT EXISTS (SELECT 1 FROM dbo.ToplanmaAlani ta WHERE ta.AlanAdi = s.AlanAdi);

    /* 5. Ekip-uzmanlik eslesmeleri: bilesik anahtar tekrarini onler. */
    DECLARE @EkipUzmanlikPlan TABLE (EkipKodu NVARCHAR(20), UzmanlikAdi NVARCHAR(100));
    INSERT INTO @EkipUzmanlikPlan VALUES
    (N'AK-02', N'Yapisal Hasar Degerlendirmesi'), (N'SB-02', N'Psikososyal Destek'),
    (N'YM-02', N'Haberlesme Koordinasyonu'), (N'LJ-01', N'Lojistik Destek'),
    (N'TK-01', N'Teknik Altyapi Onarimi'), (N'HB-01', N'Tehlikeli Madde Mudahalesi'),
    (N'TH-01', N'Tahliye Koordinasyonu'), (N'PS-01', N'Psikososyal Destek'),
    (N'ST-01', N'Su Tahliye'), (N'TY-01', N'Trafik Yonlendirme');
    INSERT INTO dbo.EkipUzmanlik (EkipId, UzmanlikId)
    SELECT e.EkipId, u.UzmanlikId FROM @EkipUzmanlikPlan s
    INNER JOIN dbo.Ekip e ON e.EkipKodu = s.EkipKodu
    INNER JOIN dbo.Uzmanlik u ON u.UzmanlikAdi = s.UzmanlikAdi
    WHERE NOT EXISTS (SELECT 1 FROM dbo.EkipUzmanlik eu WHERE eu.EkipId = e.EkipId AND eu.UzmanlikId = u.UzmanlikId);

    /* 6. Ekip uyeleri: ilk uc lider, yeni Admin hesaplariyla baglidir. */
    DECLARE @Uyeler TABLE (EkipKodu NVARCHAR(20), KullaniciAdi NVARCHAR(50) NULL, Ad NVARCHAR(50), Soyad NVARCHAR(50), GorevUnvani NVARCHAR(80), Telefon NVARCHAR(20));
    INSERT INTO @Uyeler VALUES
    (N'AK-02', N'seed.yonetici01', N'OrnekYonetici01', N'Demo', N'Ekip Lideri', N'05000000021'),
    (N'SB-02', N'seed.yonetici02', N'OrnekYonetici02', N'Demo', N'Saglik Yonetici', N'05000000022'),
    (N'YM-02', N'seed.yonetici03', N'OrnekYonetici03', N'Demo', N'Mudahale Yonetici', N'05000000023'),
    (N'LJ-01', NULL, N'OrnekPersonel01', N'Demo', N'Lojistik Personeli', N'05000000101'),
    (N'TK-01', NULL, N'OrnekPersonel02', N'Demo', N'Teknik Personel', N'05000000102'),
    (N'HB-01', NULL, N'OrnekPersonel03', N'Demo', N'Tehlikeli Madde Uzmani', N'05000000103'),
    (N'TH-01', NULL, N'OrnekPersonel04', N'Demo', N'Tahliye Gorevlisi', N'05000000104'),
    (N'PS-01', NULL, N'OrnekPersonel05', N'Demo', N'Psikososyal Destek Gorevlisi', N'05000000105'),
    (N'ST-01', NULL, N'OrnekPersonel06', N'Demo', N'Su Tahliye Operatori', N'05000000106'),
    (N'TY-01', NULL, N'OrnekPersonel07', N'Demo', N'Trafik Yonlendirme Gorevlisi', N'05000000107');
    INSERT INTO dbo.EkipUyesi (EkipId, KullaniciId, Ad, Soyad, GorevUnvani, Telefon)
    SELECT e.EkipId, k.KullaniciId, s.Ad, s.Soyad, s.GorevUnvani, s.Telefon
    FROM @Uyeler s INNER JOIN dbo.Ekip e ON e.EkipKodu = s.EkipKodu
    LEFT JOIN dbo.Kullanici k ON k.KullaniciAdi = s.KullaniciAdi
    WHERE NOT EXISTS (SELECT 1 FROM dbo.EkipUyesi eu WHERE eu.EkipId = e.EkipId AND eu.Ad = s.Ad AND eu.Soyad = s.Soyad);

    /* 7. On yeni olay/bildirim. Kayitlar benzersiz basliklar araciligiyla idempotenttir. */
    DECLARE @Olaylar TABLE (Baslik NVARCHAR(150), BolgeKodu NVARCHAR(20), TurAdi NVARCHAR(60), DurumAdi NVARCHAR(40), KullaniciAdi NVARCHAR(50), Aciklama NVARCHAR(1000), Adres NVARCHAR(250), Seviye TINYINT, BaslangicTarihi DATETIME2, BitisTarihi DATETIME2 NULL);
    INSERT INTO @Olaylar VALUES
    (N'Ornek Gaz Sizintisi - Besiktas', N'BSK-01', N'Gaz Sizintisi', N'Yeni', N'seed.vatandas01', N'Ornek veri: binada gaz kokusu bildirimi.', N'Ornek sokak 1, Besiktas', 4, '2026-11-12T08:20:00', NULL),
    (N'Ornek Heyelan Riski - Beykoz', N'BYZ-01', N'Heyelan', N'Aktif', N'seed.vatandas02', N'Ornek veri: yamacta toprak kaymasi bildirimi.', N'Ornek cadde 2, Beykoz', 5, '2026-11-13T10:10:00', NULL),
    (N'Ornek Endustriyel Kaza - Tuzla', N'TZL-01', N'Endustriyel Kaza', N'Kapandi', N'seed.vatandas03', N'Ornek veri: tesis ici yaralanma bildirimi.', N'Ornek sanayi alani 3, Tuzla', 3, '2026-11-14T09:00:00', '2026-11-14T13:30:00'),
    (N'Ornek Altyapi Arizasi - Sisli', N'SSL-01', N'Altyapi Arizasi', N'Aktif', N'seed.vatandas04', N'Ornek veri: ana su hattinda ariza bildirimi.', N'Ornek bulvar 4, Sisli', 3, '2026-11-15T07:45:00', NULL),
    (N'Ornek Yapisal Hasar - Fatih', N'FTH-01', N'Yapisal Hasar Riski', N'Kontrol Altinda', N'seed.vatandas05', N'Ornek veri: tarihi yapida catlak bildirimi.', N'Ornek meydan 5, Fatih', 4, '2026-11-16T11:15:00', NULL),
    (N'Ornek Tehlikeli Madde - Pendik', N'PND-01', N'Tehlikeli Madde Olayi', N'Aktif', N'seed.vatandas06', N'Ornek veri: supheli kimyasal madde bildirimi.', N'Ornek depo alani 6, Pendik', 5, '2026-11-17T14:00:00', NULL),
    (N'Ornek Deprem Sonrasi Hasar - Maltepe', N'MLT-01', N'Deprem', N'Kapandi', N'seed.vatandas01', N'Ornek veri: deprem sonrasi hafif bina hasari.', N'Ornek mahalle 7, Maltepe', 2, '2026-11-18T06:30:00', '2026-11-18T16:00:00'),
    (N'Ornek Trafik Kazasi - Sancaktepe', N'SNC-01', N'Trafik Kazasi', N'Yeni', N'seed.vatandas02', N'Ornek veri: iki aracli trafik kazasi bildirimi.', N'Ornek kavsak 8, Sancaktepe', 3, '2026-11-19T17:20:00', NULL),
    (N'Ornek Yangin - Bakirkoy', N'BKR-01', N'Yangin', N'Aktif', N'seed.vatandas03', N'Ornek veri: is yeri yangini bildirimi.', N'Ornek is merkezi 9, Bakirkoy', 4, '2026-11-20T12:40:00', NULL),
    (N'Ornek Su Baskini - Esenyurt', N'ESY-01', N'Sel', N'Kontrol Altinda', N'seed.vatandas04', N'Ornek veri: bodrum katta su baskini bildirimi.', N'Ornek site 10, Esenyurt', 3, '2026-11-21T18:10:00', NULL);
    INSERT INTO dbo.Olay (BolgeId, OlayTuruId, OlayDurumuId, OlusturanKullaniciId, Baslik, Aciklama, Adres, Seviye, BaslangicTarihi, BitisTarihi)
    SELECT b.BolgeId, ot.OlayTuruId, od.OlayDurumuId, k.KullaniciId, s.Baslik, s.Aciklama, s.Adres, s.Seviye, s.BaslangicTarihi, s.BitisTarihi
    FROM @Olaylar s INNER JOIN dbo.Bolge b ON b.BolgeKodu = s.BolgeKodu
    INNER JOIN dbo.OlayTuru ot ON ot.TurAdi = s.TurAdi
    INNER JOIN dbo.OlayDurumu od ON od.DurumAdi = s.DurumAdi
    INNER JOIN dbo.Kullanici k ON k.KullaniciAdi = s.KullaniciAdi
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Olay o WHERE o.Baslik = s.Baslik);

    /* 8. Kronolojik durum gecmisi; ilk kayitta Onceki durum NULL'dir. */
    DECLARE @Gecmis TABLE (Baslik NVARCHAR(150), OncekiDurum NVARCHAR(40) NULL, YeniDurum NVARCHAR(40), DegistirenKullanici NVARCHAR(50), Aciklama NVARCHAR(500), DegisiklikTarihi DATETIME2);
    INSERT INTO @Gecmis VALUES
    (N'Ornek Gaz Sizintisi - Besiktas', NULL, N'Yeni', N'seed.yonetici01', N'Ornek kayit olusturuldu.', '2026-11-12T08:25:00'),
    (N'Ornek Heyelan Riski - Beykoz', NULL, N'Yeni', N'seed.yonetici01', N'Ornek kayit olusturuldu.', '2026-11-13T10:15:00'),
    (N'Ornek Heyelan Riski - Beykoz', N'Yeni', N'Aktif', N'seed.yonetici01', N'Saha ekibi sevk edildi.', '2026-11-13T10:35:00'),
    (N'Ornek Endustriyel Kaza - Tuzla', NULL, N'Yeni', N'seed.yonetici02', N'Ornek kayit olusturuldu.', '2026-11-14T09:05:00'),
    (N'Ornek Endustriyel Kaza - Tuzla', N'Yeni', N'Aktif', N'seed.yonetici02', N'Saglik destegi baslatildi.', '2026-11-14T09:25:00'),
    (N'Ornek Endustriyel Kaza - Tuzla', N'Aktif', N'Kapandi', N'seed.yonetici02', N'Mudahale tamamlandi.', '2026-11-14T13:30:00'),
    (N'Ornek Altyapi Arizasi - Sisli', NULL, N'Yeni', N'seed.yonetici03', N'Ornek kayit olusturuldu.', '2026-11-15T07:50:00'),
    (N'Ornek Altyapi Arizasi - Sisli', N'Yeni', N'Aktif', N'seed.yonetici03', N'Teknik ekip goreve basladi.', '2026-11-15T08:20:00'),
    (N'Ornek Yapisal Hasar - Fatih', NULL, N'Yeni', N'seed.yonetici01', N'Ornek kayit olusturuldu.', '2026-11-16T11:20:00'),
    (N'Ornek Yapisal Hasar - Fatih', N'Yeni', N'Kontrol Altinda', N'seed.yonetici01', N'Yapi incelemesi suruyor.', '2026-11-16T12:00:00'),
    (N'Ornek Tehlikeli Madde - Pendik', NULL, N'Yeni', N'seed.yonetici02', N'Ornek kayit olusturuldu.', '2026-11-17T14:05:00'),
    (N'Ornek Tehlikeli Madde - Pendik', N'Yeni', N'Aktif', N'seed.yonetici02', N'Guvenlik cemberi olusturuldu.', '2026-11-17T14:30:00'),
    (N'Ornek Deprem Sonrasi Hasar - Maltepe', NULL, N'Yeni', N'seed.yonetici03', N'Ornek kayit olusturuldu.', '2026-11-18T06:35:00'),
    (N'Ornek Deprem Sonrasi Hasar - Maltepe', N'Yeni', N'Kapandi', N'seed.yonetici03', N'Kontrol sonrasi risk bulunamadi.', '2026-11-18T16:00:00'),
    (N'Ornek Trafik Kazasi - Sancaktepe', NULL, N'Yeni', N'seed.yonetici01', N'Ornek kayit olusturuldu.', '2026-11-19T17:25:00'),
    (N'Ornek Yangin - Bakirkoy', NULL, N'Yeni', N'seed.yonetici02', N'Ornek kayit olusturuldu.', '2026-11-20T12:45:00'),
    (N'Ornek Yangin - Bakirkoy', N'Yeni', N'Aktif', N'seed.yonetici02', N'Yangin mudahalesi baslatildi.', '2026-11-20T13:00:00'),
    (N'Ornek Su Baskini - Esenyurt', NULL, N'Yeni', N'seed.yonetici03', N'Ornek kayit olusturuldu.', '2026-11-21T18:15:00'),
    (N'Ornek Su Baskini - Esenyurt', N'Yeni', N'Kontrol Altinda', N'seed.yonetici03', N'Su seviyesi kontrol altinda tutuluyor.', '2026-11-21T18:40:00');
    INSERT INTO dbo.DurumGecmisi (OlayId, OncekiOlayDurumuId, YeniOlayDurumuId, DegistirenKullaniciId, Aciklama, DegisiklikTarihi)
    SELECT o.OlayId, onceki.OlayDurumuId, yeni.OlayDurumuId, k.KullaniciId, s.Aciklama, s.DegisiklikTarihi
    FROM @Gecmis s INNER JOIN dbo.Olay o ON o.Baslik = s.Baslik
    LEFT JOIN dbo.OlayDurumu onceki ON onceki.DurumAdi = s.OncekiDurum
    INNER JOIN dbo.OlayDurumu yeni ON yeni.DurumAdi = s.YeniDurum
    INNER JOIN dbo.Kullanici k ON k.KullaniciAdi = s.DegistirenKullanici
    WHERE NOT EXISTS (SELECT 1 FROM dbo.DurumGecmisi dg WHERE dg.OlayId = o.OlayId AND dg.YeniOlayDurumuId = yeni.OlayDurumuId AND dg.DegisiklikTarihi = s.DegisiklikTarihi);

    /* 9. Her yeni olay icin uzman ekiple birer atama. */
    DECLARE @Atamalar TABLE (Baslik NVARCHAR(150), EkipKodu NVARCHAR(20), AtayanKullanici NVARCHAR(50), AtamaDurumu NVARCHAR(20), AtamaTarihi DATETIME2, GorevBaslamaTarihi DATETIME2 NULL, GorevBitisTarihi DATETIME2 NULL, Notlar NVARCHAR(500));
    INSERT INTO @Atamalar VALUES
    (N'Ornek Gaz Sizintisi - Besiktas', N'HB-01', N'seed.yonetici01', N'Atandi', '2026-11-12T08:35:00', NULL, NULL, N'Gaz olcum ve alan guvenligi icin yeni atama.'),
    (N'Ornek Heyelan Riski - Beykoz', N'AK-02', N'seed.yonetici01', N'Gorevde', '2026-11-13T10:40:00', '2026-11-13T11:10:00', NULL, N'Yamac guvenligi ve tahliye destegi.'),
    (N'Ornek Endustriyel Kaza - Tuzla', N'SB-02', N'seed.yonetici02', N'Tamamlandi', '2026-11-14T09:30:00', '2026-11-14T09:45:00', '2026-11-14T13:00:00', N'Saglik destegi tamamlandi.'),
    (N'Ornek Altyapi Arizasi - Sisli', N'TK-01', N'seed.yonetici03', N'Gorevde', '2026-11-15T08:25:00', '2026-11-15T08:50:00', NULL, N'Teknik altyapi incelemesi devam ediyor.'),
    (N'Ornek Yapisal Hasar - Fatih', N'AK-02', N'seed.yonetici01', N'Yolda', '2026-11-16T12:05:00', NULL, NULL, N'Yapisal hasar degerlendirmesi icin ekip yolda.'),
    (N'Ornek Tehlikeli Madde - Pendik', N'HB-01', N'seed.yonetici02', N'Gorevde', '2026-11-17T14:35:00', '2026-11-17T14:50:00', NULL, N'Tehlikeli madde ekibi sahada.'),
    (N'Ornek Deprem Sonrasi Hasar - Maltepe', N'TH-01', N'seed.yonetici03', N'Tamamlandi', '2026-11-18T07:00:00', '2026-11-18T07:30:00', '2026-11-18T15:30:00', N'Tahliye ve barinma kontrolu tamamlandi.'),
    (N'Ornek Trafik Kazasi - Sancaktepe', N'TY-01', N'seed.yonetici01', N'Atandi', '2026-11-19T17:30:00', NULL, NULL, N'Trafik yonlendirme ekibi icin yeni atama.'),
    (N'Ornek Yangin - Bakirkoy', N'YM-02', N'seed.yonetici02', N'Gorevde', '2026-11-20T13:05:00', '2026-11-20T13:20:00', NULL, N'Yangin mudahalesi suruyor.'),
    (N'Ornek Su Baskini - Esenyurt', N'ST-01', N'seed.yonetici03', N'Gorevde', '2026-11-21T18:25:00', '2026-11-21T18:50:00', NULL, N'Su tahliye calismasi devam ediyor.');
    INSERT INTO dbo.MudahaleAtama (OlayId, EkipId, AtayanKullaniciId, AtamaDurumu, AtamaTarihi, GorevBaslamaTarihi, GorevBitisTarihi, Notlar)
    SELECT o.OlayId, e.EkipId, k.KullaniciId, s.AtamaDurumu, s.AtamaTarihi, s.GorevBaslamaTarihi, s.GorevBitisTarihi, s.Notlar
    FROM @Atamalar s INNER JOIN dbo.Olay o ON o.Baslik = s.Baslik
    INNER JOIN dbo.Ekip e ON e.EkipKodu = s.EkipKodu
    INNER JOIN dbo.Kullanici k ON k.KullaniciAdi = s.AtayanKullanici
    WHERE NOT EXISTS (SELECT 1 FROM dbo.MudahaleAtama ma WHERE ma.OlayId = o.OlayId AND ma.EkipId = e.EkipId);

    COMMIT TRANSACTION;
    PRINT N'Ek ornek veri transaction basariyla tamamlandi.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO

/* Calistirma sonrasi dogrulama: yeni senaryo kayitlarini ve sayilari gosterir. */
SELECT N'Yeni bolgeler' AS Kontrol, COUNT(*) AS KayitSayisi FROM dbo.Bolge WHERE BolgeKodu IN (N'BSK-01',N'FTH-01',N'MLT-01',N'PND-01',N'SNC-01',N'SSL-01',N'BKR-01',N'ESY-01',N'BYZ-01',N'TZL-01')
UNION ALL SELECT N'Yeni kullanicilar', COUNT(*) FROM dbo.Kullanici WHERE KullaniciAdi LIKE N'seed.%'
UNION ALL SELECT N'Yeni ekipler', COUNT(*) FROM dbo.Ekip WHERE EkipKodu IN (N'AK-02',N'SB-02',N'YM-02',N'LJ-01',N'TK-01',N'HB-01',N'TH-01',N'PS-01',N'ST-01',N'TY-01')
UNION ALL SELECT N'Yeni olaylar', COUNT(*) FROM dbo.Olay WHERE Baslik LIKE N'Ornek %'
UNION ALL SELECT N'Yeni atamalar', COUNT(*) FROM dbo.MudahaleAtama ma INNER JOIN dbo.Olay o ON o.OlayId = ma.OlayId WHERE o.Baslik LIKE N'Ornek %';
GO
