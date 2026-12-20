
from contextlib import contextmanager

import mysql.connector

from config import Config


def get_db_connection():
    return mysql.connector.connect(
        host=Config.MYSQL_HOST,
        user=Config.MYSQL_USER,
        password=Config.MYSQL_PASSWORD,
        database=Config.MYSQL_DATABASE,
        port=Config.MYSQL_PORT,
    )


def query(sql, params=None, one=False):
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
    with transaction() as cursor:
        cursor.execute(sql, params or ())
        return cursor.lastrowid


@contextmanager
def transaction():
    connection = get_db_connection()
    cursor = None

    try:
        cursor = connection.cursor(dictionary=True, buffered=True)
        yield cursor
        connection.commit()

    except Exception:
        connection.rollback()
        raise

    finally:
        if cursor is not None:
            cursor.close()

        connection.close()
