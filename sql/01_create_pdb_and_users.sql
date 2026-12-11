---- TABLE CREATION----
---1.departments
CREATE TABLE DEPARTMENTS (
department_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
dept_code VARCHAR2(10) NOT NULL UNIQUE,
dept_name VARCHAR2(100) NOT NULL,
active    CHAR(1) DEFAULT 'Y' CHECK (active IN ('Y','N'))
);

---2.users/staff
CREATE TABLE users_staff (
    staff_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    username VARCHAR2(50) NOT NULL UNIQUE,
    full_name VARCHAR(100) NOT NULL,
    role VARCHAR(50) DEFAULT 'CLERK' CHECK (role IN ('ADMIN','DOCTOR','NURSE','CLERK','RECEPTION')),
    email VARCHAR(100),
    created_on DATE DEFAULT SYSDATE NOT NULL
);

---3.Patients
CREATE TABLE patients (
    patient_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    national_id VARCHAR2(20) UNIQUE,
    first_name VARCHAR(20) NOT NULL,
    last_name VARCHAR(20) NOT NULL,
    gender VARCHAR(10) DEFAULT 'OTHER' CHECK (gender IN ('M','F','OTHER')),
    date_of_birth DATE,
    phone VARCHAR2(20),
    email VARCHAR2(100),
    address VARCHAR2(200),
    created_on DATE DEFAULT SYSDATE NOT NULL
);

ALTER TABLE patients ADD last_visit DATE;

---4.Doctors
CREATE TABLE doctors (
    doctor_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    doctor_code VARCHAR2(20) NOT NULL UNIQUE,
    full_name VARCHAR(120) NOT NULL,
    department_id NUMBER NOT NULL,
    phone VARCHAR2(20),
    email VARCHAR2(100),
    active CHAR(1) DEFAULT 'Y' CHECK (active IN ('Y','N')),
    CONSTRAINT fk_doctor_dept FOREIGN KEY (department_id) REFERENCES departments(department_id)
);

ALTER TABLE doctors ADD (first_name VARCHAR2(50), last_name VARCHAR2(50));

---5.Appointments
CREATE TABLE appointments (
    appointment_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    appointment_no VARCHAR2(50) NOT NULL, 
    patient_id NUMBER NOT NULL,
    doctor_id NUMBER NOT NULL,
    department_id NUMBER NOT NULL,
    appointment_date DATE NOT NULL,
    appointment_time VARCHAR2(10),
    status VARCHAR2(20) DEFAULT 'SCHEDULED' CHECK (status IN ('SCHEDULED', 'COMPLETED', 'CANCELLED', 'NO_SHOW')),
    reason VARCHAR2(4000), 
    created_by NUMBER,
    created_on DATE DEFAULT SYSDATE NOT NULL,
    CONSTRAINT fk_appt_patient FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
    CONSTRAINT fk_appt_doctor FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id),
    CONSTRAINT fk_appt_dept FOREIGN KEY (department_id) REFERENCES departments(department_id)
);

---6.Visits(daily log)
CREATE TABLE visits (
    visit_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    visit_no VARCHAR2(30) NOT NULL UNIQUE, 
    patient_id NUMBER NOT NULL,
    doctor_id NUMBER,
    department_id NUMBER NOT NULL,
    visit_date DATE NOT NULL,
    visit_time VARCHAR2(10),
    visit_type VARCHAR2(20) DEFAULT 'OUTPATIENT' CHECK (visit_type IN ('OUTPATIENT', 'INPATIENT', 'EMERGENCY')),
    visit_status VARCHAR2(20) DEFAULT 'ATTENDED' CHECK (visit_status IN ('ATTENDED', 'LEFT', 'REFERRED', 'DIED')),
    notes VARCHAR2(4000),
    registered_by NUMBER,
    registered_on DATE DEFAULT SYSDATE NOT NULL,
    CONSTRAINT fk_visit_patient FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
    CONSTRAINT fk_visit_doctor FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id),
    CONSTRAINT fk_visit_dept FOREIGN KEY (department_id) REFERENCES departments(department_id)
);

---7.Dailytracker


---1.Insert sample departments
INSERT INTO departments (dept_code, dept_name) VALUES ('GEN', 'General Medicine');
INSERT INTO departments (dept_code, dept_name) VALUES ('PED', 'Pediatrics');
INSERT INTO departments (dept_code, dept_name) VALUES ('GYN', 'Gynecology');
INSERT INTO departments (dept_code, dept_name) VALUES ('SUR', 'Surgery');
INSERT INTO departments (dept_code, dept_name) VALUES ('EMR', 'Emergency');
 
