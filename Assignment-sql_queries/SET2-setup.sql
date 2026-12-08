DROP DATABASE IF EXISTS insurance_db;
CREATE DATABASE insurance_db;
USE insurance_db;
CREATE TABLE customers (
cust_id INT PRIMARY KEY AUTO_INCREMENT,
cust_name VARCHAR(50),
phone VARCHAR(20),
aadhaar VARCHAR(20),
medical_info VARCHAR(100)
);
CREATE TABLE policies (
pol_id INT PRIMARY KEY AUTO_INCREMENT,
cust_id INT,
pol_type VARCHAR(30),
premium DECIMAL(10, 2),
due_date DATE,
status VARCHAR(20),
free_years INT
);
CREATE TABLE claims (
claim_id INT PRIMARY KEY AUTO_INCREMENT,
pol_id INT,
claim_status VARCHAR(20)
);
CREATE TABLE audit_log (
log_id INT PRIMARY KEY AUTO_INCREMENT,
pol_id INT,
note VARCHAR(100)
);
INSERT INTO customers (cust_name, phone, aadhaar, medical_info) VALUES
('Malar', '9876543210', '1111-2222-3333', 'Healthy'),
('Kavya', '9876543211', '4444-5555-6666', 'Asthma'),
('Mohana', '9876543212', '7777-8888-9999', 'Healthy'),
('Mano', '9876543213', '1010-2020-3030', 'Diabetes');
INSERT INTO policies (cust_id, pol_type, premium, due_date, status, free_years) VALUES
(1, 'Health', 5000.00, DATE_ADD(CURDATE(), INTERVAL 10 DAY), 'ACTIVE', 3),
(2, 'Bike', 2000.00, DATE_ADD(CURDATE(), INTERVAL 15 DAY), 'ACTIVE', 0),
(3, 'Life', 4000.00, DATE_SUB(CURDATE(), INTERVAL 5 DAY), 'ACTIVE', 2),
(4, 'Car', 6000.00, DATE_ADD(CURDATE(), INTERVAL 45 DAY), 'ACTIVE', 1);
INSERT INTO claims (pol_id, claim_status) VALUES
(2, 'PENDING');

-- Task 1: Policies Due in 30 Days View (Without sensitive columns)
USE insurance_db;
CREATE VIEW vw_policy_due AS
SELECT p.pol_id, p.pol_type, p.premium, p.due_date, c.cust_name, c.phone
FROM policies p
JOIN customers c ON p.cust_id = c.cust_id
WHERE p.due_date BETWEEN CURDATE() AND DATE_ADD(CURDATE(), INTERVAL 30 DAY)
AND p.status = 'ACTIVE';
SELECT * FROM vw_policy_due;

-- Task 3: No-Claim Discount Function & Report
USE insurance_db;
DELIMITER $$
CREATE FUNCTION fn_premium_with_no_claim_discount(p_id INT)
RETURNS DECIMAL(10, 2)
DETERMINISTIC
READS SQL DATA
BEGIN
DECLARE v_prem DECIMAL(10, 2);
DECLARE v_years INT;
    SELECT premium, free_years INTO v_prem, v_years
    FROM policies WHERE pol_id = p_id;
    IF v_years >= 2 THEN
        RETURN v_prem * 0.90;
    ELSE
        RETURN v_prem;
    END IF;
END $$
DELIMITER ;
SELECT p.pol_id, c.cust_name, p.premium AS old_premium,
       fn_premium_with_no_claim_discount(p.pol_id) AS final_premium
FROM policies p
JOIN customers c ON p.cust_id = c.cust_id;

-- Task 2 & Task 5: Renew Policy Procedure with Transaction, Exit Handler & INOUT Count
DELIMITER $$
CREATE PROCEDURE sp_renew_policy(
IN p_id INT,
INOUT p_count INT
)
BEGIN
DECLARE v_status VARCHAR(20);
DECLARE v_claims INT;
DECLARE v_new_prem DECIMAL(10, 2);
DECLARE EXIT HANDLER FOR SQLEXCEPTION
BEGIN
	ROLLBACK;
	RESIGNAL;
END;
    START TRANSACTION;
    SELECT status INTO v_status FROM policies WHERE pol_id = p_id;
    IF v_status != 'ACTIVE' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Policy not active';
    END IF;
    SELECT COUNT(*) INTO v_claims FROM claims
    WHERE pol_id = p_id AND claim_status = 'PENDING';
    IF v_claims > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pending claim exists';
    END IF;
    SET v_new_prem = fn_premium_with_no_claim_discount(p_id);
    UPDATE policies
    SET premium = v_new_prem,
        due_date = DATE_ADD(due_date, INTERVAL 1 YEAR),
        free_years = free_years + 1
    WHERE pol_id = p_id;
    INSERT INTO audit_log (pol_id, note)
    VALUES (p_id, CONCAT('Renewed: ', v_new_prem));
    SET p_count = p_count + 1;
    COMMIT;
END $$
DELIMITER ;
SET @total = 0;
CALL sp_renew_policy(1, @total);
CALL sp_renew_policy(4, @total);
SELECT @total AS processed_count;
SELECT * FROM audit_log;

-- Task 4: Cursor Procedure for Lapsed Policies
DELIMITER $$
CREATE PROCEDURE sp_lapsed_cursor()
BEGIN
DECLARE v_done INT DEFAULT 0;
DECLARE v_id INT;
DECLARE cur CURSOR FOR
	SELECT pol_id FROM policies
	WHERE status = 'ACTIVE' AND due_date < CURDATE();
DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
OPEN cur;
    my_loop: LOOP
        FETCH cur INTO v_id;
        IF v_done = 1 THEN LEAVE my_loop; END IF;
        UPDATE policies SET status = 'LAPSED' WHERE pol_id = v_id;
        INSERT INTO audit_log (pol_id, note) VALUES (v_id, 'Cursor: Policy Lapsed');
    END LOOP;
    CLOSE cur;
END $$
DELIMITER ;
CALL sp_lapsed_cursor();
SELECT * FROM policies;
SELECT * FROM audit_log;
