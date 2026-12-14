from pathlib import Path
from datetime import date
from docx import Document
from docx.shared import Cm, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT, WD_CELL_VERTICAL_ALIGNMENT
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from reportlab.lib import colors
from reportlab.lib.enums import TA_CENTER
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
from reportlab.lib.units import cm
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.platypus import SimpleDocTemplate, Paragraph, Spacer, PageBreak, KeepTogether, Table, TableStyle


ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "output"
OUT.mkdir(exist_ok=True)
DOCX = OUT / "VTYS_DDL_DML_Raporu.docx"
PDF = OUT / "VTYS_DDL_DML_Raporu.pdf"


ddl = [
    ("DDL-1: Veritabanı oluşturma", "Akıllı şehir afet koordinasyon sisteminin tüm tablolarını barındıracak SQL Server veritabanını oluşturur. Bu sorgu yalnızca ilk kurulumda çalıştırılır.", "USE master;\nIF DB_ID(N'SmartCityDisasterDB') IS NULL\n    CREATE DATABASE SmartCityDisasterDB;"),
    ("DDL-2: Rol tablosu", "Sistemde Citizen ve Admin yetkilerini tanımlayan referans tabloyu oluşturur. Rol kimliği birincil anahtardır ve rol adı boş bırakılamaz.", "CREATE TABLE dbo.Rol (\n    RolId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Rol PRIMARY KEY,\n    RolAdi NVARCHAR(30) NOT NULL,\n    Aciklama NVARCHAR(200) NULL\n);"),
    ("DDL-3: Bölge tablosu", "Olayların ve toplanma alanlarının bağlı olduğu bölgeleri tutar. AktifMi sütununda DEFAULT değeri kullanılmıştır.", "CREATE TABLE dbo.Bolge (\n    BolgeId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Bolge PRIMARY KEY,\n    BolgeKodu NVARCHAR(20) NOT NULL,\n    BolgeAdi NVARCHAR(100) NOT NULL,\n    Aciklama NVARCHAR(250) NULL,\n    AktifMi BIT NOT NULL CONSTRAINT DF_Bolge_AktifMi DEFAULT (1)\n);"),
    ("DDL-4: Kullanıcı tablosu", "Giriş yapan vatandaş ve yöneticilerin hesap bilgilerini saklar. Şifre düz metin yerine ParolaHash alanında saklanır.", "CREATE TABLE dbo.Kullanici (\n    KullaniciId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Kullanici PRIMARY KEY,\n    RolId INT NOT NULL,\n    Ad NVARCHAR(50) NOT NULL, Soyad NVARCHAR(50) NOT NULL,\n    KullaniciAdi NVARCHAR(50) NOT NULL, Eposta NVARCHAR(120) NOT NULL,\n    ParolaHash NVARCHAR(255) NOT NULL, Telefon NVARCHAR(20) NULL,\n    AktifMi BIT NOT NULL CONSTRAINT DF_Kullanici_AktifMi DEFAULT (1),\n    OlusturmaTarihi DATETIME2 NOT NULL CONSTRAINT DF_Kullanici_OlusturmaTarihi DEFAULT (SYSDATETIME())\n);"),
    ("DDL-5: Olay türü ve olay durumu tabloları", "Olay türü ile olayın yaşam döngüsündeki durumlarını tekrar etmeyen referans tablolarda saklar.", "CREATE TABLE dbo.OlayTuru (\n    OlayTuruId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_OlayTuru PRIMARY KEY,\n    TurAdi NVARCHAR(60) NOT NULL, Aciklama NVARCHAR(200) NULL\n);\n\nCREATE TABLE dbo.OlayDurumu (\n    OlayDurumuId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_OlayDurumu PRIMARY KEY,\n    DurumAdi NVARCHAR(40) NOT NULL, Siralama TINYINT NOT NULL,\n    SonlandiriciMi BIT NOT NULL CONSTRAINT DF_OlayDurumu_SonlandiriciMi DEFAULT (0)\n);"),
    ("DDL-6: Toplanma alanı tablosu", "Afet anında vatandaşların yönlendirileceği alanları ve bağlı oldukları bölgeyi saklar. Kapasite, koordinat ve aktiflik bilgilerini içerir.", "CREATE TABLE dbo.ToplanmaAlani (\n    ToplanmaAlaniId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_ToplanmaAlani PRIMARY KEY,\n    BolgeId INT NOT NULL, AlanAdi NVARCHAR(120) NOT NULL,\n    Adres NVARCHAR(250) NOT NULL, Kapasite INT NOT NULL,\n    Enlem DECIMAL(9,6) NULL, Boylam DECIMAL(9,6) NULL,\n    AktifMi BIT NOT NULL CONSTRAINT DF_ToplanmaAlani_AktifMi DEFAULT (1)\n);"),
    ("DDL-7: Olay tablosu", "Vatandaş bildirimlerinin olay kaydına dönüştürüldüğü temel işlem tablosunu oluşturur. Bölge, tür, durum ve kullanıcı kimlikleri daha sonra yabancı anahtarlarla bağlanır.", "CREATE TABLE dbo.Olay (\n    OlayId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Olay PRIMARY KEY,\n    BolgeId INT NOT NULL, OlayTuruId INT NOT NULL, OlayDurumuId INT NOT NULL,\n    OlusturanKullaniciId INT NOT NULL, Baslik NVARCHAR(150) NOT NULL,\n    Aciklama NVARCHAR(1000) NOT NULL, Adres NVARCHAR(250) NOT NULL,\n    Seviye TINYINT NOT NULL, BaslangicTarihi DATETIME2 NOT NULL,\n    BitisTarihi DATETIME2 NULL\n);"),
    ("DDL-8: Ekip, uzmanlık ve ilişki tablosu", "Müdahale ekiplerini, uzmanlık alanlarını ve EkipUzmanlik çoktan çoğa ilişkisini oluşturur. Bir ekibe birden fazla uzmanlık eklenebilir.", "CREATE TABLE dbo.Ekip (\n    EkipId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Ekip PRIMARY KEY,\n    EkipKodu NVARCHAR(20) NOT NULL, EkipAdi NVARCHAR(100) NOT NULL,\n    Durum NVARCHAR(20) NOT NULL, AktifMi BIT NOT NULL CONSTRAINT DF_Ekip_AktifMi DEFAULT (1)\n);\n\nCREATE TABLE dbo.EkipUzmanlik (\n    EkipId INT NOT NULL, UzmanlikId INT NOT NULL,\n    CONSTRAINT PK_EkipUzmanlik PRIMARY KEY (EkipId, UzmanlikId)\n);"),
    ("DDL-9: Durum geçmişi ve müdahale atama", "Olaydaki durum değişikliklerini geçmişe yönelik izler ve olaylara ekip görevlendirmesini saklar.", "CREATE TABLE dbo.DurumGecmisi (\n    DurumGecmisiId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_DurumGecmisi PRIMARY KEY,\n    OlayId INT NOT NULL, OncekiOlayDurumuId INT NULL,\n    YeniOlayDurumuId INT NOT NULL, DegistirenKullaniciId INT NOT NULL,\n    DegisiklikTarihi DATETIME2 NOT NULL CONSTRAINT DF_DurumGecmisi_Tarih DEFAULT (SYSDATETIME())\n);\n\nCREATE TABLE dbo.MudahaleAtama (\n    MudahaleAtamaId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_MudahaleAtama PRIMARY KEY,\n    OlayId INT NOT NULL, EkipId INT NOT NULL, AtayanKullaniciId INT NOT NULL,\n    AtamaDurumu NVARCHAR(20) NOT NULL, AtamaTarihi DATETIME2 NOT NULL DEFAULT (SYSDATETIME())\n);"),
    ("DDL-10: UNIQUE ve CHECK kısıtları", "Tekrarlı e-posta ve ekip kodlarını engeller; olay seviyesinin 1 ile 5 arasında olmasını zorunlu tutar.", "ALTER TABLE dbo.Kullanici\n    ADD CONSTRAINT UQ_Kullanici_Eposta UNIQUE (Eposta);\n\nALTER TABLE dbo.Olay\n    ADD CONSTRAINT CK_Olay_Seviye CHECK (Seviye BETWEEN 1 AND 5);\n\nALTER TABLE dbo.MudahaleAtama\n    ADD CONSTRAINT UQ_MudahaleAtama_Olay_Ekip UNIQUE (OlayId, EkipId);"),
    ("DDL-11: FOREIGN KEY kısıtları", "İlişkisel bütünlüğü korur; olmayan bir rol, bölge, olay veya ekip için bağlı kayıt oluşturulmasını engeller.", "ALTER TABLE dbo.Kullanici ADD CONSTRAINT FK_Kullanici_Rol\n    FOREIGN KEY (RolId) REFERENCES dbo.Rol(RolId);\nALTER TABLE dbo.Olay ADD CONSTRAINT FK_Olay_Bolge\n    FOREIGN KEY (BolgeId) REFERENCES dbo.Bolge(BolgeId);\nALTER TABLE dbo.MudahaleAtama ADD CONSTRAINT FK_MudahaleAtama_Olay\n    FOREIGN KEY (OlayId) REFERENCES dbo.Olay(OlayId);\nALTER TABLE dbo.MudahaleAtama ADD CONSTRAINT FK_MudahaleAtama_Ekip\n    FOREIGN KEY (EkipId) REFERENCES dbo.Ekip(EkipId);"),
    ("DDL-12: View oluşturma", "Sık kullanılan olay ayrıntılarını JOIN sorgusunu tekrar yazmadan görüntülemek için raporlama görünümü oluşturur.", "CREATE OR ALTER VIEW dbo.vw_OlayDetay AS\nSELECT o.OlayId, o.Baslik, b.BolgeAdi, ot.TurAdi AS OlayTuru,\n       od.DurumAdi AS OlayDurumu, o.Seviye, o.BaslangicTarihi\nFROM dbo.Olay o\nINNER JOIN dbo.Bolge b ON b.BolgeId = o.BolgeId\nINNER JOIN dbo.OlayTuru ot ON ot.OlayTuruId = o.OlayTuruId\nINNER JOIN dbo.OlayDurumu od ON od.OlayDurumuId = o.OlayDurumuId;"),
    ("DDL-13: ALTER, TRUNCATE ve DROP örneği", "Gerçek proje tablolarını etkilemeden DDL komutlarını göstermek için yalnızca ödev amaçlı deneme tablosu kullanır.", "CREATE TABLE dbo.OdevDdlDeneme (\n    DenemeId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_OdevDdlDeneme PRIMARY KEY,\n    Aciklama NVARCHAR(100) NOT NULL\n);\nALTER TABLE dbo.OdevDdlDeneme\n    ADD AktifMi BIT NOT NULL CONSTRAINT DF_OdevDdlDeneme_AktifMi DEFAULT (1);\nINSERT INTO dbo.OdevDdlDeneme (Aciklama) VALUES (N'Deneme kaydi');\nTRUNCATE TABLE dbo.OdevDdlDeneme;\nDROP TABLE dbo.OdevDdlDeneme;"),
]

