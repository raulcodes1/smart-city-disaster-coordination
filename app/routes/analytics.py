"""SQL Server tabanli raporlama ekrani route'u."""
from flask import Blueprint, flash, render_template

from app.auth import login_required
from app.database import DatabaseConnectionError
from app.services.analytics_service import get_report_data

analytics_bp = Blueprint("analytics", __name__, url_prefix="/raporlar")


@analytics_bp.get("/")
@login_required
def index():
    try:
        return render_template("analytics/index.html", **get_report_data())
    except DatabaseConnectionError:
        flash("Rapor verileri yuklenemedi. Veritabani baglantisini kontrol edin.", "danger")
        return render_template("analytics/index.html", by_event_type=[], by_region=[], team_statuses=[], assignments=[], equipment_available=False, event_type_chart={"labels": [], "values": []}, region_chart={"labels": [], "values": []})
