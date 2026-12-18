from flask import Blueprint, jsonify
from app.database import query

health_bp = Blueprint("health", __name__)


@health_bp.get("/health")
def health():
    try:
        query("SELECT 1")
        return jsonify({"status": "ok", "database": "connected"})
    except Exception:
        return jsonify({"status": "error", "database": "unreachable"}), 500