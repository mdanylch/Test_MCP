"""
Hello World app for AWS App Runner.
Minimal Flask app with a single endpoint; no secrets, no credentials.
"""
import os
import logging
from flask import Flask, jsonify

# Configure structured logging (UTC timestamps in production)
logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s [%(levelname)s] %(message)s",
)
logger = logging.getLogger(__name__)

app = Flask(__name__)


@app.route("/")
def hello():
    """Root endpoint - returns a simple greeting."""
    return jsonify({"message": "Hello, World!", "status": "ok"})


@app.route("/health")
def health():
    """Health check for App Runner and load balancers."""
    return jsonify({"status": "healthy"}), 200


if __name__ == "__main__":
    port = int(os.environ.get("PORT", 8080))
    logger.info("Starting Hello World app on port %s", port)
    app.run(host="0.0.0.0", port=port)