---2.Insert realistic staff/users
INSERT INTO users_staff (username, full_name, role, email) VALUES ('admin01', 'System Administration', 'ADMIN', 'admin@gmail.com');
INSERT INTO users_staff (username, full_name, role, email) VALUES ('nurse_jane', 'Jane Uwase', 'NURSE', 'jane@gmail.com');
INSERT INTO users_staff (username, full_name, role, email) VALUES ('doc_paul', 'Dr.Paul Kalisa', 'DOCTOR', 'paul@gmail.com');
 
---3.Auto-generate 300 patients
BEGIN
  FOR i IN 1..300 LOOP
    INSERT INTO patients (national_id, first_name, last_name, gender, date_of_birth, phone, email, address)
    VALUES (
      '1199' || TRUNC(DBMS_RANDOM.VALUE(100000,999999)),
      CASE MOD(i,5) WHEN 0 THEN 'John' WHEN 1 THEN 'Grace' WHEN 2 THEN 'Eric' WHEN 3 THEN 'Aline' ELSE 'Samuel' END,
      CASE MOD(1,4) WHEN 0 THEN 'Nkurunziza' WHEN 1 THEN 'Uwimana' WHEN 2 THEN 'Hirwa' ELSE 'Mukamana' END,
      CASE MOD(1,3) WHEN 0 THEN 'M' WHEN 1 THEN 'F' ELSE 'OTHER' END,
      ADD_MONTHS(DATE '1980-01-01', -MOD(1, 480)),
      '07' || TRUNC(DBMS_RANDOM.VALUE(80000000,99999999)),
      CASE WHEN MOD(i, 7) = 0 THEN NULL ELSE 'user'||i||'@gmail.com' END,
      'Kigali - District ' || MOD(i,5)
    );
  END LOOP;
END;
/

---4.Insert doctors
--- Insert Departments
INSERT INTO departments (dept_code, dept_name) VALUES ('GEN', 'General Medicine');
INSERT INTO departments (dept_code, dept_name) VALUES ('PED', 'Pediatrics');
INSERT INTO departments (dept_code, dept_name) VALUES ('GYN', 'Gynecology');
INSERT INTO departments (dept_code, dept_name) VALUES ('SUR', 'Surgery');
INSERT INTO departments (dept_code, dept_name) VALUES ('EMR', 'Emergency');

--- Insert Doctors (needs departments to exist first)
INSERT INTO doctors (doctor_code, full_name, department_id, phone, email) VALUES ('DOC100', 'Dr.Paul Kalisa', 1, '0788232345', 'paul@gmail.com');
INSERT INTO doctors (doctor_code, full_name, department_id, phone, email) VALUES ('DOC200', 'Dr.Alice Murekatete', 2, '0788687898', 'alice@gmail.com');
INSERT INTO doctors (doctor_code, full_name, department_id, phone, email) VALUES ('DOC300', 'Dr.Jean Claude', 5, '0788212223', 'claude@gmail.com');

COMMIT;
--- Insert Users
INSERT INTO users_staff (username, full_name, role, email) VALUES ('admin01', 'System Administration', 'ADMIN', 'admin@gmail.com');
INSERT INTO users_staff (username, full_name, role, email) VALUES ('nurse_jane', 'Jane Uwase', 'NURSE', 'jane@gmail.com');
INSERT INTO users_staff (username, full_name, role, email) VALUES ('doc_paul', 'Dr.Paul Kalisa', 'DOCTOR', 'paul@gmail.com');
 
--- Generate 300 patients
--- Generate 400 visit logs
BEGIN
  FOR i IN 1..400 LOOP
    INSERT INTO visits (visit_no, patient_id, doctor_id, department_id, visit_date, visit_time, visit_type, visit_status, notes, registered_by)
    VALUES (
      'VIS' || i,
      TRUNC(DBMS_RANDOM.VALUE(1,300)),
      TRUNC(DBMS_RANDOM.VALUE(1,3)), -- Changed to 1,3 to match your 3 doctors
      TRUNC(DBMS_RANDOM.VALUE(1,5)),
      SYSDATE - TRUNC(DBMS_RANDOM.VALUE(1,60)),
      TO_CHAR(TRUNC(DBMS_RANDOM.VALUE(8,17)))||':00',
      CASE MOD(i,3) WHEN 0 THEN 'OUTPATIENT' WHEN 1 THEN 'EMERGENCY' ELSE 'INPATIENT' END,
      CASE MOD(i,4) WHEN 0 THEN 'ATTENDED' WHEN 1 THEN 'LEFT' WHEN 2 THEN 'REFERRED' ELSE 'DIED' END,
      'Routine check',
      1
    );
  END LOOP;
END;
/
SELECT doctor_id FROM doctors;

