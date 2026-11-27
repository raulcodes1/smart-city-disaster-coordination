/* Calistirma sirasi: 4 - Iliskili test verileri */

USE SmartCityDisasterDB;
GO

IF NOT EXISTS (SELECT 1 FROM dbo.Rol WHERE RolAdi = N'Citizen')
    INSERT INTO dbo.Rol (RolAdi, Aciklama) VALUES (N'Citizen', N'Vatandas kullanicisi');
IF NOT EXISTS (SELECT 1 FROM dbo.Rol WHERE RolAdi = N'Coordinator')
    INSERT INTO dbo.Rol (RolAdi, Aciklama) VALUES (N'Coordinator', N'Koordinasyon kullanicisi');
IF NOT EXISTS (SELECT 1 FROM dbo.Rol WHERE RolAdi = N'Admin')
    INSERT INTO dbo.Rol (RolAdi, Aciklama) VALUES (N'Admin', N'Sistem yoneticisi');
GO

IF NOT EXISTS (SELECT 1 FROM dbo.Bolge WHERE BolgeKodu = N'KDK-01')
    INSERT INTO dbo.Bolge (BolgeKodu, BolgeAdi, Aciklama) VALUES (N'KDK-01', N'Kadikoy Merkez', N'Kadikoy merkez operasyon bolgesi');
IF NOT EXISTS (SELECT 1 FROM dbo.Bolge WHERE BolgeKodu = N'USK-01')
    INSERT INTO dbo.Bolge (BolgeKodu, BolgeAdi, Aciklama) VALUES (N'USK-01', N'Uskudar Sahil', N'Uskudar sahil operasyon bolgesi');
IF NOT EXISTS (SELECT 1 FROM dbo.Bolge WHERE BolgeKodu = N'ATA-01')
    INSERT INTO dbo.Bolge (BolgeKodu, BolgeAdi, Aciklama) VALUES (N'ATA-01', N'Atasehir Merkez', N'Atasehir merkez operasyon bolgesi');
GO

IF NOT EXISTS (SELECT 1 FROM dbo.OlayTuru WHERE TurAdi = N'Deprem')
    INSERT INTO dbo.OlayTuru (TurAdi, Aciklama) VALUES (N'Deprem', N'Deprem kaynakli hasar veya yardim ihtiyaci');
IF NOT EXISTS (SELECT 1 FROM dbo.OlayTuru WHERE TurAdi = N'Yangin')
    INSERT INTO dbo.OlayTuru (TurAdi, Aciklama) VALUES (N'Yangin', N'Yapi veya alan yangini');
IF NOT EXISTS (SELECT 1 FROM dbo.OlayTuru WHERE TurAdi = N'Sel')
    INSERT INTO dbo.OlayTuru (TurAdi, Aciklama) VALUES (N'Sel', N'Sel veya su baskini');
IF NOT EXISTS (SELECT 1 FROM dbo.OlayTuru WHERE TurAdi = N'Trafik Kazasi')
    INSERT INTO dbo.OlayTuru (TurAdi, Aciklama) VALUES (N'Trafik Kazasi', N'Trafik kazasi');
GO

IF NOT EXISTS (SELECT 1 FROM dbo.OlayDurumu WHERE DurumAdi = N'Yeni')
    INSERT INTO dbo.OlayDurumu (DurumAdi, Siralama, SonlandiriciMi) VALUES (N'Yeni', 1, 0);
IF NOT EXISTS (SELECT 1 FROM dbo.OlayDurumu WHERE DurumAdi = N'Aktif')
    INSERT INTO dbo.OlayDurumu (DurumAdi, Siralama, SonlandiriciMi) VALUES (N'Aktif', 2, 0);
IF NOT EXISTS (SELECT 1 FROM dbo.OlayDurumu WHERE DurumAdi = N'Kontrol Altinda')
    INSERT INTO dbo.OlayDurumu (DurumAdi, Siralama, SonlandiriciMi) VALUES (N'Kontrol Altinda', 3, 0);
