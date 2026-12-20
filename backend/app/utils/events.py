
from app.database import query


def spots_left(capacity, registered_count):
    if capacity is None:
        return None

    return max(0, capacity - registered_count)


def iso(value):
    if value is None:
        return None

    if hasattr(value, "isoformat"):
        return value.isoformat()

    return value


def fetch_events(user_id, where="", params=(), order_by="e.event_date"):
    sql = f"""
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
            COUNT(DISTINCT r.registration_id) AS registered_count,
            e.price,
            e.status,

            CASE
                WHEN e.capacity IS NULL THEN NULL
                ELSE GREATEST(
                    0,
                    e.capacity - COUNT(DISTINCT r.registration_id)
                )
            END AS spots_left,

            CASE
                WHEN e.price = 0 THEN TRUE
                ELSE FALSE
            END AS is_free,

            EXISTS (
                SELECT 1
                FROM saved_events se
                WHERE se.event_id = e.event_id
                  AND se.user_id = %s
            ) AS is_saved,

            EXISTS (
                SELECT 1
                FROM registrations mine
                WHERE mine.event_id = e.event_id
                  AND mine.user_id = %s
                  AND mine.status = 'confirmed'
            ) AS is_registered,

            (
                SELECT mine.registration_id
                FROM registrations mine
                WHERE mine.event_id = e.event_id
                  AND mine.user_id = %s
                  AND mine.status = 'confirmed'
                LIMIT 1
            ) AS registration_id

        FROM events e
        JOIN clubs c ON c.club_id = e.club_id
        LEFT JOIN categories cat ON cat.category_id = e.category_id
        LEFT JOIN registrations r
            ON r.event_id = e.event_id
           AND r.status = 'confirmed'
    """

    if where:
        sql += f" WHERE {where}"

    sql += """
        GROUP BY
            e.event_id,
            e.club_id,
            c.name,
            e.category_id,
            cat.name,
            e.title,
            e.description,
            e.event_date,
            e.end_date,
            e.location,
            e.capacity,
            e.price,
            e.status
    """

    sql += f" ORDER BY {order_by}"

    return query(sql, (user_id, user_id, user_id, *params))


def fetch_event(user_id, event_id):
    events = fetch_events(
        user_id,
        where="e.event_id = %s",
        params=(event_id,),
    )

    return events[0] if events else None
