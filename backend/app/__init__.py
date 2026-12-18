from flask import Flask, jsonify
from flask_cors import CORS


def create_app():
    app = Flask(__name__)
    CORS(app)

    @app.route("/")
    def home():
        return jsonify({
            "message": "Welcome to Kampus Backend!",
            "status": "running"
        })

    from app.routes.health import health_bp
    app.register_blueprint(health_bp, url_prefix="/api")

    return app