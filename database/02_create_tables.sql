/* Calistirma sirasi: 2 - Tablolar ve birincil anahtarlar */

USE SmartCityDisasterDB;
GO

IF OBJECT_ID(N'dbo.Rol', N'U') IS NULL
CREATE TABLE dbo.Rol (
    RolId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Rol PRIMARY KEY,
    RolAdi NVARCHAR(30) NOT NULL,
    Aciklama NVARCHAR(200) NULL
);
GO

IF OBJECT_ID(N'dbo.Bolge', N'U') IS NULL
CREATE TABLE dbo.Bolge (
    BolgeId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Bolge PRIMARY KEY,
    BolgeKodu NVARCHAR(20) NOT NULL,
    BolgeAdi NVARCHAR(100) NOT NULL,
    Aciklama NVARCHAR(250) NULL,
    AktifMi BIT NOT NULL CONSTRAINT DF_Bolge_AktifMi DEFAULT (1)
);
GO

IF OBJECT_ID(N'dbo.OlayTuru', N'U') IS NULL
CREATE TABLE dbo.OlayTuru (
    OlayTuruId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_OlayTuru PRIMARY KEY,
    TurAdi NVARCHAR(60) NOT NULL,
    Aciklama NVARCHAR(200) NULL
);
GO

IF OBJECT_ID(N'dbo.OlayDurumu', N'U') IS NULL
CREATE TABLE dbo.OlayDurumu (
    OlayDurumuId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_OlayDurumu PRIMARY KEY,
    DurumAdi NVARCHAR(40) NOT NULL,
    Siralama TINYINT NOT NULL,
    SonlandiriciMi BIT NOT NULL CONSTRAINT DF_OlayDurumu_SonlandiriciMi DEFAULT (0)
);
GO

IF OBJECT_ID(N'dbo.Kullanici', N'U') IS NULL
CREATE TABLE dbo.Kullanici (
    KullaniciId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Kullanici PRIMARY KEY,
    RolId INT NOT NULL,
    Ad NVARCHAR(50) NOT NULL,
    Soyad NVARCHAR(50) NOT NULL,
    KullaniciAdi NVARCHAR(50) NOT NULL,
    Eposta NVARCHAR(120) NOT NULL,
    ParolaHash NVARCHAR(255) NOT NULL,
    Telefon NVARCHAR(20) NULL,
    AktifMi BIT NOT NULL CONSTRAINT DF_Kullanici_AktifMi DEFAULT (1),
    OlusturmaTarihi DATETIME2 NOT NULL CONSTRAINT DF_Kullanici_OlusturmaTarihi DEFAULT (SYSDATETIME())
);
GO

IF OBJECT_ID(N'dbo.ToplanmaAlani', N'U') IS NULL
CREATE TABLE dbo.ToplanmaAlani (
    ToplanmaAlaniId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_ToplanmaAlani PRIMARY KEY,
    BolgeId INT NOT NULL,
    AlanAdi NVARCHAR(120) NOT NULL,
    Adres NVARCHAR(250) NOT NULL,
    Kapasite INT NOT NULL,
    Enlem DECIMAL(9,6) NULL,
    Boylam DECIMAL(9,6) NULL,
    AktifMi BIT NOT NULL CONSTRAINT DF_ToplanmaAlani_AktifMi DEFAULT (1)
);
GO

IF OBJECT_ID(N'dbo.Olay', N'U') IS NULL
CREATE TABLE dbo.Olay (
    OlayId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Olay PRIMARY KEY,
    BolgeId INT NOT NULL,
    OlayTuruId INT NOT NULL,
    OlayDurumuId INT NOT NULL,
    OlusturanKullaniciId INT NOT NULL,
    Baslik NVARCHAR(150) NOT NULL,
    Aciklama NVARCHAR(1000) NOT NULL,
    Adres NVARCHAR(250) NOT NULL,
    Seviye TINYINT NOT NULL,
    BaslangicTarihi DATETIME2 NOT NULL,
    BitisTarihi DATETIME2 NULL,
    OlusturmaTarihi DATETIME2 NOT NULL CONSTRAINT DF_Olay_OlusturmaTarihi DEFAULT (SYSDATETIME())
);
GO

IF OBJECT_ID(N'dbo.DurumGecmisi', N'U') IS NULL
CREATE TABLE dbo.DurumGecmisi (
    DurumGecmisiId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_DurumGecmisi PRIMARY KEY,
    OlayId INT NOT NULL,
    OncekiOlayDurumuId INT NULL,
    YeniOlayDurumuId INT NOT NULL,
    DegistirenKullaniciId INT NOT NULL,
    Aciklama NVARCHAR(500) NULL,
    DegisiklikTarihi DATETIME2 NOT NULL CONSTRAINT DF_DurumGecmisi_DegisiklikTarihi DEFAULT (SYSDATETIME())
);
GO

IF OBJECT_ID(N'dbo.Ekip', N'U') IS NULL
CREATE TABLE dbo.Ekip (
    EkipId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Ekip PRIMARY KEY,
    EkipKodu NVARCHAR(20) NOT NULL,
    EkipAdi NVARCHAR(100) NOT NULL,
    Durum NVARCHAR(20) NOT NULL,
    Telefon NVARCHAR(20) NULL,
    AktifMi BIT NOT NULL CONSTRAINT DF_Ekip_AktifMi DEFAULT (1)
);
GO

IF OBJECT_ID(N'dbo.EkipUyesi', N'U') IS NULL
CREATE TABLE dbo.EkipUyesi (
    EkipUyesiId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_EkipUyesi PRIMARY KEY,
    EkipId INT NOT NULL,
    KullaniciId INT NULL,
    Ad NVARCHAR(50) NOT NULL,
    Soyad NVARCHAR(50) NOT NULL,
    GorevUnvani NVARCHAR(80) NOT NULL,
    Telefon NVARCHAR(20) NULL,
    AktifMi BIT NOT NULL CONSTRAINT DF_EkipUyesi_AktifMi DEFAULT (1)
);
GO

IF OBJECT_ID(N'dbo.Uzmanlik', N'U') IS NULL
CREATE TABLE dbo.Uzmanlik (
    UzmanlikId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Uzmanlik PRIMARY KEY,
    UzmanlikAdi NVARCHAR(100) NOT NULL,
    Aciklama NVARCHAR(250) NULL
);
GO

IF OBJECT_ID(N'dbo.EkipUzmanlik', N'U') IS NULL
CREATE TABLE dbo.EkipUzmanlik (
    EkipId INT NOT NULL,
    UzmanlikId INT NOT NULL,
    CONSTRAINT PK_EkipUzmanlik PRIMARY KEY (EkipId, UzmanlikId)
);
GO

IF OBJECT_ID(N'dbo.MudahaleAtama', N'U') IS NULL
CREATE TABLE dbo.MudahaleAtama (
    MudahaleAtamaId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_MudahaleAtama PRIMARY KEY,
    OlayId INT NOT NULL,
    EkipId INT NOT NULL,
    AtayanKullaniciId INT NOT NULL,
    AtamaDurumu NVARCHAR(20) NOT NULL,
    AtamaTarihi DATETIME2 NOT NULL CONSTRAINT DF_MudahaleAtama_AtamaTarihi DEFAULT (SYSDATETIME()),
    GorevBaslamaTarihi DATETIME2 NULL,
    GorevBitisTarihi DATETIME2 NULL,
    Notlar NVARCHAR(500) NULL
);
GO
