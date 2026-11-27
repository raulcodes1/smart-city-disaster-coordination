# Akıllı Şehir Afet ve Acil Durum Koordinasyon Sistemi
## ER Modeli ve Tablo Sözlüğü — Aşama 2

**Amaç:** Bu doküman, veritabanı oluşturulmadan önce tablo görevlerini, anahtarları ve ilişkileri kesinleştirir. Veri türleri SQL Server içindir. `PK` birincil anahtar, `FK` yabancı anahtar anlamına gelir.

## 1. Temel iş akışı

1. Kullanıcı (`Kullanici`) bir `Olay`/bildirim kaydı oluşturur.
2. Olayın türü, durumu ve bölgesi sınıflandırılır.
3. Olay için ekipler `MudahaleAtama` üzerinden görevlendirilir.
4. Olayın durumundaki her değişiklik, değişikliği yapan kullanıcıyla birlikte `DurumGecmisi`ne yazılır.
5. Araç ve ekipman gibi kaynaklar, sonraki aşamada `KaynakAtama` yoluyla olaylara atanır.

Bu modelde kullanıcı tarafından oluşturulan bildirim doğrudan `Olay` kaydıdır. Ayrı bir ihbar tablosu bulunmaz.

## 2. ER diyagramı

```mermaid
erDiagram
    Rol ||--o{ Kullanici : "atanir"
    Bolge ||--o{ Olay : "icerir"
    Bolge ||--o{ ToplanmaAlani : "icerir"
    OlayTuru ||--o{ Olay : "siniflandirir"
    OlayDurumu ||--o{ Olay : "guncel_durumudur"
    Kullanici ||--o{ Olay : "olusturur"
    Olay ||--o{ DurumGecmisi : "durum_degisimleri"
    Kullanici ||--o{ DurumGecmisi : "degisiklik_yapan"
    Olay ||--o{ MudahaleAtama : "ekip_gorevlendirmeleri"
    Ekip ||--o{ MudahaleAtama : "gorevlendirilir"
    Ekip ||--o{ EkipUyesi : "uyeler"
    Kullanici ||--o{ EkipUyesi : "personel_hesabi"
    Ekip ||--o{ EkipUzmanlik : "sahiptir"
    Uzmanlik ||--o{ EkipUzmanlik : "eslesir"
```

> `Kullanici (1) — (N) Olay` ilişkisi, bir kullanıcının birden fazla bildirim/olay kaydı oluşturabilmesini sağlar.

## 3. Tablo sözlüğü

### Rol

Sistemdeki yetki rollerini saklar.

- `RolId`: `INT IDENTITY`, PK
- `RolAdi`: `NVARCHAR(30)`, NOT NULL, UNIQUE (`Citizen`, `Coordinator`, `Admin`)
- `Aciklama`: `NVARCHAR(200)`, NULL

### Kullanici

Sisteme giriş yapan vatandaş, koordinatör ve yöneticileri saklar.

- `KullaniciId`: `INT IDENTITY`, PK
- `RolId`: `INT`, NOT NULL, FK → `Rol.RolId`
- `Ad`: `NVARCHAR(50)`, NOT NULL
- `Soyad`: `NVARCHAR(50)`, NOT NULL
- `KullaniciAdi`: `NVARCHAR(50)`, NOT NULL, UNIQUE
- `Eposta`: `NVARCHAR(120)`, NOT NULL, UNIQUE
- `ParolaHash`: `NVARCHAR(255)`, NOT NULL
- `Telefon`: `NVARCHAR(20)`, NULL
- `AktifMi`: `BIT`, NOT NULL, DEFAULT `1`
- `OlusturmaTarihi`: `DATETIME2`, NOT NULL, DEFAULT `SYSDATETIME()`

Parola hiçbir zaman düz metin tutulmaz; sadece Python tarafında üretilen hash değeri saklanır.

### Bolge

İlçe, mahalle veya proje için belirlenen operasyon bölgesidir.

- `BolgeId`: `INT IDENTITY`, PK
- `BolgeKodu`: `NVARCHAR(20)`, NOT NULL, UNIQUE
- `BolgeAdi`: `NVARCHAR(100)`, NOT NULL
- `Aciklama`: `NVARCHAR(250)`, NULL
- `AktifMi`: `BIT`, NOT NULL, DEFAULT `1`

