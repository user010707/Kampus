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

    # Health routes
    from app.routes.health import health_bp
    app.register_blueprint(health_bp, url_prefix="/api")

    # Clubs
    from app.routes.clubs import clubs_bp
    app.register_blueprint(clubs_bp, url_prefix="/api")

    # Authentication and profile routes
    # Managing events
    from app.routes.events import events_bp
    app.register_blueprint(events_bp, url_prefix="/api")

    # Categories, for the category dropdowns and chips
    from app.routes.categories import categories_bp
    app.register_blueprint(categories_bp, url_prefix="/api")

    # Discovery: browsing events (so far only by club)
    from app.routes.discovery import discovery_bp
    app.register_blueprint(discovery_bp, url_prefix="/api")

    # Member 5: check-in, attendance and the club dashboard
    from app.routes.check_in import check_in_bp
    from app.routes.dashboard import dashboard_bp
    app.register_blueprint(check_in_bp, url_prefix="/api")
    app.register_blueprint(dashboard_bp, url_prefix="/api")

    # Member 1: authentication, profile and settings
    from app.routes.auth import auth_bp
    from app.routes.profile import profile_bp

    app.register_blueprint(auth_bp, url_prefix="/api")
    app.register_blueprint(profile_bp, url_prefix="/api")

    # My Events routes
    from app.routes.my_events import my_events_bp
    app.register_blueprint(my_events_bp, url_prefix="/api")

    # Registration routes
    from app.routes.registrations import registrations_bp
    app.register_blueprint(registrations_bp, url_prefix="/api")

    return app