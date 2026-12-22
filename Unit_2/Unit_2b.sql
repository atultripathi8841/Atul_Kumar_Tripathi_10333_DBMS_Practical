-- Name: Atul Kumar Tripathi
-- ERP: RU-25-10333
-- Unit Number: 2
-- Question Number: 2.3
-- Practical Title: Relational Algebra Query Workbench

CREATE TABLE department(dept_id INT PRIMARY KEY, dept_name VARCHAR(40));
CREATE TABLE student(student_id INT PRIMARY KEY, name VARCHAR(40), dept_id INT REFERENCES department);
CREATE TABLE course(course_id INT PRIMARY KEY, title VARCHAR(40), dept_id INT REFERENCES department);
CREATE TABLE enrollment(student_id INT REFERENCES student, course_id INT REFERENCES course,
  grade CHAR(2), PRIMARY KEY(student_id, course_id));
INSERT INTO department VALUES (1,'CS'),(2,'Maths');
INSERT INTO student VALUES (1,'Asha',1),(2,'Ravi',1),(3,'Neha',2);
INSERT INTO course VALUES (10,'DBMS',1),(11,'OS',1),(20,'Algebra',2),(21,'Topology',2);
INSERT INTO enrollment VALUES (1,10,'A'),(1,11,'B'),(2,10,'B'),(3,20,'A');

\echo Intermediate: sigma dept_name=CS
SELECT * FROM department WHERE dept_name='CS';
\echo Result
SELECT name FROM student NATURAL JOIN (SELECT * FROM department WHERE dept_name='CS') d ORDER BY name;

\echo Intermediate: student_ids enrolled in DBMS
SELECT student_id FROM enrollment JOIN course USING(course_id) WHERE title='DBMS';
\echo Result
SELECT name FROM student WHERE student_id IN
 (SELECT student_id FROM enrollment JOIN course USING(course_id) WHERE title='DBMS') ORDER BY name;

\echo Intermediate: all course_ids, then enrolled course_ids
SELECT course_id FROM course ORDER BY 1;
SELECT DISTINCT course_id FROM enrollment ORDER BY 1;
\echo Result
SELECT course_id FROM course EXCEPT SELECT course_id FROM enrollment ORDER BY 1;

SELECT name FROM student s WHERE NOT EXISTS (
  SELECT course_id FROM course WHERE dept_id=1
  EXCEPT SELECT course_id FROM enrollment e WHERE e.student_id=s.student_id);

SELECT student_id FROM enrollment WHERE course_id=11
UNION SELECT student_id FROM enrollment WHERE course_id=20 ORDER BY 1;

-- OUTPUT
-- CREATE TABLE
-- CREATE TABLE
-- CREATE TABLE
-- CREATE TABLE
-- INSERT 0 2
-- INSERT 0 3
-- INSERT 0 4
-- INSERT 0 4
-- Intermediate: sigma dept_name=CS
--  dept_id | dept_name
-- ---------+-----------
--        1 | CS
-- (1 row)
--
-- Result
--  name
-- ------
--  Asha
--  Ravi
-- (2 rows)
--
-- Intermediate: student_ids enrolled in DBMS
--  student_id
-- ------------
--           1
--           2
-- (2 rows)
--
-- Result
--  name
-- ------
--  Asha
--  Ravi
-- (2 rows)
--
-- Intermediate: all course_ids, then enrolled course_ids
--  course_id
-- -----------
--         10
--         11
--         20
--         21
-- (4 rows)
--
--  course_id
-- -----------
--         10
--         11
--         20
-- (3 rows)
--
-- Result
--  course_id
-- -----------
--         21
-- (1 row)
--
--  name
-- ------
--  Asha
-- (1 row)
--
--  student_id
-- ------------
--           1
--           3
-- (2 rows)
