CREATE DATABASE retail_sales_db;
USE retail_sales_db;

CREATE TABLE customers (
customer_id INT PRIMARY KEY AUTO_INCREMENT,
first_name VARCHAR(255),
last_name VARCHAR(255),
email VARCHAR(255),
city VARCHAR(255),
created_at DATE
);

CREATE TABLE products (
product_id INT PRIMARY KEY AUTO_INCREMENT,
product_name VARCHAR(255),
category VARCHAR(255),
price DECIMAL(10,2)
);

CREATE TABLE orders (
order_id INT PRIMARY KEY AUTO_INCREMENT,
customer_id INT,
order_date DATE,
FOREIGN KEY (customer_id)
REFERENCES customers(customer_id)
);

CREATE TABLE order_items (
item_id INT PRIMARY KEY AUTO_INCREMENT,
order_id INT,
product_id INT,
quantity INT,
unit_price DECIMAL(10,2),
FOREIGN KEY (order_id)
REFERENCES orders(order_id),
FOREIGN KEY (product_id)
REFERENCES products(product_id)
);

CREATE TABLE payments (
payment_id INT PRIMARY KEY AUTO_INCREMENT,
order_id INT UNIQUE,
amount DECIMAL(10,2),
payment_date DATE,
payment_method VARCHAR(255),
FOREIGN KEY (order_id)
REFERENCES orders(order_id)
);

INSERT INTO customers(first_name, last_name, email, city, created_at) VALUES
('Arun', 'Kumar', 'arun@gmail.com', 'Chennai', '2026-01-10'),
('Priya', 'Sharma', 'priya@gmail.com', 'Coimbatore', '2026-01-15'),
('Rahul', 'Raj', 'rahul@gmail.com', 'Chennai', '2026-02-05'),
('Divya', 'Suresh', 'divya@gmail.com', 'Madurai', '2026-02-12'),
('Karthik', 'Ravi', 'karthik@gmail.com', 'Coimbatore', '2026-03-01'),
('Meena', 'Devi', 'meena@gmail.com', 'Madurai', '2026-03-10'),
('Vijay', 'Kumar', 'vijay@gmail.com', 'Chennai', '2026-04-05'),
('Sneha', 'Raj', 'sneha@gmail.com', 'Salem', '2026-04-15');
SELECT * FROM customers;

INSERT INTO products(product_name, category, price) VALUES
('Laptop', 'Electronics', 55000.00),
('Mobile Phone', 'Electronics', 25000.00),
('Headphones', 'Electronics', 2000.00),
('Office Chair', 'Furniture', 8000.00),
('Study Table', 'Furniture', 12000.00),
('Water Bottle', 'Accessories', 500.00),
('Backpack', 'Accessories', 1500.00),
('Smart Watch', 'Electronics', 5000.00);
SELECT * FROM products;

INSERT INTO orders(customer_id, order_date) VALUES(1, '2026-01-05'),(1, '2026-01-15'),(1, '2026-02-10'),(1, '2026-03-12'),(2, '2026-01-20'),(2, '2026-02-18'),
(3, '2026-02-05'),(3, '2026-03-08'),(4, '2026-03-15'),(4, '2026-04-10'),(5, '2026-04-05'),(6, '2026-04-15'),(7, '2026-05-10');

INSERT INTO order_items(order_id, product_id, quantity, unit_price)VALUES
(1, 1, 1, 55000),(1, 3, 2, 2000),
(2, 2, 1, 25000),(2, 6, 2, 500),
(3, 1, 1, 55000),(3, 4, 1, 8000),
(4, 2, 2, 25000),(4, 8, 1, 5000),
(5, 3, 3, 2000),(5, 7, 1, 1500),
(6, 4, 2, 8000),(6, 5, 1, 12000),
(7, 1, 1, 55000),(7, 2, 1, 25000),
(8, 6, 3, 500),(8, 7, 2, 1500),
(9, 5, 1, 12000),(9, 8, 1, 5000),
(10, 2, 1, 25000),(10, 3, 2, 2000),
(11, 1, 1, 55000),(11, 4, 1, 8000),
(12, 7, 2, 1500),(12, 6, 2, 500),
(13, 8, 2, 5000),(13, 3, 1, 2000);
SELECT * FROM order_items;