### ToplanmaAlani

Afet anında kullanılabilecek toplanma alanlarını saklar.

- `ToplanmaAlaniId`: `INT IDENTITY`, PK
- `BolgeId`: `INT`, NOT NULL, FK → `Bolge.BolgeId`
- `AlanAdi`: `NVARCHAR(120)`, NOT NULL
- `Adres`: `NVARCHAR(250)`, NOT NULL
- `Kapasite`: `INT`, NOT NULL, CHECK (`Kapasite > 0`)
- `Enlem`: `DECIMAL(9,6)`, NULL
- `Boylam`: `DECIMAL(9,6)`, NULL
- `AktifMi`: `BIT`, NOT NULL, DEFAULT `1`

### OlayTuru

Deprem, yangın, sel, kaza gibi olay sınıflarını saklar.

- `OlayTuruId`: `INT IDENTITY`, PK
- `TurAdi`: `NVARCHAR(60)`, NOT NULL, UNIQUE
- `Aciklama`: `NVARCHAR(200)`, NULL

### OlayDurumu

Olayın güncel iş durumunu tanımlar.

- `OlayDurumuId`: `INT IDENTITY`, PK
- `DurumAdi`: `NVARCHAR(40)`, NOT NULL, UNIQUE (`Yeni`, `Aktif`, `KontrolAltinda`, `Kapandi`, `Iptal`)
- `Siralama`: `TINYINT`, NOT NULL, UNIQUE
- `SonlandiriciMi`: `BIT`, NOT NULL, DEFAULT `0`

### Olay

Kullanıcının oluşturduğu afet veya acil durum bildirim/kayıt bilgisidir.

- `OlayId`: `INT IDENTITY`, PK
- `BolgeId`: `INT`, NOT NULL, FK → `Bolge.BolgeId`
- `OlayTuruId`: `INT`, NOT NULL, FK → `OlayTuru.OlayTuruId`
- `OlayDurumuId`: `INT`, NOT NULL, FK → `OlayDurumu.OlayDurumuId`
- `OlusturanKullaniciId`: `INT`, NOT NULL, FK → `Kullanici.KullaniciId`
- `Baslik`: `NVARCHAR(150)`, NOT NULL
- `Aciklama`: `NVARCHAR(1000)`, NOT NULL
- `Adres`: `NVARCHAR(250)`, NOT NULL
- `Seviye`: `TINYINT`, NOT NULL, CHECK (`Seviye BETWEEN 1 AND 5`)
- `BaslangicTarihi`: `DATETIME2`, NOT NULL
- `BitisTarihi`: `DATETIME2`, NULL, CHECK (`BitisTarihi IS NULL OR BitisTarihi >= BaslangicTarihi`)
- `OlusturmaTarihi`: `DATETIME2`, NOT NULL, DEFAULT `SYSDATETIME()`

### DurumGecmisi

Olaydaki her durum değişikliğinin denetlenebilir kaydıdır.

- `DurumGecmisiId`: `INT IDENTITY`, PK
- `OlayId`: `INT`, NOT NULL, FK → `Olay.OlayId`
- `OncekiOlayDurumuId`: `INT`, NULL, FK → `OlayDurumu.OlayDurumuId`
- `YeniOlayDurumuId`: `INT`, NOT NULL, FK → `OlayDurumu.OlayDurumuId`
- `DegistirenKullaniciId`: `INT`, NOT NULL, FK → `Kullanici.KullaniciId`
- `Aciklama`: `NVARCHAR(500)`, NULL
- `DegisiklikTarihi`: `DATETIME2`, NOT NULL, DEFAULT `SYSDATETIME()`

İlk oluşturma kaydında önceki durum boş olabilir. Sonraki kayıtlarda eski ve yeni durum aynı olmamalıdır; bu kural uygulama katmanında kontrol edilir.

### Ekip

Müdahale ekiplerinin temel bilgisidir.

- `EkipId`: `INT IDENTITY`, PK
- `EkipKodu`: `NVARCHAR(20)`, NOT NULL, UNIQUE
- `EkipAdi`: `NVARCHAR(100)`, NOT NULL
- `Durum`: `NVARCHAR(20)`, NOT NULL, CHECK (`Durum IN ('Musait','Gorevde','Pasif')`)
- `Telefon`: `NVARCHAR(20)`, NULL
- `AktifMi`: `BIT`, NOT NULL, DEFAULT `1`