dml = [
    ("DML-1: İlişkili INSERT işlemleri", "13 tablonun birbiriyle ilişkili örnek kayıtlarla kullanılabildiğini gösterir. Sorgu transaction içinde çalışır ve sonunda ROLLBACK ile geri alınır; proje verileri kalıcı olarak değişmez.", "Bu rapor üretilirken dosyadaki tam DML-1 sorgusu buraya eklenir."),
    ("DML-2: JOIN ile doğrulama", "Olayların bölgesi, türü, durumu ve atanmış ekibini birlikte gösterir. Bu sorgu tek başına çalıştırılabilir.", "SELECT o.OlayId, o.Baslik, b.BolgeAdi, ot.TurAdi, od.DurumAdi,\n       e.EkipAdi, ma.AtamaDurumu\nFROM dbo.Olay o\nINNER JOIN dbo.Bolge b ON b.BolgeId=o.BolgeId\nINNER JOIN dbo.OlayTuru ot ON ot.OlayTuruId=o.OlayTuruId\nINNER JOIN dbo.OlayDurumu od ON od.OlayDurumuId=o.OlayDurumuId\nINNER JOIN dbo.MudahaleAtama ma ON ma.OlayId=o.OlayId\nINNER JOIN dbo.Ekip e ON e.EkipId=ma.EkipId\nORDER BY ma.AtamaTarihi DESC;"),
    ("DML-3: UPDATE ve WHERE", "Bir olayın seviyesini yalnızca seçili kayıt için günceller. Önce ve sonra SELECT sonuçları değişikliğin gerçekleştiğini gösterir; ROLLBACK kalıcı değişikliği önler.", "BEGIN TRANSACTION;\nDECLARE @GuncellenecekOlayId INT;\nSELECT TOP (1) @GuncellenecekOlayId=OlayId FROM dbo.Olay ORDER BY OlayId;\nUPDATE dbo.Olay\nSET Seviye = CASE WHEN Seviye < 5 THEN Seviye + 1 ELSE 4 END\nWHERE OlayId = @GuncellenecekOlayId;\nSELECT OlayId, Baslik, Seviye FROM dbo.Olay WHERE OlayId=@GuncellenecekOlayId;\nROLLBACK TRANSACTION;"),
    ("DML-4: DELETE ve WHERE", "Bir müdahale atamasını yalnızca seçilen kimlik üzerinden siler. OUTPUT ile silinen kayıt gösterilir; ROLLBACK nedeniyle gerçek kayıt geri gelir.", "BEGIN TRANSACTION;\nDECLARE @SilinecekAtamaId INT;\nSELECT TOP (1) @SilinecekAtamaId=MudahaleAtamaId\nFROM dbo.MudahaleAtama ORDER BY MudahaleAtamaId;\nDELETE FROM dbo.MudahaleAtama\nOUTPUT deleted.MudahaleAtamaId, deleted.OlayId, deleted.EkipId\nWHERE MudahaleAtamaId=@SilinecekAtamaId;\nROLLBACK TRANSACTION;"),
    ("DML-5: WHERE ve ORDER BY", "Sonlandırılmamış olayları önem derecesi ve tarih sırasına göre listeler.", "SELECT o.OlayId, o.Baslik, o.Seviye, od.DurumAdi, o.BaslangicTarihi\nFROM dbo.Olay o INNER JOIN dbo.OlayDurumu od ON od.OlayDurumuId=o.OlayDurumuId\nWHERE od.SonlandiriciMi=0\nORDER BY o.Seviye DESC, o.BaslangicTarihi DESC;"),
    ("DML-6: DISTINCT", "Olay kaydı bulunan bölgeleri tekrar etmeden listeler.", "SELECT DISTINCT b.BolgeAdi\nFROM dbo.Bolge b INNER JOIN dbo.Olay o ON o.BolgeId=b.BolgeId\nORDER BY b.BolgeAdi;"),
    ("DML-7: JOIN", "Olaylarla onlara atanmış ekipleri ve atama durumlarını gösterir.", "SELECT o.Baslik, e.EkipKodu, e.EkipAdi, ma.AtamaDurumu, ma.AtamaTarihi\nFROM dbo.MudahaleAtama ma\nINNER JOIN dbo.Olay o ON o.OlayId=ma.OlayId\nINNER JOIN dbo.Ekip e ON e.EkipId=ma.EkipId\nORDER BY ma.AtamaTarihi DESC;"),
    ("DML-8: GROUP BY ve aggregate functions", "Her olay türü için olay sayısını ve ortalama olay seviyesini hesaplar.", "SELECT ot.TurAdi, COUNT(o.OlayId) AS OlaySayisi,\n       AVG(CAST(o.Seviye AS DECIMAL(5,2))) AS OrtalamaSeviye\nFROM dbo.OlayTuru ot LEFT JOIN dbo.Olay o ON o.OlayTuruId=ot.OlayTuruId\nGROUP BY ot.TurAdi\nORDER BY OlaySayisi DESC, ot.TurAdi;"),
    ("DML-9: HAVING", "Birden fazla olay kaydı bulunan bölgeleri gruplama sonrasında filtreler.", "SELECT b.BolgeAdi, COUNT(o.OlayId) AS OlaySayisi\nFROM dbo.Bolge b INNER JOIN dbo.Olay o ON o.BolgeId=b.BolgeId\nGROUP BY b.BolgeAdi\nHAVING COUNT(o.OlayId) > 1;"),
    ("DML-10: Subquery", "Sistemdeki en yüksek öncelik seviyesine sahip olayları alt sorgu ile bulur.", "SELECT Baslik, Seviye, BaslangicTarihi\nFROM dbo.Olay\nWHERE Seviye = (SELECT MAX(Seviye) FROM dbo.Olay);"),
    ("DML-11: View kullanımı", "Önceden oluşturulan vw_OlayDetay görünümünden olay bilgilerini listeler.", "SELECT *\nFROM dbo.vw_OlayDetay\nORDER BY BaslangicTarihi DESC;"),
    ("DML-12: Çoktan çoğa ilişki sorgusu", "EkipUzmanlik ilişkisi üzerinden ekiplerin uzmanlıklarını gösterir.", "SELECT e.EkipKodu, e.EkipAdi, u.UzmanlikAdi\nFROM dbo.EkipUzmanlik eu\nINNER JOIN dbo.Ekip e ON e.EkipId=eu.EkipId\nINNER JOIN dbo.Uzmanlik u ON u.UzmanlikId=eu.UzmanlikId\nORDER BY e.EkipAdi, u.UzmanlikAdi;"),
]

