CREATE DATABASE logistics_db;
USE logistics_db;
CREATE TABLE hubs (
    hub_id INT PRIMARY KEY,
    hub_name VARCHAR(50),
    location VARCHAR(50)
);
CREATE TABLE carriers (
    carrier_id INT PRIMARY KEY,
    carrier_name VARCHAR(50)
);
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(50)
);
CREATE TABLE employees (
    employee_id INT PRIMARY KEY,
    employee_name VARCHAR(50),
    supervisor_id INT
);
CREATE TABLE shipments (
    shipment_id INT PRIMARY KEY,
    customer_id INT,
    hub_id INT,
    carrier_id INT,
    employee_id INT,
    shipping_cost DECIMAL(10,2),
    shipment_date DATE,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (hub_id) REFERENCES hubs(hub_id),
    FOREIGN KEY (carrier_id) REFERENCES carriers(carrier_id),
    FOREIGN KEY (employee_id) REFERENCES employees(employee_id)
);
CREATE TABLE delivery_events (
    event_id INT PRIMARY KEY,
    shipment_id INT,
    delay_days INT,
    event_date DATE,
    FOREIGN KEY (shipment_id) REFERENCES shipments(shipment_id)
);
INSERT INTO hubs VALUES
(1, 'Chennai Hub', 'Chennai'),
(2, 'Coimbatore Hub', 'Coimbatore'),
(3, 'Madurai Hub', 'Madurai'),
(4, 'Salem Hub', 'Salem');
INSERT INTO carriers VALUES
(1, 'BlueDart'),
(2, 'DTDC'),
(3, 'Delhivery');
INSERT INTO customers VALUES
(1, 'Arun'),
(2, 'Priya'),
(3, 'Kumar'),
(4, 'Divya'),
(5, 'Ravi');
INSERT INTO employees VALUES
(1, 'Ramesh', NULL),
(2, 'Suresh', 1),
(3, 'Karthik', 1),
(4, 'Mani', 2);
INSERT INTO shipments VALUES
(101, 1, 1, 1, 2, 500, '2026-01-01'),
(102, 2, 1, 2, 3, 300, '2026-01-02'),
(103, 1, 2, 1, 2, 700, '2026-01-03'),
(104, 2, 2, 3, 4, 400, '2026-01-04'),
(105, 3, 3, 2, 3, 600, '2026-01-05'),
(106, 4, 1, 3, 4, 200, '2026-01-06'),
(107, 5, 3, 1, 2, 800, '2026-01-07'),
(108, 3, 2, 2, 3, 900, '2026-01-08'),
(109, 4, 4, 1, 4, 350, '2026-01-09'),
(110, 5, 1, 2, 2, 450, '2026-01-10');
INSERT INTO delivery_events VALUES
(1, 101, 1, '2026-01-02'),
(2, 102, 3, '2026-01-05'),
(3, 103, 4, '2026-01-07'),
(4, 104, 2, '2026-01-06'),
(5, 105, 5, '2026-01-10'),
(6, 106, 1, '2026-01-07'),
(7, 107, 6, '2026-01-13'),
(8, 108, 3, '2026-01-11'),
(9, 109, 2, '2026-01-11'),
(10, 110, 4, '2026-01-14');
-- Query 1: Find shipments delayed by more than 2 days with carrier names
SELECT s.shipment_id, c.carrier_name, d.delay_days
FROM shipments s
INNER JOIN carriers c
ON s.carrier_id = c.carrier_id
INNER JOIN delivery_events d
ON s.shipment_id = d.shipment_id
WHERE d.delay_days > 2;
-- Query 2: Find hubs with no outbound shipments
SELECT h.hub_id, h.hub_name
FROM hubs h
LEFT JOIN shipments s
ON h.hub_id = s.hub_id
WHERE s.shipment_id IS NULL;
-- Query 3: Display employees with their supervisors
SELECT e.employee_name AS employee,
       m.employee_name AS supervisor
