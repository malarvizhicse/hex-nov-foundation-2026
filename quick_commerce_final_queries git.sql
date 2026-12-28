use quick_commerce_final;
select * from user;
select * from contact;
select * from address;
select * from customer;
select * from rider;
select * from store_manager;
select * from dark_store;
select * from orders;
select * from order_item;
select * from product;
select * from stock_batch;

INSERT INTO user (username, password, role, is_active) VALUES
('arun', 'arun@123', 'CUSTOMER', 1),
('priya_mgr', 'priya@123', 'MANAGER', 1),
('karthik_rdr', 'karthik@123', 'RIDER', 1);

INSERT INTO contact (primary_contact, alternate_contact, main_email, secondary_email) VALUES
('9876543210', '9123456780', 'arun@gmail.com', NULL),
('9988776655', NULL, 'priya@gmail.com', NULL),
('9444555666', NULL, 'karthik@gmail.com', NULL);

INSERT INTO address (street, city, state, pincode) VALUES
('12 Gandhi Road', 'Chennai', 'Tamil Nadu', '600001'),
('45 Anna Nagar', 'Chennai', 'Tamil Nadu', '600040');

INSERT INTO dark_store (name, is_open, address_id) VALUES
('Anna Nagar Hub', 1, 2);

INSERT INTO customer (name, user_id, contact_id, address_id) VALUES
('Arun Kumar', 1, 1, 1);

INSERT INTO store_manager (name, user_id, contact_id, dark_store_id) VALUES
('Priya Sharma', 2, 2, 1);

INSERT INTO rider (name, vehicle_number, is_available, user_id, contact_id, dark_store_id) VALUES
('Karthik Raj', 'TN01AB1234', 1, 3, 3, 1);

INSERT INTO product (name, category, unit_price, reorder_level) VALUES
('Milk', 'Dairy', 30.00, 20),
('Bread', 'Bakery', 45.00, 15),
('Eggs', 'Dairy', 55.00, 10),
('Mango Juice', 'Beverages', 110.00, 12);

INSERT INTO stock_batch (batch_number, quantity_available, expiry_date, received_date, dark_store_id, product_id) VALUES
('B001',50, '2026-12-05', '2026-11-28', 1, 1),
('B002',30, '2026-12-03', '2026-11-28', 1, 2),
('B003',40, '2026-12-10', '2026-11-28', 1, 3),
('B004',25, '2027-02-15', '2026-11-28', 1, 4);

INSERT INTO orders (order_status, subtotal_amount, coupon_code, discount_amount, final_amount, placed_at, delivered_at, customer_id, rider_id) VALUES
('DELIVERED', 105.00, 'FIRST10', 10.00, 95.00, '2026-11-28 10:15:00', '2026-11-28 10:28:00', 1, 1),
('PLACED', 110.00, NULL, 0.00, 110.00, '2026-11-28 11:00:00', NULL, 1, NULL);

INSERT INTO order_item (quantity, unit_price_at_purchase, order_id, stock_batch_id) VALUES
(2, 30.00, 1, 1),
(1, 45.00, 1, 2),
(1, 110.00, 2, 4);

-- 1.JOINS

-- Orders with Customer Name(Inner JOIN)
select 
o.id as order_id,
c.name as customer_name,
o.order_status,
o.final_amount
from orders o
join customer c on o.customer_id = c.id;

-- Orders with Rider Name(Left JOIN)
select
o.id as order_id,
o.order_status,
o.final_amount,
r.name as rider_name,
r.vehicle_number as vehicle_Number
from orders o 
LEFT JOIN rider r on o.rider_id=r.id;

-- All products with stock batches(RIGHT JOIN)
select 
sb.batch_number,
sb.quantity_available,
p.name as Product_Name,
p.unit_price
from stock_batch sb
RIGHT JOIN product p on sb.product_id=p.id;

-- Display all riders and all orders(UNION)
select
    o.id as order_id,
    o.order_status,
    r.name as rider_name
