"""Oturum acma, kapatma ve sayfa yetkilendirme islemleri."""
from functools import wraps

from flask import Blueprint, flash, redirect, render_template, request, session, url_for
from werkzeug.security import check_password_hash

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


@auth_bp.route("/giris", methods=["GET", "POST"])
def login():
    if "user_id" in session:
        return redirect(url_for("main.dashboard"))

    if request.method == "POST":
        username = request.form.get("kullanici_adi", "").strip()
        password = request.form.get("parola", "")

        if not username or not password:
            flash("Kullanici adi ve parola zorunludur.", "danger")
            return render_template("auth/login.html")

        try:
            connection = get_db_connection()
            try:
                cursor = connection.cursor()
                cursor.execute(
                    """
                    SELECT k.KullaniciId, k.Ad, k.Soyad, k.KullaniciAdi, k.ParolaHash, r.RolAdi
                    FROM dbo.Kullanici k
                    INNER JOIN dbo.Rol r ON r.RolId = k.RolId
                    WHERE k.KullaniciAdi = ? AND k.AktifMi = 1;
                    """,
                    (username,),
                )
                user = cursor.fetchone()
            finally:
                connection.close()
        except DatabaseConnectionError:
            flash("Veritabani baglantisi kurulamadi. Lutfen daha sonra tekrar dene.", "danger")
            return render_template("auth/login.html")

        if user and check_password_hash(user.ParolaHash, password):
            session.clear()
            session.update({
                "user_id": user.KullaniciId,
                "full_name": f"{user.Ad} {user.Soyad}",
                "role": user.RolAdi,
            })
            return redirect(url_for("main.dashboard"))

        flash("Kullanici adi veya parola hatali.", "danger")

    return render_template("auth/login.html")


@auth_bp.post("/cikis")
def logout():
    session.clear()
    flash("Guvenli sekilde cikis yapildi.", "success")
    return redirect(url_for("auth.login"))
