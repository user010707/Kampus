"""Profile and settings (Member 1), endpoints 7 to 11."""
from flask import Blueprint, g, jsonify
from mysql.connector import IntegrityError, errorcode
from werkzeug.security import check_password_hash, generate_password_hash

from app.database import execute, query
from app.utils.auth import login_required
from app.utils.errors import ApiError
from app.utils.validation import (
    check_password_strength,
    get_body,
    get_password,
    get_text,
)

profile_bp = Blueprint("profile", __name__)

PREFERENCE_KEYS = ("event_reminders", "event_updates", "club_updates")


def profile_response():
    user_id = g.current_user["user_id"]
    return jsonify(query(
        """
        SELECT u.user_id, u.full_name, u.email, u.role, u.student_id,
               un.name AS university_name,
               (SELECT COUNT(*) FROM registrations r
                JOIN attendance a ON a.registration_id = r.registration_id
                WHERE r.user_id = u.user_id AND r.status = 'confirmed') AS attended_count,
               (SELECT COUNT(*) FROM registrations r
                JOIN events e ON e.event_id = r.event_id
                WHERE r.user_id = u.user_id AND r.status = 'confirmed'
                  AND e.event_date > NOW()) AS upcoming_count,
               (SELECT COUNT(*) FROM club_followers f
                JOIN clubs c ON c.club_id = f.club_id
                WHERE f.user_id = u.user_id
                  AND c.approval_status = 'approved') AS following_count,
               (SELECT COUNT(*) FROM saved_events s
                JOIN events e ON e.event_id = s.event_id
                WHERE s.user_id = u.user_id AND e.status <> 'draft') AS saved_count
        FROM users u
        JOIN universities un ON un.university_id = u.university_id
        WHERE u.user_id = %s
        """,
        (user_id,),
        one=True,
    ))


@profile_bp.get("/profile")
@login_required
def get_profile():
    return profile_response()


@profile_bp.put("/profile")
@login_required
def update_profile():
    data = get_body()
    user = g.current_user
    full_name = user["full_name"]
    student_id = user["student_id"]

    if "full_name" in data:
        full_name = get_text(data, "full_name", "Full name", required=True, max_length=100)
    if "student_id" in data:
        # Students must keep a student ID, representatives may not have one.
        student_id = get_text(
            data, "student_id", "Student ID",
            required=user["role"] == "student", max_length=20,
        )

    try:
        execute(
            "UPDATE users SET full_name = %s, student_id = %s WHERE user_id = %s",
            (full_name, student_id, user["user_id"]),
        )
    except IntegrityError as error:
        if error.errno != errorcode.ER_DUP_ENTRY:
            raise
        raise ApiError("This student ID is already registered", 409)
    return profile_response()


@profile_bp.put("/profile/password")
@login_required
def change_password():
    data = get_body()
    current_password = get_password(data, "current_password")
    new_password = get_password(data, "new_password")
    check_password_strength(new_password)

    user_id = g.current_user["user_id"]
    row = query("SELECT password_hash FROM users WHERE user_id = %s", (user_id,), one=True)
    if not check_password_hash(row["password_hash"], current_password):
        # 400, not 401: the app logs the user out on any 401.
        raise ApiError("Current password is wrong", 400)

    execute(
        "UPDATE users SET password_hash = %s WHERE user_id = %s",
        (generate_password_hash(new_password), user_id),
    )
    return jsonify({"message": "Password updated"})


def load_preferences():
    row = query(
        """
        SELECT event_reminders, event_updates, club_updates
        FROM notification_preferences WHERE user_id = %s
        """,
        (g.current_user["user_id"],),
        one=True,
    )
    # No row yet means the user never changed anything: everything is on.
    return {key: bool(row[key]) if row else True for key in PREFERENCE_KEYS}


@profile_bp.get("/profile/preferences")
@login_required
def get_preferences():
    return jsonify(load_preferences())


@profile_bp.put("/profile/preferences")
@login_required
def update_preferences():
    data = get_body()
    preferences = load_preferences()
    for key in PREFERENCE_KEYS:
        if key in data:
            if not isinstance(data[key], bool):
                raise ApiError(f"{key} must be true or false")
            preferences[key] = data[key]

    values = tuple(preferences[key] for key in PREFERENCE_KEYS)
    execute(
        """
        INSERT INTO notification_preferences
            (user_id, event_reminders, event_updates, club_updates)
        VALUES (%s, %s, %s, %s)
        ON DUPLICATE KEY UPDATE
            event_reminders = %s, event_updates = %s, club_updates = %s
        """,
        (g.current_user["user_id"], *values, *values),
    )
    return jsonify(preferences)
