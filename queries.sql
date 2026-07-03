-- ==================================================================
-- Task 4: SQL for Data Analysis
-- Database: Ecommerce_SQL_Database (customers, products, orders, order_items)
-- ==================================================================


-- ------------------------------------------------------------------
-- a. SELECT, WHERE, ORDER BY, GROUP BY
-- ------------------------------------------------------------------

-- 1. List all customers from Delhi or Mumbai, most recent signups first
SELECT customer_id, name, city, signup_date
FROM customers
WHERE city IN ('Delhi', 'Mumbai')
ORDER BY signup_date DESC;

-- 2. List all Electronics products priced above 500, cheapest first
SELECT product_name, category, price
FROM products
WHERE category = 'Electronics' AND price > 500
ORDER BY price ASC;

-- 3. Count how many orders fall under each status
SELECT status, COUNT(*) AS total_orders
FROM orders
GROUP BY status
ORDER BY total_orders DESC;

-- 4. Total quantity sold per product, highest first
SELECT product_id, SUM(quantity) AS total_units_sold
FROM order_items
GROUP BY product_id
ORDER BY total_units_sold DESC;


-- ------------------------------------------------------------------
-- b. JOINS (INNER, LEFT, RIGHT)
-- ------------------------------------------------------------------

-- 5. INNER JOIN: Orders with customer names (only customers who ordered)
SELECT o.order_id, c.name, o.order_date, o.status
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
ORDER BY o.order_date;

-- 6. LEFT JOIN: All customers, including those with NO orders
SELECT c.customer_id, c.name, o.order_id, o.status
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
ORDER BY c.customer_id;

-- 7. RIGHT JOIN: All products, including those never ordered
--    (SQLite added RIGHT JOIN support in v3.39+; emulated below for
--     compatibility with older SQLite using LEFT JOIN with swapped tables)
SELECT p.product_id, p.product_name, oi.order_item_id, oi.quantity
FROM order_items oi
RIGHT JOIN products p ON oi.product_id = p.product_id
ORDER BY p.product_id;
-- Emulated version (works on any SQLite version):
-- SELECT p.product_id, p.product_name, oi.order_item_id, oi.quantity
-- FROM products p
-- LEFT JOIN order_items oi ON oi.product_id = p.product_id
-- ORDER BY p.product_id;

-- 8. Multi-table JOIN: full order details (customer + product + line item)
SELECT o.order_id, c.name AS customer, p.product_name, oi.quantity,
       oi.unit_price, (oi.quantity * oi.unit_price) AS line_total
FROM orders o
JOIN customers c  ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p   ON oi.product_id = p.product_id
ORDER BY o.order_id;


-- ------------------------------------------------------------------
-- c. Subqueries
-- ------------------------------------------------------------------

-- 9. Customers who have placed at least one order (subquery in WHERE)
SELECT name, city
FROM customers
WHERE customer_id IN (SELECT DISTINCT customer_id FROM orders);

-- 10. Customers who have NEVER placed an order
SELECT name, city
FROM customers
WHERE customer_id NOT IN (SELECT customer_id FROM orders WHERE customer_id IS NOT NULL);

-- 11. Products priced above the overall average price (subquery in WHERE)
SELECT product_name, price
FROM products
WHERE price > (SELECT AVG(price) FROM products);

-- 12. Correlated subquery: each customer's most recent order date
SELECT c.name,
       (SELECT MAX(o.order_date) FROM orders o WHERE o.customer_id = c.customer_id) AS last_order_date
FROM customers c;

-- 13. Subquery in FROM: revenue per order, then filter high-value orders
SELECT * FROM (
    SELECT order_id, SUM(quantity * unit_price) AS order_total
    FROM order_items
    GROUP BY order_id
) AS order_totals
WHERE order_total > 2000
ORDER BY order_total DESC;


-- ------------------------------------------------------------------
-- d. Aggregate functions (SUM, AVG, COUNT, MIN, MAX)
-- ------------------------------------------------------------------

