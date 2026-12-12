--- Insert Departments & Doctors
INSERT INTO departments (dept_code, dept_name) VALUES ('GEN', 'General Medicine');
INSERT INTO departments (dept_code, dept_name) VALUES ('PED', 'Pediatrics');
INSERT INTO departments (dept_code, dept_name) VALUES ('GYN', 'Gynecology');
INSERT INTO departments (dept_code, dept_name) VALUES ('SUR', 'Surgery');
INSERT INTO departments (dept_code, dept_name) VALUES ('EMR', 'Emergency');

INSERT INTO doctors (doctor_code, full_name, department_id, phone, email) VALUES ('DOC100', 'Dr.Paul Kalisa', 1, '0788232345', 'paul@gmail.com');
INSERT INTO doctors (doctor_code, full_name, department_id, phone, email) VALUES ('DOC200', 'Dr.Alice Murekatete', 2, '0788687898', 'alice@gmail.com');
INSERT INTO doctors (doctor_code, full_name, department_id, phone, email) VALUES ('DOC300', 'Dr.Jean Claude', 5, '0788212223', 'claude@gmail.com');

--- Insert Users
INSERT INTO users_staff (username, full_name, role, email) VALUES ('admin01', 'System Administration', 'ADMIN', 'admin@gmail.com');
INSERT INTO users_staff (username, full_name, role, email) VALUES ('nurse_jane', 'Jane Uwase', 'NURSE', 'jane@gmail.com');
INSERT INTO users_staff (username, full_name, role, email) VALUES ('doc_paul', 'Dr.Paul Kalisa', 'DOCTOR', 'paul@gmail.com');

--- Generate 300 patients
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

--- Generate Appointments and Visits Dynamically
DECLARE
    v_doctor_id doctors.doctor_id%TYPE;
    v_patient_id patients.patient_id%TYPE;
    v_dept_id departments.department_id%TYPE;
BEGIN
    FOR i IN 1..500 LOOP
        SELECT doctor_id INTO v_doctor_id FROM (SELECT doctor_id FROM doctors ORDER BY DBMS_RANDOM.VALUE) WHERE ROWNUM = 1;
        SELECT patient_id INTO v_patient_id FROM (SELECT patient_id FROM patients ORDER BY DBMS_RANDOM.VALUE) WHERE ROWNUM = 1;
        SELECT department_id INTO v_dept_id FROM (SELECT department_id FROM departments ORDER BY DBMS_RANDOM.VALUE) WHERE ROWNUM = 1;
        INSERT INTO appointments (appointment_no, patient_id, doctor_id, department_id, appointment_date, appointment_time, status, reason, created_by)
        VALUES ('APT-' || TO_CHAR(SYSDATE,'YYYMMDD') || '-' || i, v_patient_id, v_doctor_id, v_dept_id, SYSDATE - TRUNC(DBMS_RANDOM.VALUE(1,90)), TO_CHAR(TRUNC(DBMS_RANDOM.VALUE(8,17)))||':00', CASE MOD(i,4) WHEN 0 THEN 'SCHEDULED' WHEN 1 THEN 'COMPLETED' WHEN 2 THEN 'CANCELLED' ELSE 'NO_SHOW' END, 'Follow-up visit', 1);
    END LOOP;

    FOR i IN 1..400 LOOP
        SELECT doctor_id INTO v_doctor_id FROM (SELECT doctor_id FROM doctors ORDER BY DBMS_RANDOM.VALUE) WHERE ROWNUM = 1;
        SELECT patient_id INTO v_patient_id FROM (SELECT patient_id FROM patients ORDER BY DBMS_RANDOM.VALUE) WHERE ROWNUM = 1;
        SELECT department_id INTO v_dept_id FROM (SELECT department_id FROM departments ORDER BY DBMS_RANDOM.VALUE) WHERE ROWNUM = 1;
        INSERT INTO visits (visit_no, patient_id, doctor_id, department_id, visit_date, visit_time, visit_type, visit_status, notes, registered_by)
        VALUES ('VIS' || i, v_patient_id, v_doctor_id, v_dept_id, SYSDATE - TRUNC(DBMS_RANDOM.VALUE(1,60)), TO_CHAR(TRUNC(DBMS_RANDOM.VALUE(8,17)))||':00', CASE MOD(i,3) WHEN 0 THEN 'OUTPATIENT' WHEN 1 THEN 'EMERGENCY' ELSE 'INPATIENT' END, CASE MOD(i,4) WHEN 0 THEN 'ATTENDED' WHEN 1 THEN 'LEFT' WHEN 2 THEN 'REFERRED' ELSE 'DIED' END, 'Routine check', 1);
    END LOOP;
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
