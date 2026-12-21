"""Read events in the shape of the contract's `event` object.

    fetch_events(user_id, "e.club_id = %s", (club_id,))   a list of events
    fetch_event(user_id, event_id)                        one event, or None

user_id is the logged-in user: it decides is_saved, is_registered and
registration_id.
"""
from app.database import query

# The two %s are the logged-in user's id.
EVENT_SELECT = """
    SELECT e.event_id, e.club_id, c.name AS club_name,
           e.category_id, cat.name AS category,
           e.title, e.description, e.event_date, e.end_date, e.location,
           e.capacity,
           (SELECT COUNT(*) FROM registrations r
            WHERE r.event_id = e.event_id AND r.status = 'confirmed') AS registered_count,
           e.price, e.status,
           EXISTS (SELECT 1 FROM saved_events s
                   WHERE s.event_id = e.event_id AND s.user_id = %s) AS is_saved,
           (SELECT mine.registration_id FROM registrations mine
            WHERE mine.event_id = e.event_id AND mine.user_id = %s
              AND mine.status = 'confirmed'
            LIMIT 1) AS registration_id
    FROM events e
    JOIN clubs c ON c.club_id = e.club_id
    LEFT JOIN categories cat ON cat.category_id = e.category_id
"""


def iso(value):
    """A datetime as ISO 8601 text, which Dart can read. None stays None."""
    return value.isoformat() if value is not None else None


def spots_left(capacity, registered_count):
    if capacity is None:
        return None
    return max(0, capacity - registered_count)


def event_to_json(row):
    """Turn MySQL values (Decimal, 1/0, datetime) into the contract's JSON."""
    price = float(row["price"] or 0)
    return {
        "event_id": row["event_id"],
        "club_id": row["club_id"],
        "club_name": row["club_name"],
        "category_id": row["category_id"],
        "category": row["category"],
        "title": row["title"],
        "description": row["description"],
        "event_date": iso(row["event_date"]),
        "end_date": iso(row["end_date"]),
        "location": row["location"],
        "capacity": row["capacity"],
        "registered_count": row["registered_count"],
        "spots_left": spots_left(row["capacity"], row["registered_count"]),
        "price": price,
        "is_free": price == 0,
        "status": row["status"],
        "is_saved": bool(row["is_saved"]),
        "is_registered": row["registration_id"] is not None,
        "registration_id": row["registration_id"],
    }


def fetch_events(user_id, where="", params=(), order_by="e.event_date", limit=None):
    """where and order_by are SQL written by us, never text from the user."""
    sql = EVENT_SELECT
    if where:
        sql += f" WHERE {where}"
    sql += f" ORDER BY {order_by}"
    if limit is not None:
        sql += f" LIMIT {int(limit)}"
    rows = query(sql, (user_id, user_id, *params))
    return [event_to_json(row) for row in rows]


def fetch_event(user_id, event_id):
    events = fetch_events(user_id, "e.event_id = %s", (event_id,))
    return events[0] if events else None