from orders o      -- left table-order
LEFT JOIN rider r on o.rider_id = r.id    -- right table-rider
UNION
select
    o.id as order_id,
    o.order_status,
    r.name as rider_name
from orders o       -- left table-order
RIGHT JOIN rider r on o.rider_id = r.id;    -- right table-rider

-- Every product paired with Every Dark store (CROSS JOIN) 
select
ds.name as dark_store_name,
p.name as product_name,
p.unit_price
from dark_store ds
CROSS JOIN product p;  -- no on condition

-- Products in the same category compared side-by-side (SELF JOIN)
select 
p1.name as Product_1,
p2.name as Product_2,
p1.category as Product_Category
from product p1
join product p2
on p1.category=p2.category
and p1.id<p2.id;

-- Full order receipt across 5 Tables (Multi-Table INNER JOIN)
select
o.id as order_id,
c.name as customer_name,
p.name as product_name,
oi.quantity ,
oi.unit_price_at_purchase,
(oi.quantity*oi.unit_price_at_purchase) as line_total
from orders o
join customer c on o.customer_id=c.id
join order_item oi on o.id=oi.order_id
join stock_batch sb on sb.id=oi.stock_batch_id
join product p on p.id=sb.product_id;

-- Order delivery details across 4 tables (INNER + LEFT JOIN)
select 
o.id as order_id,
c.name as customer_name,
a.city,
r.name as rider_name,
o.order_status
from orders o
join customer c on o.customer_id=c.id
join address a on c.address_id=a.id
left join rider r on o.rider_id=r.id;

-- 2.Coalesce+Case

-- Order status & rider assignment
select 
o.id as order_id,
c.name as customer_name,
coalesce(r.name,'Rider not assigned') as rider_name,

case o.order_status
when 'DELIVERED' then 'COMPLETED'
when 'OUT_FOR_DELIVERY' then 'ON THE WAY'
when 'PLACED' then 'WAITING FOR RIDER'
else o.order_status
end as status_label

from orders o
join customer c on o.customer_id=c.id
left join rider r on o.rider_id=r.id;

-- 3. GROUP BY

-- Total orders per Customer
select
c.name as customer_name,
count(o.id) as total_orders
from customer c
left join orders o on o.customer_id=c.id
group by c.id,c.name;

-- 4.Aggregate Functions

-- SUM,AVG - Total & Average Spend per Customer
select
c.name as customer_name,
COUNT(o.id) as total_orders,
SUM(o.final_amount) as total_spent,
AVG(o.final_amount) as avg_order_value
from customer c
JOIN orders o on c.id = o.customer_id
GROUP BY c.id, c.name;

-- MIN,MAX - Lowest & Highest Order Bill per Customer
select
c.name as customer_name,
MIN(o.final_amount) as lowest_order,
MAX(o.final_amount) as highest_order
from customer c
JOIN orders o on c.id = o.customer_id
GROUP BY c.id, c.name;

-- 5.HAVING
select 
c.name as customer_name,
COUNT(o.id) as total_orders
from customer c
JOIN orders o on c.id = o.customer_id
GROUP BY c.id, c.name
HAVING total_orders >= 2;

-- 6.ORDER BY

--  Top-Spending Customers (DESC)
select 
c.name as customer_name,
SUM(o.final_amount) as total_spent
from customer c
JOIN orders o ON c.id = o.customer_id
GROUP BY c.id, c.name
ORDER BY total_spent DESC;

-- 7.LIMIT

-- Top 3 Highest-Spending Customers
select 
c.name as customer_name,
SUM(o.final_amount) as total_spent
from customer c
JOIN orders o ON c.id = o.customer_id
GROUP BY c.id, c.name
ORDER BY total_spent DESC
LIMIT 3;

-- 8. Procedures

-- Get all active customers
DELIMITER $$
create procedure get_all_active_customer()
BEGIN
select
 u.id as user_id,
 u.username,
 c.name as customer_name,
 ct.primary_contact,
 a.city as customer_city
