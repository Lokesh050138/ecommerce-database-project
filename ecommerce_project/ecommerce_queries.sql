-- E-Commerce Database Management System: queries, reports and transactions
-- Run after importing the exported ecommerce_db script.
USE ecommerce_db;

-- ===== Business reports =====
-- 1. Customer order history
SELECT c.id, c.first_name, c.last_name, o.order_id, o.order_date, o.status, o.total_amount
FROM customers c
INNER JOIN orders o ON c.id = o.customer_id
ORDER BY c.id, o.order_date;

-- 2. Product-wise sales
SELECT p.product_name, SUM(oi.quantity) AS total_sold, SUM(oi.quantity * oi.unit_price) AS revenue
FROM products p
INNER JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_sold DESC;

-- 3. Total revenue (payments received)
SELECT SUM(amount) AS total_revenue FROM payments;

-- 4. Category-wise product sales
SELECT cat.category_name, SUM(oi.quantity) AS units_sold, SUM(oi.quantity * oi.unit_price) AS revenue
FROM categories cat
INNER JOIN products p ON cat.category_id = p.category_id
INNER JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY cat.category_id, cat.category_name
ORDER BY revenue DESC;

-- 5. Top 3 selling products
SELECT p.product_name, SUM(oi.quantity) AS total_sold
FROM products p
INNER JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_sold DESC
LIMIT 3;

-- 6. Customers with no orders
SELECT c.id, c.first_name, c.last_name, c.email
FROM customers c
LEFT JOIN orders o ON c.id = o.customer_id
WHERE o.order_id IS NULL;

-- 7. Orders with payment details
SELECT o.order_id, o.status, o.total_amount, p.payment_method, p.payment_date, p.amount
FROM orders o
LEFT JOIN payments p ON o.order_id = p.order_id
ORDER BY o.order_id;

-- ===== HAVING and subqueries =====
-- Customers who spent more than 1000
SELECT c.first_name, COUNT(o.order_id) AS total_orders, SUM(o.total_amount) AS total_spent
FROM customers c
INNER JOIN orders o ON c.id = o.customer_id
GROUP BY c.id, c.first_name
HAVING SUM(o.total_amount) > 1000
ORDER BY total_spent DESC;

-- Products priced above the average price
SELECT product_name, price
FROM products
WHERE price > (SELECT AVG(price) FROM products)
ORDER BY price DESC;

-- ===== Update and aggregates =====
UPDATE products SET price = 2200.00 WHERE product_name = 'Headphones';
SELECT product_name, price FROM products WHERE product_name = 'Headphones';

SELECT COUNT(*) AS total_products, AVG(price) AS avg_price, MIN(price) AS cheapest, MAX(price) AS costliest
FROM products;

-- ===== Transactions =====
-- COMMIT example. Already run once on ecommerce_db: running it again adds another order.
START TRANSACTION;
INSERT INTO orders (customer_id, status, total_amount) VALUES (4, 'Delivered', 400.00);
INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES (LAST_INSERT_ID(), 5, 1, 400.00);
INSERT INTO payments (order_id, payment_method, amount) VALUES ((SELECT MAX(order_id) FROM orders), 'UPI', 400.00);
COMMIT;

-- ROLLBACK example: the deleted payment is restored
START TRANSACTION;
DELETE FROM payments WHERE order_id = 1;
ROLLBACK;
SELECT COUNT(*) AS total_payments FROM payments;

-- ===== Indexes (already included in the exported script) =====
-- CREATE INDEX idx_orders_customer ON orders(customer_id);
-- CREATE INDEX idx_orders_status ON orders(status);
-- CREATE INDEX idx_products_name ON products(product_name);
-- CREATE INDEX idx_payments_order ON payments(order_id);
