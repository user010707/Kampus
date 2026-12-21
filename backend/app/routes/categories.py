"""Categories (Member 3), endpoint 21. Written as in Docs/API.md section 11."""
from flask import Blueprint, jsonify

from app.database import query
from app.utils.auth import login_required

categories_bp = Blueprint("categories", __name__)


@categories_bp.get("/categories")
@login_required
def list_categories():
    rows = query("SELECT category_id, name FROM categories ORDER BY category_id")
    return jsonify(rows)
