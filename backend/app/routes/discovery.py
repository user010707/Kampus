"""Discovery (Member 3), endpoint 22.

Only the club_id and limit filters are here so far, for the Upcoming events
card on Club details. Member 3 adds search, category, free and the dates.
"""
from flask import Blueprint, g, jsonify

from app.utils.auth import login_required
from app.utils.events import fetch_events
from app.utils.validation import get_int_arg

discovery_bp = Blueprint("discovery", __name__)


@discovery_bp.get("/events")
@login_required
def list_events():
    # Published events of approved clubs that have not started yet.
    conditions = [
        "e.status = 'published'",
        "c.approval_status = 'approved'",
        "e.event_date > NOW()",
    ]
    params = []
    club_id = get_int_arg("club_id")
    if club_id is not None:
        conditions.append("e.club_id = %s")
        params.append(club_id)

    events = fetch_events(
        g.current_user["user_id"],
        " AND ".join(conditions),
        params,
        order_by="e.event_date",
        limit=get_int_arg("limit", 50),
    )
    return jsonify(events)
