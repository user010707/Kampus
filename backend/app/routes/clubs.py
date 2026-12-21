"""Clubs (Member 2), endpoints 12 to 16."""
from flask import Blueprint, g, jsonify, request

from app.database import execute, query
from app.utils.auth import login_required, require_own_club, role_required
from app.utils.categories import get_category_id
from app.utils.errors import ApiError
from app.utils.validation import contains, get_body, get_email, get_text

clubs_bp = Blueprint("clubs", __name__)

# The %s is the logged-in user's id.
CLUB_SELECT = """
    SELECT c.club_id, c.name, c.category_id, cat.name AS category, c.description,
           c.contact_email, c.social_link, c.founded_year, c.approval_status,
           (SELECT COUNT(*) FROM club_followers f
            WHERE f.club_id = c.club_id) AS member_count,
           (SELECT COUNT(*) FROM events e
            WHERE e.club_id = c.club_id AND e.status = 'published') AS event_count,
           EXISTS (SELECT 1 FROM club_followers f
                   WHERE f.club_id = c.club_id AND f.user_id = %s) AS is_following
    FROM clubs c
    LEFT JOIN categories cat ON cat.category_id = c.category_id
"""


def club_to_json(row):
    club = dict(row)
    club.pop("approval_status")
    club["is_following"] = bool(club["is_following"])
    return club


def get_visible_club(club_id):
    """Return the club row. Clubs that are not approved exist only for their rep."""
    club = query(
        f"{CLUB_SELECT} WHERE c.club_id = %s",
        (g.current_user["user_id"], club_id),
        one=True,
    )
    if club is None or (
        club["approval_status"] != "approved" and g.current_user["club_id"] != club_id
    ):
        raise ApiError("Club not found", 404)
    return club


@clubs_bp.get("/clubs")
@login_required
def list_clubs():
    user_id = g.current_user["user_id"]
    conditions = ["c.approval_status = 'approved'"]
    params = [user_id]

    search = request.args.get("search", "").strip()
    if search:
        conditions.append("c.name LIKE %s")
        params.append(contains(search))
    category = request.args.get("category")
    if category:
        conditions.append("cat.name = %s")
        params.append(category)
    if request.args.get("following") == "true":
        conditions.append(
            "c.club_id IN (SELECT club_id FROM club_followers WHERE user_id = %s)"
        )
        params.append(user_id)

    rows = query(f"{CLUB_SELECT} WHERE {' AND '.join(conditions)} ORDER BY c.name", params)
    return jsonify([club_to_json(row) for row in rows])


@clubs_bp.get("/clubs/<int:club_id>")
@login_required
def get_club(club_id):
    return jsonify(club_to_json(get_visible_club(club_id)))


@clubs_bp.put("/clubs/<int:club_id>")
@role_required("club_representative")
def update_club(club_id):
    require_own_club(club_id)
    data = get_body()

    # Column name -> new value, only for the fields that were sent.
    changes = {}
    if "name" in data:
        changes["name"] = get_text(data, "name", "Club name", required=True, max_length=100)
    if "category" in data:
        changes["category_id"] = get_category_id(data)
    if "description" in data:
        changes["description"] = get_text(data, "description", "Description", max_length=10000)
    if "contact_email" in data:
        changes["contact_email"] = get_email(
            data, "contact_email", "Contact email", required=False
        )
    if "social_link" in data:
        changes["social_link"] = get_text(data, "social_link", "Social link", max_length=150)

    if changes:
        # The column names come from the lines above, never from the user.
        assignments = ", ".join(f"{column} = %s" for column in changes)
        execute(
            f"UPDATE clubs SET {assignments} WHERE club_id = %s",
            (*changes.values(), club_id),
        )
    return jsonify(club_to_json(get_visible_club(club_id)))


def follow_response(club_id):
    club = get_visible_club(club_id)
    return jsonify({
        "is_following": bool(club["is_following"]),
        "member_count": club["member_count"],
    })


@clubs_bp.post("/clubs/<int:club_id>/follow")
@login_required
def follow_club(club_id):
    get_visible_club(club_id)
    # The second half makes following twice do nothing.
    execute(
        """
        INSERT INTO club_followers (user_id, club_id) VALUES (%s, %s)
        ON DUPLICATE KEY UPDATE club_id = club_id
        """,
        (g.current_user["user_id"], club_id),
    )
    return follow_response(club_id)


@clubs_bp.delete("/clubs/<int:club_id>/follow")
@login_required
def unfollow_club(club_id):
    get_visible_club(club_id)
    execute(
        "DELETE FROM club_followers WHERE user_id = %s AND club_id = %s",
        (g.current_user["user_id"], club_id),
    )
    return follow_response(club_id)
