"""Check-in and attendance (Member 5), endpoints 31 to 33."""
from datetime import timedelta

from flask import Blueprint, g, jsonify, request

from app.database import query, transaction
from app.utils.attendance import attendance_counts, percentage
from app.utils.auth import require_own_event, role_required
from app.utils.events import iso
from app.utils.validation import (
    contains,
    get_body,
    get_choice_arg,
    get_int,
    get_int_arg,
    get_text,
)

check_in_bp = Blueprint("check_in", __name__)


@check_in_bp.post("/check-in")
@role_required("club_representative")
def check_in():
    data = get_body()
    ticket_code = get_text(data, "ticket_code", "Ticket code", required=True)
    event_id = get_int(data, "event_id", "Event")
    event = require_own_event(event_id)

    with transaction() as cursor:
        # The lock stops two scanners from using the same ticket at once.
        cursor.execute(
            """
            SELECT registration_id, user_id, event_id, ticket_code, status
            FROM registrations WHERE ticket_code = %s FOR UPDATE
            """,
            (ticket_code,),
        )
        ticket = cursor.fetchone()
        if (
            ticket is None
            or ticket["event_id"] != event_id
            or ticket["status"] != "confirmed"
        ):
            return jsonify({
                "result": "invalid",
                "message": "This QR code isn't valid for this event.",
            })

        find_attendance = "SELECT check_in_time FROM attendance WHERE registration_id = %s"
        cursor.execute(find_attendance, (ticket["registration_id"],))
        attendance = cursor.fetchone()
        already_checked_in = attendance is not None
        if not already_checked_in:
            cursor.execute(
                "INSERT INTO attendance (registration_id, checked_in_by) VALUES (%s, %s)",
                (ticket["registration_id"], g.current_user["user_id"]),
            )
            cursor.execute(find_attendance, (ticket["registration_id"],))
            attendance = cursor.fetchone()

    details = {
        "student": query(
            "SELECT full_name, student_id FROM users WHERE user_id = %s",
            (ticket["user_id"],),
            one=True,
        ),
        "ticket_code": ticket["ticket_code"],
        "event_title": event["title"],
    }
    if already_checked_in:
        return jsonify({
            "result": "already_checked_in",
            "message": "This ticket has already been used.",
            **details,
            "first_check_in_time": iso(attendance["check_in_time"]),
        })

    registered, checked_in = attendance_counts(event_id)
    return jsonify({
        "result": "checked_in",
        "message": "You're checked in!",
        **details,
        "check_in_time": iso(attendance["check_in_time"]),
        "checked_in_count": checked_in,
        "registered_count": registered,
    })


@check_in_bp.get("/events/<int:event_id>/attendance")
@role_required("club_representative")
def get_attendance(event_id):
    event = require_own_event(event_id)
    registered, attended = attendance_counts(event_id)
    return jsonify({
        "event_id": event_id,
        "title": event["title"],
        "registered": registered,
        "attended": attended,
        "absent": registered - attended,
        "attendance_rate": percentage(attended, registered),
        # Not in the contract: for the report's "Most check-ins happened
        # before 10:15 AM". null when nobody has checked in.
        "most_checked_in_by": iso(most_checked_in_by(event_id)),
    })


def most_checked_in_by(event_id):
    """The next quarter hour after more than half of the check-ins."""
    times = [
        row["check_in_time"]
        for row in query(
            """
            SELECT a.check_in_time
            FROM attendance a
            JOIN registrations r ON r.registration_id = a.registration_id
            WHERE r.event_id = %s AND r.status = 'confirmed'
            ORDER BY a.check_in_time
            """,
            (event_id,),
        )
    ]
    if not times:
        return None
    middle = times[len(times) // 2]
    start = middle.replace(minute=middle.minute - middle.minute % 15,
                           second=0, microsecond=0)
    return start + timedelta(minutes=15)


@check_in_bp.get("/events/<int:event_id>/students")
@role_required("club_representative")
def list_students(event_id):
    require_own_event(event_id)
    status = get_choice_arg("status", ("all", "checked_in", "absent"))
    page = get_int_arg("page", default=1)
    limit = get_int_arg("limit", default=20)

    conditions = ["r.event_id = %s", "r.status = 'confirmed'"]
    params = [event_id]
    if status == "checked_in":
        conditions.append("a.attendance_id IS NOT NULL")
    elif status == "absent":
        conditions.append("a.attendance_id IS NULL")
    search = request.args.get("search", "").strip()
    if search:
        conditions.append("(u.full_name LIKE %s OR u.student_id LIKE %s)")
        params += [contains(search)] * 2

    # Ask for one extra row: if it comes back, there is another page.
    rows = query(
        f"""
        SELECT u.user_id, u.full_name, u.student_id, r.ticket_code,
               IF(a.attendance_id IS NULL, 'absent', 'checked_in') AS status
        FROM registrations r
        JOIN users u ON u.user_id = r.user_id
        LEFT JOIN attendance a ON a.registration_id = r.registration_id
        WHERE {' AND '.join(conditions)}
        ORDER BY u.full_name, u.user_id
        LIMIT %s OFFSET %s
        """,
        (*params, limit + 1, (page - 1) * limit),
    )
    registered, checked_in = attendance_counts(event_id)
    return jsonify({
        "registered": registered,
        "checked_in": checked_in,
        "absent": registered - checked_in,
        "page": page,
        "has_more": len(rows) > limit,
        "items": rows[:limit],
    })
