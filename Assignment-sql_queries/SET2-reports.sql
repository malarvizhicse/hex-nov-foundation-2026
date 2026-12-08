CREATE DATABASE insurance_policy_db;
USE insurance_policy_db;

CREATE TABLE customers (
customer_id INT PRIMARY KEY AUTO_INCREMENT,
customer_name VARCHAR(255),
email VARCHAR(255),
city VARCHAR(255),
date_of_birth DATE
);

CREATE TABLE products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(255),
    description VARCHAR(255)
);

CREATE TABLE agents (
agent_id INT PRIMARY KEY AUTO_INCREMENT,
agent_name VARCHAR(255),
city VARCHAR(255)
);

CREATE TABLE policies (
policy_id INT PRIMARY KEY AUTO_INCREMENT,
policy_number VARCHAR(30),
customer_id INT,
product_id INT,
agent_id INT,
start_date DATE,
end_date DATE,
status VARCHAR(20),
FOREIGN KEY (customer_id)
REFERENCES customers(customer_id),
FOREIGN KEY (product_id)
REFERENCES products(product_id),
FOREIGN KEY (agent_id)
REFERENCES agents(agent_id)
);

CREATE TABLE premiums (
premium_id INT PRIMARY KEY AUTO_INCREMENT,
policy_id INT,
premium_amount DECIMAL(10,2),
payment_date DATE,
payment_status VARCHAR(255),
FOREIGN KEY (policy_id)
REFERENCES policies(policy_id)
);

CREATE TABLE claims (
claim_id INT PRIMARY KEY AUTO_INCREMENT,
policy_id INT,
claim_amount DECIMAL(10,2),
claim_date DATE,
claim_status VARCHAR(255),
FOREIGN KEY (policy_id)
REFERENCES policies(policy_id)
);

INSERT INTO customers(customer_name, email, city, date_of_birth) VALUES
('Arun Kumar', 'arun@gmail.com', 'Chennai', '1985-05-10'),
('Priya Sharma', 'priya@gmail.com', 'Coimbatore', '1995-08-15'),
('Rahul Raj', 'rahul@gmail.com', 'Madurai', '2002-03-20'),
('Divya Suresh', 'divya@gmail.com', 'Chennai', '1978-11-12'),
('Karthik Ravi', 'karthik@gmail.com', 'Salem', '1990-06-25'),
('Meena Devi', 'meena@gmail.com', 'Coimbatore', '2005-02-14'),
('Vijay Kumar', 'vijay@gmail.com', 'Madurai', '1965-09-18'),
('Sneha Raj', 'sneha@gmail.com', 'Salem', '1988-12-01');

INSERT INTO products(product_name, description) VALUES
('Health Insurance', 'Medical expense coverage'),
('Life Insurance', 'Financial protection for family'),
('Vehicle Insurance', 'Vehicle damage and accident coverage');

INSERT INTO agents(agent_name, city) VALUES
('Ramesh', 'Chennai'),
('Priya', 'Coimbatore'),
('Kumar', 'Madurai'),
('Divya', 'Salem'),
('Suresh', 'Chennai');

INSERT INTO policies(policy_number, customer_id, product_id, agent_id,
 start_date, end_date, status) VALUES
('POL1001', 1, 1, 1, '2026-07-10',
 DATE_ADD(CURDATE(), INTERVAL 10 DAY), 'Active'),
('POL1002', 1, 2, 1, '2026-08-15',
 DATE_ADD(CURDATE(), INTERVAL 100 DAY), 'Active'),
('POL1003', 2, 1, 2, '2026-09-01',
 DATE_ADD(CURDATE(), INTERVAL 5 DAY), 'Active'),
('POL1004', 3, 2, 2, '2026-09-20',
 DATE_ADD(CURDATE(), INTERVAL 200 DAY), 'Active'),
('POL1005', 4, 3, 3, '2026-10-05',
 DATE_ADD(CURDATE(), INTERVAL 15 DAY), 'Active'),
('POL1006', 5, 1, 3, '2026-10-18',
 DATE_ADD(CURDATE(), INTERVAL 355 DAY), 'Active'),
('POL1007', 6, 3, 4, '2026-11-03',
 DATE_ADD(CURDATE(), INTERVAL 360 DAY), 'Active'),
('POL1008', 2, 2, 4, '2026-11-20',
 DATE_ADD(CURDATE(), INTERVAL 345 DAY), 'Active'),
('POL1009', 7, 1, 5, '2026-06-01',
 DATE_SUB(CURDATE(), INTERVAL 5 DAY), 'Expired'),
('POL1010', 8, 3, 5, '2026-12-01',
 DATE_ADD(CURDATE(), INTERVAL 363 DAY), 'Active');

INSERT INTO premiums(policy_id, premium_amount, payment_date, payment_status) VALUES
(1, 10000, '2026-07-10', 'Paid'),
(2, 20000, '2026-08-15', 'Paid'),
(3, 12000, '2026-09-01', 'Paid'),
(4, 15000, '2026-09-20', 'Paid'),
(5, 8000, '2026-10-05', 'Paid'),
(6, 10000, '2026-10-18', 'Paid'),
(7, 9000, '2026-11-03', 'Paid'),
(8, 14000, '2026-11-20', 'Paid'),
(9, 11000, '2026-06-01', 'Paid'),
(10, 7000, '2026-12-01', 'Paid');

INSERT INTO claims(policy_id, claim_amount, claim_date, claim_status) VALUES
(1, 7000, '2026-08-01', 'Approved'),
(2, 5000, '2026-09-10', 'Approved'),
(3, 8000, '2026-10-01', 'Approved'),
(5, 6000, '2026-11-01', 'Approved'),
(6, 2000, '2026-11-15', 'Approved'),
(8, 10000, '2026-11-25', 'Pending'),
(9, 9000, '2026-07-01', 'Approved');