IF NOT EXISTS (SELECT 1 FROM dbo.OlayDurumu WHERE DurumAdi = N'Kapandi')
    INSERT INTO dbo.OlayDurumu (DurumAdi, Siralama, SonlandiriciMi) VALUES (N'Kapandi', 4, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.OlayDurumu WHERE DurumAdi = N'Iptal')
    INSERT INTO dbo.OlayDurumu (DurumAdi, Siralama, SonlandiriciMi) VALUES (N'Iptal', 5, 1);
GO

IF NOT EXISTS (SELECT 1 FROM dbo.Kullanici WHERE KullaniciAdi = N'ayse.yilmaz')
INSERT INTO dbo.Kullanici (RolId, Ad, Soyad, KullaniciAdi, Eposta, ParolaHash, Telefon)
SELECT RolId, N'Ayse', N'Yilmaz', N'ayse.yilmaz', N'ayse.yilmaz@example.com', N'scrypt:32768:8:1$LQso9hUkkKj9A0Sj$75a46160fd2f6b55600c53816c1535aa11a48513c5a1b381ce8e2b34ed125332895f1d637d50d98c69660ffaff4eb4da5649ef9c8bf986a11b7ffb676a7a61e7', N'05320000001' FROM dbo.Rol WHERE RolAdi = N'Citizen';
IF NOT EXISTS (SELECT 1 FROM dbo.Kullanici WHERE KullaniciAdi = N'mehmet.demir')
INSERT INTO dbo.Kullanici (RolId, Ad, Soyad, KullaniciAdi, Eposta, ParolaHash, Telefon)
SELECT RolId, N'Mehmet', N'Demir', N'mehmet.demir', N'mehmet.demir@example.com', N'scrypt:32768:8:1$POdjSu7YkkabpvfB$7eafffe3e9d02bc0faccca341816377af8c1f6308402068b615ddc9c934edbecf2f7d64cdc0b4d0541d685f15ab87d86dcc7b7ef2f0b3a9fc066f55072bcfcfb', N'05320000002' FROM dbo.Rol WHERE RolAdi = N'Citizen';
IF NOT EXISTS (SELECT 1 FROM dbo.Kullanici WHERE KullaniciAdi = N'zeynep.koordinator')
INSERT INTO dbo.Kullanici (RolId, Ad, Soyad, KullaniciAdi, Eposta, ParolaHash, Telefon)
SELECT RolId, N'Zeynep', N'Kaya', N'zeynep.koordinator', N'zeynep.kaya@example.com', N'scrypt:32768:8:1$0hdvFMdvYOUW4tSp$5fe62c1cd9faab4015a39844e25cf53288712e0d235419c2369ae598ecfe940ed7434203ecff72256c5caa82dc94b50fd8bcda71dfe28e880b4f1130a9192298', N'05320000003' FROM dbo.Rol WHERE RolAdi = N'Coordinator';
IF NOT EXISTS (SELECT 1 FROM dbo.Kullanici WHERE KullaniciAdi = N'burak.koordinator')
INSERT INTO dbo.Kullanici (RolId, Ad, Soyad, KullaniciAdi, Eposta, ParolaHash, Telefon)
SELECT RolId, N'Burak', N'Arslan', N'burak.koordinator', N'burak.arslan@example.com', N'scrypt:32768:8:1$bYPuDlcOC1q9yKSX$bc4dcde45bc407e9c15401dd88d86a15e200ad6b1e300c45ac5f874f08a5e9e84e6b4bcd357c7085349d7c6cbddb95a6a87f9041c8cf5b0dc9b681a214738992', N'05320000004' FROM dbo.Rol WHERE RolAdi = N'Coordinator';
IF NOT EXISTS (SELECT 1 FROM dbo.Kullanici WHERE KullaniciAdi = N'selin.admin')
INSERT INTO dbo.Kullanici (RolId, Ad, Soyad, KullaniciAdi, Eposta, ParolaHash, Telefon)
SELECT RolId, N'Selin', N'Aksoy', N'selin.admin', N'selin.aksoy@example.com', N'scrypt:32768:8:1$smYsENx0nbivAyK5$44987d5d91940371d1b7746fe856093890dcf74deca49778b6ebb916de8fa1c8439f567377884132531394b939febbb109f893d87ad8b2fb368e44cd1f7cdfde', N'05320000005' FROM dbo.Rol WHERE RolAdi = N'Admin';
GO

