"""Club dashboard (Member 5), endpoint 34."""
from datetime import date, datetime, timedelta

from flask import Blueprint, g, jsonify

from app.database import query
from app.utils.attendance import percentage
from app.utils.auth import require_own_club, role_required
from app.utils.events import fetch_events
from app.utils.validation import get_choice_arg

dashboard_bp = Blueprint("dashboard", __name__)


def period_start(day, period):
    """First day of the month, or of the semester (January-June, July-December)."""
    if period == "month":
        return day.replace(day=1)
    return date(day.year, 1 if day.month <= 6 else 7, 1)


def count_registrations(club_id, start, end):
    return query(
        """
        SELECT COUNT(*) AS total
        FROM registrations r
        JOIN events e ON e.event_id = r.event_id
        WHERE e.club_id = %s AND r.status = 'confirmed'
          AND r.registration_date >= %s AND r.registration_date < %s
        """,
        (club_id, start, end),
        one=True,
    )["total"]


def event_numbers(club_id, start, end):
    """Numbers for the events that took place from start until end."""
    return query(
        """
        SELECT COUNT(DISTINCT e.event_id) AS hosted,
               COUNT(r.registration_id) AS registered,
               COUNT(a.attendance_id) AS attended
        FROM events e
        LEFT JOIN registrations r
               ON r.event_id = e.event_id AND r.status = 'confirmed'
        LEFT JOIN attendance a ON a.registration_id = r.registration_id
        WHERE e.club_id = %s AND e.status IN ('published', 'completed')
          AND e.event_date >= %s AND e.event_date < %s
        """,
        (club_id, start, end),
        one=True,
    )


def current_week_registrations(club_id, today):
    """Seven numbers, Monday to Sunday."""
    monday = today - timedelta(days=today.weekday())
    rows = query(
        """
        SELECT WEEKDAY(r.registration_date) AS day_number, COUNT(*) AS total
        FROM registrations r
        JOIN events e ON e.event_id = r.event_id
        WHERE e.club_id = %s AND r.status = 'confirmed'
          AND r.registration_date >= %s AND r.registration_date < %s
        GROUP BY day_number
        """,
        (club_id, monday, monday + timedelta(days=7)),
    )
    totals = {row["day_number"]: row["total"] for row in rows}
    return [totals.get(day, 0) for day in range(7)]


@dashboard_bp.get("/clubs/<int:club_id>/dashboard")
@role_required("club_representative")
def get_dashboard(club_id):
    require_own_club(club_id)
    period = get_choice_arg("period", ("semester", "month"))

    now = datetime.now()
    today = now.date()
    start = period_start(today, period)
    previous_start = period_start(start - timedelta(days=1), period)

    registrations = count_registrations(club_id, start, today + timedelta(days=1))
    previous_registrations = count_registrations(club_id, previous_start, start)
    # Only events that have started, otherwise future ones would count as absences.
    current = event_numbers(club_id, start, now)
    previous = event_numbers(club_id, previous_start, start)

    attendance_rate = percentage(current["attended"], current["registered"])

    # null when there is nothing to compare with. Flutter then hides the arrow.
    registrations_change = None
    if previous_registrations:
        registrations_change = round(
            (registrations - previous_registrations) * 100 / previous_registrations
        )
    attendance_change = None
    if current["registered"] and previous["registered"]:
        previous_rate = percentage(previous["attended"], previous["registered"])
        attendance_change = round(attendance_rate - previous_rate)

    followers = query(
        "SELECT COUNT(*) AS total FROM club_followers WHERE club_id = %s",
        (club_id,),
        one=True,
    )["total"]
    next_events = fetch_events(
        g.current_user["user_id"],
        "e.club_id = %s AND e.status = 'published' AND e.event_date > NOW()",
        (club_id,),
        limit=1,
    )

    return jsonify({
        "registrations": registrations,
        "registrations_change_percent": registrations_change,
        "attendance_rate": attendance_rate,
        "attendance_change_points": attendance_change,
        "events_hosted": current["hosted"],
        "followers": followers,
        "week_registrations": current_week_registrations(club_id, today),
        "next_event": next_events[0] if next_events else None,
    })