from customer c
join user u on c.user_id=u.id
join contact ct on c.contact_id=ct.id
join address a on c.address_id=a.id
where is_active=1;
END ;
$$
call get_all_active_customer();

-- IN
-- Get orders by customer id
DELIMITER $$
create procedure get_customer_orders(IN p_customer_id INT)
BEGIN
select 
o.id as order_id,
c.id as customer_id,
c.name as customer_name,
o.final_amount,
o.order_status
from orders o
JOIN customer c on o.customer_id = c.id
WHERE o.customer_id = p_customer_id;
END;
 $$
CALL get_customer_orders(1);

-- IN,OUT
-- Count Orders by Customer ID
DELIMITER $$
create procedure count_customer_orders(
IN p_customer_id int,
OUT p_total_orders int
)
BEGIN
select count(id) into p_total_orders
from orders
where customer_id=p_customer_id;
END;
$$
call count_customer_orders(1,@val);
select @val as total_orders;

-- lOGIN PROCEDURE

DELIMITER $$
create procedure login(
IN p_username varchar(255),
IN p_password varchar(255),
OUT p_role varchar(255)
)
BEGIN
DECLARE v_password varchar(255);
DECLARE v_role varchar(255);
DECLARE v_isactive boolean;
select u.password,u.role,u.is_active into v_password,v_role,v_isactive
from user u
where u.username=p_username and u.password=p_password;
IF v_password IS NULL OR p_password<>v_password THEN
  signal SQLSTATE '45000' SET message_text='Invalid credentials';
END IF;
IF v_isactive=FALSE THEN
  signal SQLSTATE '45000' SET message_text='User is disabled';
END IF;
SET p_role=v_role;
END;
$$

CALL login('arun', 'arun@123', @role);
SELECT @role;
CALL login('priya_mgr', 'priya@123', @role);
SELECT @role;
CALL login('karthik_rdr', 'karthik@123', @role);
SELECT @role;
CALL login('arun_pass', 'pass123', @role); -- Invalid credentials
SELECT @role;

-- SIGN UP PROCEDURE

-- Sign up for customer
DELIMITER $$
create procedure customer_signup(
IN p_username varchar(255),
IN p_password varchar(255),
IN p_primary_contact varchar(255),
IN p_main_email varchar(255),
IN p_customer_name varchar(255),
IN p_street varchar(255),
IN p_city varchar(255),
IN p_pincode varchar(255),
IN p_state varchar(255)
)
BEGIN
 DECLARE v_user_id int;
 DECLARE v_contact_id int;
 DECLARE v_address_id int;
 IF EXISTS(select 1 from user u where u.username=p_username) THEN
   signal sqlstate '45000' set message_text='Username is already taken .Try different username';
   end if;
   
   insert into user(username,password,role,is_active)values(p_username,p_password,'CUSTOMER',TRUE);
   set v_user_id=last_insert_id();
   
   insert into contact(primary_contact,main_email) values(p_primary_contact,p_main_email);
   set v_contact_id=last_insert_id();
   
   insert into address(state,city,street,pincode)values(p_state,p_city,p_street,p_pincode);
   set v_address_id=last_insert_id();
   
   insert into customer(name,user_id,contact_id,address_id)values(p_customer_name,v_user_id,v_contact_id,v_address_id);
END;
$$
drop procedure customer_signup;
CALL customer_signup(
    'kalai_k',
    'kalai@123',
    '9876543210',
    'kalai@gmail.com',
    'kalai K',
    '12 MG Road',
    'Chennai',
    'Tamilnadu',
    '600003'
);

