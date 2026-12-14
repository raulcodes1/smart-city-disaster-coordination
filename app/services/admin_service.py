"""Admin ekranlari icin parametreli SQL Server sorgulari."""
from app.database import get_db_connection


def get_users():
    connection = get_db_connection()
    try:
        cursor = connection.cursor()
        cursor.execute("""SELECT k.KullaniciId,k.Ad,k.Soyad,k.KullaniciAdi,k.Eposta,k.Telefon,k.AktifMi,r.RolAdi
                          FROM dbo.Kullanici k INNER JOIN dbo.Rol r ON r.RolId=k.RolId ORDER BY k.OlusturmaTarihi DESC;""")
        return cursor.fetchall()
    finally: connection.close()


def set_user_active(target_user_id, active, current_user_id):
    if target_user_id == current_user_id: raise ValueError("Kendi hesabınızın aktifliğini değiştiremezsiniz.")
    connection = get_db_connection()
    try:
        cursor = connection.cursor()
        cursor.execute("UPDATE dbo.Kullanici SET AktifMi=? WHERE KullaniciId=?;", (active, target_user_id))
        connection.commit()
    finally: connection.close()


def get_roles():
    connection = get_db_connection()
    try:
        cursor = connection.cursor()
        cursor.execute("SELECT RolId,RolAdi FROM dbo.Rol ORDER BY RolAdi;")
        return cursor.fetchall()
    finally: connection.close()


def change_user_role(target_user_id, role_id, current_user_id):
    """Kendi rolunu degistirmeyi ve son Admin'i indirmeyi engeller."""
    if target_user_id == current_user_id:
        raise ValueError("Kendi rolünüzü değiştiremezsiniz.")
    connection = get_db_connection()
    try:
        cursor = connection.cursor()
        cursor.execute("SELECT r.RolAdi FROM dbo.Kullanici k INNER JOIN dbo.Rol r ON r.RolId=k.RolId WHERE k.KullaniciId=?;", (target_user_id,))
        target = cursor.fetchone()
        cursor.execute("SELECT RolAdi FROM dbo.Rol WHERE RolId=?;", (role_id,))
        new_role = cursor.fetchone()
        if not target or not new_role:
            raise ValueError("Kullanıcı veya hedef rol bulunamadı.")
        if target.RolAdi == "Admin" and new_role.RolAdi != "Admin":
            cursor.execute("SELECT COUNT(*) FROM dbo.Kullanici k INNER JOIN dbo.Rol r ON r.RolId=k.RolId WHERE r.RolAdi=N'Admin' AND k.AktifMi=1;")
            if cursor.fetchone()[0] <= 1:
                raise ValueError("Son aktif yönetici hesabı vatandaş rolüne indirilemez.")
        cursor.execute("UPDATE dbo.Kullanici SET RolId=? WHERE KullaniciId=?;", (role_id, target_user_id))
        connection.commit()
    finally: connection.close()


def get_teams():
    connection = get_db_connection()
    try:
        cursor=connection.cursor()
        cursor.execute("""SELECT e.EkipId,e.EkipKodu,e.EkipAdi,e.Durum,e.Telefon,e.AktifMi,COUNT(eu.EkipUyesiId) AS UyeSayisi,
                          STUFF((SELECT N', '+u.UzmanlikAdi FROM dbo.EkipUzmanlik euz
                                 INNER JOIN dbo.Uzmanlik u ON u.UzmanlikId=euz.UzmanlikId
                                 WHERE euz.EkipId=e.EkipId FOR XML PATH('')),1,2,N'') AS Uzmanliklar
                          FROM dbo.Ekip e LEFT JOIN dbo.EkipUyesi eu ON eu.EkipId=e.EkipId AND eu.AktifMi=1
                          GROUP BY e.EkipId,e.EkipKodu,e.EkipAdi,e.Durum,e.Telefon,e.AktifMi ORDER BY e.EkipKodu;""")
        return cursor.fetchall()
    finally: connection.close()


def get_areas():
    connection=get_db_connection()
    try:
        cursor=connection.cursor()
        cursor.execute("""SELECT ta.ToplanmaAlaniId,ta.BolgeId,ta.AlanAdi,ta.Adres,ta.Kapasite,
                          ta.Enlem,ta.Boylam,ta.AktifMi,b.BolgeAdi
                          FROM dbo.ToplanmaAlani ta INNER JOIN dbo.Bolge b ON b.BolgeId=ta.BolgeId ORDER BY b.BolgeAdi,ta.AlanAdi;""")
        return cursor.fetchall()
    finally: connection.close()


def get_active_regions():
    """Toplanma alani formundaki bolge seceneklerini SQL Server'dan getirir."""
    connection = get_db_connection()
    try:
        cursor = connection.cursor()
        cursor.execute("SELECT BolgeId, BolgeAdi FROM dbo.Bolge WHERE AktifMi=1 ORDER BY BolgeAdi;")
        return cursor.fetchall()
    finally:
        connection.close()


def create_area(data):
    connection = get_db_connection()
    try:
        cursor = connection.cursor()
        cursor.execute("""INSERT INTO dbo.ToplanmaAlani
                          (BolgeId,AlanAdi,Adres,Kapasite,Enlem,Boylam,AktifMi)
                          VALUES (?,?,?,?,?,?,?);""",
                       (data["bolge_id"], data["alan_adi"], data["adres"], data["kapasite"],
                        data["enlem"], data["boylam"], data["aktif_mi"]))
        connection.commit()
    finally:
        connection.close()


