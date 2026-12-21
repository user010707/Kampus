"""Managing events (Member 2), endpoints 17 to 20."""
from flask import Blueprint, g, jsonify

from app.database import transaction
from app.utils.auth import require_own_club, require_own_event, role_required
from app.utils.categories import get_category_id
from app.utils.errors import ApiError
from app.utils.events import fetch_event, fetch_events
from app.utils.validation import get_body, get_choice_arg, get_datetime, get_text

events_bp = Blueprint("events", __name__)

MAX_PRICE = 999999.99  # events.price is DECIMAL(8,2)

# The three tabs of the Manage events screen. An event counts as past once it
# has ended (or started, when it has no end time). Cancelled events are hidden.
TAB_CONDITIONS = {
    "published": "e.status = 'published' AND COALESCE(e.end_date, e.event_date) >= NOW()",
    "draft": "e.status = 'draft'",
    "past": "e.status IN ('published', 'completed')"
            " AND COALESCE(e.end_date, e.event_date) < NOW()",
}


# --- Reading the request body --------------------------------------------------

def get_capacity(data):
    value = data.get("capacity")
    if value is None:
        return None
    if isinstance(value, bool) or not isinstance(value, int) or value < 1:
        raise ApiError("Capacity must be a whole number, 1 or more")
    return value


def get_price(data):
    value = data.get("price")
    if value is None:
        return 0
    if isinstance(value, bool) or not isinstance(value, (int, float)):
        raise ApiError("Price must be a number")
    if value < 0 or value > MAX_PRICE:
        raise ApiError("Price must be between 0 and 999999.99")
    return round(value, 2)


def get_status(data):
    status = data.get("status") or "draft"
    if status not in ("draft", "published"):
        raise ApiError("Status must be draft or published")
    return status


def get_event_date(data):
    value = get_datetime(data, "event_date", "Start time")
    if value is None:
        raise ApiError("Start time is required")
    return value


def read_event_fields(data, partial):
    """Column name -> value. With partial=True, only the fields that were sent."""
    readers = {
        "title": lambda: get_text(data, "title", "Title", required=True, max_length=150),
        "description": lambda: get_text(data, "description", "Description", max_length=10000),
        "category_id": lambda: get_category_id(data),
        "event_date": lambda: get_event_date(data),
        "end_date": lambda: get_datetime(data, "end_date", "End time"),
        "location": lambda: get_text(data, "location", "Location", max_length=150),
        "capacity": lambda: get_capacity(data),
        "price": lambda: get_price(data),
        "status": lambda: get_status(data),
    }
    # The JSON key is the column name, except for category.
    keys = {"category_id": "category"}
    return {
        column: read()
        for column, read in readers.items()
        if not partial or keys.get(column, column) in data
    }


def check_times(event_date, end_date):
    if end_date is not None and end_date <= event_date:
        raise ApiError("End time must be after start time")


def require_approved_club():
    if g.current_user["club_status"] != "approved":
        raise ApiError("Your club has not been approved yet", 403)


# --- Telling registered students -------------------------------------------------

def notify_registered_students(cursor, event_id, title, message):
    """Add a notification for every confirmed registration. Returns how many."""
    cursor.execute(
        """
        INSERT INTO notifications (user_id, event_id, title, message)
        SELECT user_id, event_id, %s, %s
        FROM registrations
        WHERE event_id = %s AND status = 'confirmed'
        """,
        (title, message, event_id),
    )
    return cursor.rowcount


def describe_changes(old, new):
    """A sentence about what changed in the date, time or location. '' if nothing."""
    def when(value):
        return value.strftime("%d %b %Y, %H:%M") if value else "not set"

    changes = []
    if new["event_date"] != old["event_date"]:
        changes.append(
            f"Start time moved from {when(old['event_date'])} to {when(new['event_date'])}"
        )
    if new["end_date"] != old["end_date"]:
        changes.append(
            f"End time moved from {when(old['end_date'])} to {when(new['end_date'])}"
        )
    if new["location"] != old["location"]:
        changes.append(
            f"Location changed from {old['location'] or 'not set'}"
            f" to {new['location'] or 'not set'}"
        )
    return ". ".join(changes)


# --- Endpoints -------------------------------------------------------------------

@events_bp.get("/clubs/<int:club_id>/events")
@role_required("club_representative")
def list_club_events(club_id):
    require_own_club(club_id)
    tab = get_choice_arg("status", ("published", "draft", "past"))
    events = fetch_events(
        g.current_user["user_id"],
        f"e.club_id = %s AND {TAB_CONDITIONS[tab]}",
        (club_id,),
        order_by="e.event_date DESC",
    )
    return jsonify(events)


@events_bp.post("/events")
@role_required("club_representative")
def create_event():
    if g.current_user["club_id"] is None:
        raise ApiError("You are not a representative of any club", 403)
    require_approved_club()

    fields = read_event_fields(get_body(), partial=False)
    check_times(fields["event_date"], fields["end_date"])

    fields["club_id"] = g.current_user["club_id"]
    fields["created_by"] = g.current_user["user_id"]
    columns = ", ".join(fields)
    placeholders = ", ".join(["%s"] * len(fields))
    with transaction() as cursor:
        # The column names come from read_event_fields, never from the user.
        cursor.execute(
            f"INSERT INTO events ({columns}) VALUES ({placeholders})",
            tuple(fields.values()),
        )
        event_id = cursor.lastrowid

    return jsonify(fetch_event(g.current_user["user_id"], event_id)), 201


@events_bp.put("/events/<int:event_id>")
@role_required("club_representative")
def update_event(event_id):
    old = require_own_event(event_id)
    if old["status"] == "cancelled":
        raise ApiError("This event has been cancelled and can't be edited")

    changes = read_event_fields(get_body(), partial=True)
    new = {**old, **changes}
    check_times(new["event_date"], new["end_date"])

    if new["status"] == "published" and old["status"] != "published":
        require_approved_club()
    if new["status"] == "draft" and old["status"] != "draft":
        # A draft is hidden from students, so it can't keep their tickets.
        raise ApiError("A published event can't go back to draft")

    change_text = describe_changes(old, new)
    with transaction() as cursor:
        if changes:
            assignments = ", ".join(f"{column} = %s" for column in changes)
            cursor.execute(
                f"UPDATE events SET {assignments} WHERE event_id = %s",
                (*changes.values(), event_id),
            )
        if change_text:
            cursor.execute(
                """
                INSERT INTO event_change_logs (event_id, changed_by, change_description)
                VALUES (%s, %s, %s)
                """,
                (event_id, g.current_user["user_id"], change_text[:255]),
            )
            notify_registered_students(
                cursor, event_id, f"{new['title']} has changed"[:150], change_text + "."
            )

    return jsonify(fetch_event(g.current_user["user_id"], event_id))


@events_bp.delete("/events/<int:event_id>")
@role_required("club_representative")
def delete_event(event_id):
    event = require_own_event(event_id)
    if event["status"] == "cancelled":
        raise ApiError("Event not found", 404)

    # The row stays, because registrations and attendance point at it.
    with transaction() as cursor:
        students_notified = notify_registered_students(
            cursor,
            event_id,
            f"{event['title']} has been cancelled"[:150],
            "The club cancelled this event, so your ticket no longer works.",
        )
        cursor.execute(
            "UPDATE registrations SET status = 'cancelled'"
            " WHERE event_id = %s AND status = 'confirmed'",
            (event_id,),
        )
        cursor.execute(
            "UPDATE events SET status = 'cancelled' WHERE event_id = %s",
            (event_id,),
        )

    return jsonify({"message": "Event deleted", "students_notified": students_notified})
