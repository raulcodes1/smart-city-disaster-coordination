# Akıllı Şehir Afet Koordinasyonu

## Proje
Akıllı şehir sistemlerinde afet durumlarını takip, değerlendir ve koordine eden bir Python platformudur. API rotaları, veritabanı işlemleri, kimlik doğrulama ve servis modülleriyle afet yönetim süreçlerini dijital bir ortamda birleştirir.

## Nasıl Başlatılır
1. Proje dosyalarını bilgisayara alın.
2. Sanal ortam açın:
   ```bash
   python -m venv .venv
   .venv\Scripts\Activate.ps1
   ```
3. Bağımlılıkları yükleyin:
   ```bash
   pip install -r requirements.txt
   ```
4. `.env` dosyasını düzenleyerek gerekli değişkenleri (veritabanı URL, API anahtarları vb.) girin.
5. Veritabanı scriptlerini sırayla çalıştırın (database/ klasöründeki SQL dosyaları).
6. Uygulamayı başlatın:
   ```bash
   python run.py
   ```
   Tarayıcıda `http://127.0.0.1:5000` adresi üzerinden erişiminiz olur.

## Proje Yapısı
- **app/** – Uygulama kodları:
  - `__init__.py` – Paketi başlatır, rotuları_register eder.
  - `auth.py` – Kullanıcı girişi ve token kontrolü.
  - `config.py` – Ortam değişkenlerini ve ayarları okur.
  - `database.py` – Veritabanı motoru ve session oluşturur.
  - `routes/` – HTTP uç noktaları (API) tanımlar.
  - `services/` – İş mantığı fonksiyonları (veri işleme, hesaplama vb.).
  - `static/` – CSS, JS, görseller.
  - `templates/` – HTML şablonları (Jinja2).
- **database/** – SQL scriptleri:
  - `01_create_database.sql` – Veritabanı yaratır.
  - `02_create_tables.sql` – Tablolar ve ilişkileri oluşturur.
  - `03_insert_data.sql` – Başlangıç verileri ekler.
  - `04_constraints.sql` – Kısıtlamalar (foreign key, unique vb.).
  - `05_views.sql` – Kullanışlı görünümler.
  - `06_queries.sql` – Uygulama tarafından tekrar kullanan sorgular.
  - `07_seed_additional_data.sql` – Ek seed verileri.
  - `08_remove_coordinator.sql` – Koordinatör silme migrasyonu.
  - `11_mevcut_veri_degerlendirme.sql` – Mevcut verilerin değerlendirilmesi.
  - `12_sunum_verisi_dump.sql` / `13_sunum_verisi_dump.sql` – Rapor/ sunum verileri.
- **tests/** – `test_app.py` ile temel fonksiyon ve rot testi.
- **tools/** – `olustur_odev_raporu.py` rapor üretmek için yardımcı betik.
- **requirements.txt** – `pip install` ile yüklenecek Python paketlerinin listesi.
- **run.py** – Uygulamayı `python run.py` ile başlatılan giriş noktası.
- **.env** – Gizli anahtarlar, DB bağlantı dizgesi gibi config değişkenleri.
- **.gitignore** – Git’e gönderilmeyen dosyalar (.venv, __pycache__ vb.).

## Testler
Testleri çalıştırmak için:
```bash
pytest tests/
```
veya
```bash
python -m pytest tests/test_app.py
```