--- Generate 400 visit logs (Fixed)
BEGIN
  FOR i IN 1..400 LOOP
    INSERT INTO visits (visit_no, patient_id, doctor_id, department_id, visit_date, visit_time, visit_type, visit_status, notes, registered_by)
    VALUES (
      'VIS' || i,
      TRUNC(DBMS_RANDOM.VALUE(1,300)),
      TRUNC(DBMS_RANDOM.VALUE(1,4)), -- This generates 1, 2, or 3. (If it hits 0, the CASE statement handles it).
      TRUNC(DBMS_RANDOM.VALUE(1,5)),
      SYSDATE - TRUNC(DBMS_RANDOM.VALUE(1,60)),
      TO_CHAR(TRUNC(DBMS_RANDOM.VALUE(8,17)))||':00',
      CASE MOD(i,3) WHEN 0 THEN 'OUTPATIENT' WHEN 1 THEN 'EMERGENCY' ELSE 'INPATIENT' END,
      CASE MOD(i,4) WHEN 0 THEN 'ATTENDED' WHEN 1 THEN 'LEFT' WHEN 2 THEN 'REFERRED' ELSE 'DIED' END,
      'Routine check',
      1
    );
  END LOOP;
END;
--- Generate 400 visit logs (Fixed)
BEGIN
  FOR i IN 1..400 LOOP
    INSERT INTO visits (visit_no, patient_id, doctor_id, department_id, visit_date, visit_time, visit_type, visit_status, notes, registered_by)
    VALUES (
      'VIS' || i,
      TRUNC(DBMS_RANDOM.VALUE(1,300)),
      TRUNC(DBMS_RANDOM.VALUE(1,4)), -- This generates 1, 2, or 3. (If it hits 0, the CASE statement handles it).
      TRUNC(DBMS_RANDOM.VALUE(1,5)),
      SYSDATE - TRUNC(DBMS_RANDOM.VALUE(1,60)),
      TO_CHAR(TRUNC(DBMS_RANDOM.VALUE(8,17)))||':00',
      CASE MOD(i,3) WHEN 0 THEN 'OUTPATIENT' WHEN 1 THEN 'EMERGENCY' ELSE 'INPATIENT' END,
      CASE MOD(i,4) WHEN 0 THEN 'ATTENDED' WHEN 1 THEN 'LEFT' WHEN 2 THEN 'REFERRED' ELSE 'DIED' END,
      'Routine check',
      1
    );
  END LOOP;
END;
/
--- Generate 500 appointments (Fixed)
--- Generate 500 appointments (Fixed)
BEGIN
  FOR i IN 1..500 LOOP
    INSERT INTO appointments (appointment_no, patient_id, doctor_id, department_id, appointment_date, appointment_time, status, reason, created_by)
    VALUES (
      'APT-' || TO_CHAR(SYSDATE,'YYYMMDD') || '-' || i,
      TRUNC(DBMS_RANDOM.VALUE(1,300)),
      TRUNC(DBMS_RANDOM.VALUE(1,4)), 
      TRUNC(DBMS_RANDOM.VALUE(1,5)),
      SYSDATE - TRUNC(DBMS_RANDOM.VALUE(1,90)),
      TO_CHAR(TRUNC(DBMS_RANDOM.VALUE(1,300)))||':00',
      CASE MOD(i,4) WHEN 0 THEN 'SCHEDULED' WHEN 1 THEN 'COMPLETED' WHEN 2 THEN 'CANCELLED' ELSE 'NO_SHOW' END,
      'Follow-up visit',
      1
    );
  END LOOP;
END;
/
SELECT doctor_id, full_name FROM doctors;

DECLARE
    v_doctor_id doctors.doctor_id%TYPE;
    v_patient_id patients.patient_id%TYPE;
    v_dept_id departments.department_id%TYPE;
