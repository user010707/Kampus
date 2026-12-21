from contextlib import contextmanager

import mysql.connector

from config import Config


def get_db_connection():
    options = {}
    if Config.MYSQL_SSL:
        options = {
            "ssl_ca": "/etc/ssl/certs/ca-certificates.crt",
            "ssl_verify_cert": True,
            "ssl_verify_identity": True,
            "time_zone": "+02:00",  # Egypt winter time
        }
    return mysql.connector.connect(
        host=Config.MYSQL_HOST,
        user=Config.MYSQL_USER,
        password=Config.MYSQL_PASSWORD,
        database=Config.MYSQL_DATABASE,
        port=Config.MYSQL_PORT,
        **options,
    )


def query(sql, params=None, one=False):
    """Run a SELECT. Returns a list of dicts, or one dict/None if one=True."""
    connection = get_db_connection()
    try:
        cursor = connection.cursor(dictionary=True)
        cursor.execute(sql, params or ())
        rows = cursor.fetchall()
        cursor.close()
        if one:
            return rows[0] if rows else None
        return rows
    finally:
        connection.close()


def execute(sql, params=None):
    """Run INSERT/UPDATE/DELETE. Returns the last inserted id."""
    with transaction() as cursor:
        cursor.execute(sql, params or ())
        return cursor.lastrowid


@contextmanager
def transaction():
    """Run several statements that must all succeed or all be undone.

        with transaction() as cursor:
            cursor.execute("INSERT ...", (...))
            cursor.execute("UPDATE ...", (...))

    Commits at the end of the block. Any exception rolls everything back.
    """
    connection = get_db_connection()
    try:
        cursor = connection.cursor(dictionary=True, buffered=True)
        yield cursor
        connection.commit()
    except Exception:
        connection.rollback()
        raise
    finally:
        connection.close()