def update_area(area_id, data):
    connection = get_db_connection()
    try:
        cursor = connection.cursor()
        cursor.execute("""UPDATE dbo.ToplanmaAlani
                          SET BolgeId=?,AlanAdi=?,Adres=?,Kapasite=?,Enlem=?,Boylam=?,AktifMi=?
                          WHERE ToplanmaAlaniId=?;""",
                       (data["bolge_id"], data["alan_adi"], data["adres"], data["kapasite"],
                        data["enlem"], data["boylam"], data["aktif_mi"], area_id))
        if cursor.rowcount == 0:
            raise ValueError("Toplanma alanı bulunamadı.")
        connection.commit()
    finally:
        connection.close()


def deactivate_area(area_id):
    """Kaydi silmek yerine AktifMi=0 yaparak gecmis veriyi korur."""
    connection = get_db_connection()
    try:
        cursor = connection.cursor()
        cursor.execute("UPDATE dbo.ToplanmaAlani SET AktifMi=0 WHERE ToplanmaAlaniId=?;", (area_id,))
        if cursor.rowcount == 0:
            raise ValueError("Toplanma alanı bulunamadı.")
        connection.commit()
    finally:
        connection.close()


def get_assignable_teams():
    connection=get_db_connection()
    try:
        c=connection.cursor()
        c.execute("""SELECT e.EkipId,e.EkipKodu,e.EkipAdi,e.Durum,
                     STUFF((SELECT N', '+u.UzmanlikAdi FROM dbo.EkipUzmanlik eu
                            INNER JOIN dbo.Uzmanlik u ON u.UzmanlikId=eu.UzmanlikId
                            WHERE eu.EkipId=e.EkipId FOR XML PATH('')),1,2,N'') AS Uzmanliklar
                     FROM dbo.Ekip e
                     WHERE e.AktifMi=1 AND e.Durum=N'Musait'
                     ORDER BY e.EkipAdi;""")
        return c.fetchall()
    finally:connection.close()


def get_assignable_events():
    """Ekip ekraninda secilebilecek, kapanmamis olaylari getirir."""
    connection = get_db_connection()
    try:
        cursor = connection.cursor()
        cursor.execute("""SELECT o.OlayId,o.Baslik,b.BolgeAdi,ot.TurAdi,od.DurumAdi
                          FROM dbo.Olay o
                          INNER JOIN dbo.Bolge b ON b.BolgeId=o.BolgeId
                          INNER JOIN dbo.OlayTuru ot ON ot.OlayTuruId=o.OlayTuruId
                          INNER JOIN dbo.OlayDurumu od ON od.OlayDurumuId=o.OlayDurumuId
                          WHERE od.SonlandiriciMi=0
                          ORDER BY o.BaslangicTarihi DESC;""")
        return cursor.fetchall()
    finally:
        connection.close()


def create_assignment(event_id,team_id,admin_id,notes):
    connection=get_db_connection()
    try:
        c=connection.cursor()
        c.execute("SELECT 1 FROM dbo.Olay WHERE OlayId=?;", (event_id,))
        if not c.fetchone():
            raise ValueError("Seçilen olay bulunamadı.")
        c.execute("SELECT 1 FROM dbo.MudahaleAtama WHERE OlayId=? AND EkipId=?;",(event_id,team_id))
        if c.fetchone():
            raise ValueError("Bu ekip zaten bu olaya atanmış.")
        # Yalnizca musait ekip atanabilir. Kosul UPDATE sorgusunda da korunur.
        c.execute("""UPDATE dbo.Ekip SET Durum=N'Gorevde'
                     WHERE EkipId=? AND AktifMi=1 AND Durum=N'Musait';""", (team_id,))
        if c.rowcount == 0:
            raise ValueError("Yalnızca müsait ve aktif ekipler olaya atanabilir.")
        c.execute("""INSERT INTO dbo.MudahaleAtama
                     (OlayId,EkipId,AtayanKullaniciId,AtamaDurumu,Notlar)
                     VALUES (?,?,?,N'Atandi',?);""",(event_id,team_id,admin_id,notes or None))
        connection.commit()
    except Exception:
        connection.rollback()
        raise
    finally:
        connection.close()


def mark_team_available(team_id):
    """Gorevdeki ekibi musait yapar ve acik atamalarini tamamlar."""
    connection = get_db_connection()
    try:
        cursor = connection.cursor()
        cursor.execute("""UPDATE dbo.Ekip SET Durum=N'Musait'
                          WHERE EkipId=? AND AktifMi=1 AND Durum=N'Gorevde';""", (team_id,))
        if cursor.rowcount == 0:
            raise ValueError("Yalnızca görevdeki aktif ekipler müsait duruma alınabilir.")
        cursor.execute("""UPDATE dbo.MudahaleAtama
                          SET AtamaDurumu=N'Tamamlandi',
                              GorevBitisTarihi=COALESCE(GorevBitisTarihi,SYSDATETIME())
                          WHERE EkipId=? AND AtamaDurumu IN (N'Atandi',N'Yolda',N'Gorevde');""", (team_id,))
        connection.commit()
    except Exception:
        connection.rollback()
        raise
    finally:
        connection.close()