full_dml_script = (ROOT / 'database' / '10_odev_dml_sorgulari.sql').read_text(encoding='utf-8')
dml1_sql = '/* DML-1: 13 tablonun iliskili INSERT islemleri */' + full_dml_script.split('/* DML-1:')[1].split('/* DML-3:')[0]
dml[0] = (dml[0][0], dml[0][1], dml1_sql)


def set_cell_shading(cell, fill):
    tcPr = cell._tc.get_or_add_tcPr()
    shd = OxmlElement('w:shd')
    shd.set(qn('w:fill'), fill)
    tcPr.append(shd)


def add_doc_code(doc, text):
    table = doc.add_table(rows=1, cols=1)
    table.alignment = WD_TABLE_ALIGNMENT.CENTER
    cell = table.cell(0, 0)
    set_cell_shading(cell, 'F2F4F7')
    cell.vertical_alignment = WD_CELL_VERTICAL_ALIGNMENT.TOP
    p = cell.paragraphs[0]
    p.paragraph_format.space_after = Pt(0)
    run = p.add_run(text)
    run.font.name = 'Consolas'; run._element.rPr.rFonts.set(qn('w:eastAsia'), 'Consolas'); run.font.size = Pt(8)


def add_placeholder(doc, title):
    p = doc.add_paragraph(); p.paragraph_format.space_before = Pt(8)
    p.add_run('Çıktı ekran görüntüsü: ').bold = True
    p.add_run('SSMS sonuç ekranının görüntüsünü aşağıdaki alana ekleyiniz.')
    t = doc.add_table(rows=1, cols=1); t.alignment = WD_TABLE_ALIGNMENT.CENTER
    c = t.cell(0, 0); set_cell_shading(c, 'FAFAFA'); c.text = '\n\n' + title + '\n\n'
    c.paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
    for r in c.paragraphs[0].runs: r.font.color.rgb = RGBColor(100, 100, 100); r.italic = True