### EkipUyesi

Ekipte görev alan kişileri saklar. Bir üyenin uygulama hesabı zorunlu değildir.

- `EkipUyesiId`: `INT IDENTITY`, PK
- `EkipId`: `INT`, NOT NULL, FK → `Ekip.EkipId`
- `KullaniciId`: `INT`, NULL, FK → `Kullanici.KullaniciId`
- `Ad`: `NVARCHAR(50)`, NOT NULL
- `Soyad`: `NVARCHAR(50)`, NOT NULL
- `GorevUnvani`: `NVARCHAR(80)`, NOT NULL
- `Telefon`: `NVARCHAR(20)`, NULL
- `AktifMi`: `BIT`, NOT NULL, DEFAULT `1`

### Uzmanlik

Arama-kurtarma, ilk yardım, yangın müdahalesi gibi uzmanlık alanlarını saklar.

- `UzmanlikId`: `INT IDENTITY`, PK
- `UzmanlikAdi`: `NVARCHAR(100)`, NOT NULL, UNIQUE
- `Aciklama`: `NVARCHAR(250)`, NULL

### EkipUzmanlik

Ekip ile uzmanlık arasındaki çoktan çoğa ilişkiyi kurar.

- `EkipId`: `INT`, NOT NULL, FK → `Ekip.EkipId`
- `UzmanlikId`: `INT`, NOT NULL, FK → `Uzmanlik.UzmanlikId`
- Birincil anahtar: (`EkipId`, `UzmanlikId`)

### MudahaleAtama

Bir ekibin belirli bir olaya görevlendirilmesini saklar.

- `MudahaleAtamaId`: `INT IDENTITY`, PK
- `OlayId`: `INT`, NOT NULL, FK → `Olay.OlayId`
- `EkipId`: `INT`, NOT NULL, FK → `Ekip.EkipId`
- `AtayanKullaniciId`: `INT`, NOT NULL, FK → `Kullanici.KullaniciId`
- `AtamaDurumu`: `NVARCHAR(20)`, NOT NULL, CHECK (`AtamaDurumu IN ('Atandi','Yolda','Gorevde','Tamamlandi','Iptal')`)
- `AtamaTarihi`: `DATETIME2`, NOT NULL, DEFAULT `SYSDATETIME()`
- `GorevBaslamaTarihi`: `DATETIME2`, NULL
- `GorevBitisTarihi`: `DATETIME2`, NULL
- `Notlar`: `NVARCHAR(500)`, NULL
- UNIQUE (`OlayId`, `EkipId`)

## 4. Sonraki aşamada eklenecek kaynak tabloları

Sistemin araç ve ekipman gereksinimini karşılamak için, çekirdek model onaylandıktan sonra aşağıdaki üç tablo eklenir:

- `Arac`: plaka, araç türü, kapasite, müsaitlik ve bağlı ekip bilgisi.
- `Ekipman`: ekipman kodu, adı, toplam adet, kullanılabilir adet ve durum bilgisi.
- `KaynakAtama`: bir olaya veya müdahale atamasına araç/ekipman tahsis kaydı.

Bu tabloların kaynak stok kuralları, Aşama 13'te ayrıca tasarlanacaktır. Böylece ilk DDL scripti yine de proje işlevleri için eksiksiz hazırlanabilir.

## 5. Uygulanacak veri bütünlüğü kuralları

1. Bir kullanıcının rolü zorunludur.
2. Bir olayın bölgesi, türü, güncel durumu ve oluşturan kullanıcısı zorunludur.
3. Aynı ekip aynı olaya ikinci kez atanamaz.
4. Ekip-uzmanlık eşleşmesi tekrar edemez.
5. Kapanış zamanı, olay başlangıç zamanından önce olamaz.
6. Silme işlemleri, geçmiş verileri kaybetmemek için ilk sürümde fiziksel silme yerine `AktifMi` veya durum değişikliği ile yönetilecektir.

## 6. Aşama 3'e giriş ölçütü

Bu model onaylandığında sonraki aşamada 1NF, 2NF ve 3NF değerlendirmesi; seçilecek CHECK/UNIQUE/NOT NULL kuralları ve silme-güncelleme davranışları kesinleştirilecektir.
