-- Name: Atul Kumar Tripathi
-- ERP: RU-25-10333
-- Unit Number: 2
-- Question Number: 2.2
-- Practical Title: Relational Model, Keys and Integrity Constraints

CREATE TABLE student(student_id INT PRIMARY KEY, name VARCHAR(50) NOT NULL, email VARCHAR(80) NOT NULL UNIQUE);
CREATE TABLE subject(subject_id INT PRIMARY KEY, subject_name VARCHAR(50) NOT NULL UNIQUE);
CREATE TABLE exam(exam_id INT PRIMARY KEY, subject_id INT NOT NULL REFERENCES subject,
  exam_date DATE NOT NULL, UNIQUE(subject_id, exam_date));
CREATE TABLE question(question_id INT PRIMARY KEY, exam_id INT NOT NULL REFERENCES exam,
  question_text TEXT NOT NULL, correct_option CHAR(1) NOT NULL CHECK (correct_option IN ('A','B','C','D')),
  marks INT NOT NULL CHECK (marks > 0));
CREATE TABLE student_response(student_id INT REFERENCES student, question_id INT REFERENCES question,
  chosen_option CHAR(1) CHECK (chosen_option IN ('A','B','C','D')), PRIMARY KEY(student_id, question_id));

INSERT INTO student VALUES (1,'Asha','asha@example.com'),(2,'Ravi','ravi@example.com');
INSERT INTO subject VALUES (1,'DBMS');
INSERT INTO exam VALUES (1,1,'2026-12-10');
INSERT INTO question VALUES (1,1,'SQL command to read data?','A',1),(2,1,'Key that references another table?','B',1);
INSERT INTO student_response VALUES (1,1,'A'),(1,2,'B'),(2,1,'C');

INSERT INTO student_response VALUES (99,1,'A');
INSERT INTO student_response VALUES (2,2,'Z');
INSERT INTO student VALUES (1,'Dup','dup@example.com');
UPDATE question SET marks = -5 WHERE question_id = 1;

SELECT s.name, SUM(CASE WHEN r.chosen_option=q.correct_option THEN q.marks ELSE 0 END) AS score
FROM student s JOIN student_response r USING(student_id) JOIN question q USING(question_id)
GROUP BY s.name ORDER BY s.name;

-- OUTPUT
-- CREATE TABLE
-- CREATE TABLE
-- CREATE TABLE
-- CREATE TABLE
-- CREATE TABLE
-- INSERT 0 2
-- INSERT 0 1
-- INSERT 0 1
-- INSERT 0 2
-- INSERT 0 3
-- ERROR:  insert or update on table "student_response" violates foreign key constraint "student_response_student_id_fkey"
-- DETAIL:  Key (student_id)=(99) is not present in table "student".
-- ERROR:  new row for relation "student_response" violates check constraint "student_response_chosen_option_check"
-- DETAIL:  Failing row contains (2, 2, Z).
-- ERROR:  duplicate key value violates unique constraint "student_pkey"
-- DETAIL:  Key (student_id)=(1) already exists.
-- ERROR:  new row for relation "question" violates check constraint "question_marks_check"
-- DETAIL:  Failing row contains (1, 1, SQL command to read data?, A, -5).
--  name | score
-- ------+-------
--  Asha |     2
--  Ravi |     0
-- (2 rows)