def build_docx():
    doc = Document()
    sec = doc.sections[0]; sec.top_margin= Cm(1.7); sec.bottom_margin=Cm(1.7); sec.left_margin=Cm(1.8); sec.right_margin=Cm(1.8)
    styles=doc.styles
    styles['Normal'].font.name='Times New Roman'; styles['Normal']._element.rPr.rFonts.set(qn('w:eastAsia'),'Times New Roman'); styles['Normal'].font.size=Pt(11)
    for style in ('Title','Heading 1','Heading 2'):
        styles[style].font.name='Times New Roman'; styles[style]._element.rPr.rFonts.set(qn('w:eastAsia'),'Times New Roman')
    styles['Title'].font.size=Pt(18); styles['Heading 1'].font.size=Pt(15); styles['Heading 2'].font.size=Pt(12)
    title=doc.add_paragraph(style='Title'); title.alignment=WD_ALIGN_PARAGRAPH.CENTER; title.add_run('AKILLI ŞEHİR AFET VE ACİL DURUM\nKOORDİNASYON SİSTEMİ')
    p=doc.add_paragraph(); p.alignment=WD_ALIGN_PARAGRAPH.CENTER; p.add_run('VTYS Dönem Projesi - DDL ve DML Sorgu Raporu').bold=True
    doc.add_paragraph('\nGrup üyeleri: ............................................................\nÖğrenci numaraları: ....................................................\nTeslim tarihi: ............................................................')
    doc.add_heading('Proje Kısa Tanımı', 1)
    doc.add_paragraph('Akıllı Şehir Afet ve Acil Durum Koordinasyon Sistemi; vatandaşların olay bildirmesini, yöneticilerin olayları izlemesini, müdahale ekiplerini atamasını ve operasyon verilerini raporlamasını sağlayan web tabanlı bir uygulamadır. Uygulama Microsoft SQL Server üzerinde ilişkisel veri tabanı kullanır ve tüm veri tabanı işlemleri pyodbc ile doğrudan SQL sorguları üzerinden gerçekleştirilir; ORM kullanılmamıştır.')
    doc.add_heading('Çalıştırma Notu', 1)
    doc.add_paragraph('Bu rapordaki sorgular SSMS içinde SmartCityDisasterDB seçiliyken çalıştırılmalıdır. CREATE TABLE sorguları proje kurulurken zaten uygulanmıştır; mevcut veritabanında tekrar çalıştırmak zorunlu değildir. DML-1, DML-3 ve DML-4 transaction kullanır ve ROLLBACK ile biter. Böylece ekran görüntüsü alınırken proje verileri kalıcı olarak değişmez.')
    doc.add_heading('Soru 1 - DDL Sorguları', 1)
    for title, purpose, code in ddl:
        doc.add_heading(title, 2); p=doc.add_paragraph(); p.add_run('Amaç: ').bold=True; p.add_run(purpose)
        p=doc.add_paragraph(); p.add_run('Sorgu:').bold=True; add_doc_code(doc, code); add_placeholder(doc, 'Buraya ' + title + ' sonucunun SSMS ekran görüntüsünü ekleyiniz.')
    doc.add_page_break(); doc.add_heading('Soru 2 - DML Sorguları', 1)
    for title, purpose, code in dml:
        doc.add_heading(title, 2); p=doc.add_paragraph(); p.add_run('Amaç: ').bold=True; p.add_run(purpose)
        p=doc.add_paragraph(); p.add_run('Sorgu:').bold=True; add_doc_code(doc, code); add_placeholder(doc, 'Buraya ' + title + ' sonucunun SSMS ekran görüntüsünü ekleyiniz.')
    doc.add_heading('Sonuç', 1)
    doc.add_paragraph('Bu çalışmada veri tabanı şeması CREATE, ALTER, DROP ve TRUNCATE komutlarıyla; veri işlemleri ise INSERT, SELECT, UPDATE ve DELETE komutlarıyla gösterilmiştir. Kısıtlar ve yabancı anahtar ilişkileri veri bütünlüğünü korurken, JOIN ve raporlama sorguları sistemdeki ilişkili verilerin anlamlı biçimde kullanılmasını sağlamaktadır.')
    doc.save(DOCX)