IF NOT EXISTS (SELECT 1 FROM dbo.ToplanmaAlani WHERE AlanAdi = N'Kadikoy Belediye Bahcesi')
INSERT INTO dbo.ToplanmaAlani (BolgeId, AlanAdi, Adres, Kapasite, Enlem, Boylam)
SELECT BolgeId, N'Kadikoy Belediye Bahcesi', N'Osmanağa Mahallesi, Kadikoy', 850, 40.990900, 29.027000 FROM dbo.Bolge WHERE BolgeKodu = N'KDK-01';
IF NOT EXISTS (SELECT 1 FROM dbo.ToplanmaAlani WHERE AlanAdi = N'Uskudar Meydan Toplanma Alani')
INSERT INTO dbo.ToplanmaAlani (BolgeId, AlanAdi, Adres, Kapasite, Enlem, Boylam)
SELECT BolgeId, N'Uskudar Meydan Toplanma Alani', N'Uskudar Meydan, Uskudar', 1200, 41.025500, 29.015300 FROM dbo.Bolge WHERE BolgeKodu = N'USK-01';
GO

IF NOT EXISTS (SELECT 1 FROM dbo.Ekip WHERE EkipKodu = N'AK-01')
    INSERT INTO dbo.Ekip (EkipKodu, EkipAdi, Durum, Telefon) VALUES (N'AK-01', N'Arama Kurtarma Ekibi 1', N'Gorevde', N'02160000001');
IF NOT EXISTS (SELECT 1 FROM dbo.Ekip WHERE EkipKodu = N'SG-01')
    INSERT INTO dbo.Ekip (EkipKodu, EkipAdi, Durum, Telefon) VALUES (N'SG-01', N'Saglik Destek Ekibi 1', N'Musait', N'02160000002');
IF NOT EXISTS (SELECT 1 FROM dbo.Ekip WHERE EkipKodu = N'YM-01')
    INSERT INTO dbo.Ekip (EkipKodu, EkipAdi, Durum, Telefon) VALUES (N'YM-01', N'Yangin Mudahale Ekibi 1', N'Musait', N'02160000003');
GO

IF NOT EXISTS (SELECT 1 FROM dbo.Uzmanlik WHERE UzmanlikAdi = N'Arama Kurtarma')
    INSERT INTO dbo.Uzmanlik (UzmanlikAdi, Aciklama) VALUES (N'Arama Kurtarma', N'Enkaz ve kayip kisi arama kurtarma');
IF NOT EXISTS (SELECT 1 FROM dbo.Uzmanlik WHERE UzmanlikAdi = N'Ilk Yardim')
    INSERT INTO dbo.Uzmanlik (UzmanlikAdi, Aciklama) VALUES (N'Ilk Yardim', N'Ilk yardim ve saglik destegi');
IF NOT EXISTS (SELECT 1 FROM dbo.Uzmanlik WHERE UzmanlikAdi = N'Yangin Mudahalesi')
    INSERT INTO dbo.Uzmanlik (UzmanlikAdi, Aciklama) VALUES (N'Yangin Mudahalesi', N'Yangin sondurme ve alan guvenligi');
GO

