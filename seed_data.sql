-- ======================================================
-- Ecommerce_SQL_Database - Sample Data
-- ======================================================

INSERT INTO customers (name, email, city, signup_date) VALUES
('Aarav Sharma',   'aarav.sharma@mail.com',   'Delhi',      '2024-01-15'),
('Priya Verma',    'priya.verma@mail.com',    'Mumbai',     '2024-02-10'),
('Rohan Gupta',    'rohan.gupta@mail.com',    'Bengaluru',  '2024-02-20'),
('Sneha Iyer',     'sneha.iyer@mail.com',     'Chennai',    '2024-03-05'),
('Karan Mehta',    'karan.mehta@mail.com',    'Delhi',      '2024-03-18'),
('Ananya Singh',   'ananya.singh@mail.com',   'Pune',       '2024-04-02'),
('Vikram Rao',     NULL,                      'Hyderabad',  '2024-04-25'),
('Neha Kapoor',    'neha.kapoor@mail.com',    'Mumbai',     '2024-05-11');

INSERT INTO products (product_name, category, price) VALUES
('Wireless Mouse',        'Electronics', 599.00),
('Mechanical Keyboard',   'Electronics', 2499.00),
('USB-C Cable',           'Electronics', 199.00),
('Running Shoes',         'Footwear',    2999.00),
('Casual Sneakers',       'Footwear',    1899.00),
('Cotton T-Shirt',        'Apparel',     499.00),
('Denim Jeans',           'Apparel',     1299.00),
('Coffee Mug',            'Home',        249.00),
('Study Desk Lamp',       'Home',        899.00),
('Bluetooth Speaker',     'Electronics', 1599.00);

INSERT INTO orders (customer_id, order_date, status) VALUES
(1, '2024-05-01', 'Delivered'),
(1, '2024-06-12', 'Delivered'),
(2, '2024-05-15', 'Delivered'),
(3, '2024-05-20', 'Cancelled'),
(4, '2024-06-01', 'Delivered'),
(5, '2024-06-05', 'Pending'),
(2, '2024-06-18', 'Delivered'),
(6, '2024-06-20', 'Delivered'),
(7, '2024-06-22', 'Delivered'),
(1, '2024-06-25', 'Delivered'),
(8, '2024-06-28', 'Cancelled');
-- Note: customer with no orders is left out intentionally to test LEFT/RIGHT JOIN

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
(1, 1, 1, 599.00),
(1, 3, 2, 199.00),
(2, 2, 1, 2499.00),
(3, 4, 1, 2999.00),
(4, 5, 1, 1899.00),
(5, 6, 3, 499.00),
(5, 8, 2, 249.00),
(6, 9, 1, 899.00),
(7, 10, 1, 1599.00),
(7, 3, 1, 199.00),
(8, 7, 1, 1299.00),
(9, 1, 2, 599.00),
(10, 2, 1, 2499.00),
(10, 4, 1, 2999.00),
(11, 6, 1, 499.00);
