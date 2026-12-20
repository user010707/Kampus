from flask import Flask, jsonify
from flask_cors import CORS


def create_app():
    app = Flask(__name__)
    CORS(app)

    from app.utils.errors import register_error_handlers
    register_error_handlers(app)

    @app.route("/")
    def home():
        return jsonify({
            "message": "Welcome to Kampus Backend!",
            "status": "running"
        })

    from app.routes.health import health_bp
    app.register_blueprint(health_bp, url_prefix="/api")

    # Member 1: authentication
    from app.routes.auth import auth_bp
    app.register_blueprint(auth_bp, url_prefix="/api")

    return app
