import os
from flask import Flask, jsonify

app = Flask(__name__)

@app.route('/')
def index():
    return jsonify({
        'service': 'checkout-service',
        'version': 'v1.1.0',
        'environment': os.getenv('ENVIRONMENT', 'development'),
        'status': 'Operational'
    })

@app.route('/health')
def health():
    # Endpoint used by the deployment pipeline to verify application health
    return 'OK', 200

if __name__ == '__main__':
    port = int(os.getenv('PORT', 8000))
    app.run(host='0.0.0.0', port=port)