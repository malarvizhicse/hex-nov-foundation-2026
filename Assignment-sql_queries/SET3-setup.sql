CREATE DATABASE telecom_db;
USE telecom_db;
CREATE TABLE subscribers (
sub_id INT PRIMARY KEY AUTO_INCREMENT,
sub_name VARCHAR(50),
phone VARCHAR(15),
plan VARCHAR(20),
balance DECIMAL(10, 2),
expiry DATE,
aadhaar VARCHAR(20)
);
CREATE TABLE recharge_history (
rech_id INT PRIMARY KEY AUTO_INCREMENT,
sub_id INT,
amount DECIMAL(10, 2)
);
CREATE TABLE notifications (
notif_id INT PRIMARY KEY AUTO_INCREMENT,
sub_id INT,
msg VARCHAR(50)
);
INSERT INTO subscribers (sub_name, phone, plan, balance, expiry, aadhaar) VALUES
('Malar', '9876500001', 'PREPAID', 30.00, DATE_ADD(CURDATE(), INTERVAL 10 DAY), '1111-2222'),
('Kavya', '9876500002', 'PREPAID', 150.00, DATE_ADD(CURDATE(), INTERVAL 20 DAY), '3333-4444'),
('Mohana', '9876500003', 'POSTPAID', 500.00, DATE_ADD(CURDATE(), INTERVAL 15 DAY), '5555-6666'),
('Mano', '9876500004', 'PREPAID', 20.00, DATE_SUB(CURDATE(), INTERVAL 2 DAY), '7777-8888');
INSERT INTO recharge_history (sub_id, amount) VALUES (1, 100.00), (2, 200.00);

-- Task 1: Prepaid Subscribers View
CREATE VIEW vw_prepaid_subscribers AS
SELECT sub_id, sub_name, phone, balance, expiry
FROM subscribers
WHERE plan = 'PREPAID';
SELECT * FROM vw_prepaid_subscribers;

-- Task 1: Recharge Summary View
CREATE VIEW vw_recharge_summary AS
SELECT r.rech_id, s.sub_name, r.amount
FROM recharge_history r
JOIN subscribers s ON r.sub_id = s.sub_id
WHERE s.plan = 'PREPAID';
SELECT * FROM vw_recharge_summary;

-- Task 2 & Task 5: Recharge Procedure
DELIMITER $$
CREATE PROCEDURE sp_recharge(
    IN p_id INT,
    IN p_amt DECIMAL(10, 2),
    OUT p_new_bal DECIMAL(10, 2)
)
BEGIN
    DECLARE v_plan VARCHAR(20);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    START TRANSACTION;
    SELECT plan INTO v_plan FROM subscribers WHERE sub_id = p_id;
    IF p_amt <= 0 OR v_plan != 'PREPAID' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid amount or plan';
    END IF;
    UPDATE subscribers SET balance = balance + p_amt WHERE sub_id = p_id;
    INSERT INTO recharge_history (sub_id, amount) VALUES (p_id, p_amt);
    SELECT balance INTO p_new_bal FROM subscribers WHERE sub_id = p_id;
    COMMIT;
END $$
DELIMITER ;
CALL sp_recharge(1, 100.00, @bal);
SELECT @bal;

-- Task 3: Validity Days Left Function
DELIMITER $$
CREATE FUNCTION fn_validity_days_left(p_id INT)
RETURNS INT
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_days INT;
    SELECT DATEDIFF(expiry, CURDATE()) INTO v_days FROM subscribers WHERE sub_id = p_id;
    RETURN IF(v_days < 0, 0, v_days);
END $$
DELIMITER ;
SELECT sub_name, fn_validity_days_left(sub_id) AS days_left FROM subscribers;

-- Task 4: Cursor Procedure
DELIMITER $$
CREATE PROCEDURE sp_low_bal_cursor()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_id INT;
    DECLARE cur CURSOR FOR
        SELECT sub_id FROM subscribers WHERE plan = 'PREPAID' AND balance < 50;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    OPEN cur;
    my_loop: LOOP
        FETCH cur INTO v_id;
        IF v_done = 1 THEN LEAVE my_loop; END IF;
        INSERT INTO notifications (sub_id, msg) VALUES (v_id, 'Cursor: Low balance');
    END LOOP;
    CLOSE cur;
END $$
DELIMITER ;
CALL sp_low_bal_cursor();
SELECT * FROM notifications;
-- Task 4: Set-Based Query
INSERT INTO notifications (sub_id, msg)
SELECT sub_id, 'Set-Based: Low balance'
FROM subscribers
WHERE plan = 'PREPAID' AND balance < 50;


