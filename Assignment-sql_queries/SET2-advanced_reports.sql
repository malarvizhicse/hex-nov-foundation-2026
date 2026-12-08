CREATE DATABASE bank_loan_db;
USE bank_loan_db;
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(50)
);
CREATE TABLE branches (
    branch_id INT PRIMARY KEY,
    branch_name VARCHAR(50),
    location VARCHAR(50)
);
CREATE TABLE loans (
    loan_id INT PRIMARY KEY,
    customer_id INT,
    branch_id INT,
    loan_amount DECIMAL(10,2),
    installments_due INT,
    installments_paid INT,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (branch_id) REFERENCES branches(branch_id)
);
CREATE TABLE repayments (
    repayment_id INT PRIMARY KEY,
    loan_id INT,
    repayment_date DATE,
    repayment_amount DECIMAL(10,2),
    FOREIGN KEY (loan_id) REFERENCES loans(loan_id)
);
CREATE TABLE guarantors (
    loan_id INT,
    guarantor_customer_id INT,
    PRIMARY KEY (loan_id, guarantor_customer_id),
    FOREIGN KEY (loan_id) REFERENCES loans(loan_id),
    FOREIGN KEY (guarantor_customer_id) REFERENCES customers(customer_id)
);
INSERT INTO customers VALUES
(1, 'Arun'),
(2, 'Priya'),
(3, 'Kumar'),
(4, 'Divya'),
(5, 'Ravi'),
(6, 'Meena');
INSERT INTO branches VALUES
(1, 'Chennai Branch', 'Chennai'),
(2, 'Coimbatore Branch', 'Coimbatore'),
(3, 'Madurai Branch', 'Madurai'),
(4, 'Salem Branch', 'Salem');
INSERT INTO loans VALUES
(101, 1, 1, 500000, 10, 5),
(102, 2, 1, 300000, 8, 4),
(103, 1, 2, 700000, 12, 8),
(104, 3, 2, 400000, 10, 6),
(105, 4, 3, 600000, 9, 5),
(106, 5, 1, 200000, 6, 2),
(107, 6, 3, 800000, 12, 5),
(108, 3, 2, 900000, 15, 10),
(109, 4, 4, 350000, 8, 3),
(110, 5, 1, 450000, 10, 6);
INSERT INTO repayments VALUES
(1, 101, '2026-10-01', 50000),
(2, 102, '2026-10-05', 30000),
(3, 103, '2026-10-10', 70000),
(4, 104, '2026-10-15', 40000),
(5, 105, '2026-07-01', 60000),
(6, 106, '2026-06-01', 20000),
(7, 107, '2026-10-20', 80000),
(8, 108, '2026-10-25', 90000),
(9, 109, '2026-07-15', 35000);
INSERT INTO guarantors VALUES
(101, 2),
(102, 1),
(103, 3),
(104, 1),
(105, 5),
(107, 3),
(108, 6),
(110, 2);
-- Query 1: Find loans overdue by more than three installments
SELECT loan_id, customer_id, installments_due, installments_paid
FROM loans
WHERE installments_due - installments_paid > 3;
-- Query 2: Find customers who have loans in more than one branch
SELECT c.customer_name
FROM customers c
INNER JOIN loans l
ON c.customer_id = l.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(DISTINCT l.branch_id) > 1;
-- Query 3: Find guarantors who are also borrowers
SELECT DISTINCT c.customer_name
FROM customers c
INNER JOIN loans l
ON c.customer_id = l.customer_id
INNER JOIN guarantors g
ON c.customer_id = g.guarantor_customer_id;
-- Query 4: Find branches with no loans
SELECT b.branch_name
FROM branches b
LEFT JOIN loans l
ON b.branch_id = l.branch_id
WHERE l.loan_id IS NULL;
-- Query 5: Display customer names with their loan amounts
SELECT c.customer_name, l.loan_amount
FROM customers c
INNER JOIN loans l
ON c.customer_id = l.customer_id;
-- Query 6: Display loan details with branch names
SELECT l.loan_id, l.loan_amount, b.branch_name
FROM loans l
INNER JOIN branches b
ON l.branch_id = b.branch_id;
-- Query 7: Find customers who have not taken any loans
SELECT c.customer_name
FROM customers c
LEFT JOIN loans l
ON c.customer_id = l.customer_id
WHERE l.loan_id IS NULL;
-- Query 8: Find the total loan amount in each branch
SELECT b.branch_name, SUM(l.loan_amount) AS total_loan
FROM branches b
INNER JOIN loans l
ON b.branch_id = l.branch_id
GROUP BY b.branch_id, b.branch_name;
-- Query 9: Find customers with their guarantor names
SELECT c.customer_name AS borrower,
       g_customer.customer_name AS guarantor
FROM loans l
INNER JOIN customers c
ON l.customer_id = c.customer_id
INNER JOIN guarantors g
ON l.loan_id = g.loan_id
INNER JOIN customers g_customer
ON g.guarantor_customer_id = g_customer.customer_id;
-- Query 10: Find loans with customer, branch, and repayment details
SELECT l.loan_id,
       c.customer_name,
       b.branch_name,
       l.loan_amount,
       r.repayment_amount
FROM loans l
INNER JOIN customers c
ON l.customer_id = c.customer_id
INNER JOIN branches b
ON l.branch_id = b.branch_id
LEFT JOIN repayments r
ON l.loan_id = r.loan_id;

-- TASK-2
-- Query 1: Uncorrelated subquery
SELECT customer_id, SUM(loan_amount) AS total_exposure
FROM loans
GROUP BY customer_id
HAVING SUM(loan_amount) > (
    SELECT AVG(loan_amount)
    FROM loans
);
-- Query 2: Correlated subquery
SELECT c.customer_name, l.branch_id,
       SUM(l.loan_amount) AS total_exposure
FROM customers c
INNER JOIN loans l
ON c.customer_id = l.customer_id
GROUP BY c.customer_id, c.customer_name, l.branch_id
HAVING SUM(l.loan_amount) > (
    SELECT AVG(customer_total)
    FROM (
        SELECT SUM(loan_amount) AS customer_total
        FROM loans l2
        WHERE l2.branch_id = l.branch_id
        GROUP BY l2.customer_id
    ) AS branch_totals
);

-- Task 3: Use EXISTS and NOT EXISTS
-- Query 1: Using EXISTS
SELECT c.customer_name
FROM customers c
WHERE EXISTS (
    SELECT 1
    FROM loans l
    WHERE l.customer_id = c.customer_id
)
AND EXISTS (
    SELECT 1
    FROM loans l
    WHERE l.customer_id = c.customer_id
    AND NOT EXISTS (
        SELECT 1
        FROM repayments r
        WHERE r.loan_id = l.loan_id
        AND r.repayment_date >= DATE_SUB(CURDATE(), INTERVAL 60 DAY)
    )
);
-- Query 2: Simple NOT EXISTS example
SELECT c.customer_name
FROM customers c
WHERE EXISTS (
    SELECT 1
    FROM loans l
    WHERE l.customer_id = c.customer_id
)
AND NOT EXISTS (
    SELECT 1
    FROM loans l
    INNER JOIN repayments r
    ON l.loan_id = r.loan_id
    WHERE l.customer_id = c.customer_id
);

-- Task 4:Nested subquery to find branches whose highest loan is greater than the average of all branch loans
SELECT branch_name
FROM branches
WHERE branch_id IN (
    SELECT branch_id
    FROM loans
    GROUP BY branch_id
    HAVING MAX(loan_amount) > (
        SELECT AVG(loan_amount)
        FROM loans
    )
);




























































