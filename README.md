# Akıllı Şehir Afet Koordinasyon Sistemi (Smart City Disaster Coordination)

Afet ve acil durum süreçlerini tek bir dijital merkezden takip etmek, kaynakları değerlendirmek ve saha operasyonlarını koordine etmek amacıyla geliştirilmiş **Python (Flask)** ve **SQL Server** tabanlı bir web platformudur.

---

## Temel Özellikler

- **Katmanlı Web Mimarisi:** Rotalar (`routes`), iş mantığı (`services`), veritabanı erişimi (`database.py`) ve yapılandırma (`config.py`) modüllerine ayrılmış temiz proje yapısı.
- **Kimlik Doğrulama ve Yetkilendirme:** Kullanıcı oturum yönetimi, parola özetleme (hashing) ve rol bazlı erişim kontrolü (`auth.py`).
- **İlişkisel Veritabanı Yönetimi:** Tablolar, kısıtlamalar (Foreign Key, Unique), görünümler (Views) ve hazır sorgularla desteklenen uçtan uca SQL Server şeması.
- **Web Arayüzü ve API Uç Noktaları:** Jinja2 HTML şablonları (`templates/`) ve dinamik ön yüz bileşenleri (`static/`) ile etkileşimli yönetim paneli.
- **Otomatik Test Altyapısı:** Uygulama fonksiyonlarını ve HTTP rotalarını doğrulayan `pytest` test paketi.

---

## Teknoloji Yığını

- **Backend:** Python 3, Flask
- **Frontend:** HTML5, CSS3, JavaScript, Jinja2
- **Veritabanı:** Microsoft SQL Server (T-SQL)
- **Test:** Pytest

---

## Proje Yapısı

```text
SmartCityDisasterCoordination/
├── app/
│   ├── __init__.py          # Uygulama fabrikası ve Blueprint/rota kayıtları
│   ├── auth.py              # Kullanıcı girişi, oturum ve parola doğrulama işlemleri
│   ├── config.py            # Ortam değişkenleri (.env) ve uygulama ayarları
│   ├── database.py          # Veritabanı bağlantı motoru ve oturum yönetimi
│   ├── routes/              # HTTP uç noktaları ve sayfa yönlendirmeleri
│   ├── services/            # Afet koordinasyonu ve veri işleme iş mantığı
│   ├── static/              # CSS, JavaScript ve görsel dosyalar
│   └── templates/           # Jinja2 HTML arayüz şablonları
├── database/
│   ├── 01_create_database.sql         # Veritabanı oluşturma betiği
│   ├── 02_create_tables.sql           # Temel tablolar ve sütun tanımları
│   ├── 03_insert_data.sql             # Başlangıç (seed) verileri
│   ├── 04_constraints.sql             # İlişkisel kısıtlamalar (PK, FK, Unique)
│   ├── 05_views.sql                   # Raporlama ve özet görünümler (Views)
│   ├── 06_queries.sql                 # Uygulamada kullanılan temel SQL sorguları
│   ├── 07_seed_additional_data.sql    # Ek örnek veri setleri
│   ├── 08_remove_coordinator.sql      # Şema güncelleme (migration) betiği
│   ├── 11_mevcut_veri_degerlendirme.sql
│   ├── 12_sunum_verisi_dump.sql
│   └── 13_sunum_verisi_dump.sql
├── tests/
│   └── test_app.py          # Uygulama fonksiyonları ve rota testleri
├── tools/
│   └── olustur_odev_raporu.py # Dokümantasyon ve rapor üretme betiği
├── .env                     # Ortam değişkenleri (Git'e dahil edilmez)
├── .gitignore               # Sürüm kontrolü dışında bırakılan dosya kuralları
├── requirements.txt         # Python bağımlılık listesi
└── run.py                   # Uygulama başlangıç noktası
```

---

## Gereksinimler

Projeyi yerel ortamınızda çalıştırmadan önce aşağıdakilerin kurulu olduğundan emin olun:

- **Python 3.10+**
- **Microsoft SQL Server** ve **SQL Server Management Studio (SSMS)**
- **ODBC Driver 17 (veya 18) for SQL Server**

---

## Kurulum ve Çalıştırma

### 1. Depoyu Klonlayın
```bash
git clone [https://github.com/RaulKazimli/SmartCityDisasterCoordination.git](https://github.com/RaulKazimli/SmartCityDisasterCoordination.git)
cd SmartCityDisasterCoordination
```

### 2. Sanal Ortam (Virtual Environment) Oluşturun
**Windows (PowerShell):**
```powershell
python -m venv .venv
.venv\Scripts\Activate.ps1
```

**macOS / Linux:**
```bash
python3 -m venv .venv
source .venv/bin/activate
```

### 3. Python Bağımlılıklarını Yükleyin
```bash
pip install -r requirements.txt
```

### 4. Ortam Değişkenlerini (`.env`) Yapılandırın
Proje kök dizininde `.env` dosyasını oluşturun ve kendi yerel SQL Server bağlantı bilgilerinizi girin:
```env
SECRET_KEY=guclu-ve-gizli-bir-anahtar-belirleyin
DATABASE_URL=mssql+pyodbc://kullanici_adi:sifre@localhost/SmartCityDisasterDB?driver=ODBC+Driver+17+for+SQL+Server
```

### 5. Veritabanını Oluşturun ve Hazırlayın
SQL Server Management Studio (SSMS) üzerinden `database/` klasöründeki SQL betiklerini **numara sırasıyla** çalıştırın:
1. `01_create_database.sql` — Veritabanını oluşturur.
2. `02_create_tables.sql` — Tüm ilişkisel tabloları oluşturur.
3. `03_insert_data.sql` — Temel başlangıç verilerini yükler.
4. `04_constraints.sql` — Birincil/yabancı anahtar ve benzersizlik kısıtlamalarını ekler.
5. `05_views.sql` — Raporlama ve analiz görünümlerini oluşturur.
6. `07_seed_additional_data.sql` — Ek test ve saha verilerini ekler.
7. `08_remove_coordinator.sql` — Güncel şema düzenlemesini uygular.

### 6. Uygulamayı Başlatın
```bash
python run.py
```
Sunucu çalıştıktan sonra tarayıcınızdan **`http://127.0.0.1:5000`** adresine giderek uygulamayı kullanabilirsiniz.

---

## Testleri Çalıştırma

Uygulamanın temel fonksiyonlarını, veritabanı işlemlerini ve HTTP rotalarını doğrulamak için kök dizinde aşağıdaki komutu çalıştırın:
```bash
pytest tests/
```

---

## Güvenlik ve Katkı Notları

- `.env` dosyası veritabanı parolaları ve gizli uygulama anahtarlarını içerdiği için `.gitignore` kapsamında tutulmalıdır; kesinlikle herkese açık depolara yüklemeyin.
- Yeni özellik veya hata düzeltmesi eklerken ilgili test senaryolarını `tests/test_app.py` dosyasına dahil edin.