import os
import secrets

from dotenv import load_dotenv

load_dotenv()


class Config:
    MYSQL_HOST = os.getenv("MYSQL_HOST", "localhost")
    MYSQL_USER = os.getenv("MYSQL_USER", "root")
    MYSQL_PASSWORD = os.getenv("MYSQL_PASSWORD", "")
    MYSQL_DATABASE = os.getenv("MYSQL_DATABASE", "kampus")
    MYSQL_PORT = int(os.getenv("MYSQL_PORT", "3306"))
    # Set MYSQL_SSL=true for TiDB Cloud, which only accepts encrypted connections.
    MYSQL_SSL = os.getenv("MYSQL_SSL", "").lower() in ("1", "true", "yes")

    # Signs the login tokens. Without one in .env we use a random key, so
    # everybody is logged out each time the server restarts.
    SECRET_KEY = os.getenv("SECRET_KEY")
    if not SECRET_KEY:
        print("WARNING: SECRET_KEY is missing from .env, using a temporary one")
        SECRET_KEY = secrets.token_hex(32)
