from app import create_app


def test_login_page_opens():
    app = create_app({"TESTING": True})
    response = app.test_client().get("/giris")
    assert response.status_code == 200
    assert "Afet Koordinasyon Sistemi" in response.get_data(as_text=True)


def test_dashboard_requires_login():
    app = create_app({"TESTING": True})
    response = app.test_client().get("/")
    assert response.status_code == 302
    assert response.headers["Location"].endswith("/giris")
