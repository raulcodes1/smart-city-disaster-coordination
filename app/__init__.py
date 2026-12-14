"""Flask uygulama fabrikasi."""
from flask import Flask

from app.config import Config


def create_app(test_config=None):
    """Uygulamayi olusturur ve blueprint'leri kaydeder."""
    app = Flask(__name__)
    app.config.from_object(Config)
    if test_config:
        app.config.update(test_config)

    from app.routes.main import main_bp
    from app.routes.reports import reports_bp
    from app.routes.analytics import analytics_bp
    from app.routes.citizen import citizen_bp
    from app.routes.admin import admin_bp
    from app.auth import auth_bp

    app.register_blueprint(main_bp)
    app.register_blueprint(auth_bp)
    app.register_blueprint(reports_bp)
    app.register_blueprint(analytics_bp)
    app.register_blueprint(citizen_bp)
    app.register_blueprint(admin_bp)

    labels = {
        "Admin": "Yönetici",
        "Citizen": "Vatandaş",
        "Musait": "Müsait",
        "Gorevde": "Görevde",
        "Atandi": "Atandı",
        "Tamamlandi": "Tamamlandı",
    }

    @app.template_filter("tr")
    def turkish_label(value):
        if value is None:
            return ""
        return labels.get(value, value)

    return app
