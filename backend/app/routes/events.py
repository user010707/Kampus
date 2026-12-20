
import secrets

from flask import Blueprint, jsonify, request

from app.database import get_db_connection

events_bp = Blueprint("events", __name__)


@events_bp.post("/events/<int:event_id>/register")
def register_for_event(event_id):
    data = request.get_json(silent=True) or {}
    user_id = data.get("user_id")

    if not user_id:
        return jsonify({"error": "user_id is required"}), 400

    connection = get_db_connection()
    cursor = connection.cursor(dictionary=True)

    try:
        connection.start_transaction()

        cursor.execute(
            "SELECT event_id, capacity, status FROM events "
            "WHERE event_id = %s FOR UPDATE",
            (event_id,)
        )
        event = cursor.fetchone()

        if not event or event["status"] != "published":
            connection.rollback()
            return jsonify({"error": "Event not found or unavailable"}), 404

        cursor.execute(
            "SELECT user_id, role FROM users WHERE user_id = %s",
            (user_id,)
        )
        user = cursor.fetchone()

        if not user or user["role"] != "student":
            connection.rollback()
            return jsonify({"error": "Student not found"}), 404

        cursor.execute(
            "SELECT registration_id, status FROM registrations "
            "WHERE event_id = %s AND user_id = %s",
            (event_id, user_id)
        )
        existing = cursor.fetchone()

        if existing and existing["status"] == "confirmed":
            connection.rollback()
            return jsonify({"error": "Already registered"}), 409

        cursor.execute(
            "SELECT COUNT(*) AS total FROM registrations "
            "WHERE event_id = %s AND status = 'confirmed'",
            (event_id,)
        )
        registered_count = cursor.fetchone()["total"]

        if (event["capacity"] is not None
                and registered_count >= event["capacity"]):
            connection.rollback()
            return jsonify({"error": "Event is full"}), 409

        ticket_code = secrets.token_urlsafe(24)

        if existing:
            cursor.execute(
                "UPDATE registrations SET ticket_code = %s, "
                "status = 'confirmed', registration_date = CURRENT_TIMESTAMP "
                "WHERE registration_id = %s",
                (ticket_code, existing["registration_id"])
            )
            registration_id = existing["registration_id"]
        else:
            cursor.execute(
                "INSERT INTO registrations "
                "(event_id, user_id, ticket_code) VALUES (%s, %s, %s)",
                (event_id, user_id, ticket_code)
            )
            registration_id = cursor.lastrowid

        connection.commit()

        return jsonify({
            "message": "Registration successful",
            "registration_id": registration_id,
            "ticket_code": ticket_code
        }), 201

    except Exception:
        connection.rollback()
        return jsonify({"error": "Registration failed"}), 500

    finally:
        cursor.close()
        connection.close()


@events_bp.delete("/registrations/<int:registration_id>")
def cancel_registration(registration_id):
    data = request.get_json(silent=True) or {}
    user_id = data.get("user_id")

    if not user_id:
        return jsonify({"error": "user_id is required"}), 400

    connection = get_db_connection()
    cursor = connection.cursor(dictionary=True)

    try:
        cursor.execute(
            "SELECT registration_id, status FROM registrations "
            "WHERE registration_id = %s AND user_id = %s",
            (registration_id, user_id)
        )
        registration = cursor.fetchone()

        if not registration:
            return jsonify({"error": "Registration not found"}), 404

        if registration["status"] == "cancelled":
            return jsonify({"error": "Registration already cancelled"}), 409

        cursor.execute(
            "UPDATE registrations SET status = 'cancelled' "
            "WHERE registration_id = %s",
            (registration_id,)
        )
        connection.commit()

        return jsonify({"message": "Registration cancelled successfully"})

    except Exception:
        connection.rollback()
        return jsonify({"error": "Cancellation failed"}), 500

    finally:
        cursor.close()
        connection.close()


@events_bp.get("/students/<int:user_id>/tickets")
def get_student_tickets(user_id):
    connection = get_db_connection()
    cursor = connection.cursor(dictionary=True)

    try:
        cursor.execute(
            """
            SELECT
                r.registration_id,
                r.ticket_code,
                r.registration_date,
                r.status,
                e.event_id,
                e.title,
                e.event_date,
                e.location
            FROM registrations r
            JOIN events e ON r.event_id = e.event_id
            WHERE r.user_id = %s
            ORDER BY r.registration_date DESC
            """,
            (user_id,)
        )

        tickets = cursor.fetchall()
        return jsonify({"tickets": tickets})

    except Exception:
        return jsonify({"error": "Could not retrieve tickets"}), 500

    finally:
        cursor.close()
        connection.close()

