-- Name: Atul Kumar Tripathi
-- ERP: RU-25-10333
-- Unit Number: 4
-- Question Number: 4.1
-- Practical Title: Functional Dependency and Candidate-Key Analyzer

CREATE TABLE fd(lhs TEXT[], rhs TEXT[]);
INSERT INTO fd VALUES ('{student_id}','{student_name,dept_id}'),('{dept_id}','{dept_name}'),
 ('{course_id}','{course_name,faculty_id}'),('{faculty_id}','{faculty_name}'),('{student_id,course_id}','{grade}');

CREATE FUNCTION closure(attrs TEXT[]) RETURNS TEXT[] LANGUAGE plpgsql AS $$
DECLARE result TEXT[] := attrs; f RECORD; changed BOOLEAN := TRUE;
BEGIN
  WHILE changed LOOP
    changed := FALSE;
    FOR f IN SELECT * FROM fd LOOP
      IF f.lhs <@ result AND NOT f.rhs <@ result THEN
        result := ARRAY(SELECT DISTINCT unnest(result || f.rhs) ORDER BY 1);
        changed := TRUE;
      END IF;
    END LOOP;
  END LOOP;
  RETURN result;
END $$;

SELECT a AS attributes, closure(a) AS closure, cardinality(closure(a)) = 9 AS is_super_key
FROM (VALUES ('{student_id}'::TEXT[]),('{course_id}'),('{student_id,course_id}'),('{student_id,course_id,grade}')) v(a);

-- OUTPUT
-- CREATE TABLE
-- INSERT 0 5
-- CREATE FUNCTION
--           attributes          |                                             closure                                             | is_super_key
-- ------------------------------+-------------------------------------------------------------------------------------------------+--------------
--  {student_id}                 | {dept_id,dept_name,student_id,student_name}                                                     | f
--  {course_id}                  | {course_id,course_name,faculty_id,faculty_name}                                                 | f
--  {student_id,course_id}       | {course_id,course_name,dept_id,dept_name,faculty_id,faculty_name,grade,student_id,student_name} | t
--  {student_id,course_id,grade} | {course_id,course_name,dept_id,dept_name,faculty_id,faculty_name,grade,student_id,student_name} | t
-- (4 rows)
