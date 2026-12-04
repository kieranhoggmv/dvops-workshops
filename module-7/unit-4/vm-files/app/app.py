import json
import logging
import os
import psycopg2
from flask import Flask, request, jsonify
from psycopg2.extras import RealDictCursor

# Configure structured application logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s [%(levelname)s] [%(name)s] %(message)s'
)
logger = logging.getLogger("settlement-api")

app = Flask(__name__)

# Load runtime environment variables
PORT = int(os.getenv("PORT", "5000"))
NODE_ROLE = os.getenv("NODE_ROLE", "primary")
DB_HOST = os.getenv("DB_HOST", "dr-postgres-db")
DB_NAME = os.getenv("DB_NAME", "appdb")
DB_USER = os.getenv("DB_USER", "postgres")
DB_PASSWORD = os.getenv("DB_PASSWORD", "postgrespassword")
DB_PORT = int(os.getenv("DB_PORT", "5432"))


def get_db_connection():
    """Establish a direct PostgreSQL database connection with strict timeouts."""
    return psycopg2.connect(
        host=DB_HOST,
        database=DB_NAME,
        user=DB_USER,
        password=DB_PASSWORD,
        port=DB_PORT,
        connect_timeout=2
    )


@app.route("/", methods=["GET"])
def index():
    """
    Primary ingress route.
    Returns HTTP 200 when database is healthy.
    """
    try:
        conn = get_db_connection()
        with conn.cursor() as cur:
            cur.execute("SELECT COUNT(*) FROM transactions;")
            tx_count = cur.fetchone()[0]
        conn.close()

        return jsonify({
            "service": "payment-clearing-engine",
            "status": "operational",
            "node_role": NODE_ROLE,
            "listening_port": PORT,
            "verified_transactions": tx_count
        }), 200

    except Exception as err:
        logger.error(f"Ingress route database failure on node [{NODE_ROLE}]: {err}")
        return jsonify({
            "service": "payment-clearing-engine",
            "status": "degraded",
            "node_role": NODE_ROLE,
            "error": "Database connectivity failed",
            "details": str(err)
        }), 500


@app.route("/healthz", methods=["GET"])
def healthz():
    """
    Automated health check probe queried by nginx and smoke test scripts.
    Validates PostgreSQL connection and schema accessibility.
    """
    try:
        conn = get_db_connection()
        with conn.cursor() as cur:
            cur.execute("SELECT 1;")
            cur.execute("SELECT count(*) FROM transactions;")
            tx_count = cur.fetchone()[0]
        conn.close()

        return jsonify({
            "status": "healthy",
            "database": "connected",
            "node_role": NODE_ROLE,
            "port": PORT,
            "records_available": tx_count
        }), 200

    except Exception as err:
        logger.warning(f"Health probe check failed on node [{NODE_ROLE}]: {err}")
        return jsonify({
            "status": "unhealthy",
            "database": "disconnected",
            "node_role": NODE_ROLE,
            "port": PORT,
            "error": str(err)
        }), 500


@app.route("/api/synthetic-test", methods=["POST"])
def synthetic_test():
    """
    Post-recovery smoke test endpoint.
    Verifies that the restored system accepts write payloads and commits transactions.
    """
    payload = request.get_json(silent=True) or {}
    test_id = payload.get("test_id", "probe-default")
    action = payload.get("action", "unspecified")

    try:
        conn = get_db_connection()
        with conn.cursor() as cur:
            # Insert synthetic audit record to verify database write capability
            cur.execute(
                "INSERT INTO audit_logs (action, details) VALUES (%s, %s);",
                (f"SYNTHETIC_PROBE:{action}", f"Verification test_id={test_id}")
            )
            conn.commit()
        conn.close()

        logger.info(f"Synthetic transaction [{test_id}] successfully committed to database.")
        return jsonify({
            "status": "acknowledged",
            "test_id": test_id,
            "node_role": NODE_ROLE,
            "write_verified": True
        }), 200

    except Exception as err:
        logger.error(f"Synthetic write test failed on node [{NODE_ROLE}]: {err}")
        return jsonify({
            "status": "failed",
            "test_id": test_id,
            "node_role": NODE_ROLE,
            "write_verified": False,
            "error": str(err)
        }), 500


if __name__ == "__main__":
    logger.info(f"Starting settlement service on port {PORT} with role [{NODE_ROLE}]")
    app.run(host="0.0.0.0", port=PORT, debug=False)
