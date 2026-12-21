from flask import Blueprint, g, jsonify, request

from app.services.my_events import get_my_events
from app.utils.auth import role_required
from app.utils.errors import ApiError

my_events_bp = Blueprint("my_events", __name__)


@my_events_bp.get("/my-events")
@role_required("student")
def list_my_events():
    when = request.args.get("when", "upcoming").strip().lower()

    if when not in ("upcoming", "past"):
        raise ApiError("when must be 'upcoming' or 'past'")

    result = get_my_events(g.current_user["user_id"], when)

    return jsonify(result)