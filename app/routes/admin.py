"""Admin rolune ozel yonetim route'lari."""
import pyodbc

from flask import Blueprint, flash, redirect, render_template, request, session, url_for

from app.auth import role_required
from app.database import DatabaseConnectionError
from app.services import admin_service

admin_bp=Blueprint("admin",__name__,url_prefix="/yonetim")

@admin_bp.get("/kullanicilar")
@role_required("Admin")
def users(): return render_template("admin/users.html",users=admin_service.get_users(),roles=admin_service.get_roles())

@admin_bp.post("/kullanicilar/<int:user_id>/aktiflik")
@role_required("Admin")
def toggle_user(user_id):
    try:
        admin_service.set_user_active(user_id, request.form.get("aktif") == "1", session["user_id"])
        flash("Kullanıcı durumu güncellendi.","success")
    except ValueError as error: flash(str(error),"warning")
    return redirect(url_for("admin.users"))

@admin_bp.post("/kullanicilar/<int:user_id>/rol")
@role_required("Admin")
def change_role(user_id):
    try:
        admin_service.change_user_role(user_id, int(request.form.get("rol_id", "0")), session["user_id"])
        flash("Kullanıcı rolü güncellendi.", "success")
    except (ValueError, TypeError, pyodbc.Error, DatabaseConnectionError) as error:
        flash(str(error) or "Rol değiştirilemedi.", "warning")
    return redirect(url_for("admin.users"))

@admin_bp.get("/ekipler")
@role_required("Admin")
def teams():
    return render_template("admin/teams.html", teams=admin_service.get_teams(), events=admin_service.get_assignable_events())

@admin_bp.post("/ekipler/<int:team_id>/olaya-ata")
@role_required("Admin")
def assign_team_to_event(team_id):
    try:
        admin_service.create_assignment(int(request.form.get("olay_id", "0")), team_id, session["user_id"], request.form.get("notlar", ""))
        flash("Ekip olaya atandı ve durumu Görevde olarak güncellendi.", "success")
    except (ValueError, TypeError, pyodbc.Error, DatabaseConnectionError) as error:
        flash(str(error) or "Ekip ataması yapılamadı.", "warning")
    return redirect(url_for("admin.teams"))

@admin_bp.post("/ekipler/<int:team_id>/musait-yap")
@role_required("Admin")
def mark_team_available(team_id):
    try:
        admin_service.mark_team_available(team_id)
        flash("Ekip müsait duruma alındı. Açık atamaları tamamlandı.", "success")
    except (ValueError, pyodbc.Error, DatabaseConnectionError) as error:
        flash(str(error) or "Ekip durumu güncellenemedi.", "warning")
    return redirect(url_for("admin.teams"))

@admin_bp.get("/toplanma-alanlari")
@role_required("Admin")
def areas():
    return render_template("admin/areas.html", areas=admin_service.get_areas(), regions=admin_service.get_active_regions())


def validate_area_form(form):
    errors = []
    data = {
        "alan_adi": form.get("alan_adi", "").strip(),
        "adres": form.get("adres", "").strip(),
        "aktif_mi": form.get("aktif_mi") == "1",
    }
    try:
        data["bolge_id"] = int(form.get("bolge_id", ""))
        data["kapasite"] = int(form.get("kapasite", ""))
    except (TypeError, ValueError):
        errors.append("Bölge ve kapasite geçerli değerlerle girilmelidir.")
    for field, label, maximum in (("alan_adi", "Alan adı", 120), ("adres", "Adres", 250)):
        if not data[field]: errors.append(f"{label} zorunludur.")
        elif len(data[field]) > maximum: errors.append(f"{label} en fazla {maximum} karakter olabilir.")
    if isinstance(data.get("kapasite"), int) and data["kapasite"] <= 0:
        errors.append("Kapasite sıfırdan büyük olmalıdır.")
    for field, label in (("enlem", "Enlem"), ("boylam", "Boylam")):
        value = form.get(field, "").strip().replace(",", ".")
        if not value:
            data[field] = None
        else:
            try: data[field] = float(value)
            except ValueError: errors.append(f"{label} sayısal bir değer olmalıdır.")
    return data, errors


@admin_bp.post("/toplanma-alanlari/yeni")
@role_required("Admin")
def create_area():
    data, errors = validate_area_form(request.form)
    if errors:
        for error in errors: flash(error, "warning")
    else:
        try:
            admin_service.create_area(data)
            flash("Yeni toplanma alanı eklendi.", "success")
        except (ValueError, pyodbc.Error, DatabaseConnectionError) as error:
            flash(str(error) or "Toplanma alanı eklenemedi.", "danger")
    return redirect(url_for("admin.areas"))

@admin_bp.post("/toplanma-alanlari/<int:area_id>/duzenle")
@role_required("Admin")
def update_area(area_id):
    data, errors = validate_area_form(request.form)
    if errors:
        for error in errors: flash(error, "warning")
    else:
        try:
            admin_service.update_area(area_id, data)
            flash("Toplanma alanı bilgileri güncellendi.", "success")
        except (ValueError, pyodbc.Error, DatabaseConnectionError) as error:
            flash(str(error) or "Toplanma alanı güncellenemedi.", "danger")
    return redirect(url_for("admin.areas"))

@admin_bp.post("/toplanma-alanlari/<int:area_id>/sil")
@role_required("Admin")
def deactivate_area(area_id):
    try:
        admin_service.deactivate_area(area_id)
        flash("Toplanma alanı silinmedi; veri kaybını önlemek için pasif yapıldı.", "success")
    except (ValueError, pyodbc.Error, DatabaseConnectionError) as error:
        flash(str(error) or "Toplanma alanı pasifleştirilemedi.", "danger")
    return redirect(url_for("admin.areas"))

@admin_bp.get("/veritabani-rehberi")
@role_required("Admin")
def database_guide(): return render_template("admin/database_guide.html")

@admin_bp.get("/er-gorunumu")
@role_required("Admin")
def er_view(): return render_template("admin/er_view.html")