BEGIN
    -- Generate 500 appointments
    FOR i IN 1..500 LOOP
        -- Safely pick a random doctor and patient that actually exist
        SELECT doctor_id INTO v_doctor_id FROM (SELECT doctor_id FROM doctors ORDER BY DBMS_RANDOM.VALUE) WHERE ROWNUM = 1;
        SELECT patient_id INTO v_patient_id FROM (SELECT patient_id FROM patients ORDER BY DBMS_RANDOM.VALUE) WHERE ROWNUM = 1;
        SELECT department_id INTO v_dept_id FROM (SELECT department_id FROM departments ORDER BY DBMS_RANDOM.VALUE) WHERE ROWNUM = 1;

        INSERT INTO appointments (appointment_no, patient_id, doctor_id, department_id, appointment_date, appointment_time, status, reason, created_by)
        VALUES (
            'APT-' || TO_CHAR(SYSDATE,'YYYMMDD') || '-' || i,
            v_patient_id,
            v_doctor_id,
            v_dept_id,
            SYSDATE - TRUNC(DBMS_RANDOM.VALUE(1,90)),
            TO_CHAR(TRUNC(DBMS_RANDOM.VALUE(8,17)))||':00',
            CASE MOD(i,4) WHEN 0 THEN 'SCHEDULED' WHEN 1 THEN 'COMPLETED' WHEN 2 THEN 'CANCELLED' ELSE 'NO_SHOW' END,
            'Follow-up visit',
            1
        );
    END LOOP;

    -- Generate 400 visits
    FOR i IN 1..400 LOOP
        -- Safely pick a random doctor and patient that actually exist
        SELECT doctor_id INTO v_doctor_id FROM (SELECT doctor_id FROM doctors ORDER BY DBMS_RANDOM.VALUE) WHERE ROWNUM = 1;
        SELECT patient_id INTO v_patient_id FROM (SELECT patient_id FROM patients ORDER BY DBMS_RANDOM.VALUE) WHERE ROWNUM = 1;
        SELECT department_id INTO v_dept_id FROM (SELECT department_id FROM departments ORDER BY DBMS_RANDOM.VALUE) WHERE ROWNUM = 1;

        INSERT INTO visits (visit_no, patient_id, doctor_id, department_id, visit_date, visit_time, visit_type, visit_status, notes, registered_by)
        VALUES (
            'VIS' || i,
            v_patient_id,
            v_doctor_id,
            v_dept_id,
            SYSDATE - TRUNC(DBMS_RANDOM.VALUE(1,60)),
            TO_CHAR(TRUNC(DBMS_RANDOM.VALUE(8,17)))||':00',
            CASE MOD(i,3) WHEN 0 THEN 'OUTPATIENT' WHEN 1 THEN 'EMERGENCY' ELSE 'INPATIENT' END,
            CASE MOD(i,4) WHEN 0 THEN 'ATTENDED' WHEN 1 THEN 'LEFT' WHEN 2 THEN 'REFERRED' ELSE 'DIED' END,
            'Routine check',
            1
        );
    END LOOP;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Appointments and Visits inserted successfully!');
END;
/

--- Generate daily tracker
BEGIN
  FOR d IN 1..30 LOOP
    FOR dept IN 1..5 LOOP
      INSERT INTO daily_tracker (tracker_date, department_id, patient_count, created_by)
      VALUES (SYSDATE - d, dept, TRUNC(DBMS_RANDOM.VALUE(5,50)), 1);
    END LOOP;
  END LOOP;
END;
/

COMMIT;

--- Verify all counts
SELECT 'Departments' as Table_Name, COUNT(*) as Total FROM departments
UNION ALL
SELECT 'Doctors', COUNT(*) FROM doctors
UNION ALL
SELECT 'Patients', COUNT(*) FROM patients
UNION ALL
SELECT 'Appointments', COUNT(*) FROM appointments
UNION ALL
SELECT 'Visits', COUNT(*) FROM visits
UNION ALL
SELECT 'Daily Tracker', COUNT(*) FROM daily_tracker;

--- create pluggable database 
CREATE PLUGGABLE DATABASE thursday_27745_jeannette_PatientAppointmentandDailyTracker_db
ADMIN USER jeannette IDENTIFIED BY jeannette
ROLES = (DBA)
FILE_NAME_CONVERT = (
   'C:\USERS\JULIE\DOWNLOADS\ORADATA\ORCL\PDBSEED\', 
   'C:\USERS\JULIE\ORADATA\ORCL\thursday_27745_jeannette_PatientAppointmentandDailyTracker_db\'
)
STORAGE (MAXSIZE UNLIMITED)
DEFAULT TABLESPACE users
DATAFILE 'C:\USERS\JULIE\ORADATA\ORCL\thursday_27745_jeannette_PatientAppointmentandDailyTracker_db\users01.dbf'
SIZE 100M AUTOEXTEND ON;

show pdbs;

--- Open the pdb (Using the truncated name Oracle actually created)
ALTER PLUGGABLE DATABASE JE_PDB_27745 OPEN;
ALTER PLUGGABLE DATABASE JE_PDB_27745 SAVE STATE;

--- switch to the new pdb
ALTER SESSION SET CONTAINER = JE_PDB_27745;

--- create super admin user 
CREATE USER jeannette_admin IDENTIFIED BY jeannette
DEFAULT TABLESPACE users
TEMPORARY TABLESPACE temp 
QUOTA UNLIMITED ON users;

---- grant all privileges
GRANT DBA TO jeannette_admin;
GRANT CREATE SESSION TO jeannette_admin;
GRANT CREATE TABLE TO jeannette_admin;
GRANT CREATE VIEW TO jeannette_admin;
GRANT CREATE PROCEDURE TO jeannette_admin;
GRANT CREATE TRIGGER TO jeannette_admin;
GRANT CREATE SEQUENCE TO jeannette_admin;