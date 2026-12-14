"""SQL Server tabanli raporlama ekrani route'u."""
from flask import Blueprint, flash, render_template

from app.auth import role_required
from app.database import DatabaseConnectionError
from app.services.analytics_service import get_report_data

analytics_bp = Blueprint("analytics", __name__, url_prefix="/raporlar")


@analytics_bp.get("/")
@role_required("Admin")
def index():
    try:
        return render_template("analytics/index.html", **get_report_data())
    except DatabaseConnectionError:
        flash("Rapor verileri yüklenemedi. Veritabanı bağlantısını kontrol edin.", "danger")
        return render_template("analytics/index.html", by_event_type=[], by_region=[], team_statuses=[], assignments=[], event_type_chart={"labels": [], "values": []}, region_chart={"labels": [], "values": []})
