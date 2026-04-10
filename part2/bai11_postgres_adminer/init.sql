-- Tạo bảng users
CREATE TABLE IF NOT EXISTS users (
    id SERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    full_name VARCHAR(100),
    age INTEGER,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tạo bảng products
CREATE TABLE IF NOT EXISTS products (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    stock INTEGER DEFAULT 0,
    category VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tạo bảng orders
CREATE TABLE IF NOT EXISTS orders (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id),
    product_id INTEGER REFERENCES products(id),
    quantity INTEGER NOT NULL,
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) DEFAULT 'pending'
);

-- Chèn dữ liệu mẫu
INSERT INTO users (username, email, full_name, age) VALUES
    ('john_doe', 'john@example.com', 'John Doe', 28),
    ('jane_smith', 'jane@example.com', 'Jane Smith', 32),
    ('bob_wilson', 'bob@example.com', 'Bob Wilson', 25),
    ('alice_brown', 'alice@example.com', 'Alice Brown', 35),
    ('charlie_davis', 'charlie@example.com', 'Charlie Davis', 29);

INSERT INTO products (name, price, stock, category) VALUES
    ('Laptop Pro', 1299.99, 10, 'Electronics'),
    ('Wireless Mouse', 29.99, 50, 'Accessories'),
    ('Mechanical Keyboard', 89.99, 30, 'Accessories'),
    ('4K Monitor', 399.99, 15, 'Electronics'),
    ('USB-C Hub', 49.99, 40, 'Accessories'),
    ('External SSD', 159.99, 20, 'Storage');

INSERT INTO orders (user_id, product_id, quantity, status) VALUES
    (1, 1, 1, 'completed'),
    (2, 3, 2, 'pending'),
    (3, 2, 1, 'completed'),
    (1, 4, 1, 'shipped'),
    (4, 5, 3, 'pending');

-- Tạo view cho thống kê
CREATE VIEW order_summary AS
SELECT 
    o.id as order_id,
    u.username,
    p.name as product_name,
    o.quantity,
    p.price,
    (o.quantity * p.price) as total_amount,
    o.status,
    o.order_date
FROM orders o
JOIN users u ON o.user_id = u.id
JOIN products p ON o.product_id = p.id;

-- Tạo function
CREATE OR REPLACE FUNCTION get_user_orders(user_id_param INTEGER)
RETURNS TABLE(
    order_id INTEGER,
    product_name VARCHAR,
    quantity INTEGER,
    total_amount NUMERIC,
    status VARCHAR
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        o.id,
        p.name,
        o.quantity,
        (o.quantity * p.price),
        o.status
    FROM orders o
    JOIN products p ON o.product_id = p.id
    WHERE o.user_id = user_id_param;
END;
$$ LANGUAGE plpgsql;

-- Tạo trigger để tự động cập nhật stock
CREATE OR REPLACE FUNCTION update_stock()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE products
    SET stock = stock - NEW.quantity
    WHERE id = NEW.product_id;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_stock_trigger
AFTER INSERT ON orders
FOR EACH ROW
EXECUTE FUNCTION update_stock();