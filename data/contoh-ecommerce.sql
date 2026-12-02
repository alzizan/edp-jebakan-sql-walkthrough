-- Contoh data e-commerce untuk walkthrough "Jebakan SQL" (PostgreSQL).
-- Masalah kualitas data di bawah SENGAJA ada, supaya jebakannya bisa dilihat:
--   - customers.email: 2 NULL
--   - products.sku: 1 duplikat ("SKU-004")
--   - orders.status: 1 nilai di luar daftar ("unknown_status")
--   - orders: 1 baris refund bernilai negatif berstatus 'completed'
-- Pakai: psql -d <database> -f contoh-ecommerce.sql

CREATE TABLE customers (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255),
    country VARCHAR(100),
    signup_date DATE NOT NULL
);

CREATE TABLE products (
    id SERIAL PRIMARY KEY,
    sku VARCHAR(50) NOT NULL,
    name VARCHAR(255) NOT NULL,
    category VARCHAR(100),
    price NUMERIC(10, 2) NOT NULL
);

CREATE TABLE orders (
    id SERIAL PRIMARY KEY,
    customer_id INTEGER REFERENCES customers(id),
    product_id INTEGER REFERENCES products(id),
    order_date DATE NOT NULL,
    status VARCHAR(20) NOT NULL,
    quantity INTEGER NOT NULL,
    total_amount NUMERIC(10, 2) NOT NULL
);

INSERT INTO customers (name, email, country, signup_date) VALUES
    ('Amelia Putri', 'amelia@example.com', 'Indonesia', '2024-01-15'),
    ('Budi Santoso', 'budi@example.com', 'Indonesia', '2024-02-20'),
    ('Chandra Wijaya', NULL, 'Indonesia', '2024-03-05'),
    ('Diana Lestari', 'diana@example.com', 'Malaysia', '2024-03-10'),
    ('Eko Prasetyo', NULL, 'Indonesia', '2024-04-01'),
    ('Fitri Handayani', 'fitri@example.com', 'Singapore', '2024-04-15'),
    ('Gilang Ramadhan', 'gilang@example.com', 'Indonesia', '2024-05-01'),
    ('Hana Yuliana', 'hana@example.com', 'Indonesia', '2024-05-20'),
    ('Indra Kusuma', 'indra@example.com', 'Indonesia', '2024-06-01'),
    ('Joko Widodo Jr', 'joko@example.com', 'Indonesia', '2024-06-15');

INSERT INTO products (sku, name, category, price) VALUES
    ('SKU-001', 'Wireless Mouse', 'Electronics', 15.99),
    ('SKU-002', 'Mechanical Keyboard', 'Electronics', 89.99),
    ('SKU-003', 'USB-C Hub', 'Electronics', 24.50),
    ('SKU-004', 'Office Chair', 'Furniture', 149.00),
    ('SKU-004', 'Standing Desk', 'Furniture', 299.00),
    ('SKU-005', 'Notebook Set', 'Stationery', 6.75),
    ('SKU-006', 'Desk Lamp', 'Furniture', 34.90);

INSERT INTO orders (customer_id, product_id, order_date, status, quantity, total_amount) VALUES
    (1, 1, '2024-02-01', 'completed', 2, 31.98),
    (2, 2, '2024-02-25', 'completed', 1, 89.99),
    (3, 3, '2024-03-10', 'pending', 1, 24.50),
    (4, 4, '2024-03-15', 'completed', 1, 149.00),
    (5, 1, '2024-04-05', 'cancelled', 1, 15.99),
    (6, 5, '2024-04-20', 'shipped', 1, 299.00),
    (7, 6, '2024-05-05', 'completed', 3, 20.25),
    (8, 7, '2024-05-25', 'unknown_status', 1, 34.90),
    (9, 2, '2024-06-05', 'completed', -1, -89.99),
    (10, 3, '2024-06-20', 'pending', 1, 24.50);

-- Riwayat order tambahan (beberapa order per pelanggan).
INSERT INTO orders (customer_id, product_id, order_date, status, quantity, total_amount) VALUES
    (1, 1, '2024-07-02', 'completed', 2, 45.00),
    (1, 6, '2024-07-20', 'completed', 3, 52.50),
    (1, 1, '2024-08-05', 'completed', 2, 38.00),
    (1, 7, '2024-08-22', 'shipped', 1, 61.00),
    (1, 1, '2024-09-10', 'completed', 3, 44.90),
    (2, 2, '2024-06-30', 'completed', 1, 89.99),
    (2, 4, '2024-07-28', 'completed', 1, 120.00),
    (2, 2, '2024-08-25', 'completed', 1, 95.50),
    (2, 4, '2024-09-15', 'shipped', 1, 110.00),
    (3, 3, '2024-05-10', 'completed', 1, 24.50),
    (3, 6, '2024-07-12', 'completed', 2, 30.00),
    (3, 3, '2024-09-05', 'completed', 1, 27.50),
    (4, 4, '2024-05-20', 'completed', 1, 150.00),
    (4, 4, '2024-07-18', 'completed', 1, 145.00),
    (4, 5, '2024-09-12', 'completed', 4, 1250.00),
    (5, 1, '2024-04-25', 'completed', 1, 15.99),
    (5, 1, '2024-06-10', 'completed', 1, 18.50),
    (6, 5, '2024-05-15', 'completed', 1, 299.00),
    (9, 2, '2024-07-01', 'completed', 1, 89.99),
    (9, 2, '2024-08-30', 'completed', 1, 92.00),
    (10, 3, '2024-07-05', 'completed', 1, 24.50),
    (10, 6, '2024-07-25', 'completed', 2, 30.00),
    (10, 3, '2024-08-15', 'completed', 1, 26.00),
    (10, 6, '2024-09-08', 'completed', 2, 28.50);
