CREATE DATABASE telecom_billing_db;
USE telecom_billing_db;

CREATE TABLE subscribers (
subscriber_id INT PRIMARY KEY AUTO_INCREMENT,
subscriber_name VARCHAR(100),
phone_number VARCHAR(15),
circle VARCHAR(50),
plan_id INT
);

CREATE TABLE plans (
plan_id INT PRIMARY KEY AUTO_INCREMENT,
plan_name VARCHAR(100),
monthly_price DECIMAL(10,2),
data_limit DECIMAL(10,2)
);

CREATE TABLE call_records (
record_id INT PRIMARY KEY AUTO_INCREMENT,
subscriber_id INT,
call_minutes INT,
data_used DECIMAL(10,2),
usage_date DATE,
FOREIGN KEY (subscriber_id)
REFERENCES subscribers(subscriber_id)
);

CREATE TABLE invoices (
invoice_id INT PRIMARY KEY AUTO_INCREMENT,
subscriber_id INT,
invoice_number VARCHAR(30),
invoice_date DATE,
due_date DATE,
amount DECIMAL(10,2),
payment_status VARCHAR(20),
FOREIGN KEY (subscriber_id)
REFERENCES subscribers(subscriber_id)
);

INSERT INTO plans(plan_name, monthly_price, data_limit) VALUES
('Basic', 199, 2),
('Standard', 399, 5),
('Premium', 599, 10),
('Unlimited', 999, 20);

INSERT INTO subscribers(subscriber_name, phone_number, circle, plan_id) VALUES
('Arun', '9876543210', 'Chennai', 1),
('Priya', '9876543211', 'Coimbatore', 2),
('Rahul', '9876543212', 'Chennai', 3),
('Divya', '9876543213', 'Madurai', 1),
('Karthik', '9876543214', 'Coimbatore', 4),
('Meena', '9876543215', 'Chennai', 2),
('Vijay', '9876543216', 'Salem', 3),
('Sneha', '9876543217', 'Madurai', 1);

INSERT INTO call_records(subscriber_id, call_minutes, data_used, usage_date)VALUES
(1, 120, 1.5, '2026-10-05'),
(1, 100, 1.0, '2026-11-05'),
(2, 200, 3.0, '2026-10-10'),
(2, 150, 3.0, '2026-11-10'),
(3, 300, 6.0, '2026-10-15'),
(3, 250, 5.0, '2026-11-15'),
(4, 80, 1.0, '2026-10-20'),
(4, 90, 1.5, '2026-11-20'),
(5, 400, 8.0, '2026-10-25'),
(5, 350, 7.0, '2026-11-25'),
(6, 180, 2.0, '2026-11-12'),
(7, 280, 5.0, '2026-11-18'),
(7, 220, 6.0, '2026-11-28');

INSERT INTO invoices(subscriber_id, invoice_number, invoice_date,due_date, amount, payment_status)VALUES
(1, 'INV1001', '2026-10-01', '2026-10-15', 199, 'Paid'),
(2, 'INV1002', '2026-10-01', '2026-10-15', 399, 'Paid'),
(3, 'INV1003', '2026-10-01', '2026-10-15', 599, 'Unpaid'),
(4, 'INV1004', '2026-11-01', '2026-11-15', 199, 'Unpaid'),
(5, 'INV1005', '2026-11-01', '2026-11-15', 999, 'Paid'),
(6, 'INV1006', '2026-11-01', '2026-11-15', 399, 'Paid'),
(7, 'INV1007', '2026-11-01', '2026-11-15', 599, 'Unpaid'),
(8, 'INV1008', '2026-11-01', '2026-11-15', 199, 'Paid');

-- 1: TOTAL CALL MINUTES PER PLAN
SELECT
p.plan_name,
SUM(c.call_minutes) AS total_minutes
FROM plans p
JOIN subscribers s
ON p.plan_id = s.plan_id
JOIN call_records c
ON s.subscriber_id = c.subscriber_id
GROUP BY p.plan_name;

