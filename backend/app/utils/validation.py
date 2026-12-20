"""Small helpers that read and check what the app sent us.

Every helper raises ApiError (400) when the value is not acceptable.
"""
import re
from datetime import datetime

from flask import request

from app.utils.errors import ApiError

EMAIL_PATTERN = re.compile(r"[^@\s]+@[^@\s]+\.[^@\s]+")


# --- JSON body ---------------------------------------------------------------

def get_body():
    data = request.get_json(silent=True)
    if not isinstance(data, dict):
        raise ApiError("The request body must be a JSON object")
    return data


def get_text(data, key, label, required=False, max_length=None):
    """Return the trimmed text, or None when it is missing or empty."""
    value = data.get(key)
    if value is not None and not isinstance(value, str):
        raise ApiError(f"{label} must be text")
    value = (value or "").strip()
    if not value:
        if required:
            raise ApiError(f"{label} is required")
        return None
    if max_length and len(value) > max_length:
        raise ApiError(f"{label} must be at most {max_length} characters")
    return value


def get_int(data, key, label):
    """Return a required whole number."""
    value = data.get(key)
    if value is None:
        raise ApiError(f"{label} is required")
    # In Python True and False are ints too, so refuse them by name.
    if isinstance(value, bool) or not isinstance(value, int):
        raise ApiError(f"{label} must be a whole number")
    return value


def get_email(data, key="email", label="Email", required=True):
    value = get_text(data, key, label, required=required, max_length=100)
    if value is None:
        return None
    if not EMAIL_PATTERN.fullmatch(value):
        raise ApiError(f"{label} is not valid")
    return value.lower()


def get_password(data, key):
    """Return a password as typed. Use check_password_strength for new ones."""
    value = data.get(key)
    if not isinstance(value, str) or not value:
        raise ApiError("Password is required")
    return value


def check_password_strength(password):
    if len(password) < 8 or not any(char.isdigit() for char in password):
        raise ApiError("Use at least 8 characters, with a number")


def get_datetime(data, key, label):
    """Turn ISO 8601 text into a datetime. Returns None when it is missing."""
    value = get_text(data, key, label)
    if value is None:
        return None
    try:
        parsed = datetime.fromisoformat(value)
        # The database stores local times without a timezone.
        if parsed.tzinfo is not None:
            parsed = parsed.astimezone().replace(tzinfo=None)
    except (ValueError, OverflowError, OSError):
        raise ApiError(f"{label} must look like 2026-12-17T10:00:00")
    return parsed.replace(microsecond=0)


# --- Query parameters (?key=value) -------------------------------------------

def get_choice_arg(key, allowed):
    """Return one of the allowed values. The first one is the default."""
    value = request.args.get(key) or allowed[0]
    if value not in allowed:
        raise ApiError(f"{key} must be one of: {', '.join(allowed)}")
    return value


def get_int_arg(key, default=None):
    value = request.args.get(key)
    if not value:
        return default
    if not re.fullmatch(r"[0-9]{1,9}", value) or int(value) < 1:
        raise ApiError(f"{key} must be a whole number, 1 or more")
    return int(value)


def get_date_arg(key):
    value = request.args.get(key)
    if not value:
        return None
    try:
        return datetime.strptime(value, "%Y-%m-%d").date()
    except ValueError:
        raise ApiError(f"{key} must look like 2026-12-17")


def contains(text):
    """Build a LIKE value. % and _ typed by the user are treated as plain text."""
    escaped = text.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_")
    return f"%{escaped}%"
