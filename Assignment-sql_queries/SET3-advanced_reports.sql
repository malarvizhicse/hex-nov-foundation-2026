CREATE DATABASE retail_db;
USE retail_db;
CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(50),
    category VARCHAR(50)
);
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(50)
);
CREATE TABLE stores (
    store_id INT PRIMARY KEY,
    store_name VARCHAR(50),
    region VARCHAR(50)
);
CREATE TABLE employees (
    employee_id INT PRIMARY KEY,
    employee_name VARCHAR(50),
    manager_id INT,
    store_id INT,
    FOREIGN KEY (store_id) REFERENCES stores(store_id)
);
CREATE TABLE sales (
    sale_id INT PRIMARY KEY,
    product_id INT,
    customer_id INT,
    store_id INT,
    employee_id INT,
    sale_date DATE,
    quantity INT,
    sale_amount DECIMAL(10,2),
    FOREIGN KEY (product_id) REFERENCES products(product_id),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (store_id) REFERENCES stores(store_id),
    FOREIGN KEY (employee_id) REFERENCES employees(employee_id)
);
CREATE TABLE returns (
    return_id INT PRIMARY KEY,
    sale_id INT,
    return_date DATE,
    return_quantity INT,
    refund_amount DECIMAL(10,2),
    FOREIGN KEY (sale_id) REFERENCES sales(sale_id)
);
INSERT INTO products VALUES
(1, 'Laptop', 'Electronics'),
(2, 'Phone', 'Electronics'),
(3, 'Chair', 'Furniture'),
(4, 'Table', 'Furniture'),
(5, 'Headphones', 'Electronics'),
(6, 'Keyboard', 'Electronics');
INSERT INTO customers VALUES
(1, 'Arun'),
(2, 'Priya'),
(3, 'Kumar'),
(4, 'Divya'),
(5, 'Ravi');
INSERT INTO stores VALUES
(1, 'Chennai Store', 'South'),
(2, 'Coimbatore Store', 'South'),
(3, 'Madurai Store', 'South'),
(4, 'Delhi Store', 'North');
INSERT INTO employees VALUES
(1, 'Ramesh', NULL, 1),
(2, 'Suresh', 1, 1),
(3, 'Karthik', 1, 2),
(4, 'Mani', 3, 2),
(5, 'Priya', NULL, 3),
(6, 'Vijay', 5, 3);
INSERT INTO sales VALUES
(101, 1, 1, 1, 2, '2026-01-01', 10, 10000),
(102, 2, 2, 1, 2, '2026-01-02', 10, 5000),
(103, 3, 1, 2, 3, '2026-01-03', 10, 4000),
(104, 4, 3, 2, 4, '2026-01-04', 10, 6000),
(105, 5, 4, 3, 6, '2026-01-05', 10, 2000),
(106, 1, 5, 3, 6, '2026-01-06', 10, 10000),
(107, 2, 3, 4, 5, '2026-01-07', 10, 5000),
(108, 6, 4, 4, 5, '2026-01-08', 10, 3000),
(109, 3, 2, 1, 2, '2026-01-09', 10, 4000),
(110, 5, 5, 2, 4, '2026-01-10', 10, 2000);
INSERT INTO returns VALUES
(1, 101, '2026-01-05', 2, 2000),
(2, 102, '2026-01-06', 1, 500),
(3, 103, '2026-01-07', 3, 1200),
(4, 104, '2026-01-08', 1, 600),
(5, 105, '2026-01-09', 2, 400),
(6, 106, '2026-01-10', 1, 1000),
(7, 107, '2026-01-11', 2, 1000),
(8, 108, '2026-01-12', 1, 300),
(9, 109, '2026-01-13', 1, 400);

-- Task 1
-- Query 1: Find products with a return rate above 10%
SELECT p.product_name,
       SUM(s.quantity) AS total_sold,
       SUM(r.return_quantity) AS total_returned,
       SUM(r.return_quantity) * 100.0 / SUM(s.quantity)
           AS return_rate
FROM products p
INNER JOIN sales s
ON p.product_id = s.product_id
INNER JOIN returns r
ON s.sale_id = r.sale_id
GROUP BY p.product_id, p.product_name
HAVING return_rate > 10;

-- Query 2: Find customers who have returns but no refunds
SELECT DISTINCT c.customer_name
FROM customers c
INNER JOIN sales s
ON c.customer_id = s.customer_id
INNER JOIN returns r
ON s.sale_id = r.sale_id
WHERE r.refund_amount = 0;

-- Query 3: Find the store with the highest refund value
SELECT st.store_name,
       SUM(r.refund_amount) AS total_refund
FROM stores st
INNER JOIN sales s
ON st.store_id = s.store_id
INNER JOIN returns r
ON s.sale_id = r.sale_id
GROUP BY st.store_id, st.store_name
ORDER BY total_refund DESC
LIMIT 1;
-- Query 4: Display employees and their managers
SELECT e.employee_name AS employee,
       m.employee_name AS manager
FROM employees e
LEFT JOIN employees m
ON e.manager_id = m.employee_id;
-- Query 5: Find all products with their total sales
SELECT p.product_name,
       SUM(s.sale_amount) AS total_sales
FROM products p
INNER JOIN sales s
ON p.product_id = s.product_id
GROUP BY p.product_id, p.product_name;