-- TASK 1: 
-- 1.POLICIES EXPIRING IN NEXT 30 DAYS
SELECT
policy_number,
start_date,
end_date,
status
FROM policies
WHERE end_date BETWEEN CURDATE()
AND DATE_ADD(CURDATE(), INTERVAL 30 DAY);

-- 2: PREMIUM PER PRODUCT
SELECT
pr.product_name,
SUM(pm.premium_amount) AS total_premium
FROM products pr
JOIN policies p
ON pr.product_id = p.product_id
JOIN premiums pm
ON p.policy_id = pm.policy_id
GROUP BY pr.product_id, pr.product_name
ORDER BY total_premium DESC;

-- 3: CUSTOMERS WITH MORE THAN ONE ACTIVE POLICY
SELECT
c.customer_name,
COUNT(p.policy_id) AS active_policy_count
FROM customers c
JOIN policies p
ON c.customer_id = p.customer_id
WHERE p.status = 'Active'
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(p.policy_id) > 1;

-- 4.CLAIM RATIO PER PRODUCT
SELECT
pr.product_name,
SUM(DISTINCT pm.premium_amount) AS total_premium,
SUM(DISTINCT cl.claim_amount) AS total_claims,
ROUND(
	SUM(DISTINCT cl.claim_amount) * 100 /
	SUM(DISTINCT pm.premium_amount), 2
    ) AS claim_ratio
FROM products pr
JOIN policies p
ON pr.product_id = p.product_id
JOIN premiums pm
ON p.policy_id = pm.policy_id
JOIN claims cl
ON p.policy_id = cl.policy_id
GROUP BY pr.product_id, pr.product_name;

-- 5: POLICIES WITHOUT CLAIMS
SELECT
p.policy_number,
p.status,
pr.product_name
FROM policies p
LEFT JOIN claims cl
ON p.policy_id = cl.policy_id
JOIN products pr
ON p.product_id = pr.product_id
WHERE cl.claim_id IS NULL;

-- 6: AVERAGE PREMIUM BY AGE BAND
SELECT
b.age_band,
ROUND(AVG(pm.premium_amount), 2) AS average_premium
FROM (
SELECT '18-30' AS age_band, 18 AS min_age, 30 AS max_age
UNION ALL
SELECT '31-45', 31, 45
UNION ALL
SELECT '46-60', 46, 60
UNION ALL
SELECT '61+', 61, 120
) b
CROSS JOIN customers c
LEFT JOIN policies p
ON c.customer_id = p.customer_id
AND TIMESTAMPDIFF(YEAR, c.date_of_birth, CURDATE())
BETWEEN b.min_age AND b.max_age
LEFT JOIN premiums pm
ON p.policy_id = pm.policy_id
GROUP BY b.age_band, b.min_age
ORDER BY b.min_age;

-- 7: MONTHLY NEW POLICIES
SELECT
DATE_FORMAT(start_date, '%Y-%m') AS policy_month,
COUNT(policy_id) AS total_new_policies
FROM policies
GROUP BY DATE_FORMAT(start_date, '%Y-%m')
ORDER BY policy_month;

-- 8: TOP 5 AGENTS BY PREMIUM
SELECT
a.agent_name,
SUM(pm.premium_amount) AS total_premium
FROM agents a
JOIN policies p
ON a.agent_id = p.agent_id
JOIN premiums pm
ON p.policy_id = pm.policy_id
GROUP BY a.agent_id, a.agent_name
ORDER BY total_premium DESC
LIMIT 5;

-- TASK 2:
SELECT
policy_number,
DATE_ADD(start_date, INTERVAL 1 YEAR) AS renewal_date,
DATEDIFF(end_date, CURDATE()) AS days_remaining,
CASE
	WHEN TIMESTAMPDIFF(YEAR, c.date_of_birth, CURDATE()) <= 30
		THEN 'Young'
	WHEN TIMESTAMPDIFF(YEAR, c.date_of_birth, CURDATE()) <= 45
		THEN 'Middle Age'
ELSE 'Senior'
END AS age_band,
CONCAT('POL-', SUBSTRING(policy_number, 4)) AS masked_policy
FROM policies p
JOIN customers c
ON p.customer_id = c.customer_id;

-- TASK 3: CLAIM RATIO ABOVE 60%
SELECT
pr.product_name,
SUM(cl.claim_amount) AS total_claims,
SUM(pm.premium_amount) AS total_premium,
ROUND(
	SUM(cl.claim_amount) * 100 /
	SUM(pm.premium_amount), 2
    ) AS claim_ratio
FROM products pr
JOIN policies p
ON pr.product_id = p.product_id
JOIN premiums pm
ON p.policy_id = pm.policy_id
LEFT JOIN claims cl
ON p.policy_id = cl.policy_id
GROUP BY pr.product_id, pr.product_name
HAVING claim_ratio > 60;

-- Task 4
-- INNER JOIN
SELECT
c.customer_name,
p.policy_number
FROM customers c
INNER JOIN policies p
ON c.customer_id = p.customer_id;

-- LEFT JOIN
SELECT
p.policy_number,
cl.claim_id
FROM policies p
LEFT JOIN claims cl
ON p.policy_id = cl.policy_id
WHERE cl.claim_id IS NULL;

-- CROSS JOIN
SELECT
pr.product_name,
a.agent_name
FROM products pr
CROSS JOIN agents a;


