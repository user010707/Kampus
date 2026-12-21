import os

from flask import request, send_from_directory

from app import create_app

app = create_app()

WEB = os.path.join(os.path.dirname(os.path.abspath(__file__)), "web")


@app.before_request
def serve_flutter():
    name = request.path.lstrip("/") or "index.html"
    if request.method == "GET" and os.path.isfile(os.path.join(WEB, name)):
        return send_from_directory(WEB, name)


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=True)