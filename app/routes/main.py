"""Ana panel ve baglanti kontrolu route'lari."""
from flask import Blueprint, jsonify, render_template

from app.auth import login_required
from app.database import DatabaseConnectionError, test_database_connection
from app.services.dashboard_service import get_dashboard_data

main_bp = Blueprint("main", __name__)


@main_bp.route("/")
@login_required
def dashboard():
    try:
        return render_template("dashboard.html", connection_status={"connected": True, **test_database_connection()}, **get_dashboard_data())
    except DatabaseConnectionError:
        return render_template("dashboard.html", connection_status={"connected": False}, counts=None, team_counts=None, recent_reports=[], chart_labels=[], chart_values=[], region_labels=[], region_values=[])


@main_bp.route("/sistem/veritabani-durumu")
def database_status():
    try:
        return jsonify({"status": "connected", **test_database_connection()})
    except DatabaseConnectionError:
        return jsonify({"status": "not_connected"}), 503
