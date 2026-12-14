"""Citizen rolune ozel route'lar."""
from datetime import datetime

from flask import Blueprint, flash, redirect, render_template, request, session, url_for

from app.auth import role_required
from app.database import DatabaseConnectionError
from app.services import citizen_service

citizen_bp = Blueprint("citizen", __name__, url_prefix="/vatandas")


@citizen_bp.get("/")
@role_required("Citizen")
def dashboard():
    try:
        counts, events = citizen_service.get_dashboard(session["user_id"])
        return render_template("citizen/dashboard.html", counts=counts, events=events)
    except DatabaseConnectionError:
        flash("Bilgiler yüklenemedi. Veritabanı bağlantısını kontrol edin.", "danger")
        return render_template("citizen/dashboard.html", counts=None, events=[])


@citizen_bp.route("/bildirim-yeni", methods=["GET", "POST"])
@role_required("Citizen")
def create_event():
    try:
        regions, event_types = citizen_service.get_reference_data()
        if request.method == "POST":
            data = {key: request.form.get(key, "").strip() for key in ("bolge_id", "olay_turu_id", "baslik", "adres", "aciklama", "olay_zamani")}
            errors = []
            if not all(data.values()): errors.append("Tüm alanlar zorunludur.")
            try:
                data["bolge_id"], data["olay_turu_id"] = int(data["bolge_id"]), int(data["olay_turu_id"])
                data["olay_zamani"] = datetime.fromisoformat(data["olay_zamani"])
            except ValueError: errors.append("Bölge, olay türü ve olay zamanı geçersiz.")
            if len(data["baslik"]) > 150 or len(data["adres"]) > 250 or len(data["aciklama"]) > 1000: errors.append("Metin alanları izin verilen uzunluğu aşıyor.")
            if errors:
                for error in errors: flash(error, "danger")
            else:
                citizen_service.create_event(data, session["user_id"])
                flash("Bildiriminiz kaydedildi. İlk durumu Yeni olarak oluşturuldu.", "success")
                return redirect(url_for("citizen.events"))
        return render_template("citizen/event_form.html", regions=regions, event_types=event_types)
    except DatabaseConnectionError:
        flash("Bildirim işlemi şu an kullanılamıyor.", "danger")
        return redirect(url_for("citizen.dashboard"))


@citizen_bp.get("/olaylarim")
@role_required("Citizen")
def events():
    return render_template("citizen/events.html", events=citizen_service.list_own_events(session["user_id"]))


@citizen_bp.get("/olaylarim/<int:event_id>")
@role_required("Citizen")
def event_detail(event_id):
    event, history = citizen_service.get_owned_event(event_id, session["user_id"])
    if not event:
        flash("Bu bildirime erişim yetkiniz yok veya kayıt bulunamadı.", "warning")
        return redirect(url_for("citizen.events"))
    return render_template("citizen/event_detail.html", event=event, history=history)


@citizen_bp.get("/toplanma-alanlari")
@role_required("Citizen")
def assembly_areas():
    regions, _ = citizen_service.get_reference_data()
    region_id = request.args.get("bolge", type=int)
    return render_template("citizen/assembly_areas.html", regions=regions, selected_region=region_id, areas=citizen_service.list_assembly_areas(region_id))


@citizen_bp.route("/profil", methods=["GET", "POST"])
@role_required("Citizen")
def profile():
    if request.method == "POST":
        ad, soyad, telefon = request.form.get("ad", "").strip(), request.form.get("soyad", "").strip(), request.form.get("telefon", "").strip()
        if not ad or not soyad or len(ad) > 50 or len(soyad) > 50:
            flash("Ad ve soyad zorunludur; en fazla 50 karakter olabilir.", "danger")
        else:
            citizen_service.update_profile(session["user_id"], ad, soyad, telefon)
            session["full_name"] = f"{ad} {soyad}"
            flash("Profiliniz güncellendi.", "success")
            return redirect(url_for("citizen.profile"))
    return render_template("citizen/profile.html", profile=citizen_service.get_profile(session["user_id"]))
