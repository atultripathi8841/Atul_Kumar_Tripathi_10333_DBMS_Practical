-- Name: Atul Kumar Tripathi
-- ERP: RU-25-10333
-- Unit Number: 5
-- Question Number: 5.1
-- Practical Title: PL/pgSQL Stored Procedure and Function Toolkit

CREATE TABLE employee(emp_id INT PRIMARY KEY, name TEXT NOT NULL, dept TEXT NOT NULL,
  basic NUMERIC CHECK (basic>0), allowance NUMERIC DEFAULT 0, deduction NUMERIC DEFAULT 0);
CREATE TABLE salary_transaction(txn_id SERIAL PRIMARY KEY, emp_id INT REFERENCES employee,
  pay_month DATE, net_salary NUMERIC, UNIQUE(emp_id, pay_month));
INSERT INTO employee VALUES (1,'Asha','IT',50000,5000,2000),(2,'Ravi','IT',40000,4000,1500),(3,'Neha','HR',45000,3000,1000);

CREATE FUNCTION net_salary(b NUMERIC, a NUMERIC, d NUMERIC) RETURNS NUMERIC LANGUAGE plpgsql AS $$
BEGIN
  IF b <= 0 OR a < 0 OR d < 0 OR d > b + a THEN
    RAISE EXCEPTION 'Invalid salary values';
  END IF;
  RETURN b + a - d;
END $$;

CREATE PROCEDURE process_payroll(p_dept TEXT, p_month DATE) LANGUAGE plpgsql AS $$
DECLARE cur CURSOR FOR SELECT * FROM employee WHERE dept = p_dept ORDER BY emp_id;
  r employee%ROWTYPE; n INT := 0;
BEGIN
  OPEN cur;
  LOOP
    FETCH cur INTO r;
    EXIT WHEN NOT FOUND;
    BEGIN
      INSERT INTO salary_transaction(emp_id, pay_month, net_salary)
      VALUES (r.emp_id, p_month, net_salary(r.basic, r.allowance, r.deduction));
      n := n + 1;
    EXCEPTION WHEN unique_violation THEN
      RAISE NOTICE 'Employee % already paid for %', r.emp_id, p_month;
    END;
  END LOOP;
  CLOSE cur;
  IF n = 0 THEN RAISE NOTICE 'No new payments for department %', p_dept;
  ELSE RAISE NOTICE '% payments processed', n;
  END IF;
END $$;

CALL process_payroll('IT','2026-12-01');
CALL process_payroll('IT','2026-12-01');
CALL process_payroll('Sales','2026-12-01');
SELECT net_salary(-100,0,0);
SELECT * FROM salary_transaction ORDER BY txn_id;

-- OUTPUT
-- CREATE TABLE
-- CREATE TABLE
-- INSERT 0 3
-- CREATE FUNCTION
-- CREATE PROCEDURE
-- NOTICE:  2 payments processed
-- CALL
-- NOTICE:  Employee 1 already paid for 2026-12-01
-- NOTICE:  Employee 2 already paid for 2026-12-01
-- NOTICE:  No new payments for department IT
-- CALL
-- NOTICE:  No new payments for department Sales
-- CALL
-- ERROR:  Invalid salary values
-- CONTEXT:  PL/pgSQL function net_salary(numeric,numeric,numeric) line 4 at RAISE
--  txn_id | emp_id | pay_month  | net_salary
-- --------+--------+------------+------------
--       1 |      1 | 2026-12-01 |      53000
--       2 |      2 | 2026-12-01 |      42500
-- (2 rows)
