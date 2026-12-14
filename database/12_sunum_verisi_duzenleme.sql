/*
  SUNUM VERISI DUZENLEME - CALISTIRMADAN ONCE 11_mevcut_veri_deneticisi.sql
  SONUCLARINI INCELEYIN.

  - SQL Server uyumludur.
  - Mevcut tablolari silmez, DROP/TRUNCATE/DELETE kullanmaz.
  - Bilinen eski ornek metinleri Turkcelestirir.
  - Sunum icin Elif Yildirim vatandasinin 6 baglantili olayini ekler.
  - Hata olursa tum islem ROLLBACK edilir.
*/
USE SmartCityDisasterDB;
GO

SET XACT_ABORT ON;
BEGIN TRY
    BEGIN TRANSACTION;

    /* A. On kosullar */
    IF NOT EXISTS (SELECT 1 FROM dbo.Rol WHERE RolAdi=N'Citizen')
        THROW 53001, N'Citizen rolu bulunamadi.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.Rol WHERE RolAdi=N'Admin')
        THROW 53002, N'Admin rolu bulunamadi.', 1;

    /* B. Referans verilerini Turkcelestir. Mevcut ID degerleri degismez. */
    UPDATE dbo.Rol SET Aciklama=N'Vatandaş kullanıcısı' WHERE RolAdi=N'Citizen';
    UPDATE dbo.Rol SET Aciklama=N'Sistem yöneticisi' WHERE RolAdi=N'Admin';

    UPDATE dbo.Bolge SET BolgeAdi=N'Kadıköy Merkez', Aciklama=N'Kadıköy operasyon bölgesi'
    WHERE BolgeKodu=N'KDK-01';
    UPDATE dbo.Bolge SET BolgeAdi=N'Üsküdar Sahil', Aciklama=N'Üsküdar operasyon bölgesi'
    WHERE BolgeKodu=N'USK-01';
    UPDATE dbo.Bolge SET BolgeAdi=N'Ataşehir Merkez', Aciklama=N'Ataşehir operasyon bölgesi'
    WHERE BolgeKodu=N'ATA-01';
    UPDATE dbo.Bolge SET BolgeAdi=N'Maltepe Operasyon Bölgesi' WHERE BolgeKodu=N'MLT-01';
    UPDATE dbo.Bolge SET BolgeAdi=N'Beşiktaş Operasyon Bölgesi' WHERE BolgeKodu=N'BSK-01';
    UPDATE dbo.Bolge SET BolgeAdi=N'Fatih Operasyon Bölgesi' WHERE BolgeKodu=N'FTH-01';
    UPDATE dbo.Bolge SET BolgeAdi=N'Şişli Operasyon Bölgesi' WHERE BolgeKodu=N'SSL-01';
    UPDATE dbo.Bolge SET BolgeAdi=N'Bakırköy Operasyon Bölgesi' WHERE BolgeKodu=N'BKR-01';
    UPDATE dbo.Bolge SET BolgeAdi=N'Beykoz Operasyon Bölgesi' WHERE BolgeKodu=N'BYZ-01';
    UPDATE dbo.Bolge SET BolgeAdi=N'Tuzla Operasyon Bölgesi' WHERE BolgeKodu=N'TZL-01';

    IF NOT EXISTS (SELECT 1 FROM dbo.Bolge WHERE BolgeKodu=N'UMR-01')
        INSERT INTO dbo.Bolge (BolgeKodu,BolgeAdi,Aciklama)
        VALUES (N'UMR-01',N'Ümraniye Operasyon Bölgesi',N'Ümraniye için kurgusal proje operasyon bölgesi');

    IF EXISTS (SELECT 1 FROM dbo.OlayTuru WHERE TurAdi=N'Yangin')
       AND NOT EXISTS (SELECT 1 FROM dbo.OlayTuru WHERE TurAdi=N'Yangın')
        UPDATE dbo.OlayTuru SET TurAdi=N'Yangın', Aciklama=N'Yapı veya açık alan yangını' WHERE TurAdi=N'Yangin';
    IF EXISTS (SELECT 1 FROM dbo.OlayTuru WHERE TurAdi=N'Trafik Kazasi')
       AND NOT EXISTS (SELECT 1 FROM dbo.OlayTuru WHERE TurAdi=N'Trafik Kazası')
        UPDATE dbo.OlayTuru SET TurAdi=N'Trafik Kazası', Aciklama=N'Trafik kazası bildirimi' WHERE TurAdi=N'Trafik Kazasi';
    IF EXISTS (SELECT 1 FROM dbo.OlayTuru WHERE TurAdi=N'Gaz Sizintisi')
       AND NOT EXISTS (SELECT 1 FROM dbo.OlayTuru WHERE TurAdi=N'Gaz Sızıntısı')
        UPDATE dbo.OlayTuru SET TurAdi=N'Gaz Sızıntısı' WHERE TurAdi=N'Gaz Sizintisi';
    IF NOT EXISTS (SELECT 1 FROM dbo.OlayTuru WHERE TurAdi=N'Heyelan')
        INSERT INTO dbo.OlayTuru (TurAdi,Aciklama) VALUES (N'Heyelan',N'Toprak veya kaya kayması riski');
    IF NOT EXISTS (SELECT 1 FROM dbo.OlayTuru WHERE TurAdi=N'Bina Hasarı')
        INSERT INTO dbo.OlayTuru (TurAdi,Aciklama) VALUES (N'Bina Hasarı',N'Yapısal hasar veya çatlak bildirimi');
    IF NOT EXISTS (SELECT 1 FROM dbo.OlayTuru WHERE TurAdi=N'Gaz Sızıntısı')
        INSERT INTO dbo.OlayTuru (TurAdi,Aciklama) VALUES (N'Gaz Sızıntısı',N'Gaz sızıntısı veya gaz kokusu bildirimi');

    /* Durum adlari ve siralari. Once siralar bos araliga tasinir; UNIQUE korunur. */
    UPDATE dbo.OlayDurumu SET Siralama=Siralama+20 WHERE Siralama BETWEEN 1 AND 10;
    IF EXISTS (SELECT 1 FROM dbo.OlayDurumu WHERE DurumAdi=N'Yeni')
       AND NOT EXISTS (SELECT 1 FROM dbo.OlayDurumu WHERE DurumAdi=N'Yeni Bildirildi')
        UPDATE dbo.OlayDurumu SET DurumAdi=N'Yeni Bildirildi' WHERE DurumAdi=N'Yeni';
    IF EXISTS (SELECT 1 FROM dbo.OlayDurumu WHERE DurumAdi=N'Kontrol Altinda')
       AND NOT EXISTS (SELECT 1 FROM dbo.OlayDurumu WHERE DurumAdi=N'İnceleniyor')
        UPDATE dbo.OlayDurumu SET DurumAdi=N'İnceleniyor' WHERE DurumAdi=N'Kontrol Altinda';
    IF EXISTS (SELECT 1 FROM dbo.OlayDurumu WHERE DurumAdi=N'Aktif')
       AND NOT EXISTS (SELECT 1 FROM dbo.OlayDurumu WHERE DurumAdi=N'Müdahale Devam Ediyor')
        UPDATE dbo.OlayDurumu SET DurumAdi=N'Müdahale Devam Ediyor' WHERE DurumAdi=N'Aktif';
    IF EXISTS (SELECT 1 FROM dbo.OlayDurumu WHERE DurumAdi=N'Kapandi')
       AND NOT EXISTS (SELECT 1 FROM dbo.OlayDurumu WHERE DurumAdi=N'Çözüldü')
        UPDATE dbo.OlayDurumu SET DurumAdi=N'Çözüldü', SonlandiriciMi=1 WHERE DurumAdi=N'Kapandi';
    IF EXISTS (SELECT 1 FROM dbo.OlayDurumu WHERE DurumAdi=N'Iptal')
       AND NOT EXISTS (SELECT 1 FROM dbo.OlayDurumu WHERE DurumAdi=N'İptal Edildi')
        UPDATE dbo.OlayDurumu SET DurumAdi=N'İptal Edildi', SonlandiriciMi=1 WHERE DurumAdi=N'Iptal';
    IF NOT EXISTS (SELECT 1 FROM dbo.OlayDurumu WHERE DurumAdi=N'Ekip Atandı')
        INSERT INTO dbo.OlayDurumu (DurumAdi,Siralama,SonlandiriciMi) VALUES (N'Ekip Atandı',3,0);
    UPDATE dbo.OlayDurumu SET Siralama=1, SonlandiriciMi=0 WHERE DurumAdi=N'Yeni Bildirildi';
    UPDATE dbo.OlayDurumu SET Siralama=2, SonlandiriciMi=0 WHERE DurumAdi=N'İnceleniyor';
    UPDATE dbo.OlayDurumu SET Siralama=3, SonlandiriciMi=0 WHERE DurumAdi=N'Ekip Atandı';
    UPDATE dbo.OlayDurumu SET Siralama=4, SonlandiriciMi=0 WHERE DurumAdi=N'Müdahale Devam Ediyor';
    UPDATE dbo.OlayDurumu SET Siralama=5, SonlandiriciMi=1 WHERE DurumAdi=N'Çözüldü';
    UPDATE dbo.OlayDurumu SET Siralama=6, SonlandiriciMi=1 WHERE DurumAdi=N'İptal Edildi';

    /* C. Bilinen ekip ve uzmanlik metinlerini duzelt. */
    UPDATE dbo.Ekip SET EkipAdi=N'Anadolu Arama Kurtarma Ekibi' WHERE EkipKodu=N'AK-01';
    UPDATE dbo.Ekip SET EkipAdi=N'Acil Sağlık Müdahale Ekibi' WHERE EkipKodu=N'SG-01';
    UPDATE dbo.Ekip SET EkipAdi=N'Yangın Müdahale Ekibi' WHERE EkipKodu=N'YM-01';
    IF EXISTS (SELECT 1 FROM dbo.Uzmanlik WHERE UzmanlikAdi=N'Ilk Yardim')
       AND NOT EXISTS (SELECT 1 FROM dbo.Uzmanlik WHERE UzmanlikAdi=N'İlk Yardım')
        UPDATE dbo.Uzmanlik SET UzmanlikAdi=N'İlk Yardım' WHERE UzmanlikAdi=N'Ilk Yardim';
    IF EXISTS (SELECT 1 FROM dbo.Uzmanlik WHERE UzmanlikAdi=N'Yangin Mudahalesi')
       AND NOT EXISTS (SELECT 1 FROM dbo.Uzmanlik WHERE UzmanlikAdi=N'Yangın Söndürme')
        UPDATE dbo.Uzmanlik SET UzmanlikAdi=N'Yangın Söndürme' WHERE UzmanlikAdi=N'Yangin Mudahalesi';
    IF NOT EXISTS (SELECT 1 FROM dbo.Uzmanlik WHERE UzmanlikAdi=N'Su Tahliye')
        INSERT INTO dbo.Uzmanlik (UzmanlikAdi,Aciklama) VALUES (N'Su Tahliye',N'Su baskını tahliyesi ve pompalama desteği');
    IF NOT EXISTS (SELECT 1 FROM dbo.Ekip WHERE EkipKodu=N'ST-01')
        INSERT INTO dbo.Ekip (EkipKodu,EkipAdi,Durum,Telefon) VALUES (N'ST-01',N'Su Tahliye Müdahale Ekibi',N'Musait',N'02160000109');
    IF NOT EXISTS (SELECT 1 FROM dbo.EkipUzmanlik eu INNER JOIN dbo.Ekip e ON e.EkipId=eu.EkipId INNER JOIN dbo.Uzmanlik u ON u.UzmanlikId=eu.UzmanlikId WHERE e.EkipKodu=N'ST-01' AND u.UzmanlikAdi=N'Su Tahliye')
        INSERT INTO dbo.EkipUzmanlik (EkipId,UzmanlikId)
        SELECT e.EkipId,u.UzmanlikId FROM dbo.Ekip e CROSS JOIN dbo.Uzmanlik u WHERE e.EkipKodu=N'ST-01' AND u.UzmanlikAdi=N'Su Tahliye';

    /* D. Tum giris parolalari hash olarak saklanir; duz metin parola eklenmez. */
    DECLARE @CitizenRolId INT=(SELECT RolId FROM dbo.Rol WHERE RolAdi=N'Citizen');
    DECLARE @AdminRolId INT=(SELECT RolId FROM dbo.Rol WHERE RolAdi=N'Admin');
    DECLARE @ParolaHash NVARCHAR(255)=N'scrypt:32768:8:1$LQso9hUkkKj9A0Sj$75a46160fd2f6b55600c53816c1535aa11a48513c5a1b381ce8e2b34ed125332895f1d637d50d98c69660ffaff4eb4da5649ef9c8bf986a11b7ffb676a7a61e7';
    IF NOT EXISTS (SELECT 1 FROM dbo.Kullanici WHERE KullaniciAdi=N'elif.yildirim' OR Eposta=N'elif.yildirim@ornekproje.test')
        INSERT INTO dbo.Kullanici (RolId,Ad,Soyad,KullaniciAdi,Eposta,ParolaHash,Telefon)
        VALUES (@CitizenRolId,N'Elif',N'Yıldırım',N'elif.yildirim',N'elif.yildirim@ornekproje.test',@ParolaHash,N'05320001001');
    IF NOT EXISTS (SELECT 1 FROM dbo.Kullanici WHERE KullaniciAdi=N'aylin.demir' OR Eposta=N'aylin.demir@ornekproje.test')
        INSERT INTO dbo.Kullanici (RolId,Ad,Soyad,KullaniciAdi,Eposta,ParolaHash,Telefon)
        VALUES (@AdminRolId,N'Aylin',N'Demir',N'aylin.demir',N'aylin.demir@ornekproje.test',@ParolaHash,N'05320001002');
    IF NOT EXISTS (SELECT 1 FROM dbo.Kullanici WHERE KullaniciAdi=N'baris.koc' OR Eposta=N'baris.koc@ornekproje.test')
        INSERT INTO dbo.Kullanici (RolId,Ad,Soyad,KullaniciAdi,Eposta,ParolaHash,Telefon)
        VALUES (@AdminRolId,N'Barış',N'Koç',N'baris.koc',N'baris.koc@ornekproje.test',@ParolaHash,N'05320001003');

    /* E. Ekip uyelerini gercek Kullanici kayitlariyla bagla. */
    INSERT INTO dbo.EkipUyesi (EkipId,KullaniciId,Ad,Soyad,GorevUnvani,Telefon)
    SELECT e.EkipId,k.KullaniciId,k.Ad,k.Soyad,N'Ekip Lideri',k.Telefon
    FROM dbo.Ekip e INNER JOIN dbo.Kullanici k ON k.KullaniciAdi=N'aylin.demir'
    WHERE e.EkipKodu=N'AK-01' AND NOT EXISTS (SELECT 1 FROM dbo.EkipUyesi eu WHERE eu.EkipId=e.EkipId AND eu.KullaniciId=k.KullaniciId);
    INSERT INTO dbo.EkipUyesi (EkipId,KullaniciId,Ad,Soyad,GorevUnvani,Telefon)
    SELECT e.EkipId,k.KullaniciId,k.Ad,k.Soyad,N'Saha Sorumlusu',k.Telefon
    FROM dbo.Ekip e INNER JOIN dbo.Kullanici k ON k.KullaniciAdi=N'baris.koc'
    WHERE e.EkipKodu=N'ST-01' AND NOT EXISTS (SELECT 1 FROM dbo.EkipUyesi eu WHERE eu.EkipId=e.EkipId AND eu.KullaniciId=k.KullaniciId);

    /* F. Kurgusal toplanma alanlari; koordinatlar gercek afet konumu degildir. */
    DECLARE @Alanlar TABLE (BolgeKodu NVARCHAR(20),AlanAdi NVARCHAR(120),Adres NVARCHAR(250),Kapasite INT,Enlem DECIMAL(9,6),Boylam DECIMAL(9,6));
    INSERT INTO @Alanlar VALUES
    (N'KDK-01',N'Kadıköy Rıhtım Toplanma Alanı',N'Kurgusal proje adresi, Kadıköy',700,40.990900,29.027000),
    (N'USK-01',N'Üsküdar Sahil Toplanma Alanı',N'Kurgusal proje adresi, Üsküdar',900,41.025500,29.015300),
    (N'ATA-01',N'Ataşehir Kent Parkı Toplanma Alanı',N'Kurgusal proje adresi, Ataşehir',650,40.992500,29.124000),
    (N'MLT-01',N'Maltepe Sahil Toplanma Alanı',N'Kurgusal proje adresi, Maltepe',800,40.932400,29.131100),
    (N'UMR-01',N'Ümraniye Meydan Toplanma Alanı',N'Kurgusal proje adresi, Ümraniye',750,41.024000,29.124000);
    INSERT INTO dbo.ToplanmaAlani (BolgeId,AlanAdi,Adres,Kapasite,Enlem,Boylam)
    SELECT b.BolgeId,a.AlanAdi,a.Adres,a.Kapasite,a.Enlem,a.Boylam FROM @Alanlar a INNER JOIN dbo.Bolge b ON b.BolgeKodu=a.BolgeKodu
    WHERE NOT EXISTS (SELECT 1 FROM dbo.ToplanmaAlani ta WHERE ta.AlanAdi=a.AlanAdi);

    /* G. Elif Yildirim icin 6 farkli ve baglantili olay. */
    DECLARE @ElifId INT=(SELECT TOP (1) KullaniciId FROM dbo.Kullanici WHERE KullaniciAdi=N'elif.yildirim' OR Eposta=N'elif.yildirim@ornekproje.test');
    DECLARE @AylinId INT=(SELECT TOP (1) KullaniciId FROM dbo.Kullanici WHERE KullaniciAdi=N'aylin.demir' OR Eposta=N'aylin.demir@ornekproje.test');
    DECLARE @OlayPlan TABLE (Baslik NVARCHAR(150),BolgeKodu NVARCHAR(20),TurAdi NVARCHAR(60),DurumAdi NVARCHAR(40),Aciklama NVARCHAR(1000),Adres NVARCHAR(250),Seviye TINYINT,BaslangicTarihi DATETIME2,BitisTarihi DATETIME2 NULL);
    INSERT INTO @OlayPlan VALUES
    (N'Kadıköy Apartman Yangını',N'KDK-01',N'Yangın',N'Çözüldü',N'Kurgusal senaryoda apartman girişindeki küçük yangın itfaiye desteğiyle söndürülmüştür.',N'Kurgusal proje adresi, Kadıköy',4,'2026-11-01T09:10:00','2026-11-01T11:05:00'),
    (N'Üsküdar Alt Geçit Su Birikintisi',N'USK-01',N'Sel',N'Müdahale Devam Ediyor',N'Kurgusal senaryoda yoğun yağış nedeniyle alt geçitte su birikintisi bildirilmiştir.',N'Kurgusal proje adresi, Üsküdar',3,'2026-11-03T14:20:00',NULL),
    (N'Ataşehir Bina Çatlak Bildirimi',N'ATA-01',N'Bina Hasarı',N'İnceleniyor',N'Kurgusal senaryoda bina dış cephesindeki çatlaklar için teknik inceleme talep edilmiştir.',N'Kurgusal proje adresi, Ataşehir',3,'2026-11-05T10:40:00',NULL),
    (N'Maltepe Deprem Sonrası Hasar Bildirimi',N'MLT-01',N'Deprem',N'Ekip Atandı',N'Kurgusal senaryoda deprem sonrası hafif yapısal hasar incelemesi istenmiştir.',N'Kurgusal proje adresi, Maltepe',4,'2026-11-07T08:30:00',NULL),
    (N'Ümraniye Yamaç Kayması Riski',N'UMR-01',N'Heyelan',N'Yeni Bildirildi',N'Kurgusal senaryoda yağış sonrası yamaçta toprak hareketi gözlenmiştir.',N'Kurgusal proje adresi, Ümraniye',5,'2026-11-09T16:15:00',NULL),
    (N'Kadıköy Doğal Gaz Kokusu Bildirimi',N'KDK-01',N'Gaz Sızıntısı',N'Çözüldü',N'Kurgusal senaryoda binada gaz kokusu ihbarı alınmış ve alan güvenliği sağlanmıştır.',N'Kurgusal proje adresi, Kadıköy',4,'2026-11-11T19:00:00','2026-11-11T20:20:00');
    INSERT INTO dbo.Olay (BolgeId,OlayTuruId,OlayDurumuId,OlusturanKullaniciId,Baslik,Aciklama,Adres,Seviye,BaslangicTarihi,BitisTarihi)
    SELECT b.BolgeId,t.OlayTuruId,d.OlayDurumuId,@ElifId,p.Baslik,p.Aciklama,p.Adres,p.Seviye,p.BaslangicTarihi,p.BitisTarihi
    FROM @OlayPlan p INNER JOIN dbo.Bolge b ON b.BolgeKodu=p.BolgeKodu
    INNER JOIN dbo.OlayTuru t ON t.TurAdi=p.TurAdi INNER JOIN dbo.OlayDurumu d ON d.DurumAdi=p.DurumAdi
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Olay o WHERE o.Baslik=p.Baslik);

    /* H. Kronolojik durum gecmisleri */
    DECLARE @GecmisPlan TABLE (Baslik NVARCHAR(150),OncekiDurum NVARCHAR(40) NULL,YeniDurum NVARCHAR(40),DegisiklikTarihi DATETIME2,Aciklama NVARCHAR(500),VatandasMi BIT);
    INSERT INTO @GecmisPlan VALUES
    (N'Kadıköy Apartman Yangını',NULL,N'Yeni Bildirildi','2026-11-01T09:10:00',N'Vatandaş bildirimi kaydedildi.',1),(N'Kadıköy Apartman Yangını',N'Yeni Bildirildi',N'Ekip Atandı','2026-11-01T09:18:00',N'Yangın müdahale ekibi atandı.',0),(N'Kadıköy Apartman Yangını',N'Ekip Atandı',N'Çözüldü','2026-11-01T11:05:00',N'Müdahale tamamlandı.',0),
    (N'Üsküdar Alt Geçit Su Birikintisi',NULL,N'Yeni Bildirildi','2026-11-03T14:20:00',N'Vatandaş bildirimi kaydedildi.',1),(N'Üsküdar Alt Geçit Su Birikintisi',N'Yeni Bildirildi',N'Ekip Atandı','2026-11-03T14:30:00',N'Su tahliye ekibi atandı.',0),(N'Üsküdar Alt Geçit Su Birikintisi',N'Ekip Atandı',N'Müdahale Devam Ediyor','2026-11-03T14:50:00',N'Pompalama çalışması sürüyor.',0),
    (N'Ataşehir Bina Çatlak Bildirimi',NULL,N'Yeni Bildirildi','2026-11-05T10:40:00',N'Vatandaş bildirimi kaydedildi.',1),(N'Ataşehir Bina Çatlak Bildirimi',N'Yeni Bildirildi',N'İnceleniyor','2026-11-05T11:05:00',N'Teknik inceleme için kayıt açıldı.',0),
    (N'Maltepe Deprem Sonrası Hasar Bildirimi',NULL,N'Yeni Bildirildi','2026-11-07T08:30:00',N'Vatandaş bildirimi kaydedildi.',1),(N'Maltepe Deprem Sonrası Hasar Bildirimi',N'Yeni Bildirildi',N'Ekip Atandı','2026-11-07T08:50:00',N'Arama kurtarma ekibi atandı.',0),
    (N'Ümraniye Yamaç Kayması Riski',NULL,N'Yeni Bildirildi','2026-11-09T16:15:00',N'Vatandaş bildirimi kaydedildi.',1),
    (N'Kadıköy Doğal Gaz Kokusu Bildirimi',NULL,N'Yeni Bildirildi','2026-11-11T19:00:00',N'Vatandaş bildirimi kaydedildi.',1),(N'Kadıköy Doğal Gaz Kokusu Bildirimi',N'Yeni Bildirildi',N'Ekip Atandı','2026-11-11T19:08:00',N'Yangın müdahale ekibi atandı.',0),(N'Kadıköy Doğal Gaz Kokusu Bildirimi',N'Ekip Atandı',N'Çözüldü','2026-11-11T20:20:00',N'Gaz ölçümü tamamlandı ve alan güvenli bulundu.',0);
    INSERT INTO dbo.DurumGecmisi (OlayId,OncekiOlayDurumuId,YeniOlayDurumuId,DegistirenKullaniciId,Aciklama,DegisiklikTarihi)
    SELECT o.OlayId,onceki.OlayDurumuId,yeni.OlayDurumuId,CASE WHEN p.VatandasMi=1 THEN @ElifId ELSE @AylinId END,p.Aciklama,p.DegisiklikTarihi
    FROM @GecmisPlan p INNER JOIN dbo.Olay o ON o.Baslik=p.Baslik
    LEFT JOIN dbo.OlayDurumu onceki ON onceki.DurumAdi=p.OncekiDurum
    INNER JOIN dbo.OlayDurumu yeni ON yeni.DurumAdi=p.YeniDurum
    WHERE NOT EXISTS (SELECT 1 FROM dbo.DurumGecmisi dg WHERE dg.OlayId=o.OlayId AND dg.YeniOlayDurumuId=yeni.OlayDurumuId AND dg.DegisiklikTarihi=p.DegisiklikTarihi);

    /* I. Olay turu ile uzmanligi uyumlu ekip atamalari */
    DECLARE @AtamaPlan TABLE (Baslik NVARCHAR(150),EkipKodu NVARCHAR(20),AtamaDurumu NVARCHAR(20),AtamaTarihi DATETIME2,GorevBaslamaTarihi DATETIME2 NULL,GorevBitisTarihi DATETIME2 NULL,Notlar NVARCHAR(500));
    INSERT INTO @AtamaPlan VALUES
    (N'Kadıköy Apartman Yangını',N'YM-01',N'Tamamlandi','2026-11-01T09:18:00','2026-11-01T09:30:00','2026-11-01T11:05:00',N'Yangın söndürme ve alan güvenliği tamamlandı.'),
    (N'Üsküdar Alt Geçit Su Birikintisi',N'ST-01',N'Gorevde','2026-11-03T14:30:00','2026-11-03T14:50:00',NULL,N'Su tahliye ve pompalama çalışması sürüyor.'),
    (N'Maltepe Deprem Sonrası Hasar Bildirimi',N'AK-01',N'Atandi','2026-11-07T08:50:00',NULL,NULL,N'Yapısal hasar için arama kurtarma ekibi atandı.'),
    (N'Kadıköy Doğal Gaz Kokusu Bildirimi',N'YM-01',N'Tamamlandi','2026-11-11T19:08:00','2026-11-11T19:20:00','2026-11-11T20:20:00',N'Gaz ölçümü ve alan güvenliği tamamlandı.');
    INSERT INTO dbo.MudahaleAtama (OlayId,EkipId,AtayanKullaniciId,AtamaDurumu,AtamaTarihi,GorevBaslamaTarihi,GorevBitisTarihi,Notlar)
    SELECT o.OlayId,e.EkipId,@AylinId,p.AtamaDurumu,p.AtamaTarihi,p.GorevBaslamaTarihi,p.GorevBitisTarihi,p.Notlar
    FROM @AtamaPlan p INNER JOIN dbo.Olay o ON o.Baslik=p.Baslik INNER JOIN dbo.Ekip e ON e.EkipKodu=p.EkipKodu
    WHERE NOT EXISTS (SELECT 1 FROM dbo.MudahaleAtama ma WHERE ma.OlayId=o.OlayId AND ma.EkipId=e.EkipId);
    UPDATE dbo.Ekip SET Durum=N'Gorevde' WHERE EkipKodu IN (N'ST-01',N'AK-01') AND AktifMi=1;
    UPDATE dbo.Ekip SET Durum=N'Musait' WHERE EkipKodu=N'YM-01' AND AktifMi=1;

    /* J. Bilinen eski "Ornek" olay basliklarini sunuma uygun hale getir. */
    UPDATE dbo.Olay SET Baslik=REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(Baslik,N'Ornek ',N''),N'Besiktas',N'Beşiktaş'),N'Sisli',N'Şişli'),N'Bakirkoy',N'Bakırköy'),N'Yapisal',N'Yapısal'),
                        Aciklama=REPLACE(Aciklama,N'Ornek veri: ',N''),Adres=REPLACE(Adres,N'Ornek ',N'Kurgusal ')
    WHERE Baslik LIKE N'Ornek %';

    COMMIT TRANSACTION;
    PRINT N'Sunum verisi düzenleme işlemi başarıyla tamamlandı.';
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
