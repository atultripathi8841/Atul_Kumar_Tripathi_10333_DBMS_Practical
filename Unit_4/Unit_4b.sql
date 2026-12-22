-- Name: Atul Kumar Tripathi
-- ERP: RU-25-10333
-- Unit Number: 4
-- Question Number: 4.2
-- Practical Title: Normalization Case Study: 1NF to BCNF

CREATE TABLE flat(order_id INT, order_date DATE, customer_id INT, customer_name TEXT, customer_city TEXT,
  product_id INT, product_name TEXT, unit_price NUMERIC, quantity INT, PRIMARY KEY(order_id, product_id));
INSERT INTO flat VALUES
 (1,'2026-11-01',1,'Asha','Durg',10,'Pen',10,5),(1,'2026-11-01',1,'Asha','Durg',11,'Book',100,1),
 (2,'2026-11-03',2,'Ravi','Raipur',10,'Pen',10,2);

CREATE TABLE customer(customer_id INT PRIMARY KEY, customer_name TEXT, customer_city TEXT);
CREATE TABLE product(product_id INT PRIMARY KEY, product_name TEXT, unit_price NUMERIC);
CREATE TABLE orders(order_id INT PRIMARY KEY, order_date DATE, customer_id INT REFERENCES customer);
CREATE TABLE order_item(order_id INT REFERENCES orders, product_id INT REFERENCES product,
  quantity INT, PRIMARY KEY(order_id, product_id));
INSERT INTO customer SELECT DISTINCT customer_id, customer_name, customer_city FROM flat;
INSERT INTO product SELECT DISTINCT product_id, product_name, unit_price FROM flat;
INSERT INTO orders SELECT DISTINCT order_id, order_date, customer_id FROM flat;
INSERT INTO order_item SELECT order_id, product_id, quantity FROM flat;

\echo Lossless join check: both counts must be 0
CREATE VIEW rejoined AS SELECT order_id, order_date, customer_id, customer_name, customer_city,
  product_id, product_name, unit_price, quantity
  FROM order_item JOIN orders USING(order_id) JOIN customer USING(customer_id) JOIN product USING(product_id);
SELECT (SELECT COUNT(*) FROM (SELECT * FROM flat EXCEPT SELECT * FROM rejoined) a) AS missing,
       (SELECT COUNT(*) FROM (SELECT * FROM rejoined EXCEPT SELECT * FROM flat) b) AS extra;

-- OUTPUT
-- CREATE TABLE
-- INSERT 0 3
-- CREATE TABLE
-- CREATE TABLE
-- CREATE TABLE
-- CREATE TABLE
-- INSERT 0 2
-- INSERT 0 2
-- INSERT 0 2
-- INSERT 0 3
-- Lossless join check: both counts must be 0
-- CREATE VIEW
--  missing | extra
-- ---------+-------
--        0 |     0
-- (1 row)