-- Query 6: Find customers who have returned products
SELECT DISTINCT c.customer_name
FROM customers c
INNER JOIN sales s
ON c.customer_id = s.customer_id
INNER JOIN returns r
ON s.sale_id = r.sale_id;

-- Query 7: Find products that have never been returned
SELECT p.product_name
FROM products p
LEFT JOIN sales s
ON p.product_id = s.product_id
LEFT JOIN returns r
ON s.sale_id = r.sale_id
WHERE r.return_id IS NULL;

-- Query 8: Find total refund value for each store
SELECT st.store_name,
       SUM(r.refund_amount) AS total_refund
FROM stores st
INNER JOIN sales s
ON st.store_id = s.store_id
INNER JOIN returns r
ON s.sale_id = r.sale_id
GROUP BY st.store_id, st.store_name;

-- Query 9: Find customers with their returned products
SELECT c.customer_name,
       p.product_name,
       r.refund_amount
FROM customers c
INNER JOIN sales s
ON c.customer_id = s.customer_id
INNER JOIN products p
ON s.product_id = p.product_id
INNER JOIN returns r
ON s.sale_id = r.sale_id;

-- Query 10: Find sales that have no returns
SELECT s.sale_id, p.product_name
FROM sales s
INNER JOIN products p
ON s.product_id = p.product_id
LEFT JOIN returns r
ON s.sale_id = r.sale_id
WHERE r.return_id IS NULL;

-- Task 2: Demonstrate the NULL pitfall with NOT IN
-- The incorrect query
SELECT product_name
FROM products
WHERE product_id NOT IN (
    SELECT product_id
    FROM sales
);
SELECT 1
WHERE 1 NOT IN (2, NULL);
-- 2: Correct query using NOT EXISTS
SELECT p.product_name
FROM products p
WHERE NOT EXISTS (
    SELECT 1
    FROM sales s
    WHERE s.product_id = p.product_id
);
SELECT 1
WHERE 1 NOT IN (2, NULL);

SELECT 1
WHERE NOT EXISTS (
    SELECT 1
    FROM (SELECT 2 AS value UNION SELECT NULL) t
    WHERE t.value = 1
);

-- Task 3: Use ANY and ALL to compare refunds within a region
-- Query 1: Store refund greater than ANY other store's refund
SELECT store_name, total_refund
FROM (
    SELECT st.store_id,
           st.store_name,
           st.region,
           COALESCE(SUM(r.refund_amount), 0) AS total_refund
    FROM stores st
    LEFT JOIN sales s
    ON st.store_id = s.store_id
    LEFT JOIN returns r
    ON s.sale_id = r.sale_id
    GROUP BY st.store_id, st.store_name, st.region
) AS store_refunds
WHERE total_refund > ANY (
    SELECT COALESCE(SUM(r2.refund_amount), 0)
    FROM stores st2
    LEFT JOIN sales s2
    ON st2.store_id = s2.store_id
    LEFT JOIN returns r2
    ON s2.sale_id = r2.sale_id
    WHERE st2.region = store_refunds.region
    AND st2.store_id <> store_refunds.store_id
    GROUP BY st2.store_id
);

-- Query 2: Store refund greater than ALL other stores' refunds
SELECT store_name, total_refund
FROM (
    SELECT st.store_id,
           st.store_name,
           st.region,
           COALESCE(SUM(r.refund_amount), 0) AS total_refund
    FROM stores st
    LEFT JOIN sales s
    ON st.store_id = s.store_id
    LEFT JOIN returns r
    ON s.sale_id = r.sale_id
    GROUP BY st.store_id, st.store_name, st.region
) AS store_refunds
WHERE total_refund > ALL (
    SELECT COALESCE(SUM(r2.refund_amount), 0)
    FROM stores st2
    LEFT JOIN sales s2
    ON st2.store_id = s2.store_id
    LEFT JOIN returns r2
    ON s2.sale_id = r2.sale_id
    WHERE st2.region = store_refunds.region
    AND st2.store_id <> store_refunds.store_id
    GROUP BY st2.store_id
);

-- Task 4: Write two nested subqueries and include execution results
-- Nested Query 1: Find products whose total refund is greater than the average refund
SELECT p.product_name,
       SUM(r.refund_amount) AS total_refund
FROM products p
INNER JOIN sales s
ON p.product_id = s.product_id
INNER JOIN returns r
ON s.sale_id = r.sale_id
GROUP BY p.product_id, p.product_name
HAVING SUM(r.refund_amount) > (
    SELECT AVG(refund_amount)
    FROM returns
);

-- Nested Query 2: Find customers whose total refund is greater than the average customer refund
SELECT c.customer_name,
       SUM(r.refund_amount) AS total_refund
FROM customers c
INNER JOIN sales s
ON c.customer_id = s.customer_id
INNER JOIN returns r
ON s.sale_id = r.sale_id
GROUP BY c.customer_id, c.customer_name
HAVING SUM(r.refund_amount) > (
    SELECT AVG(customer_refund)
    FROM (
        SELECT SUM(r2.refund_amount) AS customer_refund
        FROM sales s2
        INNER JOIN returns r2
        ON s2.sale_id = r2.sale_id
        GROUP BY s2.customer_id
    ) AS customer_totals
);

















