"""Login tokens and the decorators that protect endpoints.

    @login_required                          any logged-in user
    @role_required("club_representative")    representatives only

Inside the endpoint the user is in g.current_user:
user_id, full_name, email, role, student_id, university_id, club_id, club_status
"""
from functools import wraps

from flask import g, request
from itsdangerous import BadSignature, URLSafeTimedSerializer

from app.database import query
from app.utils.errors import ApiError
from config import Config

TOKEN_MAX_AGE = 7 * 24 * 60 * 60  # 7 days, in seconds

_serializer = URLSafeTimedSerializer(Config.SECRET_KEY, salt="login-token")


def create_token(user_id):
    return _serializer.dumps({"user_id": user_id})


def load_user(user_id):
    """Return the contract's `user` object, or None. Never has password_hash."""
    user = query(
        """
        SELECT user_id, full_name, email, role, student_id, university_id
        FROM users WHERE user_id = %s
        """,
        (user_id,),
        one=True,
    )
    if user is None:
        return None

    club = None
    if user["role"] == "club_representative":
        club = query(
            """
            SELECT c.club_id, c.approval_status
            FROM club_members m
            JOIN clubs c ON c.club_id = m.club_id
            WHERE m.user_id = %s
            ORDER BY c.club_id LIMIT 1
            """,
            (user_id,),
            one=True,
        )
    user["club_id"] = club["club_id"] if club else None
    user["club_status"] = club["approval_status"] if club else None
    return user


def _authenticate():
    scheme, _, token = request.headers.get("Authorization", "").partition(" ")
    if scheme.lower() != "bearer" or not token:
        raise ApiError("Please log in", 401)
    try:
        # SignatureExpired is a kind of BadSignature, so this catches both.
        payload = _serializer.loads(token.strip(), max_age=TOKEN_MAX_AGE)
    except BadSignature:
        raise ApiError("Your session has expired, please log in again", 401)

    user = load_user(payload["user_id"])
    if user is None:
        raise ApiError("Your session has expired, please log in again", 401)
    g.current_user = user


def login_required(view):
    @wraps(view)
    def wrapper(*args, **kwargs):
        _authenticate()
        return view(*args, **kwargs)
    return wrapper


def role_required(role):
    def decorator(view):
        @wraps(view)
        def wrapper(*args, **kwargs):
            _authenticate()
            if g.current_user["role"] != role:
                raise ApiError("You are not allowed to do this", 403)
            return view(*args, **kwargs)
        return wrapper
    return decorator


def require_own_club(club_id):
    """Stop with 404 if the club does not exist, 403 if it is not mine."""
    if not query("SELECT 1 FROM clubs WHERE club_id = %s", (club_id,), one=True):
        raise ApiError("Club not found", 404)
    if g.current_user["club_id"] != club_id:
        raise ApiError("This is not your club", 403)


def require_own_event(event_id):
    """Return the event row. 404 if it does not exist, 403 if not my club's."""
    event = query("SELECT * FROM events WHERE event_id = %s", (event_id,), one=True)
    if event is None:
        raise ApiError("Event not found", 404)
    if g.current_user["club_id"] != event["club_id"]:
        raise ApiError("This is not your club's event", 403)
    return event
