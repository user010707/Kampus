"""Registration and tickets (Member 4), endpoints 27 to 30."""
import secrets
import string
from datetime import datetime

from flask import Blueprint, g, jsonify

from app.database import query, transaction
from app.utils.auth import login_required
from app.utils.errors import ApiError
from app.utils.events import fetch_event, fetch_events, spots_left
from app.utils.validation import get_choice_arg

registrations_bp = Blueprint("registrations", __name__)

TICKET_CHARACTERS = string.ascii_uppercase + string.digits


def new_ticket_code(cursor):
    """Return a code like TKT-2026-A8F3K2 that no other ticket has."""
    while True:
        random_part = "".join(secrets.choice(TICKET_CHARACTERS) for _ in range(6))
        code = f"TKT-{datetime.now().year}-{random_part}"
        cursor.execute("SELECT 1 FROM registrations WHERE ticket_code = %s", (code,))
        if cursor.fetchone() is None:
            return code


@registrations_bp.post("/events/<int:event_id>/register")
@login_required
def register_for_event(event_id):
    user_id = g.current_user["user_id"]

    with transaction() as cursor:
        # FOR UPDATE makes simultaneous registrations wait for each other,
        # so two students can never take the same last spot.
        cursor.execute(
            """
            SELECT status, capacity, event_date <= NOW() AS has_started
            FROM events WHERE event_id = %s FOR UPDATE
            """,
            (event_id,),
        )
        event = cursor.fetchone()
        if event is None:
            raise ApiError("Event not found", 404)
        if event["status"] != "published" or event["has_started"]:
            raise ApiError("Registration is closed for this event")

        cursor.execute(
            """
            SELECT registration_id, status FROM registrations
            WHERE event_id = %s AND user_id = %s
            """,
            (event_id, user_id),
        )
        existing = cursor.fetchone()
        if existing and existing["status"] == "confirmed":
            raise ApiError("You are already registered", 409)

        cursor.execute(
            """
            SELECT COUNT(*) AS total FROM registrations
            WHERE event_id = %s AND status = 'confirmed'
            """,
            (event_id,),
        )
        registered = cursor.fetchone()["total"]
        if event["capacity"] is not None and registered >= event["capacity"]:
            raise ApiError("This event is full", 409)

        ticket_code = new_ticket_code(cursor)
        if existing:
            # Cancelled before: the table allows one row per student and event.
            registration_id = existing["registration_id"]
            cursor.execute(
                """
                UPDATE registrations
                SET status = 'confirmed', ticket_code = %s, registration_date = NOW()
                WHERE registration_id = %s
                """,
                (ticket_code, registration_id),
            )
        else:
            cursor.execute(
                "INSERT INTO registrations (event_id, user_id, ticket_code) VALUES (%s, %s, %s)",
                (event_id, user_id, ticket_code),
            )
            registration_id = cursor.lastrowid

    return jsonify({
        "registration_id": registration_id,
        "ticket_code": ticket_code,
        "status": "confirmed",
        "event_id": event_id,
        "registered_count": registered + 1,
        "spots_left": spots_left(event["capacity"], registered + 1),
    }), 201


@registrations_bp.get("/registrations/mine")
@login_required
def list_my_registrations():
    user_id = g.current_user["user_id"]
    when = get_choice_arg("when", ("upcoming", "past"))

    # An event stays in "upcoming" until it ends, so the ticket is easy to
    # find while the student is at the door.
    if when == "upcoming":
        time_filter = "COALESCE(e.end_date, e.event_date) >= NOW()"
        order_by = "e.event_date, e.event_id"
    else:
        time_filter = "COALESCE(e.end_date, e.event_date) < NOW()"
        order_by = "e.event_date DESC, e.event_id DESC"

    rows = query(
        """
        SELECT r.registration_id, r.ticket_code, r.status, r.event_id, e.club_id,
               a.attendance_id IS NOT NULL AS attended
        FROM registrations r
        JOIN events e ON e.event_id = r.event_id
        LEFT JOIN attendance a ON a.registration_id = r.registration_id
        WHERE r.user_id = %s AND r.status = 'confirmed'
        """,
        (user_id,),
    )
    tickets = {row["event_id"]: row for row in rows}
    events = fetch_events(
        user_id,
        f"""{time_filter} AND e.event_id IN
            (SELECT event_id FROM registrations
             WHERE user_id = %s AND status = 'confirmed')""",
        (user_id,),
        order_by=order_by,
    )

    items = []
    for event in events:
        ticket = tickets.get(event["event_id"])
        if ticket is None:
            continue  # registered between the two queries, shown on next refresh
        items.append({
            "registration_id": ticket["registration_id"],
            "ticket_code": ticket["ticket_code"],
            "status": ticket["status"],
            "attended": bool(ticket["attended"]),
            "event": event,
        })

    return jsonify({
        "stats": {
            "events_attended": sum(1 for row in rows if row["attended"]),
            "clubs_explored": len({row["club_id"] for row in rows}),
        },
        "items": items,
    })


@registrations_bp.get("/registrations/<int:registration_id>")
@login_required
def get_registration(registration_id):
    user = g.current_user
    row = query(
        """
        SELECT r.user_id, r.event_id, r.ticket_code, r.status,
               a.attendance_id IS NOT NULL AS checked_in
        FROM registrations r
        LEFT JOIN attendance a ON a.registration_id = r.registration_id
        WHERE r.registration_id = %s
        """,
        (registration_id,),
        one=True,
    )
    if row is None:
        raise ApiError("Registration not found", 404)
    if row["user_id"] != user["user_id"]:
        raise ApiError("This is not your registration", 403)

    return jsonify({
        "registration_id": registration_id,
        "ticket_code": row["ticket_code"],
        "qr_data": row["ticket_code"],
        "status": row["status"],
        "checked_in": bool(row["checked_in"]),
        "student": {"full_name": user["full_name"], "student_id": user["student_id"]},
        "event": fetch_event(user["user_id"], row["event_id"]),
    })


@registrations_bp.delete("/registrations/<int:registration_id>")
@login_required
def cancel_registration(registration_id):
    with transaction() as cursor:
        # The lock stops a check-in from happening while we cancel.
        cursor.execute(
            """
            SELECT user_id, event_id, status FROM registrations
            WHERE registration_id = %s FOR UPDATE
            """,
            (registration_id,),
        )
        row = cursor.fetchone()
        if row is None:
            raise ApiError("Registration not found", 404)
        if row["user_id"] != g.current_user["user_id"]:
            raise ApiError("This is not your registration", 403)

        if row["status"] == "confirmed":
            cursor.execute(
                "SELECT event_date <= NOW() AS has_started FROM events WHERE event_id = %s",
                (row["event_id"],),
            )
            if cursor.fetchone()["has_started"]:
                raise ApiError("This event has already started")
            cursor.execute(
                "SELECT 1 FROM attendance WHERE registration_id = %s", (registration_id,)
            )
            if cursor.fetchone():
                raise ApiError("You are already checked in to this event")
            cursor.execute(
                "UPDATE registrations SET status = 'cancelled' WHERE registration_id = %s",
                (registration_id,),
            )

    return jsonify({
        "registration_id": registration_id,
        "status": "cancelled",
        "message": "Registration cancelled",
    })
