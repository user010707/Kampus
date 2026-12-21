"""Registration and tickets (Member 4), endpoints 27 to 30."""
import secrets
import string
from datetime import datetime

from flask import Blueprint, g, jsonify

from app.database import query, transaction
from app.utils.auth import role_required
from app.utils.errors import ApiError
from app.utils.events import fetch_event, fetch_events, spots_left
from app.utils.validation import get_choice_arg

registrations_bp = Blueprint("registrations", __name__)

TICKET_CHARACTERS = string.ascii_uppercase + string.digits

# The two tabs of My events. An event is past once it has ended, or once it
# has started when it has no end time (the same rule as Manage events).
WHEN_CONDITIONS = {
    "upcoming": "COALESCE(e.end_date, e.event_date) >= NOW()",
    "past": "COALESCE(e.end_date, e.event_date) < NOW()",
}


def new_ticket_code(cursor):
    """TKT-<year>-<6 capital letters or digits>, not used by any ticket yet."""
    while True:
        suffix = "".join(secrets.choice(TICKET_CHARACTERS) for _ in range(6))
        code = f"TKT-{datetime.now().year}-{suffix}"
        cursor.execute(
            "SELECT 1 FROM registrations WHERE ticket_code = %s", (code,)
        )
        if cursor.fetchone() is None:
            return code


def get_my_registration(registration_id):
    """The registration row, if it is the logged-in student's. 404 or 403."""
    row = query(
        """
        SELECT r.registration_id, r.event_id, r.user_id, r.ticket_code,
               r.status, a.attendance_id IS NOT NULL AS checked_in
        FROM registrations r
        LEFT JOIN attendance a ON a.registration_id = r.registration_id
        WHERE r.registration_id = %s
        """,
        (registration_id,),
        one=True,
    )
    if row is None:
        raise ApiError("Registration not found", 404)
    if row["user_id"] != g.current_user["user_id"]:
        raise ApiError("This is not your registration", 403)
    return row


# --- 27. Register for an event -------------------------------------------------

@registrations_bp.post("/events/<int:event_id>/register")
@role_required("student")
def register(event_id):
    user_id = g.current_user["user_id"]
    with transaction() as cursor:
        # Locking the event makes two students racing for the last spot wait
        # for each other, so the count below is always up to date.
        cursor.execute(
            """
            SELECT event_id, capacity, status, event_date <= NOW() AS started
            FROM events WHERE event_id = %s FOR UPDATE
            """,
            (event_id,),
        )
        event = cursor.fetchone()
        if event is None:
            raise ApiError("Event not found", 404)
        if event["status"] != "published" or event["started"]:
            raise ApiError("Registration is closed for this event")

        cursor.execute(
            "SELECT registration_id, status FROM registrations"
            " WHERE event_id = %s AND user_id = %s",
            (event_id, user_id),
        )
        mine = cursor.fetchone()
        if mine is not None and mine["status"] == "confirmed":
            raise ApiError("You are already registered", 409)

        cursor.execute(
            "SELECT COUNT(*) AS total FROM registrations"
            " WHERE event_id = %s AND status = 'confirmed'",
            (event_id,),
        )
        registered = cursor.fetchone()["total"]
        if event["capacity"] is not None and registered >= event["capacity"]:
            raise ApiError("This event is full", 409)

        code = new_ticket_code(cursor)
        if mine is None:
            cursor.execute(
                "INSERT INTO registrations (event_id, user_id, ticket_code, status)"
                " VALUES (%s, %s, %s, 'confirmed')",
                (event_id, user_id, code),
            )
            registration_id = cursor.lastrowid
        else:
            # Registered before and cancelled: the table allows one row per
            # student and event, so the old row gets a new ticket.
            registration_id = mine["registration_id"]
            cursor.execute(
                "UPDATE registrations SET status = 'confirmed', ticket_code = %s,"
                " registration_date = NOW() WHERE registration_id = %s",
                (code, registration_id),
            )

    registered += 1
    return jsonify({
        "registration_id": registration_id,
        "ticket_code": code,
        "status": "confirmed",
        "event_id": event_id,
        "registered_count": registered,
        "spots_left": spots_left(event["capacity"], registered),
    }), 201


