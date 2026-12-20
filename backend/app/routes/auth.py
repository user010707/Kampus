"""Authentication (Member 1), endpoints 1 to 6."""
import hashlib
import secrets

from flask import Blueprint, jsonify
from mysql.connector import IntegrityError, errorcode
from werkzeug.security import check_password_hash, generate_password_hash

from app.database import query, transaction
from app.utils.auth import create_token, load_user
from app.utils.errors import ApiError
from app.utils.validation import (
    check_password_strength,
    get_body,
    get_email,
    get_int,
    get_password,
    get_text,
)

auth_bp = Blueprint("auth", __name__)


def session_response(user_id, status=200):
    return jsonify({"token": create_token(user_id), "user": load_user(user_id)}), status


def read_new_account(data):
    """Check the fields that both sign-up forms have in common."""
    account = {
        "full_name": get_text(data, "full_name", "Full name", required=True, max_length=100),
        "email": get_email(data),
        "university_id": get_int(data, "university_id", "University"),
        "password": get_password(data, "password"),
    }
    check_password_strength(account["password"])
    if not query(
        "SELECT 1 FROM universities WHERE university_id = %s",
        (account["university_id"],),
        one=True,
    ):
        raise ApiError("Unknown university")
    return account


def insert_user(cursor, account, role, student_id=None):
    """Insert the user and return the new id. The UNIQUE columns catch repeats."""
    try:
        cursor.execute(
            """
            INSERT INTO users
                (university_id, full_name, email, password_hash, role, student_id)
            VALUES (%s, %s, %s, %s, %s, %s)
            """,
            (
                account["university_id"],
                account["full_name"],
                account["email"],
                generate_password_hash(account["password"]),
                role,
                student_id,
            ),
        )
    except IntegrityError as error:
        if error.errno != errorcode.ER_DUP_ENTRY:
            raise
        # MySQL says: Duplicate entry '...' for key 'users.student_id'
        key_name = error.msg.rsplit("for key", 1)[-1]
        if "student_id" in key_name:
            raise ApiError("This student ID is already registered", 409)
        raise ApiError("This email is already registered", 409)
    return cursor.lastrowid


@auth_bp.get("/universities")
def list_universities():
    return jsonify(query("SELECT university_id, name FROM universities ORDER BY name"))


@auth_bp.post("/auth/register/student")
def register_student():
    data = get_body()
    account = read_new_account(data)
    student_id = get_text(data, "student_id", "Student ID", required=True, max_length=20)

    with transaction() as cursor:
        user_id = insert_user(cursor, account, "student", student_id)
    return session_response(user_id, 201)


@auth_bp.post("/auth/register/club")
def register_club():
    data = get_body()
    account = read_new_account(data)
    club_name = get_text(data, "club_name", "Club name", required=True, max_length=100)
    club_role = get_text(data, "club_role", "Your role", required=True, max_length=50)

    # One transaction, so we never keep a user without a club.
    with transaction() as cursor:
        user_id = insert_user(cursor, account, "club_representative")
        cursor.execute(
            """
            INSERT INTO clubs (university_id, name, approval_status)
            VALUES (%s, %s, 'pending')
            """,
            (account["university_id"], club_name),
        )
        cursor.execute(
            "INSERT INTO club_members (club_id, user_id, club_role) VALUES (%s, %s, %s)",
            (cursor.lastrowid, user_id, club_role),
        )
    return session_response(user_id, 201)


@auth_bp.post("/auth/login")
def login():
    data = get_body()
    email = get_text(data, "email", "Email", required=True)
    password = get_password(data, "password")

    user = query(
        "SELECT user_id, password_hash FROM users WHERE email = %s",
        (email.lower(),),
        one=True,
    )
    if user is None or not check_password_hash(user["password_hash"], password):
        raise ApiError("Wrong email or password", 401)
    return session_response(user["user_id"])


def hash_reset_token(token):
    """We store only the hash, so a leaked table cannot be used to reset passwords."""
    return hashlib.sha256(token.encode()).hexdigest()


@auth_bp.post("/auth/forgot-password")
def forgot_password():
    email = get_text(get_body(), "email", "Email", required=True)
    user = query("SELECT user_id FROM users WHERE email = %s", (email.lower(),), one=True)

    if user:
        token = secrets.token_urlsafe(32)
        with transaction() as cursor:
            # Only the newest link works.
            cursor.execute(
                "DELETE FROM password_reset_tokens WHERE user_id = %s", (user["user_id"],)
            )
            cursor.execute(
                """
                INSERT INTO password_reset_tokens (user_id, token, expires_at)
                VALUES (%s, %s, NOW() + INTERVAL 30 MINUTE)
                """,
                (user["user_id"], hash_reset_token(token)),
            )
        # Development only: replace this print with a real email later.
        print(f"Password reset link: kampus://reset-password?token={token}", flush=True)

    return jsonify({"message": "If this email exists, a reset link has been sent"})


@auth_bp.post("/auth/reset-password")
def reset_password():
    data = get_body()
    token = get_text(data, "token", "Token", required=True)
    new_password = get_password(data, "new_password")
    check_password_strength(new_password)

    with transaction() as cursor:
        cursor.execute(
            """
            SELECT user_id FROM password_reset_tokens
            WHERE token = %s AND expires_at > NOW()
            FOR UPDATE
            """,
            (hash_reset_token(token),),
        )
        row = cursor.fetchone()
        if row is None:
            raise ApiError("This link is invalid or has expired")
        cursor.execute(
            "UPDATE users SET password_hash = %s WHERE user_id = %s",
            (generate_password_hash(new_password), row["user_id"]),
        )
        cursor.execute(
            "DELETE FROM password_reset_tokens WHERE user_id = %s", (row["user_id"],)
        )
    return jsonify({"message": "Password updated"})