-- 2: SUBSCRIBERS EXCEEDING DATA LIMIT
SELECT
s.subscriber_name,
p.plan_name,
p.data_limit,
SUM(c.data_used) AS total_data_used
FROM subscribers s
JOIN plans p
ON s.plan_id = p.plan_id
JOIN call_records c
ON s.subscriber_id = c.subscriber_id
GROUP BY
s.subscriber_id,
s.subscriber_name,
p.plan_name,
p.data_limit
HAVING SUM(c.data_used) > p.data_limit;

-- 3: MONTH-WISE REVENUE
SELECT
DATE_FORMAT(invoice_date, '%Y-%m') AS invoice_month,
SUM(amount) AS total_revenue
FROM invoices
GROUP BY DATE_FORMAT(invoice_date, '%Y-%m')
ORDER BY invoice_month;

-- 4: OVERDUE INVOICES
SELECT
invoice_number,
subscriber_id,
due_date,
amount,
payment_status
FROM invoices
WHERE payment_status = 'Unpaid'
AND DATEDIFF(CURDATE(), due_date) > 15;

-- 5: SUBSCRIBERS WITH NO USAGE
SELECT
s.subscriber_id,
s.subscriber_name
FROM subscribers s
LEFT JOIN call_records c
ON s.subscriber_id = c.subscriber_id
WHERE c.record_id IS NULL;

-- 6: ARPU BY CIRCLE
SELECT
s.circle,
ROUND(
	SUM(i.amount) / COUNT(DISTINCT s.subscriber_id), 2
    ) AS arpu
FROM subscribers s
JOIN invoices i
ON s.subscriber_id = i.subscriber_id
GROUP BY s.circle;

-- 7: PLAN POPULARITY
SELECT
p.plan_name,
COUNT(s.subscriber_id) AS total_subscribers
FROM plans p
LEFT JOIN subscribers s
ON p.plan_id = s.plan_id
GROUP BY p.plan_name
ORDER BY total_subscribers DESC;

--  8: TOP 10 DATA CONSUMERS
SELECT
s.subscriber_name,
SUM(c.data_used) AS total_data_used
FROM subscribers s
JOIN call_records c
ON s.subscriber_id = c.subscriber_id
GROUP BY s.subscriber_id, s.subscriber_name
ORDER BY total_data_used DESC
LIMIT 10;

-- TASK 2:
--  STRING AND DATE FUNCTIONS
SELECT
CONCAT('TEL-', SUBSTRING(invoice_number, 4)) AS formatted_invoice,
DATE_FORMAT(invoice_date, '%d-%m-%Y') AS invoice_date,
DATEDIFF(due_date, CURDATE()) AS days_remaining,
CASE
	WHEN payment_status = 'Paid' THEN 'Completed'
	WHEN due_date < CURDATE() THEN 'Overdue'
	ELSE 'Pending'
END AS due_status
FROM invoices;

-- TASK 3A: NULL BEHAVIOUR
SELECT
s.subscriber_name,
SUM(c.data_used) AS total_data,
AVG(c.data_used) AS average_data
FROM subscribers s
LEFT JOIN call_records c
ON s.subscriber_id = c.subscriber_id
GROUP BY s.subscriber_id, s.subscriber_name;

-- TASK 3B: FIX NULL USING IFNULL
SELECT
s.subscriber_name,
IFNULL(SUM(c.data_used), 0) AS total_data,
IFNULL(AVG(c.data_used), 0) AS average_data
FROM subscribers s
LEFT JOIN call_records c
ON s.subscriber_id = c.subscriber_id
GROUP BY s.subscriber_id, s.subscriber_name;

-- TASK 4: REVENUE PER PLAN AND CIRCLE
SELECT
p.plan_name,
s.circle,
SUM(i.amount) AS total_revenue
FROM subscribers s
JOIN plans p
ON s.plan_id = p.plan_id
JOIN invoices i
ON s.subscriber_id = i.subscriber_id
GROUP BY p.plan_name, s.circle
ORDER BY p.plan_name;