-- sign up for store manager
DELIMITER $$
CREATE PROCEDURE store_manager_signup(
    IN p_username VARCHAR(255),
    IN p_password VARCHAR(255),
    IN p_primary_contact VARCHAR(255),
    IN p_main_email VARCHAR(255),
    IN p_manager_name VARCHAR(255),
    IN p_dark_store_id INT
)
BEGIN
    DECLARE v_user_id INT;
    DECLARE v_contact_id INT;

    IF EXISTS (SELECT 1 FROM user u WHERE u.username = p_username) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Username already taken, try a new one';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM dark_store ds WHERE ds.id = p_dark_store_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid Dark Store ID';
    END IF;

    INSERT INTO user(username, password, role, is_active)
    VALUES (p_username, p_password, 'MANAGER', TRUE);
    SET v_user_id = LAST_INSERT_ID();

    INSERT INTO contact(primary_contact, main_email)
    VALUES (p_primary_contact, p_main_email);
    SET v_contact_id = LAST_INSERT_ID();

    INSERT INTO store_manager(name, user_id, contact_id, dark_store_id)
    VALUES (p_manager_name, v_user_id, v_contact_id, p_dark_store_id);

END ;
$$

DESC store_manager;
SELECT * FROM dark_store;
drop procedure store_manager_signup;

-- Test valid store manager 
CALL store_manager_signup(
    'suresh_mgr',
    'suresh@123',
    '9876501234',
    'suresh.mgr@gmail.com',
    'Suresh Kumar',
    1
);

-- Test invalid dark_store_id -> Error Code: 1644 (Invalid Dark Store ID)
CALL store_manager_signup(
    'deepak_mgr',
    'deepak@123',
    '9876509999',
    'deepak@gmail.com',
    'Deepak R',
    999
);

DESC rider;
-- Signup for Rider

DELIMITER $$
CREATE PROCEDURE rider_signup(
    IN p_username VARCHAR(255),
    IN p_password VARCHAR(255),
    IN p_primary_contact VARCHAR(255),
    IN p_main_email VARCHAR(255),
    IN p_rider_name VARCHAR(255),
    IN p_vehicle_number VARCHAR(255),
    IN p_dark_store_id INT
)
BEGIN
    DECLARE v_user_id INT;
    DECLARE v_contact_id INT;

    IF EXISTS (SELECT 1 FROM user u WHERE u.username = p_username) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Username already taken, try a new one';
    END IF;

    IF EXISTS (SELECT 1 FROM rider r WHERE r.vehicle_number = p_vehicle_number) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Vehicle number already registered';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM dark_store ds WHERE ds.id = p_dark_store_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid Dark Store ID';
    END IF;

    INSERT INTO user(username, password, role, is_active)
    VALUES (p_username, p_password, 'RIDER', TRUE);
    SET v_user_id = LAST_INSERT_ID();

    INSERT INTO contact(primary_contact, main_email)
    VALUES (p_primary_contact, p_main_email);
    SET v_contact_id = LAST_INSERT_ID();

    INSERT INTO rider(name, vehicle_number, user_id, contact_id, dark_store_id)
    VALUES (p_rider_name, p_vehicle_number, v_user_id, v_contact_id, p_dark_store_id);
END ;
$$

CALL rider_signup(
    'ajith_rider',
    'ajith@123',
    '9876522222',
    'ajith@gmail.com',
    'Ajith K',
    'TN-39-AB-1234',
    1
);


-- 9.VIEWS
-- customer order summary
CREATE  VIEW vw_customer_order_summary as
SELECT 
o.id as order_id,
c.name as customer_name,
COALESCE(r.name, 'Rider Not Assigned') as rider_name,
o.final_amount,
o.order_status
FROM orders o
JOIN customer c on o.customer_id = c.id
LEFT JOIN rider r on o.rider_id = r.id;

SELECT * FROM vw_customer_order_summary;
SELECT * FROM vw_customer_order_summary WHERE order_status = 'DELIVERED';

-- customer spending report
CREATE VIEW vw_customer_spending_report as
SELECT 
c.id as customer_id,
c.name as customer_name,
COUNT(o.id) as total_orders,
COALESCE(SUM(o.final_amount), 0) as total_spent
FROM customer c
LEFT JOIN orders o on c.id = o.customer_id
GROUP BY c.id, c.name;

