CREATE DATABASE retail_fulfilment;
USE retail_fulfilment;
CREATE TABLE products (
product_id INT PRIMARY KEY AUTO_INCREMENT,
product_name VARCHAR(100),
selling_price DECIMAL(10, 2),
cost_price DECIMAL(10, 2),
supplier VARCHAR(100),
stock_qty INT
);
CREATE TABLE orders (
order_id INT PRIMARY KEY AUTO_INCREMENT,
customer_name VARCHAR(100),
order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
status VARCHAR(20) DEFAULT 'PENDING'
);
CREATE TABLE order_lines (
line_id INT PRIMARY KEY AUTO_INCREMENT,
order_id INT,
product_id INT,
quantity INT,
unit_price DECIMAL(10, 2)
);
CREATE TABLE order_followups (
followup_id INT PRIMARY KEY AUTO_INCREMENT,
order_id INT,
followup_note VARCHAR(255)
);
INSERT INTO products (product_name, selling_price, cost_price, supplier, stock_qty) VALUES
('Mouse', 25.00, 12.00, 'TechCo', 50),
('Keyboard', 80.00, 45.00, 'KeyCo', 4);
INSERT INTO orders (customer_name, order_date, status) VALUES
('Alice', DATE_SUB(NOW(), INTERVAL 5 DAY), 'PENDING'),
('Bob', NOW(), 'PENDING');
INSERT INTO order_lines (order_id, product_id, quantity, unit_price) VALUES
(1, 1, 2, 25.00),
(2, 2, 1, 80.00);

-- Task 1: Low Stock View
CREATE VIEW vw_low_stock AS
SELECT product_id, product_name, selling_price, stock_qty
FROM products
WHERE stock_qty < 10;
SELECT * FROM vw_low_stock;
-- Updatable View with Check Option
CREATE VIEW vw_pending_orders AS
SELECT order_id, customer_name, status
FROM orders
WHERE status = 'PENDING'
WITH CHECK OPTION;
UPDATE vw_pending_orders SET customer_name = 'Alice Updated' WHERE order_id = 1;

-- Task 2: Place Order Procedure with Transaction & Rollback
USE retail_fulfilment;
DELIMITER $$
CREATE PROCEDURE sp_place_order(
IN p_customer VARCHAR(100),
IN p_prod_id INT,
IN p_qty INT,
OUT p_order_id INT
)
BEGIN
DECLARE v_stock INT;
DECLARE v_price DECIMAL(10, 2);
DECLARE EXIT HANDLER FOR SQLEXCEPTION
BEGIN
	ROLLBACK;
	RESIGNAL;
END;
    START TRANSACTION;
    SELECT stock_qty, selling_price INTO v_stock, v_price
    FROM products WHERE product_id = p_prod_id;
    IF v_stock < p_qty THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Not enough stock';
    END IF;
    INSERT INTO orders (customer_name, status) VALUES (p_customer, 'PENDING');
    SET p_order_id = LAST_INSERT_ID();
    INSERT INTO order_lines (order_id, product_id, quantity, unit_price)
    VALUES (p_order_id, p_prod_id, p_qty, v_price);
    UPDATE products SET stock_qty = stock_qty - p_qty WHERE product_id = p_prod_id;
    COMMIT;
END $$
DELIMITER ;
CALL sp_place_order('Charlie', 1, 2, @new_id);
SELECT @new_id;

-- Task 3: Order Total with Tax Function
DELIMITER //
CREATE FUNCTION fn_order_total_with_tax(p_order_id INT)
RETURNS DECIMAL(10, 2)
DETERMINISTIC
READS SQL DATA
BEGIN
DECLARE v_total DECIMAL(10, 2);
SELECT SUM(quantity * unit_price) * 1.18 INTO v_total
FROM order_lines WHERE order_id = p_order_id;
RETURN v_total;
END //
DELIMITER ;
SELECT order_id, customer_name, fn_order_total_with_tax(order_id) AS total_with_tax
FROM orders;

-- Task 5: Trigger Custom Business Error (SIGNAL)
CALL sp_place_order('David', 2, 100, @fail_id);

-- Task 4: Cursor Procedure for Old Pending Orders
USE retail_fulfilment;
DELIMITER //
CREATE PROCEDURE sp_check_pending()
BEGIN
DECLARE v_done INT DEFAULT 0;
DECLARE v_id INT;
DECLARE cur CURSOR FOR
	SELECT order_id FROM orders 
	WHERE status = 'PENDING' AND order_date < DATE_SUB(NOW(), INTERVAL 3 DAY);
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    OPEN cur;
    read_loop: LOOP
        FETCH cur INTO v_id;
        IF v_done = 1 THEN LEAVE read_loop; END IF;
        INSERT INTO order_followups (order_id, followup_note) VALUES (v_id, 'Follow up needed');
    END LOOP;
    CLOSE cur;
END //
DELIMITER ;
INSERT INTO order_followups (order_id, followup_note)
SELECT order_id, 'Follow up needed'
FROM orders
WHERE status = 'PENDING' AND order_date < DATE_SUB(NOW(), INTERVAL 3 DAY);

CALL sp_check_pending();
SELECT * FROM order_followups;