def pdf_code_flow(text, style):
    safe = text.replace('&','&amp;').replace('<','&lt;').replace('>','&gt;').replace('\n','<br/>')
    return Paragraph('<font face="ArialTR" size="7">' + safe + '</font>', style)


def pdf_placeholder(style):
    table = Table([[Paragraph('Çıktı ekran görüntüsü için boş alan\nSSMS sonuç ekranını Word sürümünde bu alana ekleyiniz.', style)]], colWidths=[17.5 * cm], rowHeights=[2.4 * cm])
    table.setStyle(TableStyle([
        ('BOX', (0, 0), (-1, -1), 0.6, colors.HexColor('#AAB2BD')),
        ('VALIGN', (0, 0), (-1, -1), 'MIDDLE'),
        ('ALIGN', (0, 0), (-1, -1), 'CENTER'),
        ('BACKGROUND', (0, 0), (-1, -1), colors.HexColor('#FAFAFA')),
    ]))
    return table


def build_pdf():
    fonts = Path('C:/Windows/Fonts')
    pdfmetrics.registerFont(TTFont('ArialTR', str(fonts / 'arial.ttf')))
    pdfmetrics.registerFont(TTFont('ArialTR-Bold', str(fonts / 'arialbd.ttf')))
    doc=SimpleDocTemplate(str(PDF), pagesize=A4, rightMargin=1.4*cm,leftMargin=1.4*cm,topMargin=1.4*cm,bottomMargin=1.4*cm)
    st=getSampleStyleSheet(); st.add(ParagraphStyle('T', parent=st['Title'], fontName='ArialTR-Bold', fontSize=17, leading=21, alignment=TA_CENTER, spaceAfter=10)); st.add(ParagraphStyle('H1x', parent=st['Heading1'], fontName='ArialTR-Bold', fontSize=14, leading=17, spaceBefore=10, spaceAfter=5)); st.add(ParagraphStyle('H2x', parent=st['Heading2'], fontName='ArialTR-Bold', fontSize=11, leading=14, spaceBefore=7, spaceAfter=3)); st.add(ParagraphStyle('Bx', parent=st['BodyText'], fontName='ArialTR', fontSize=9, leading=12, spaceAfter=5)); st.add(ParagraphStyle('Cx', parent=st['BodyText'], fontName='ArialTR', fontSize=7.5, leading=9, backColor=colors.HexColor('#F2F4F7'), borderColor=colors.HexColor('#D0D5DD'), borderWidth=0.4, borderPadding=6, spaceAfter=7)); st.add(ParagraphStyle('Ph', parent=st['BodyText'], fontName='ArialTR', fontSize=8, leading=10, alignment=TA_CENTER, textColor=colors.HexColor('#666666')))
    story=[Paragraph('AKILLI ŞEHİR AFET VE ACİL DURUM<br/>KOORDİNASYON SİSTEMİ',st['T']), Paragraph('VTYS Dönem Projesi - DDL ve DML Sorgu Raporu',st['Bx']), Spacer(1,8), Paragraph('Grup üyeleri: ............................................................<br/>Öğrenci numaraları: ....................................................',st['Bx']), Paragraph('Proje Kısa Tanımı',st['H1x']), Paragraph('Sistem, vatandaş bildirimlerini olay kayıtlarına dönüştürür; ekip atama, durum takibi ve raporlamayı Microsoft SQL Server üzerinde yürütür. Uygulamada ORM kullanılmaz; veri tabanı işlemleri pyodbc ile doğrudan SQL sorgularıyla yapılır.',st['Bx']), Paragraph('Soru 1 - DDL Sorguları',st['H1x'])]
    for title,purpose,code in ddl:
        story += [Paragraph(title,st['H2x']),Paragraph('<b>Amaç:</b> '+purpose,st['Bx']),Paragraph('<b>Sorgu:</b>',st['Bx']),pdf_code_flow(code,st['Cx']),pdf_placeholder(st['Ph']), Spacer(1, 7)]
    story += [Paragraph('Soru 2 - DML Sorguları',st['H1x'])]
    for title,purpose,code in dml:
        story += [Paragraph(title,st['H2x']),Paragraph('<b>Amaç:</b> '+purpose,st['Bx']),Paragraph('<b>Sorgu:</b>',st['Bx']),pdf_code_flow(code,st['Cx']),pdf_placeholder(st['Ph']), Spacer(1, 7)]
    story += [Paragraph('Sonuç',st['H1x']),Paragraph('Sorgular, veri bütünlüğünü sağlayan PK, FK, UNIQUE, CHECK ve DEFAULT kısıtlarını; ayrıca INSERT, SELECT, UPDATE, DELETE, JOIN, GROUP BY, HAVING, aggregate function, subquery ve VIEW kullanımını kapsamaktadır.',st['Bx'])]
    doc.build(story)


if __name__ == '__main__':
    build_docx(); build_pdf()