INSERT INTO dbo.EkipUzmanlik (EkipId, UzmanlikId)
SELECT e.EkipId, u.UzmanlikId FROM dbo.Ekip e CROSS JOIN dbo.Uzmanlik u
WHERE ((e.EkipKodu = N'AK-01' AND u.UzmanlikAdi = N'Arama Kurtarma')
    OR (e.EkipKodu = N'SG-01' AND u.UzmanlikAdi = N'Ilk Yardim')
    OR (e.EkipKodu = N'YM-01' AND u.UzmanlikAdi = N'Yangin Mudahalesi'))
  AND NOT EXISTS (
      SELECT 1 FROM dbo.EkipUzmanlik eu
      WHERE eu.EkipId = e.EkipId AND eu.UzmanlikId = u.UzmanlikId
  );
GO

IF NOT EXISTS (SELECT 1 FROM dbo.EkipUyesi WHERE EkipId = (SELECT EkipId FROM dbo.Ekip WHERE EkipKodu = N'AK-01') AND Ad = N'Zeynep' AND Soyad = N'Kaya')
INSERT INTO dbo.EkipUyesi (EkipId, KullaniciId, Ad, Soyad, GorevUnvani, Telefon)
SELECT e.EkipId, k.KullaniciId, N'Zeynep', N'Kaya', N'Ekip Lideri', N'05320000003' FROM dbo.Ekip e CROSS JOIN dbo.Kullanici k WHERE e.EkipKodu = N'AK-01' AND k.KullaniciAdi = N'zeynep.koordinator';
IF NOT EXISTS (SELECT 1 FROM dbo.EkipUyesi WHERE EkipId = (SELECT EkipId FROM dbo.Ekip WHERE EkipKodu = N'SG-01') AND Ad = N'Elif' AND Soyad = N'Can')
INSERT INTO dbo.EkipUyesi (EkipId, KullaniciId, Ad, Soyad, GorevUnvani, Telefon)
SELECT EkipId, NULL, N'Elif', N'Can', N'Paramedik', N'05320000006' FROM dbo.Ekip WHERE EkipKodu = N'SG-01';
IF NOT EXISTS (SELECT 1 FROM dbo.EkipUyesi WHERE EkipId = (SELECT EkipId FROM dbo.Ekip WHERE EkipKodu = N'YM-01') AND Ad = N'Can' AND Soyad = N'Yildiz')
INSERT INTO dbo.EkipUyesi (EkipId, KullaniciId, Ad, Soyad, GorevUnvani, Telefon)
SELECT EkipId, NULL, N'Can', N'Yildiz', N'Itfaiye Personeli', N'05320000007' FROM dbo.Ekip WHERE EkipKodu = N'YM-01';
GO

IF NOT EXISTS (SELECT 1 FROM dbo.Olay WHERE Baslik = N'Kadikoy bina yangini')
INSERT INTO dbo.Olay (BolgeId, OlayTuruId, OlayDurumuId, OlusturanKullaniciId, Baslik, Aciklama, Adres, Seviye, BaslangicTarihi)
SELECT b.BolgeId, ot.OlayTuruId, od.OlayDurumuId, k.KullaniciId, N'Kadikoy bina yangini', N'Bes katli bir binanin giris katinda yangin bildirimi alindi.', N'Rasimpaşa Mahallesi, Kadikoy', 4, '2026-11-27T09:15:00'
FROM dbo.Bolge b CROSS JOIN dbo.OlayTuru ot CROSS JOIN dbo.OlayDurumu od CROSS JOIN dbo.Kullanici k
WHERE b.BolgeKodu = N'KDK-01' AND ot.TurAdi = N'Yangin' AND od.DurumAdi = N'Aktif' AND k.KullaniciAdi = N'ayse.yilmaz';
IF NOT EXISTS (SELECT 1 FROM dbo.Olay WHERE Baslik = N'Uskudar su baskini')
INSERT INTO dbo.Olay (BolgeId, OlayTuruId, OlayDurumuId, OlusturanKullaniciId, Baslik, Aciklama, Adres, Seviye, BaslangicTarihi)
SELECT b.BolgeId, ot.OlayTuruId, od.OlayDurumuId, k.KullaniciId, N'Uskudar su baskini', N'Yogun yagis sonrasi alt gecitte su birikmesi olustu.', N'Hakimiyet-i Milliye Caddesi, Uskudar', 3, '2026-11-26T17:40:00'
FROM dbo.Bolge b CROSS JOIN dbo.OlayTuru ot CROSS JOIN dbo.OlayDurumu od CROSS JOIN dbo.Kullanici k
WHERE b.BolgeKodu = N'USK-01' AND ot.TurAdi = N'Sel' AND od.DurumAdi = N'Kontrol Altinda' AND k.KullaniciAdi = N'mehmet.demir';
GO

