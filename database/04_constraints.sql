/* Calistirma sirasi: 3 - UNIQUE, CHECK ve FOREIGN KEY kisitlari */

USE SmartCityDisasterDB;
GO

IF NOT EXISTS (SELECT 1 FROM sys.key_constraints WHERE name = N'UQ_Rol_RolAdi') ALTER TABLE dbo.Rol ADD CONSTRAINT UQ_Rol_RolAdi UNIQUE (RolAdi);
IF NOT EXISTS (SELECT 1 FROM sys.key_constraints WHERE name = N'UQ_Bolge_BolgeKodu') ALTER TABLE dbo.Bolge ADD CONSTRAINT UQ_Bolge_BolgeKodu UNIQUE (BolgeKodu);
IF NOT EXISTS (SELECT 1 FROM sys.key_constraints WHERE name = N'UQ_OlayTuru_TurAdi') ALTER TABLE dbo.OlayTuru ADD CONSTRAINT UQ_OlayTuru_TurAdi UNIQUE (TurAdi);
IF NOT EXISTS (SELECT 1 FROM sys.key_constraints WHERE name = N'UQ_OlayDurumu_DurumAdi') ALTER TABLE dbo.OlayDurumu ADD CONSTRAINT UQ_OlayDurumu_DurumAdi UNIQUE (DurumAdi);
IF NOT EXISTS (SELECT 1 FROM sys.key_constraints WHERE name = N'UQ_OlayDurumu_Siralama') ALTER TABLE dbo.OlayDurumu ADD CONSTRAINT UQ_OlayDurumu_Siralama UNIQUE (Siralama);
IF NOT EXISTS (SELECT 1 FROM sys.key_constraints WHERE name = N'UQ_Kullanici_KullaniciAdi') ALTER TABLE dbo.Kullanici ADD CONSTRAINT UQ_Kullanici_KullaniciAdi UNIQUE (KullaniciAdi);
IF NOT EXISTS (SELECT 1 FROM sys.key_constraints WHERE name = N'UQ_Kullanici_Eposta') ALTER TABLE dbo.Kullanici ADD CONSTRAINT UQ_Kullanici_Eposta UNIQUE (Eposta);
IF NOT EXISTS (SELECT 1 FROM sys.key_constraints WHERE name = N'UQ_Ekip_EkipKodu') ALTER TABLE dbo.Ekip ADD CONSTRAINT UQ_Ekip_EkipKodu UNIQUE (EkipKodu);
IF NOT EXISTS (SELECT 1 FROM sys.key_constraints WHERE name = N'UQ_Uzmanlik_UzmanlikAdi') ALTER TABLE dbo.Uzmanlik ADD CONSTRAINT UQ_Uzmanlik_UzmanlikAdi UNIQUE (UzmanlikAdi);
IF NOT EXISTS (SELECT 1 FROM sys.key_constraints WHERE name = N'UQ_MudahaleAtama_Olay_Ekip') ALTER TABLE dbo.MudahaleAtama ADD CONSTRAINT UQ_MudahaleAtama_Olay_Ekip UNIQUE (OlayId, EkipId);
GO

IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = N'CK_ToplanmaAlani_Kapasite') ALTER TABLE dbo.ToplanmaAlani ADD CONSTRAINT CK_ToplanmaAlani_Kapasite CHECK (Kapasite > 0);
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = N'CK_Olay_Seviye') ALTER TABLE dbo.Olay ADD CONSTRAINT CK_Olay_Seviye CHECK (Seviye BETWEEN 1 AND 5);
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = N'CK_Olay_BitisTarihi') ALTER TABLE dbo.Olay ADD CONSTRAINT CK_Olay_BitisTarihi CHECK (BitisTarihi IS NULL OR BitisTarihi >= BaslangicTarihi);
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = N'CK_Ekip_Durum') ALTER TABLE dbo.Ekip ADD CONSTRAINT CK_Ekip_Durum CHECK (Durum IN (N'Musait', N'Gorevde', N'Pasif'));
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = N'CK_MudahaleAtama_Durum') ALTER TABLE dbo.MudahaleAtama ADD CONSTRAINT CK_MudahaleAtama_Durum CHECK (AtamaDurumu IN (N'Atandi', N'Yolda', N'Gorevde', N'Tamamlandi', N'Iptal'));
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = N'CK_MudahaleAtama_Tarih') ALTER TABLE dbo.MudahaleAtama ADD CONSTRAINT CK_MudahaleAtama_Tarih CHECK (GorevBitisTarihi IS NULL OR GorevBaslamaTarihi IS NULL OR GorevBitisTarihi >= GorevBaslamaTarihi);
GO

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_Kullanici_Rol') ALTER TABLE dbo.Kullanici ADD CONSTRAINT FK_Kullanici_Rol FOREIGN KEY (RolId) REFERENCES dbo.Rol(RolId);
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_ToplanmaAlani_Bolge') ALTER TABLE dbo.ToplanmaAlani ADD CONSTRAINT FK_ToplanmaAlani_Bolge FOREIGN KEY (BolgeId) REFERENCES dbo.Bolge(BolgeId);
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_Olay_Bolge') ALTER TABLE dbo.Olay ADD CONSTRAINT FK_Olay_Bolge FOREIGN KEY (BolgeId) REFERENCES dbo.Bolge(BolgeId);
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_Olay_OlayTuru') ALTER TABLE dbo.Olay ADD CONSTRAINT FK_Olay_OlayTuru FOREIGN KEY (OlayTuruId) REFERENCES dbo.OlayTuru(OlayTuruId);
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_Olay_OlayDurumu') ALTER TABLE dbo.Olay ADD CONSTRAINT FK_Olay_OlayDurumu FOREIGN KEY (OlayDurumuId) REFERENCES dbo.OlayDurumu(OlayDurumuId);
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_Olay_Kullanici') ALTER TABLE dbo.Olay ADD CONSTRAINT FK_Olay_Kullanici FOREIGN KEY (OlusturanKullaniciId) REFERENCES dbo.Kullanici(KullaniciId);
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_DurumGecmisi_Olay') ALTER TABLE dbo.DurumGecmisi ADD CONSTRAINT FK_DurumGecmisi_Olay FOREIGN KEY (OlayId) REFERENCES dbo.Olay(OlayId);
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_DurumGecmisi_OncekiDurum') ALTER TABLE dbo.DurumGecmisi ADD CONSTRAINT FK_DurumGecmisi_OncekiDurum FOREIGN KEY (OncekiOlayDurumuId) REFERENCES dbo.OlayDurumu(OlayDurumuId);
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_DurumGecmisi_YeniDurum') ALTER TABLE dbo.DurumGecmisi ADD CONSTRAINT FK_DurumGecmisi_YeniDurum FOREIGN KEY (YeniOlayDurumuId) REFERENCES dbo.OlayDurumu(OlayDurumuId);
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_DurumGecmisi_Kullanici') ALTER TABLE dbo.DurumGecmisi ADD CONSTRAINT FK_DurumGecmisi_Kullanici FOREIGN KEY (DegistirenKullaniciId) REFERENCES dbo.Kullanici(KullaniciId);
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_EkipUyesi_Ekip') ALTER TABLE dbo.EkipUyesi ADD CONSTRAINT FK_EkipUyesi_Ekip FOREIGN KEY (EkipId) REFERENCES dbo.Ekip(EkipId);
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_EkipUyesi_Kullanici') ALTER TABLE dbo.EkipUyesi ADD CONSTRAINT FK_EkipUyesi_Kullanici FOREIGN KEY (KullaniciId) REFERENCES dbo.Kullanici(KullaniciId);
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_EkipUzmanlik_Ekip') ALTER TABLE dbo.EkipUzmanlik ADD CONSTRAINT FK_EkipUzmanlik_Ekip FOREIGN KEY (EkipId) REFERENCES dbo.Ekip(EkipId);
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_EkipUzmanlik_Uzmanlik') ALTER TABLE dbo.EkipUzmanlik ADD CONSTRAINT FK_EkipUzmanlik_Uzmanlik FOREIGN KEY (UzmanlikId) REFERENCES dbo.Uzmanlik(UzmanlikId);
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_MudahaleAtama_Olay') ALTER TABLE dbo.MudahaleAtama ADD CONSTRAINT FK_MudahaleAtama_Olay FOREIGN KEY (OlayId) REFERENCES dbo.Olay(OlayId);
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_MudahaleAtama_Ekip') ALTER TABLE dbo.MudahaleAtama ADD CONSTRAINT FK_MudahaleAtama_Ekip FOREIGN KEY (EkipId) REFERENCES dbo.Ekip(EkipId);
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_MudahaleAtama_Kullanici') ALTER TABLE dbo.MudahaleAtama ADD CONSTRAINT FK_MudahaleAtama_Kullanici FOREIGN KEY (AtayanKullaniciId) REFERENCES dbo.Kullanici(KullaniciId);
GO
