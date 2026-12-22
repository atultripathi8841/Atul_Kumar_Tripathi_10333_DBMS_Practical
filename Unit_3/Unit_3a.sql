-- Name: Atul Kumar Tripathi
-- ERP: RU-25-10333
-- Unit Number: 3
-- Question Number: 3.1
-- Practical Title: Academic Records: DDL, DML and Constraints

CREATE TABLE department(dept_id INT PRIMARY KEY, dept_name VARCHAR(40) NOT NULL UNIQUE);
CREATE TABLE student(student_id INT PRIMARY KEY, name VARCHAR(40) NOT NULL,
  email VARCHAR(60) UNIQUE, dept_id INT NOT NULL REFERENCES department);
CREATE TABLE faculty(faculty_id INT PRIMARY KEY, name VARCHAR(40) NOT NULL, dept_id INT REFERENCES department);
CREATE TABLE course(course_id INT PRIMARY KEY, title VARCHAR(40) NOT NULL,
  credits INT CHECK (credits BETWEEN 1 AND 6), faculty_id INT REFERENCES faculty);
CREATE TABLE enrollment(student_id INT REFERENCES student ON DELETE CASCADE, course_id INT REFERENCES course,
  marks INT CHECK (marks BETWEEN 0 AND 100), PRIMARY KEY(student_id, course_id));
CREATE TABLE temp_notes(note TEXT);

INSERT INTO department VALUES (1,'CS'),(2,'Maths'),(3,'Physics');
INSERT INTO student SELECT i, n, lower(n)||'@example.com', 1+(i%3)
  FROM unnest(ARRAY['Asha','Ravi','Neha','Arjun','Sara','Kabir','Isha','Manav']) WITH ORDINALITY t(n,i);
INSERT INTO faculty VALUES (1,'Dr. Rao',1),(2,'Dr. Sen',2),(3,'Dr. Iyer',3),(4,'Dr. Khan',1);
INSERT INTO course VALUES (1,'DBMS',4,1),(2,'OS',4,4),(3,'Algebra',3,2),(4,'Calculus',3,2),(5,'Optics',3,3),(6,'Networks',4,4);
INSERT INTO enrollment VALUES (1,1,85),(1,2,78),(2,3,66),(2,4,72),(3,5,91),(3,1,55),
  (4,2,60),(5,3,88),(6,6,74),(7,1,95),(8,5,48),(8,6,69);

ALTER TABLE student ADD COLUMN phone VARCHAR(15);
ALTER TABLE course ALTER COLUMN title TYPE VARCHAR(80);
DROP TABLE temp_notes;
UPDATE enrollment SET marks = marks + 5 WHERE marks < 60;
DELETE FROM student WHERE student_id = 8;

INSERT INTO student(student_id,name,email,dept_id) VALUES (9,'X','asha@example.com',1);
INSERT INTO enrollment VALUES (1,3,150);
DELETE FROM department WHERE dept_id = 1;

SELECT * FROM student ORDER BY student_id;
SELECT * FROM enrollment ORDER BY 1,2;

-- OUTPUT
-- CREATE TABLE
-- CREATE TABLE
-- CREATE TABLE
-- CREATE TABLE
-- CREATE TABLE
-- CREATE TABLE
-- INSERT 0 3
-- INSERT 0 8
-- INSERT 0 4
-- INSERT 0 6
-- INSERT 0 12
-- ALTER TABLE
-- ALTER TABLE
-- DROP TABLE
-- UPDATE 2
-- DELETE 1
-- ERROR:  duplicate key value violates unique constraint "student_email_key"
-- DETAIL:  Key (email)=(asha@example.com) already exists.
-- ERROR:  new row for relation "enrollment" violates check constraint "enrollment_marks_check"
-- DETAIL:  Failing row contains (1, 3, 150).
-- ERROR:  update or delete on table "department" violates foreign key constraint "student_dept_id_fkey" on table "student"
-- DETAIL:  Key (dept_id)=(1) is still referenced from table "student".
--  student_id | name  |       email       | dept_id | phone
-- ------------+-------+-------------------+---------+-------
--           1 | Asha  | asha@example.com  |       2 |
--           2 | Ravi  | ravi@example.com  |       3 |
--           3 | Neha  | neha@example.com  |       1 |
--           4 | Arjun | arjun@example.com |       2 |
--           5 | Sara  | sara@example.com  |       3 |
--           6 | Kabir | kabir@example.com |       1 |
--           7 | Isha  | isha@example.com  |       2 |
-- (7 rows)
--
--  student_id | course_id | marks
-- ------------+-----------+-------
--           1 |         1 |    85
--           1 |         2 |    78
--           2 |         3 |    66
--           2 |         4 |    72
--           3 |         1 |    60
--           3 |         5 |    91
--           4 |         2 |    60
--           5 |         3 |    88
--           6 |         6 |    74
--           7 |         1 |    95
-- (10 rows)