SELECT * FROM vw_customer_spending_report ORDER BY total_spent DESC;

-- 10.TRIGGERS
-- Trigger 1: Order Audit Log Trigger (AFTER INSERT on orders)
-- 1. Create the audit log table
CREATE TABLE order_audit_log (
id INT NOT NULL AUTO_INCREMENT,
action VARCHAR(255) NULL,
performed_by VARCHAR(255) NULL,
performed_at DATE NULL,
order_id INT NULL,
customer_id INT NULL,
PRIMARY KEY (id)
) 
-- 2. Create the AFTER INSERT trigger
DELIMITER $$
create TRIGGER trg_order_audit_log
AFTER INSERT on orders
FOR EACH ROW
BEGIN
INSERT INTO order_audit_log(action, performed_by, performed_at, order_id, customer_id)
VALUES ('ORDER_PLACED', USER(), CURDATE(), NEW.id, NEW.customer_id);
END;
 $$
 desc orders;
insert into orders (order_status, subtotal_amount, discount_amount, final_amount, placed_at, customer_id)
values ('PLACED', 400.00, 50.00, 350.00, NOW(), 1);
select * from order_audit_log;

-- Trigger 2: Delivery Review Validation Trigger (BEFORE INSERT on order_review)
-- 1. Create order_review table 
CREATE TABLE order_review (
    id INT NOT NULL AUTO_INCREMENT,
    rating DOUBLE NULL,
    review_text VARCHAR(255) NULL,
    customer_id INT NOT NULL,
    order_id INT NOT NULL,
    PRIMARY KEY (id)
) 
-- 2. Create the BEFORE INSERT validation trigger
DROP TRIGGER IF EXISTS trg_order_review_check;

DELIMITER $$
CREATE TRIGGER trg_order_review_check
BEFORE INSERT ON order_review
FOR EACH ROW
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM orders o
        WHERE o.id = NEW.order_id
          AND o.customer_id = NEW.customer_id
          AND o.order_status = 'DELIVERED'
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Only DELIVERED orders placed by this customer can be reviewed';
    END IF;
END$$
DELIMITER ;
-- 11.CURSOR
-- Loop through a result set one record at a time
-- Create a procedure to display all products ordered by a customer 
-- IN: p_customer_id, OUT: p_products 
DELIMITER $$
CREATE PROCEDURE customer_products_cursor(
    IN p_customer_id INT,
    OUT p_products VARCHAR(255)
)
BEGIN
DECLARE v_num INT;
DECLARE i INT DEFAULT 0;
DECLARE p_name VARCHAR(255) DEFAULT '';
DECLARE products VARCHAR(255) DEFAULT '';
    DECLARE cur CURSOR FOR
        SELECT p.name
        FROM orders o
        JOIN order_item oi ON oi.order_id = o.id
        JOIN stock_batch sb ON sb.id = oi.stock_batch_id
        JOIN product p ON p.id = sb.product_id
        WHERE o.customer_id = p_customer_id;

    SELECT COUNT(oi.id) INTO v_num
    FROM orders o
    JOIN order_item oi ON oi.order_id = o.id
    WHERE o.customer_id = p_customer_id;
    
    OPEN cur;
    WHILE i < v_num DO
        FETCH cur INTO p_name;
        SET products = CONCAT(products, ' ', p_name);
        SET i = i + 1;
    END WHILE;
    CLOSE cur;
    SET p_products = products;
END;
 $$
DROP PROCEDURE IF EXISTS customer_products_cursor;
call customer_products_cursor(1, @products);
select @products;

