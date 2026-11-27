"""ORM kullanmadan, pyodbc ile SQL Server baglantisi."""
import pyodbc
from flask import current_app


class DatabaseConnectionError(Exception):
    """SQL Server baglantisi kurulamadiginda kullanilir."""


def get_db_connection():
    """.env ayarlariyla yeni bir SQL Server baglantisi acar."""
    try:
        return pyodbc.connect(
            current_app.config["SQL_SERVER_CONNECTION_STRING"],
            timeout=current_app.config["DB_CONNECTION_TIMEOUT"],
        )
    except pyodbc.Error as error:
        current_app.logger.error("SQL Server baglantisi kurulamadi: %s", error)
        raise DatabaseConnectionError("SQL Server baglantisi kurulamadi.") from error


def test_database_connection():
    """Baglantiyi, veritabani adini ve Windows kullanicisini kontrol eder."""
    connection = get_db_connection()
    try:
        cursor = connection.cursor()
        cursor.execute("SELECT DB_NAME() AS DatabaseName, SUSER_SNAME() AS LoginName;")
        row = cursor.fetchone()
        return {"database_name": row.DatabaseName, "login_name": row.LoginName}
    finally:
        connection.close()
