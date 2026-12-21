"""Discovery (Member 3), endpoints 22 to 26: browsing, one event, saving."""
from flask import Blueprint, g, jsonify, request

from app.database import execute, query
from app.utils.auth import login_required
from app.utils.errors import ApiError
from app.utils.events import fetch_event, fetch_events
from app.utils.validation import contains, get_date_arg, get_int_arg

discovery_bp = Blueprint("discovery", __name__)

MAX_LIMIT = 200


# --- 22. Browse, search and filter ------------------------------------------------

@discovery_bp.get("/events")
@login_required
def list_events():
    # Published events of approved clubs.
    conditions = ["e.status = 'published'", "c.approval_status = 'approved'"]
    params = []

    search = request.args.get("search", "").strip()
    if search:
        conditions.append(
            "(e.title LIKE %s OR e.description LIKE %s OR c.name LIKE %s)"
        )
        params += [contains(search)] * 3

    category = request.args.get("category", "").strip()
    if category:
        conditions.append("cat.name = %s")
        params.append(category)

    club_id = get_int_arg("club_id")
    if club_id is not None:
        conditions.append("e.club_id = %s")
        params.append(club_id)

    free = request.args.get("free")
    if free not in (None, "", "true", "false"):
        raise ApiError("free must be true or false")
    if free == "true":
        conditions.append("e.price = 0")

    # Upcoming only, unless date_from asks for a day (which may be past).
    date_from = get_date_arg("date_from")
    date_to = get_date_arg("date_to")
    if date_from is not None:
        conditions.append("DATE(e.event_date) >= %s")
        params.append(date_from)
    else:
        conditions.append("e.event_date > NOW()")
    if date_to is not None:
        conditions.append("DATE(e.event_date) <= %s")
        params.append(date_to)
    if date_from and date_to and date_to < date_from:
        raise ApiError("date_to must not be before date_from")

    limit = get_int_arg("limit", 50)
    if limit < 1 or limit > MAX_LIMIT:
        raise ApiError(f"limit must be between 1 and {MAX_LIMIT}")

    events = fetch_events(
        g.current_user["user_id"],
        " AND ".join(conditions),
        params,
        order_by="e.event_date",
        limit=limit,
    )
    return jsonify(events)


# --- 23. One event ----------------------------------------------------------------

def get_visible_event(event_id):
    """The event, if the logged-in user may see it. 404 otherwise.

    Published and completed events of approved clubs are for everyone. Drafts
    and cancelled events only for a representative of that club.
    """
    event = fetch_event(g.current_user["user_id"], event_id)
    if event is None:
        raise ApiError("Event not found", 404)
    own_club = g.current_user.get("club_id") == event["club_id"]
    if own_club:
        return event
    club = query(
        "SELECT approval_status FROM clubs WHERE club_id = %s",
        (event["club_id"],),
        one=True,
    )
    if event["status"] not in ("published", "completed") \
            or club["approval_status"] != "approved":
        raise ApiError("Event not found", 404)
    return event


@discovery_bp.get("/events/<int:event_id>")
@login_required
def one_event(event_id):
    return jsonify(get_visible_event(event_id))


# --- 24 to 26. Saved events --------------------------------------------------------

@discovery_bp.get("/events/saved")
@login_required
def saved_events():
    events = fetch_events(
        g.current_user["user_id"],
        """
        e.status IN ('published', 'completed')
        AND EXISTS (SELECT 1 FROM saved_events s
                    WHERE s.event_id = e.event_id AND s.user_id = %s)
        """,
        (g.current_user["user_id"],),
        order_by="e.event_date",
    )
    return jsonify(events)


@discovery_bp.post("/events/<int:event_id>/save")
@login_required
def save_event(event_id):
    get_visible_event(event_id)
    # Saving twice is fine: the second time changes nothing.
    execute(
        "INSERT IGNORE INTO saved_events (user_id, event_id) VALUES (%s, %s)",
        (g.current_user["user_id"], event_id),
    )
    return jsonify({"is_saved": True})


@discovery_bp.delete("/events/<int:event_id>/save")
@login_required
def unsave_event(event_id):
    execute(
        "DELETE FROM saved_events WHERE user_id = %s AND event_id = %s",
        (g.current_user["user_id"], event_id),
    )
    return jsonify({"is_saved": False})
