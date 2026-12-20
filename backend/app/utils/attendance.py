from app.database import query


def attendance_counts(event_id):
    """Return (registered, checked_in) for one event."""
    row = query(
        """
        SELECT COUNT(*) AS registered, COUNT(a.attendance_id) AS checked_in
        FROM registrations r
        LEFT JOIN attendance a ON a.registration_id = r.registration_id
        WHERE r.event_id = %s AND r.status = 'confirmed'
        """,
        (event_id,),
        one=True,
    )
    return row["registered"], row["checked_in"]


def percentage(part, total):
    """Percentage with 1 decimal, 0 when there is nothing to divide by."""
    return round(part * 100 / total, 1) if total else 0
