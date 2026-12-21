
import secrets

from app.database import transaction
from app.utils.errors import ApiError


def register_for_event(user_id, event_id):
    with transaction() as cursor:

        # 1. Find the event and lock its row
        cursor.execute(
            """
            SELECT event_id, event_date, capacity, status
            FROM events
            WHERE event_id = %s
            FOR UPDATE
            """,
            (event_id,)
        )

        event = cursor.fetchone()

        if not event:
            raise ApiError("Event not found", 404)

        # 2. Check that the event is published
        if event["status"] != "published":
            raise ApiError("This event is not available for registration")

        # 3. Check that the event has not started
        cursor.execute("SELECT NOW() AS server_now")
        current_time = cursor.fetchone()["server_now"]

        if event["event_date"] <= current_time:
            raise ApiError("Registration is closed for this event")

        # 4. Check if the student is already registered
        cursor.execute(
            """
            SELECT registration_id
            FROM registrations
            WHERE event_id = %s
              AND user_id = %s
              AND status = 'confirmed'
            """,
            (event_id, user_id)
        )

        if cursor.fetchone():
            raise ApiError("You are already registered for this event")

        # 5. Check event capacity
        if event["capacity"] is not None:
            cursor.execute(
                """
                SELECT COUNT(*) AS total
                FROM registrations
                WHERE event_id = %s
                  AND status = 'confirmed'
                """,
                (event_id,)
            )

            registered = cursor.fetchone()["total"]

            if registered >= event["capacity"]:
                raise ApiError("This event is full")

        # 6. Generate a unique ticket code
        ticket_code = secrets.token_urlsafe(12)

        # 7. Save the registration
        cursor.execute(
            """
            INSERT INTO registrations
                (event_id, user_id, ticket_code, status)
            VALUES (%s, %s, %s, 'confirmed')
            """,
            (event_id, user_id, ticket_code)
        )

        # 8. Return registration details
        return {
            "registration_id": cursor.lastrowid,
            "ticket_code": ticket_code,
            "event_id": event_id,
            "status": "confirmed"
        }