FROM employees e
LEFT JOIN employees m
ON e.supervisor_id = m.employee_id;
-- Query 4: Find all shipments with customer names
SELECT s.shipment_id, c.customer_name
FROM shipments s
INNER JOIN customers c
ON s.customer_id = c.customer_id;
-- Query 5: Find all shipments with hub names
SELECT s.shipment_id, h.hub_name
FROM shipments s
INNER JOIN hubs h
ON s.hub_id = h.hub_id;
-- Query 6: Find all shipments with carrier names
SELECT s.shipment_id, c.carrier_name
FROM shipments s
INNER JOIN carriers c
ON s.carrier_id = c.carrier_id;
-- Query 7: Find customers who have not made any shipments
SELECT c.customer_id, c.customer_name
FROM customers c
LEFT JOIN shipments s
ON c.customer_id = s.customer_id
WHERE s.shipment_id IS NULL;
-- Query 8: Find carriers with no shipments
SELECT c.carrier_id, c.carrier_name
FROM carriers c
LEFT JOIN shipments s
ON c.carrier_id = s.carrier_id
WHERE s.shipment_id IS NULL;
-- Query 9: Find employees who handled shipments and their supervisor names
SELECT e.employee_name AS employee,
       m.employee_name AS supervisor,
       s.shipment_id
FROM shipments s
INNER JOIN employees e
ON s.employee_id = e.employee_id
LEFT JOIN employees m
ON e.supervisor_id = m.employee_id;
-- Query 10: Find shipments with their customer, hub, carrier, and delay
SELECT s.shipment_id,
       c.customer_name,
       h.hub_name,
       cr.carrier_name,
       d.delay_days
FROM shipments s
INNER JOIN customers c
ON s.customer_id = c.customer_id
INNER JOIN hubs h
ON s.hub_id = h.hub_id
INNER JOIN carriers cr
ON s.carrier_id = cr.carrier_id
LEFT JOIN delivery_events d
ON s.shipment_id = d.shipment_id;

-- TASK -2
-- Query 1: Find customers who shipped to every hub
SELECT customer_name
FROM customers
WHERE customer_id IN (
    SELECT customer_id
    FROM shipments
    GROUP BY customer_id
    HAVING COUNT(DISTINCT hub_id) = (
        SELECT COUNT(*)
        FROM hubs
    )
);
-- Query 2: Find carriers whose average delay is above the overall average delay
SELECT carrier_name
FROM carriers
WHERE carrier_id IN (
    SELECT s.carrier_id
    FROM shipments s
    INNER JOIN delivery_events d
    ON s.shipment_id = d.shipment_id
    GROUP BY s.carrier_id
    HAVING AVG(d.delay_days) > (
        SELECT AVG(delay_days)
        FROM delivery_events
    )
);
-- Query 3: Use EXISTS to find customers who have shipments
SELECT customer_name
FROM customers c
WHERE EXISTS (
    SELECT 1
    FROM shipments s
    WHERE s.customer_id = c.customer_id
);
-- Query 4: Use NOT EXISTS to find customers who have no shipments
SELECT customer_name
FROM customers c
WHERE NOT EXISTS (
    SELECT 1
    FROM shipments s
    WHERE s.customer_id = c.customer_id
);
-- Query 5: Use ANY to find shipments costing more than any shipment from hub 1
SELECT shipment_id, shipping_cost
FROM shipments
WHERE shipping_cost > ANY (
    SELECT shipping_cost
    FROM shipments
    WHERE hub_id = 1
);
-- Query 6: Use ALL to find shipments costing more than every shipment from hub 1
SELECT shipment_id, shipping_cost
FROM shipments
WHERE shipping_cost > ALL (
    SELECT shipping_cost
    FROM shipments
    WHERE hub_id = 1
);

-- TASK-3
-- Find customers who have shipments
SELECT customer_name
FROM customers
WHERE customer_id IN (
    SELECT customer_id
    FROM shipments
);
-- Using a JOIN
SELECT DISTINCT c.customer_name
FROM customers c
INNER JOIN shipments s
ON c.customer_id = s.customer_id;

-- TASK-4
SELECT h.hub_name, s.shipping_cost
FROM shipments s
INNER JOIN hubs h
ON s.hub_id = h.hub_id
WHERE 1 = (
    SELECT COUNT(DISTINCT s2.shipping_cost)
    FROM shipments s2
    WHERE s2.hub_id = s.hub_id
    AND s2.shipping_cost > s.shipping_cost
);

-- TASK-5
SELECT s.shipment_id, c.customer_name
FROM shipments s
INNER JOIN customers c
ON s.customer_id = c.customer_id;

SELECT h.hub_name
FROM hubs h
LEFT JOIN shipments s
ON h.hub_id = s.hub_id
WHERE s.shipment_id IS NULL;

SELECT e.employee_name, m.employee_name AS supervisor
FROM employees e
LEFT JOIN employees m
ON e.supervisor_id = m.employee_id;



































































