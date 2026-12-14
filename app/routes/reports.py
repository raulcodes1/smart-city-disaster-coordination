"""Ihbar (Olay) CRUD route'lari."""
import pyodbc

from flask import Blueprint, flash, redirect, render_template, request, session, url_for

from app.auth import role_required
from app.database import DatabaseConnectionError
from app.services.report_service import (
    ReportDependencyError,
    ReportNotFoundError,
    create_report,
    delete_report,
    get_reference_data,
    get_report_by_id,
    get_reports,
    update_report,
)
from app.services import admin_service

reports_bp = Blueprint("reports", __name__, url_prefix="/ihbarlar")


def validate_report_form(form):
    """Kullanici girdilerini kontrol eder ve temizlenmis veriyi dondurur."""
    errors = []
    data = {key: form.get(key, "").strip() for key in (
        "bolge_id", "olay_turu_id", "olay_durumu_id", "baslik", "aciklama", "adres", "seviye"
    )}
    labels = {"bolge_id": "Bölge", "olay_turu_id": "Olay türü", "olay_durumu_id": "Durum", "baslik": "Başlık", "aciklama": "Açıklama", "adres": "Adres", "seviye": "Seviye"}
    for field, value in data.items():
        if not value:
            errors.append(f"{labels[field]} alanı zorunludur.")

    if len(data["baslik"]) > 150:
        errors.append("Başlık en fazla 150 karakter olabilir.")
    if len(data["aciklama"]) > 1000:
        errors.append("Açıklama en fazla 1000 karakter olabilir.")
    if len(data["adres"]) > 250:
        errors.append("Adres en fazla 250 karakter olabilir.")

    for key in ("bolge_id", "olay_turu_id", "olay_durumu_id", "seviye"):
        try:
            data[key] = int(data[key])
        except ValueError:
            errors.append(f"{labels[key]} geçersizdir.")
    if isinstance(data["seviye"], int) and data["seviye"] not in range(1, 6):
        errors.append("Seviye 1 ile 5 arasında olmalıdır.")
    return data, errors


@reports_bp.route("/")
@role_required("Admin")
def index():
    status_id = request.args.get("durum", type=int)
    event_type_id = request.args.get("tur", type=int)
    region_id = request.args.get("bolge", type=int)
    search_term = request.args.get("arama", "").strip()
    sort_order = request.args.get("sirala", "newest")
    if sort_order not in ("newest", "oldest"):
        sort_order = "newest"
    try:
        regions, event_types, statuses = get_reference_data()
        reports = get_reports(status_id, event_type_id, region_id, search_term, sort_order)
        assignable_teams = admin_service.get_assignable_teams()
    except DatabaseConnectionError:
        flash("Veritabanı bağlantısı kurulamadı.", "danger")
        regions, event_types, statuses, reports, assignable_teams = [], [], [], [], []
    return render_template("reports/index.html", reports=reports, statuses=statuses, selected_status=status_id, selected_event_type=event_type_id, selected_region=region_id, search_term=search_term, sort_order=sort_order, regions=regions, event_types=event_types, assignable_teams=assignable_teams)


@reports_bp.post("/yeni")
@role_required("Admin")
def create():
    data, errors = validate_report_form(request.form)
    if errors:
        for error in errors:
            flash(error, "danger")
        return redirect(url_for("reports.index"))
    try:
        create_report(data, session["user_id"])
        flash("Yeni ihbar başarıyla kaydedildi.", "success")
    except (DatabaseConnectionError, pyodbc.Error):
        flash("İhbar kaydedilemedi. Bağlantı ve form seçimlerini kontrol edin.", "danger")
    return redirect(url_for("reports.index"))


@reports_bp.route("/<int:report_id>/duzenle", methods=["GET", "POST"])
@role_required("Admin")
def edit(report_id):
    try:
        regions, event_types, statuses = get_reference_data()
        if request.method == "POST":
            data, errors = validate_report_form(request.form)
            if errors:
                for error in errors:
                    flash(error, "danger")
            else:
                update_report(report_id, data, session["user_id"])
                flash("İhbar başarıyla güncellendi.", "success")
                return redirect(url_for("reports.index"))
        report = get_report_by_id(report_id)
        return render_template("reports/edit.html", report=report, regions=regions, event_types=event_types, statuses=statuses)
    except ReportNotFoundError:
        flash("Düzenlemek istediğiniz ihbar bulunamadı.", "warning")
    except (DatabaseConnectionError, pyodbc.Error):
        flash("İhbar bilgisi yüklenemedi. Veritabanı bağlantısını kontrol edin.", "danger")
    return redirect(url_for("reports.index"))


@reports_bp.post("/<int:report_id>/sil")
@role_required("Admin")
def delete(report_id):
    try:
        delete_report(report_id)
        flash("İhbar başarıyla silindi.", "success")
    except ReportDependencyError:
        flash("Bu ihbarın durum geçmişi veya ekip ataması var; veri bütünlüğünü korumak için silinemez.", "warning")
    except ReportNotFoundError:
        flash("Silinmek istenen ihbar bulunamadı.", "warning")
    except (DatabaseConnectionError, pyodbc.Error):
        flash("İhbar silinemedi. Veritabanı bağlantısını kontrol edin.", "danger")
    return redirect(url_for("reports.index"))

@reports_bp.post("/<int:report_id>/ekip-ata")
@role_required("Admin")
def assign_team(report_id):
    try:
        admin_service.create_assignment(report_id, int(request.form["ekip_id"]), session["user_id"], request.form.get("notlar", ""))
        flash("Ekip olaya atandı ve durumu Görevde olarak güncellendi.", "success")
    except (ValueError,pyodbc.Error,DatabaseConnectionError) as error:
        flash(str(error) or "Atama işlemi başarısız.", "danger")
    return redirect(url_for("reports.index"))
