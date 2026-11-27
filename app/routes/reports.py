"""Ihbar (Olay) CRUD route'lari."""
import pyodbc

from flask import Blueprint, flash, redirect, render_template, request, session, url_for

from app.auth import login_required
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

reports_bp = Blueprint("reports", __name__, url_prefix="/ihbarlar")


def validate_report_form(form):
    """Kullanici girdilerini kontrol eder ve temizlenmis veriyi dondurur."""
    errors = []
    data = {key: form.get(key, "").strip() for key in (
        "bolge_id", "olay_turu_id", "olay_durumu_id", "baslik", "aciklama", "adres", "seviye"
    )}
    labels = {"bolge_id": "Bolge", "olay_turu_id": "Olay turu", "olay_durumu_id": "Durum", "baslik": "Baslik", "aciklama": "Aciklama", "adres": "Adres", "seviye": "Seviye"}
    for field, value in data.items():
        if not value:
            errors.append(f"{labels[field]} alani zorunludur.")

    if len(data["baslik"]) > 150:
        errors.append("Baslik en fazla 150 karakter olabilir.")
    if len(data["aciklama"]) > 1000:
        errors.append("Aciklama en fazla 1000 karakter olabilir.")
    if len(data["adres"]) > 250:
        errors.append("Adres en fazla 250 karakter olabilir.")

    for key in ("bolge_id", "olay_turu_id", "olay_durumu_id", "seviye"):
        try:
            data[key] = int(data[key])
        except ValueError:
            errors.append(f"{labels[key]} gecersizdir.")
    if isinstance(data["seviye"], int) and data["seviye"] not in range(1, 6):
        errors.append("Seviye 1 ile 5 arasynda olmalidir.")
    return data, errors


@reports_bp.route("/")
@login_required
def index():
    status_id = request.args.get("durum", type=int)
    event_type_id = request.args.get("tur", type=int)
    search_term = request.args.get("arama", "").strip()
    sort_order = request.args.get("sirala", "newest")
    if sort_order not in ("newest", "oldest"):
        sort_order = "newest"
    try:
        regions, event_types, statuses = get_reference_data()
        reports = get_reports(status_id, event_type_id, search_term, sort_order)
    except DatabaseConnectionError:
        flash("Veritabani baglantisi kurulamadi.", "danger")
        regions, event_types, statuses, reports = [], [], [], []
    return render_template("reports/index.html", reports=reports, statuses=statuses, selected_status=status_id, selected_event_type=event_type_id, search_term=search_term, sort_order=sort_order, regions=regions, event_types=event_types)


@reports_bp.post("/yeni")
@login_required
def create():
    data, errors = validate_report_form(request.form)
    if errors:
        for error in errors:
            flash(error, "danger")
        return redirect(url_for("reports.index"))
    try:
        create_report(data, session["user_id"])
        flash("Yeni ihbar basariyla kaydedildi.", "success")
    except (DatabaseConnectionError, pyodbc.Error):
        flash("Ihbar kaydedilemedi. Baglanti ve form secimlerini kontrol edin.", "danger")
    return redirect(url_for("reports.index"))


@reports_bp.route("/<int:report_id>/duzenle", methods=["GET", "POST"])
@login_required
def edit(report_id):
    try:
        regions, event_types, statuses = get_reference_data()
        if request.method == "POST":
            data, errors = validate_report_form(request.form)
            if errors:
                for error in errors:
                    flash(error, "danger")
            else:
                update_report(report_id, data)
                flash("Ihbar basariyla guncellendi.", "success")
                return redirect(url_for("reports.index"))
        report = get_report_by_id(report_id)
        return render_template("reports/edit.html", report=report, regions=regions, event_types=event_types, statuses=statuses)
    except ReportNotFoundError:
        flash("Duzenlemek istediginiz ihbar bulunamadi.", "warning")
    except (DatabaseConnectionError, pyodbc.Error):
        flash("Ihbar bilgisi yuklenemedi. Veritabani baglantisini kontrol edin.", "danger")
    return redirect(url_for("reports.index"))


@reports_bp.post("/<int:report_id>/sil")
@login_required
def delete(report_id):
    try:
        delete_report(report_id)
        flash("Ihbar basariyla silindi.", "success")
    except ReportDependencyError:
        flash("Bu ihbarin durum gecmisi veya ekip atamasi var; veri butunlugunu korumak icin silinemez.", "warning")
    except ReportNotFoundError:
        flash("Silinmek istenen ihbar bulunamadi.", "warning")
    except (DatabaseConnectionError, pyodbc.Error):
        flash("Ihbar silinemedi. Veritabani baglantisini kontrol edin.", "danger")
    return redirect(url_for("reports.index"))
