from flask import jsonify
from werkzeug.exceptions import HTTPException


class ApiError(Exception):
    """Raise this anywhere to answer with {"error": message} and a status code.

        raise ApiError("Event not found", 404)
    """

    def __init__(self, message, status=400):
        super().__init__(message)
        self.message = message
        self.status = status


def register_error_handlers(app):
    @app.errorhandler(ApiError)
    def handle_api_error(error):
        return jsonify({"error": error.message}), error.status

    # Flask's own errors (unknown URL, wrong method, crash) are HTML by default.
    @app.errorhandler(HTTPException)
    def handle_http_error(error):
        return jsonify({"error": error.description}), error.code
