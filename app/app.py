from flask import Flask, request, jsonify
from datetime import datetime, timezone

app = Flask(__name__)


@app.route("/")
def time_service():
    visitor_ip = request.headers.get("X-Forwarded-For", request.remote_addr)
    if visitor_ip and "," in visitor_ip:
        visitor_ip = visitor_ip.split(",")[0].strip()

    return jsonify({
        "timestamp": datetime.now(timezone.utc).isoformat(),
        "ip": visitor_ip,
    })


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8080)