IF NOT EXISTS (SELECT 1 FROM dbo.DurumGecmisi WHERE OlayId = (SELECT OlayId FROM dbo.Olay WHERE Baslik = N'Kadikoy bina yangini') AND YeniOlayDurumuId = (SELECT OlayDurumuId FROM dbo.OlayDurumu WHERE DurumAdi = N'Aktif'))
INSERT INTO dbo.DurumGecmisi (OlayId, OncekiOlayDurumuId, YeniOlayDurumuId, DegistirenKullaniciId, Aciklama, DegisiklikTarihi)
SELECT o.OlayId, NULL, od.OlayDurumuId, k.KullaniciId, N'Olay aktif olarak kaydedildi.', '2026-11-27T09:18:00' FROM dbo.Olay o CROSS JOIN dbo.OlayDurumu od CROSS JOIN dbo.Kullanici k WHERE o.Baslik = N'Kadikoy bina yangini' AND od.DurumAdi = N'Aktif' AND k.KullaniciAdi = N'zeynep.koordinator';
IF NOT EXISTS (SELECT 1 FROM dbo.DurumGecmisi WHERE OlayId = (SELECT OlayId FROM dbo.Olay WHERE Baslik = N'Uskudar su baskini') AND YeniOlayDurumuId = (SELECT OlayDurumuId FROM dbo.OlayDurumu WHERE DurumAdi = N'Kontrol Altinda'))
INSERT INTO dbo.DurumGecmisi (OlayId, OncekiOlayDurumuId, YeniOlayDurumuId, DegistirenKullaniciId, Aciklama, DegisiklikTarihi)
SELECT o.OlayId, NULL, od.OlayDurumuId, k.KullaniciId, N'Su tahliye calismasi kontrol altinda devam ediyor.', '2026-11-26T18:10:00' FROM dbo.Olay o CROSS JOIN dbo.OlayDurumu od CROSS JOIN dbo.Kullanici k WHERE o.Baslik = N'Uskudar su baskini' AND od.DurumAdi = N'Kontrol Altinda' AND k.KullaniciAdi = N'burak.koordinator';
GO

IF NOT EXISTS (SELECT 1 FROM dbo.MudahaleAtama WHERE OlayId = (SELECT OlayId FROM dbo.Olay WHERE Baslik = N'Kadikoy bina yangini') AND EkipId = (SELECT EkipId FROM dbo.Ekip WHERE EkipKodu = N'AK-01'))
INSERT INTO dbo.MudahaleAtama (OlayId, EkipId, AtayanKullaniciId, AtamaDurumu, AtamaTarihi, GorevBaslamaTarihi, Notlar)
SELECT o.OlayId, e.EkipId, k.KullaniciId, N'Gorevde', '2026-11-27T09:20:00', '2026-11-27T09:35:00', N'Bina tahliyesi ve arama kurtarma destegi.' FROM dbo.Olay o CROSS JOIN dbo.Ekip e CROSS JOIN dbo.Kullanici k WHERE o.Baslik = N'Kadikoy bina yangini' AND e.EkipKodu = N'AK-01' AND k.KullaniciAdi = N'zeynep.koordinator';
GO
