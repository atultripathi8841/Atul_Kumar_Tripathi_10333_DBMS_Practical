-- Name: Atul Kumar Tripathi
-- ERP: RU-25-10333
-- Unit Number: 3
-- Question Number: 3.2
-- Practical Title: Retail Analytics Using Joins, Subqueries and Aggregates

CREATE TABLE customer(customer_id INT PRIMARY KEY, name VARCHAR(40) NOT NULL);
CREATE TABLE product(product_id INT PRIMARY KEY, name VARCHAR(40), category VARCHAR(30), price NUMERIC(10,2));
CREATE TABLE orders(order_id INT PRIMARY KEY, customer_id INT REFERENCES customer, order_date DATE);
CREATE TABLE order_item(order_id INT REFERENCES orders, product_id INT REFERENCES product,
  quantity INT CHECK (quantity>0), unit_price NUMERIC(10,2), PRIMARY KEY(order_id, product_id));
INSERT INTO customer VALUES (1,'Asha'),(2,'Ravi'),(3,'Neha'),(4,'Arjun');
INSERT INTO product VALUES (1,'Laptop','Electronics',50000),(2,'Mouse','Electronics',500),
 (3,'Notebook','Stationery',60),(4,'Chair','Furniture',3000),(5,'Desk','Furniture',7000);
INSERT INTO orders VALUES (1,1,'2026-10-05'),(2,2,'2026-10-20'),(3,1,'2026-11-02'),(4,3,'2026-11-15');
INSERT INTO order_item VALUES (1,1,1,50000),(1,2,2,500),(2,3,10,60),(3,4,2,3000),(4,2,1,500),(4,3,5,60);

CREATE VIEW order_total AS SELECT order_id, customer_id, order_date, SUM(quantity*unit_price) total
  FROM orders JOIN order_item USING(order_id) GROUP BY order_id;
\echo Customer-wise totals
SELECT c.name, COALESCE(SUM(t.total),0) total FROM customer c LEFT JOIN order_total t USING(customer_id)
  GROUP BY c.customer_id ORDER BY total DESC;
\echo Products never ordered (correlated subquery)
SELECT name FROM product p WHERE NOT EXISTS (SELECT 1 FROM order_item i WHERE i.product_id=p.product_id);
\echo Highest-value order (non-correlated subquery)
SELECT * FROM order_total WHERE total = (SELECT MAX(total) FROM order_total);
\echo Monthly revenue
SELECT to_char(order_date,'YYYY-MM') AS month, SUM(total) revenue FROM order_total GROUP BY 1 ORDER BY 1;
\echo Category-wise sales above 1000
SELECT category, SUM(quantity*unit_price) sales FROM product INNER JOIN order_item USING(product_id)
  GROUP BY category HAVING SUM(quantity*unit_price) > 1000 ORDER BY sales DESC;
\echo Customers spending above average
SELECT c.name, SUM(t.total) total FROM customer c JOIN order_total t USING(customer_id) GROUP BY c.customer_id
  HAVING SUM(t.total) > (SELECT AVG(s) FROM (SELECT SUM(total) s FROM order_total GROUP BY customer_id) x);

-- OUTPUT
-- CREATE TABLE
-- CREATE TABLE
-- CREATE TABLE
-- CREATE TABLE
-- INSERT 0 4
-- INSERT 0 5
-- INSERT 0 4
-- INSERT 0 6
-- CREATE VIEW
-- Customer-wise totals
--  name  |  total
-- -------+----------
--  Asha  | 57000.00
--  Neha  |   800.00
--  Ravi  |   600.00
--  Arjun |        0
-- (4 rows)
--
-- Products never ordered (correlated subquery)
--  name
-- ------
--  Desk
-- (1 row)
--
-- Highest-value order (non-correlated subquery)
--  order_id | customer_id | order_date |  total
-- ----------+-------------+------------+----------
--         1 |           1 | 2026-10-05 | 51000.00
-- (1 row)
--
-- Monthly revenue
--   month  | revenue
-- ---------+----------
--  2026-10 | 51600.00
--  2026-11 |  6800.00
-- (2 rows)
--
-- Category-wise sales above 1000
--   category   |  sales
-- -------------+----------
--  Electronics | 51500.00
--  Furniture   |  6000.00
-- (2 rows)
--
-- Customers spending above average
--  name |  total
-- ------+----------
--  Asha | 57000.00
-- (1 row)