# --- 28. My events ---------------------------------------------------------------

@registrations_bp.get("/registrations/mine")
@role_required("student")
def my_registrations():
    user_id = g.current_user["user_id"]
    when = get_choice_arg("when", ("upcoming", "past"))

    rows = query(
        f"""
        SELECT r.registration_id, r.event_id, r.ticket_code, r.status,
               a.attendance_id IS NOT NULL AS attended
        FROM registrations r
        JOIN events e ON e.event_id = r.event_id
        LEFT JOIN attendance a ON a.registration_id = r.registration_id
        WHERE r.user_id = %s AND r.status = 'confirmed'
          AND e.status IN ('published', 'completed')
          AND {WHEN_CONDITIONS[when]}
        """,
        (user_id,),
    )
    events = {}
    if rows:
        ids = [row["event_id"] for row in rows]
        marks = ", ".join(["%s"] * len(ids))
        order = "e.event_date" if when == "upcoming" else "e.event_date DESC"
        for event in fetch_events(
            user_id, f"e.event_id IN ({marks})", ids, order_by=order
        ):
            events[event["event_id"]] = event
    by_event = {row["event_id"]: row for row in rows}

    stats = query(
        """
        SELECT COUNT(a.attendance_id) AS events_attended,
               COUNT(DISTINCT e.club_id) AS clubs_explored
        FROM registrations r
        JOIN events e ON e.event_id = r.event_id
        LEFT JOIN attendance a ON a.registration_id = r.registration_id
        WHERE r.user_id = %s AND r.status = 'confirmed'
        """,
        (user_id,),
        one=True,
    )

    return jsonify({
        "stats": {
            "events_attended": stats["events_attended"],
            "clubs_explored": stats["clubs_explored"],
        },
        # In the order fetch_events sorted them.
        "items": [
            {
                "registration_id": by_event[event_id]["registration_id"],
                "ticket_code": by_event[event_id]["ticket_code"],
                "status": by_event[event_id]["status"],
                "attended": bool(by_event[event_id]["attended"]),
                "event": event,
            }
            for event_id, event in events.items()
        ],
    })


# --- 29. One ticket ----------------------------------------------------------------

@registrations_bp.get("/registrations/<int:registration_id>")
@role_required("student")
def one_registration(registration_id):
    row = get_my_registration(registration_id)
    student = query(
        """
        SELECT u.full_name, u.student_id, uni.name AS university
        FROM events e
        JOIN clubs c ON c.club_id = e.club_id
        JOIN universities uni ON uni.university_id = c.university_id
        JOIN users u ON u.user_id = %s
        WHERE e.event_id = %s
        """,
        (g.current_user["user_id"], row["event_id"]),
        one=True,
    )
    return jsonify({
        "registration_id": row["registration_id"],
        "ticket_code": row["ticket_code"],
        "qr_data": row["ticket_code"],
        "status": row["status"],
        "checked_in": bool(row["checked_in"]),
        "student": {
            "full_name": student["full_name"],
            "student_id": student["student_id"],
        },
        # Not in the contract: the event's university, for the ticket's
        # "Main Auditorium · Northbridge University" line.
        "university": student["university"],
        "event": fetch_event(g.current_user["user_id"], row["event_id"]),
    })


# --- 30. Cancel a registration -------------------------------------------------------

@registrations_bp.delete("/registrations/<int:registration_id>")
@role_required("student")
def cancel_registration(registration_id):
    row = get_my_registration(registration_id)
    if row["status"] == "cancelled":
        raise ApiError("This registration is already cancelled")
    started = query(
        "SELECT event_date <= NOW() AS started FROM events WHERE event_id = %s",
        (row["event_id"],),
        one=True,
    )["started"]
    if started:
        raise ApiError("This event has already started")

    with transaction() as cursor:
        cursor.execute(
            "UPDATE registrations SET status = 'cancelled'"
            " WHERE registration_id = %s AND status = 'confirmed'",
            (registration_id,),
        )
    return jsonify({
        "registration_id": registration_id,
        "status": "cancelled",
        "message": "Registration cancelled",
    })
