from flask import Flask, jsonify, request
from datetime import datetime
from flask_cors import CORS

app = Flask(__name__)
CORS(app)

items = []

@app.route('/', methods=['GET'])
def home():
    return jsonify({
        'message': 'Hello from Flask + Docker Compose!',
        'timestamp': datetime.now().isoformat(),
        'endpoints': {
            '/': 'GET - Welcome message',
            '/health': 'GET - Health check',
            '/items': 'GET - List all items, POST - Add new item',
            '/items/<id>': 'GET - Get item by id, DELETE - Delete item'
        }
    })

@app.route('/health', methods=['GET'])
def health():
    return jsonify({'status': 'healthy', 'timestamp': datetime.now().isoformat()})

@app.route('/items', methods=['GET'])
def get_items():
    return jsonify(items)

@app.route('/items', methods=['POST'])
def add_item():
    data = request.get_json()
    item = {
        'id': len(items) + 1,
        'name': data.get('name'),
        'created_at': datetime.now().isoformat()
    }
    items.append(item)
    return jsonify(item), 201

@app.route('/items/<int:item_id>', methods=['GET'])
def get_item(item_id):
    item = next((i for i in items if i['id'] == item_id), None)
    if item:
        return jsonify(item)
    return jsonify({'error': 'Item not found'}), 404

@app.route('/items/<int:item_id>', methods=['DELETE'])
def delete_item(item_id):
    global items
    items = [i for i in items if i['id'] != item_id]
    return jsonify({'message': 'Item deleted'})

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000, debug=False)