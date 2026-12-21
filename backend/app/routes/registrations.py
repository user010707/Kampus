from flask import Blueprint, g, jsonify, request

from app.services.registrations import register_for_event
from app.utils.auth import role_required
from app.utils.errors import ApiError

registrations_bp = Blueprint("registrations", __name__)


@registrations_bp.post("/registrations")
@role_required("student")
def create_registration():
    data = request.get_json(silent=True) or {}

    event_id = data.get("event_id")

    if not isinstance(event_id, int) or isinstance(event_id, bool) or event_id <= 0:
        raise ApiError("A valid event_id is required")

    result = register_for_event(
        g.current_user["user_id"],
        event_id
    )

    return jsonify({
        "message": "Successfully registered for the event",
        "registration": result
    }), 201