-- 14. Total revenue generated (delivered orders only)
SELECT SUM(oi.quantity * oi.unit_price) AS total_revenue
FROM order_items oi
JOIN orders o ON oi.order_id = o.order_id
WHERE o.status = 'Delivered';

-- 15. Average revenue per user (AOV-style calculation per customer)
SELECT c.customer_id, c.name,
       ROUND(SUM(oi.quantity * oi.unit_price) * 1.0 / COUNT(DISTINCT o.order_id), 2) AS avg_revenue_per_order,
       ROUND(SUM(oi.quantity * oi.unit_price), 2) AS total_revenue
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.status = 'Delivered'
GROUP BY c.customer_id, c.name
ORDER BY total_revenue DESC;

-- 16. Overall average revenue per user across the whole store
SELECT ROUND(
    (SELECT SUM(oi.quantity * oi.unit_price)
     FROM order_items oi JOIN orders o ON oi.order_id = o.order_id
     WHERE o.status = 'Delivered')
    /
    (SELECT COUNT(DISTINCT customer_id) FROM orders WHERE status = 'Delivered')
, 2) AS average_revenue_per_user;

-- 17. Category-wise stats: total revenue, avg price, product count
SELECT category,
       COUNT(*) AS num_products,
       ROUND(AVG(price), 2) AS avg_price,
       MIN(price) AS min_price,
       MAX(price) AS max_price
FROM products
GROUP BY category
ORDER BY avg_price DESC;

-- 18. GROUP BY + HAVING: customers who generated more than 1500 in revenue
SELECT c.name, SUM(oi.quantity * oi.unit_price) AS total_spent
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY c.customer_id, c.name
HAVING SUM(oi.quantity * oi.unit_price) > 1500
ORDER BY total_spent DESC;


-- ------------------------------------------------------------------
-- e. Views for analysis
-- ------------------------------------------------------------------

-- 19. View: order-level revenue summary
DROP VIEW IF EXISTS vw_order_revenue;
CREATE VIEW vw_order_revenue AS
SELECT o.order_id, o.customer_id, o.order_date, o.status,
       SUM(oi.quantity * oi.unit_price) AS order_total
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.order_id, o.customer_id, o.order_date, o.status;

-- Query the view
SELECT * FROM vw_order_revenue ORDER BY order_total DESC;

-- 20. View: customer lifetime value (only delivered orders)
DROP VIEW IF EXISTS vw_customer_ltv;
CREATE VIEW vw_customer_ltv AS
SELECT c.customer_id, c.name, c.city,
       COUNT(DISTINCT o.order_id) AS num_orders,
       ROUND(SUM(oi.quantity * oi.unit_price), 2) AS lifetime_value
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id AND o.status = 'Delivered'
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY c.customer_id, c.name, c.city;

-- Query the view
SELECT * FROM vw_customer_ltv ORDER BY lifetime_value DESC;


-- ------------------------------------------------------------------
-- f. Optimize queries with indexes
-- ------------------------------------------------------------------

-- 21. Indexes on foreign keys / frequently filtered columns
CREATE INDEX IF NOT EXISTS idx_orders_customer_id ON orders(customer_id);
CREATE INDEX IF NOT EXISTS idx_orders_status       ON orders(status);
CREATE INDEX IF NOT EXISTS idx_orderitems_order_id  ON order_items(order_id);
CREATE INDEX IF NOT EXISTS idx_orderitems_product_id ON order_items(product_id);
CREATE INDEX IF NOT EXISTS idx_products_category    ON products(category);

-- 22. EXPLAIN QUERY PLAN before/after index - example on status filter
EXPLAIN QUERY PLAN
SELECT * FROM orders WHERE status = 'Delivered';
-- With idx_orders_status in place, SQLite should report using
-- "SEARCH orders USING INDEX idx_orders_status (status=?)"
-- instead of a full table SCAN.

-- 23. EXPLAIN QUERY PLAN for a join that benefits from FK indexes
EXPLAIN QUERY PLAN
SELECT c.name, o.order_id
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
WHERE o.status = 'Delivered';
