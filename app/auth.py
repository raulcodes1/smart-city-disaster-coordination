"""Oturum acma, kapatma ve sayfa yetkilendirme islemleri."""
from functools import wraps

from flask import Blueprint, abort, flash, redirect, render_template, request, session, url_for
from werkzeug.security import check_password_hash, generate_password_hash

from app.database import DatabaseConnectionError, get_db_connection

auth_bp = Blueprint("auth", __name__)


def login_required(view):
    """Oturumu olmayan kullanicilari giris sayfasina yonlendirir."""
    @wraps(view)
    def wrapped_view(*args, **kwargs):
        if "user_id" not in session:
            return redirect(url_for("auth.login"))
        return view(*args, **kwargs)
    return wrapped_view


def role_required(*allowed_roles):
    """Route seviyesinde rol yetkisi kontrolu yapar."""
    def decorator(view):
        @wraps(view)
        def wrapped_view(*args, **kwargs):
            if "user_id" not in session:
                return redirect(url_for("auth.login"))
            if session.get("role") not in allowed_roles:
                abort(403)
            return view(*args, **kwargs)
        return wrapped_view
    return decorator


def redirect_for_role():
    return redirect(url_for("citizen.dashboard" if session.get("role") == "Citizen" else "main.dashboard"))


@auth_bp.route("/giris", methods=["GET", "POST"])
def login():
    if "user_id" in session:
        return redirect_for_role()

    if request.method == "POST":
        email = request.form.get("eposta", "").strip().lower()
        password = request.form.get("parola", "")

        if not email or not password:
            flash("E-posta ve parola zorunludur.", "danger")
            return render_template("auth/login.html")

        try:
            connection = get_db_connection()
            try:
                cursor = connection.cursor()
                cursor.execute(
                    """
                    SELECT k.KullaniciId, k.Ad, k.Soyad, k.KullaniciAdi, k.Eposta, k.ParolaHash, r.RolAdi
                    FROM dbo.Kullanici k
                    INNER JOIN dbo.Rol r ON r.RolId = k.RolId
                    WHERE k.Eposta = ? AND k.AktifMi = 1;
                    """,
                    (email,),
                )
                user = cursor.fetchone()
            finally:
                connection.close()
        except DatabaseConnectionError:
            flash("Veritabanı bağlantısı kurulamadı. Lütfen daha sonra tekrar deneyin.", "danger")
            return render_template("auth/login.html")

        if user and check_password_hash(user.ParolaHash, password):
            session.clear()
            session.update({
                "user_id": user.KullaniciId,
                "full_name": f"{user.Ad} {user.Soyad}",
                "role": user.RolAdi,
            })
            return redirect_for_role()

        flash("E-posta veya parola hatalı.", "danger")

    return render_template("auth/login.html")


@auth_bp.route("/kayit", methods=["GET", "POST"])
def register():
    """Yeni kullanicilari sadece Citizen roluyle kaydeder."""
    if "user_id" in session:
        return redirect_for_role()
    if request.method == "POST":
        data = {key: request.form.get(key, "").strip() for key in ("ad", "soyad", "kullanici_adi", "eposta", "telefon")}
        data["eposta"] = data["eposta"].lower()
        password = request.form.get("parola", "")
        password_repeat = request.form.get("parola_tekrar", "")
        errors = []
        if not all(data[key] for key in ("ad", "soyad", "kullanici_adi", "eposta")):
            errors.append("Ad, soyad, kullanıcı adı ve e-posta zorunludur.")
        if "@" not in data["eposta"] or len(data["eposta"]) > 120:
            errors.append("Geçerli bir e-posta adresi girin.")
        if len(data["kullanici_adi"]) < 3 or len(data["kullanici_adi"]) > 50:
            errors.append("Kullanıcı adı 3 ile 50 karakter arasında olmalıdır.")
        if len(password) < 8:
            errors.append("Parola en az 8 karakter olmalıdır.")
        if password != password_repeat:
            errors.append("Parola tekrarı eşleşmiyor.")
        if errors:
            for error in errors:
                flash(error, "danger")
            return render_template("auth/register.html", form_data=data)
        try:
            connection = get_db_connection()
            try:
                cursor = connection.cursor()
                cursor.execute("SELECT 1 FROM dbo.Kullanici WHERE Eposta = ? OR KullaniciAdi = ?;", (data["eposta"], data["kullanici_adi"]))
                if cursor.fetchone():
                    flash("Bu e-posta veya kullanıcı adı zaten kullanılıyor.", "danger")
                    return render_template("auth/register.html", form_data=data)
                cursor.execute("SELECT RolId FROM dbo.Rol WHERE RolAdi = N'Citizen';")
                citizen_role = cursor.fetchone()
                if not citizen_role:
                    flash("Vatandaş rolü bulunamadı. Sistem yöneticisine başvurun.", "danger")
                    return render_template("auth/register.html", form_data=data)
                cursor.execute("""INSERT INTO dbo.Kullanici (RolId, Ad, Soyad, KullaniciAdi, Eposta, ParolaHash, Telefon)
                                  VALUES (?, ?, ?, ?, ?, ?, ?);""", (citizen_role.RolId, data["ad"], data["soyad"], data["kullanici_adi"], data["eposta"], generate_password_hash(password), data["telefon"] or None))
                connection.commit()
            finally:
                connection.close()
            flash("Kaydınız oluşturuldu. E-posta ve parolanızla giriş yapabilirsiniz.", "success")
            return redirect(url_for("auth.login"))
        except Exception:
            flash("Kayıt oluşturulamadı. Lütfen bilgileri kontrol edin.", "danger")
    return render_template("auth/register.html", form_data={})


@auth_bp.post("/cikis")
def logout():
    session.clear()
    flash("Güvenli şekilde çıkış yapıldı.", "success")
    return redirect(url_for("auth.login"))
