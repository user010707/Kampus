"""Browse and filter published events. Moved here from app/routes/events.py,
which it had replaced by mistake in PR #46. Not used by any route yet:
a starting point for endpoint 22 (Member 3)."""

from app.database import query


def get_published_events(search=None, category=None, club_id=None, free=None,
                         date_from=None, date_to=None, limit=50):
    """
    Get published events with optional search and filters.
    """

    limit = int(limit)

    if limit < 1:
        raise ValueError("Limit must be greater than 0.")

    sql = """
        SELECT
            e.event_id,
            e.club_id,
            c.name AS club_name,
            e.category_id,
            cat.name AS category,
            e.title,
            e.description,
            e.event_date,
            e.end_date,
            e.location,
            e.capacity,

            (
                SELECT COUNT(*)
                FROM registrations r
                WHERE r.event_id = e.event_id
                AND r.status = %s
            ) AS registered_count,

            CASE
                WHEN e.capacity IS NULL THEN NULL
                ELSE e.capacity - (
                    SELECT COUNT(*)
                    FROM registrations r
                    WHERE r.event_id = e.event_id
                    AND r.status = %s
                )
            END AS spots_left,

            e.price,
            (e.price = 0) AS is_free,
            e.status

        FROM events e
        JOIN clubs c ON e.club_id = c.club_id
        LEFT JOIN categories cat
            ON e.category_id = cat.category_id

        WHERE e.status = %s
    """

    params = ["confirmed", "confirmed", "published"]

    # Show upcoming events by default.
    # If date_from is provided, past events can also be included.
    if date_from:
        sql += " AND DATE(e.event_date) >= %s"
        params.append(date_from)
    else:
        sql += " AND e.event_date >= NOW()"

    # Search by event title, description, or club name.
    if search:
        sql += """
            AND (
                e.title LIKE %s
                OR e.description LIKE %s
                OR c.name LIKE %s
            )
        """
        value = f"%{search}%"
        params.extend([value, value, value])

    # Filter by category.
    if category:
        sql += " AND cat.name = %s"
        params.append(category)

    # Filter by club.
    if club_id is not None:
        sql += " AND e.club_id = %s"
        params.append(club_id)

    # Show free events only.
    if free is True or free == "true":
        sql += " AND e.price = 0"

    # Filter by ending date (inclusive).
    if date_to:
        sql += " AND DATE(e.event_date) <= %s"
        params.append(date_to)

    sql += " ORDER BY e.event_date ASC LIMIT %s"
    params.append(limit)

    return query(sql, params)


def get_categories():
    """
    Get all event categories from the database.
    """

    sql = """
        SELECT category_id, name
        FROM categories
        ORDER BY category_id ASC
    """

    return query(sql)