INSERT INTO payments(order_id, amount, payment_date, payment_method) VALUES
(1, 59000, '2026-01-05', 'UPI'),
(2, 26000, '2026-01-15', 'Card'),
(3, 63000, '2026-02-10', 'Cash'),
(5, 7500, '2026-01-20', 'UPI'),
(6, 28000, '2026-02-18', 'Card'),
(7, 80000, '2026-02-05', 'UPI'),
(8, 4500, '2026-03-08', 'Cash'),
(9, 17000, '2026-03-15', 'Card'),
(11, 63000, '2026-04-05', 'UPI'),
(13, 12000, '2026-05-10', 'Cash');

-- TASK 1:

-- 1:TOP 5 PRODUCTS BY REVENUE
SELECT
p.product_name,
SUM(oi.quantity * oi.unit_price) AS total_revenue
FROM products p
JOIN order_items oi
ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_revenue DESC
LIMIT 5;

-- 2: MONTH-WISE SALES
SELECT
DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
SUM(oi.quantity * oi.unit_price) AS total_sales
FROM orders o
JOIN order_items oi
ON o.order_id = oi.order_id
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY sales_month;

-- 3: CUSTOMERS WITH MORE THAN 3 ORDERS
SELECT
c.customer_id,
c.first_name,
COUNT(o.order_id) AS total_orders
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.first_name
HAVING COUNT(o.order_id) > 3;

-- 4: AVERAGE BASKET VALUE PER CITY
SELECT
c.city,
ROUND(AVG(ot.order_total), 2) AS average_basket_value
FROM customers c
LEFT JOIN orders o
ON c.customer_id = o.customer_id
LEFT JOIN (
SELECT
	order_id,
	SUM(quantity * unit_price) AS order_total
    FROM order_items
    GROUP BY order_id
) ot
ON o.order_id = ot.order_id
GROUP BY c.city;

-- 5: ORDERS WITHOUT PAYMENT
SELECT
o.order_id,
o.customer_id,
o.order_date
FROM orders o
LEFT JOIN payments p
ON o.order_id = p.order_id
WHERE p.payment_id IS NULL;

-- 6: CUSTOMERS WITH NO ORDERS
SELECT
c.customer_id,
CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
c.city
FROM customers c
LEFT JOIN orders o
ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;

-- 7: PRODUCT CATEGORY REVENUE SHARE
SELECT
p.category,
SUM(oi.quantity * oi.unit_price) AS category_revenue,
ROUND(
	SUM(oi.quantity * oi.unit_price) * 100 /
	(SELECT SUM(quantity * unit_price) FROM order_items),
	2
    ) AS revenue_percentage
FROM products p
JOIN order_items oi
ON p.product_id = oi.product_id
GROUP BY p.category;

-- 8: DAY WITH HIGHEST SALES
SELECT
o.order_date,
SUM(oi.quantity * oi.unit_price) AS total_sales
FROM orders o
JOIN order_items oi
ON o.order_id = oi.order_id
GROUP BY o.order_date
ORDER BY total_sales DESC
LIMIT 1;

-- TASK 2: 
SELECT
c.customer_id,
UPPER(c.first_name) AS customer_name,
CONCAT(c.first_name, ' ', c.last_name) AS full_name,
DATEDIFF(CURDATE(), c.created_at) AS days_since_registration,
DATE_FORMAT(o.order_date, '%d-%m-%Y') AS formatted_order_date,
ROUND(oi.quantity * oi.unit_price, 2) AS item_total
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
JOIN order_items oi
ON o.order_id = oi.order_id;

-- TASK 3: 
SELECT
COUNT(*) AS total_orders,
COUNT(p.amount) AS paid_orders,
SUM(p.amount) AS total_payment,
AVG(p.amount) AS average_payment
FROM orders o
LEFT JOIN payments p
ON o.order_id = p.order_id;

-- TASK 4: WHERE VS HAVING
SELECT
c.first_name,
COUNT(o.order_id) AS total_orders
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
WHERE o.order_date >= '2026-01-01'
GROUP BY c.customer_id, c.first_name
HAVING COUNT(o.order_id) > 3;