-- 12.TRANSACTION
DELIMITER $$
CREATE PROCEDURE add_order_item_txn(
IN p_order_id INT,
IN p_stock_batch_id INT,
IN p_quantity INT,
IN p_unit_price DECIMAL(10,2)
)
BEGIN
    DECLARE v_remaining INT;
    START TRANSACTION;
    -- Insert item into order_item
    INSERT INTO order_item(quantity, unit_price_at_purchase, order_id, stock_batch_id)
    VALUES (p_quantity, p_unit_price, p_order_id, p_stock_batch_id);
    SAVEPOINT item_added;
    -- Deduct ordered quantity from stockbatch
    UPDATE stock_batch
    SET quantity_available = quantity_available - p_quantity
    WHERE id = p_stock_batch_id;
    -- Check stockbatch row updated
    IF ROW_COUNT() = 0 THEN
        ROLLBACK TO item_added;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Stock batch update failed, insert rolled back.';
    END IF;
-- (insufficient stock)
    SELECT quantity_available INTO v_remaining
    FROM stock_batch
    WHERE id = p_stock_batch_id;

    IF v_remaining < 0 THEN
        ROLLBACK TO item_added;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Insufficient stock, order item and stock update rolled back.';
    ELSE
        COMMIT;
    END IF;
END ;
$$

SELECT id, customer_id FROM orders LIMIT 3;
SELECT id, product_id, quantity_available FROM stock_batch LIMIT 3;

CALL add_order_item_txn(1, 1, 2, 50.00);-- valid transaction
SELECT * FROM order_item;-- stockbatch id=1 should now show 48, and order_item has the new row
SELECT id, product_id, quantity_available FROM stock_batch WHERE id = 1;
CALL add_order_item_txn(1, 1, 999, 50.00);-- Insufficient stock
SELECT id, product_id, quantity_available FROM stock_batch WHERE id = 1;-- still 48 left

-- 13.Subquery - Customers Who Spent More Than Average
select
c.id as customer_id,
c.name as customer_name,
o.id as order_id,
o.final_amount as final_amount
from customer c
join orders o on c.id=o.customer_id
where o.final_amount>(
select avg(final_amount)
from orders
);

-- 14.Rank Customers by Total Spending
select
c.id as customer_id,
c.name as customer_name,
COALESCE(SUM(o.final_amount), 0) as total_spent,
DENSE_RANK() OVER (ORDER BY COALESCE(SUM(o.final_amount), 0) DESC) as spending_rank
from customer c
left join orders o ON c.id = o.customer_id
group by c.id, c.name;

-- PROCEDURE
DROP PROCEDURE IF EXISTS add_product;

DELIMITER $$
create procedure add_product(
IN p_name varchar(255),
IN p_category varchar(255),
IN p_unit_price decimal(10,2),
IN p_reorder_level int,
IN p_initial_stock int,
IN p_dark_store_id int
)
BEGIN
DECLARE v_product_id INT;
DECLARE v_batch_number VARCHAR(255);
-- Check duplicate product
IF EXISTS (SELECT 1 FROM product WHERE name = p_name) THEN
	SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Product already exists';
END IF;
-- Check valid dark store
IF NOT EXISTS (SELECT 1 FROM dark_store WHERE id = p_dark_store_id) THEN
	SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid Dark Store ID';
END IF;
-- Step 1: Insert into product
INSERT INTO product (name, category, unit_price, reorder_level)
VALUES (p_name, p_category, p_unit_price, p_reorder_level);
SET v_product_id = LAST_INSERT_ID();
-- Step 2: Insert initial stock batch
IF p_initial_stock > 0 THEN
	SET v_batch_number = CONCAT('B', v_product_id);
	INSERT INTO stock_batch (
batch_number,quantity_available,expiry_date,received_date,dark_store_id,product_id
) VALUES (v_batch_number,p_initial_stock,DATE_ADD(CURDATE(), INTERVAL 30 DAY),CURDATE(),p_dark_store_id
,v_product_id);
END IF;
END;
$$

CALL add_product('diarymilk', 'Dairy', 20.00, 10, 50, 1);
SELECT * FROM product;
SELECT * FROM stock_batch;







