
from app.database import query


def get_my_events(user_id, when="upcoming"):
    """
    Get a student's registered events.

    when:
        upcoming - events that have not ended yet
        past     - events that have ended
    """

    if when not in ("upcoming", "past"):
        raise ValueError("when must be 'upcoming' or 'past'.")

    date_condition = (
        "COALESCE(e.end_date, e.event_date) >= NOW()"
        if when == "upcoming"
        else "COALESCE(e.end_date, e.event_date) < NOW()"
    )

    order_direction = "ASC" if when == "upcoming" else "DESC"

    sql = f"""
        SELECT
            r.registration_id,
            r.ticket_code,
            r.status AS registration_status,

            CASE
                WHEN a.registration_id IS NOT NULL THEN TRUE
                ELSE FALSE
            END AS attended,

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
                FROM registrations confirmed_r
                WHERE confirmed_r.event_id = e.event_id
                AND confirmed_r.status = 'confirmed'
            ) AS registered_count,

            CASE
                WHEN e.capacity IS NULL THEN NULL
                ELSE e.capacity - (
                    SELECT COUNT(*)
                    FROM registrations confirmed_r
                    WHERE confirmed_r.event_id = e.event_id
                    AND confirmed_r.status = 'confirmed'
                )
            END AS spots_left,

            e.price,
            (e.price = 0) AS is_free,
            e.status AS event_status,

            CASE
                WHEN saved.event_id IS NOT NULL THEN TRUE
                ELSE FALSE
            END AS is_saved

        FROM registrations r

        JOIN events e
            ON r.event_id = e.event_id

        JOIN clubs c
            ON e.club_id = c.club_id

        LEFT JOIN categories cat
            ON e.category_id = cat.category_id

        LEFT JOIN attendance a
            ON r.registration_id = a.registration_id

        LEFT JOIN saved_events saved
            ON saved.event_id = e.event_id
            AND saved.user_id = r.user_id

        WHERE r.user_id = %s
        AND r.status != 'cancelled'
        AND {date_condition}

        ORDER BY e.event_date {order_direction}
    """

    rows = query(sql, (user_id,))

    items = []

    for row in rows:
        items.append({
            "registration_id": row["registration_id"],
            "ticket_code": row["ticket_code"],
            "status": row["registration_status"],
            "attended": bool(row["attended"]),
            "event": {
                "event_id": row["event_id"],
                "club_id": row["club_id"],
                "club_name": row["club_name"],
                "category_id": row["category_id"],
                "category": row["category"],
                "title": row["title"],
                "description": row["description"],
                "event_date": (
                    row["event_date"].isoformat()
                    if row["event_date"] else None
                ),
                "end_date": (
                    row["end_date"].isoformat()
                    if row["end_date"] else None
                ),
                "location": row["location"],
                "capacity": row["capacity"],
                "registered_count": row["registered_count"],
                "spots_left": row["spots_left"],
                "price": (
                    float(row["price"])
                    if row["price"] is not None else None
                ),
                "is_free": bool(row["is_free"]),
                "status": row["event_status"],
                "is_saved": bool(row["is_saved"]),
                "is_registered": True,
                "registration_id": row["registration_id"]
            }
        })

    stats_sql = """
        SELECT
            COUNT(DISTINCT CASE
                WHEN a.registration_id IS NOT NULL
                THEN r.event_id
            END) AS events_attended,

            COUNT(DISTINCT e.club_id) AS clubs_explored

        FROM registrations r

        JOIN events e
            ON r.event_id = e.event_id

        LEFT JOIN attendance a
            ON r.registration_id = a.registration_id

        WHERE r.user_id = %s
        AND r.status != 'cancelled'
    """

    stats = query(stats_sql, (user_id,), one=True)

    return {
        "stats": {
            "events_attended": stats["events_attended"],
            "clubs_explored": stats["clubs_explored"]
        },
        "items": items
    }
