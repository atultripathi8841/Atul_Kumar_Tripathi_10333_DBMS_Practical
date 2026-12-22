-- Name: Atul Kumar Tripathi
-- ERP: RU-25-10333
-- Unit Number: 5
-- Question Number: 5.2
-- Practical Title: Automated Audit Trail Using Triggers

DROP ROLE IF EXISTS app_admin, inventory_manager, readonly_auditor;

CREATE TABLE product(product_id INT PRIMARY KEY, name TEXT NOT NULL,
  price NUMERIC CHECK (price>=0), stock INT CHECK (stock>=0));
CREATE TABLE product_audit(audit_id SERIAL PRIMARY KEY, product_id INT, operation TEXT,
  old_price NUMERIC, new_price NUMERIC, old_stock INT, new_stock INT,
  changed_at TIMESTAMPTZ DEFAULT now(), changed_by TEXT);

CREATE FUNCTION audit_product() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  INSERT INTO product_audit(product_id, operation, old_price, new_price, old_stock, new_stock, changed_by)
  VALUES (OLD.product_id, TG_OP, OLD.price, NEW.price, OLD.stock, NEW.stock, session_user);
  RETURN NULL;
END $$;
CREATE TRIGGER trg_product_audit AFTER UPDATE OF price, stock OR DELETE ON product
  FOR EACH ROW EXECUTE FUNCTION audit_product();

CREATE ROLE app_admin;
CREATE ROLE inventory_manager;
CREATE ROLE readonly_auditor;
GRANT SELECT, INSERT, UPDATE, DELETE ON product TO app_admin;
GRANT SELECT ON product_audit TO app_admin;
GRANT USAGE ON SCHEMA public TO app_admin, inventory_manager, readonly_auditor;
GRANT SELECT, UPDATE(price, stock) ON product TO inventory_manager;
GRANT SELECT ON product, product_audit TO readonly_auditor;

INSERT INTO product VALUES (1,'Pen',10,100),(2,'Book',100,50),(3,'Bag',500,20);

SET SESSION AUTHORIZATION inventory_manager;
UPDATE product SET stock = 90 WHERE product_id = 1;
DELETE FROM product WHERE product_id = 2;
SET SESSION AUTHORIZATION readonly_auditor;
SELECT * FROM product ORDER BY 1;
UPDATE product SET price = 1;
SET SESSION AUTHORIZATION app_admin;
DELETE FROM product WHERE product_id = 3;
RESET SESSION AUTHORIZATION;

SELECT * FROM product_audit ORDER BY audit_id;

-- OUTPUT
-- NOTICE:  role "app_admin" does not exist, skipping
-- NOTICE:  role "inventory_manager" does not exist, skipping
-- NOTICE:  role "readonly_auditor" does not exist, skipping
-- DROP ROLE
-- CREATE TABLE
-- CREATE TABLE
-- CREATE FUNCTION
-- CREATE TRIGGER
-- CREATE ROLE
-- CREATE ROLE
-- CREATE ROLE
-- GRANT
-- GRANT
-- GRANT
-- GRANT
-- GRANT
-- INSERT 0 3
-- SET
-- UPDATE 1
-- ERROR:  permission denied for table product
-- SET
--  product_id | name | price | stock
-- ------------+------+-------+-------
--           1 | Pen  |    10 |    90
--           2 | Book |   100 |    50
--           3 | Bag  |   500 |    20
-- (3 rows)
--
-- ERROR:  permission denied for table product
-- SET
-- DELETE 1
-- RESET
--  audit_id | product_id | operation | old_price | new_price | old_stock | new_stock |          changed_at           |    changed_by
-- ----------+------------+-----------+-----------+-----------+-----------+-----------+-------------------------------+-------------------
--         1 |          1 | UPDATE    |        10 |        10 |       100 |        90 | 2026-12-22 16:39:24.402914+00 | inventory_manager
--         2 |          3 | DELETE    |       500 |           |        20 |           | 2026-12-22 16:39:24.404531+00 | app_admin
-- (2 rows)
