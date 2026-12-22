-- Name: Atul Kumar Tripathi
-- ERP: RU-25-10333
-- Unit Number: 1
-- Question Number: 1.2
-- Practical Title: Relational Database Design for a Clinic

CREATE TABLE patient(patient_id INT PRIMARY KEY, name VARCHAR(50) NOT NULL, dob DATE, phone VARCHAR(15) UNIQUE);
CREATE TABLE doctor(doctor_id INT PRIMARY KEY, name VARCHAR(50) NOT NULL, speciality VARCHAR(40));
CREATE TABLE appointment(appt_id INT PRIMARY KEY, patient_id INT NOT NULL REFERENCES patient,
  doctor_id INT NOT NULL REFERENCES doctor, appt_time TIMESTAMP NOT NULL, UNIQUE(doctor_id, appt_time));
CREATE TABLE prescription(presc_id INT PRIMARY KEY, appt_id INT NOT NULL REFERENCES appointment,
  medicine VARCHAR(60) NOT NULL, dosage VARCHAR(40));
CREATE TABLE bill(bill_id INT PRIMARY KEY, appt_id INT NOT NULL UNIQUE REFERENCES appointment,
  amount NUMERIC(10,2) CHECK (amount >= 0), paid BOOLEAN DEFAULT FALSE);

INSERT INTO patient VALUES (1,'Meena','1990-04-12','9000000001'),(2,'John','1985-09-30','9000000002');
INSERT INTO doctor VALUES (1,'Dr. Rao','General'),(2,'Dr. Sen','Dermatology');
INSERT INTO appointment VALUES (1,1,1,'2026-12-01 10:00'),(2,2,2,'2026-12-01 11:00');
INSERT INTO prescription VALUES (1,1,'Medicine A','As advised'),(2,2,'Ointment B','As advised');
INSERT INTO bill VALUES (1,1,500,TRUE),(2,2,700,FALSE);

SELECT p.name patient, d.name doctor, a.appt_time, b.amount, b.paid
FROM appointment a JOIN patient p USING(patient_id) JOIN doctor d USING(doctor_id) JOIN bill b USING(appt_id);

SELECT table_name, column_name, data_type, is_nullable FROM information_schema.columns
WHERE table_schema='public' ORDER BY table_name, ordinal_position;

-- OUTPUT
-- CREATE TABLE
-- CREATE TABLE
-- CREATE TABLE
-- CREATE TABLE
-- CREATE TABLE
-- INSERT 0 2
-- INSERT 0 2
-- INSERT 0 2
-- INSERT 0 2
-- INSERT 0 2
--  patient | doctor  |      appt_time      | amount | paid
-- ---------+---------+---------------------+--------+------
--  Meena   | Dr. Rao | 2026-12-01 10:00:00 | 500.00 | t
--  John    | Dr. Sen | 2026-12-01 11:00:00 | 700.00 | f
-- (2 rows)
--
--   table_name  | column_name |          data_type          | is_nullable
-- --------------+-------------+-----------------------------+-------------
--  appointment  | appt_id     | integer                     | NO
--  appointment  | patient_id  | integer                     | NO
--  appointment  | doctor_id   | integer                     | NO
--  appointment  | appt_time   | timestamp without time zone | NO
--  bill         | bill_id     | integer                     | NO
--  bill         | appt_id     | integer                     | NO
--  bill         | amount      | numeric                     | YES
--  bill         | paid        | boolean                     | YES
--  doctor       | doctor_id   | integer                     | NO
--  doctor       | name        | character varying           | NO
--  doctor       | speciality  | character varying           | YES
--  patient      | patient_id  | integer                     | NO
--  patient      | name        | character varying           | NO
--  patient      | dob         | date                        | YES
--  patient      | phone       | character varying           | YES
--  prescription | presc_id    | integer                     | NO
--  prescription | appt_id     | integer                     | NO
--  prescription | medicine    | character varying           | NO
--  prescription | dosage      | character varying           | YES
-- (19 rows)
