-- Name: Atul Kumar Tripathi
-- ERP: RU-25-10333
-- Unit Number: 1
-- Question Number: 1.1
-- Practical Title: University Database Blueprint

CREATE TABLE department(dept_id INT PRIMARY KEY, dept_name VARCHAR(50) NOT NULL UNIQUE);
CREATE TABLE student(student_id INT PRIMARY KEY, name VARCHAR(50) NOT NULL,
  dept_id INT NOT NULL REFERENCES department);
CREATE TABLE course(course_id INT PRIMARY KEY, title VARCHAR(60) NOT NULL,
  dept_id INT NOT NULL REFERENCES department);
CREATE TABLE enrollment(student_id INT REFERENCES student, course_id INT REFERENCES course,
  grade CHAR(2), PRIMARY KEY(student_id, course_id));
INSERT INTO department VALUES (1,'Computer Science'),(2,'Mathematics');
INSERT INTO student VALUES (101,'Asha',1),(102,'Ravi',2);
INSERT INTO course VALUES (201,'DBMS',1),(202,'Algebra',2);
INSERT INTO enrollment VALUES (101,201,'A'),(102,202,'B');

CREATE VIEW student_result AS
  SELECT s.student_id, s.name, c.title, e.grade
  FROM student s JOIN enrollment e USING(student_id) JOIN course c USING(course_id);
SELECT * FROM student_result ORDER BY student_id;

ALTER TABLE student ADD COLUMN email VARCHAR(80);
SELECT * FROM student_result ORDER BY student_id;

CREATE INDEX idx_student_name ON student(name);
SELECT * FROM student_result WHERE name = 'Asha';

-- OUTPUT
-- CREATE TABLE
-- CREATE TABLE
-- CREATE TABLE
-- CREATE TABLE
-- INSERT 0 2
-- INSERT 0 2
-- INSERT 0 2
-- INSERT 0 2
-- CREATE VIEW
--  student_id | name |  title  | grade
-- ------------+------+---------+-------
--         101 | Asha | DBMS    | A
--         102 | Ravi | Algebra | B
-- (2 rows)
--
-- ALTER TABLE
--  student_id | name |  title  | grade
-- ------------+------+---------+-------
--         101 | Asha | DBMS    | A
--         102 | Ravi | Algebra | B
-- (2 rows)
--
-- CREATE INDEX
--  student_id | name | title | grade
-- ------------+------+-------+-------
--         101 | Asha | DBMS  | A
-- (1 row)
