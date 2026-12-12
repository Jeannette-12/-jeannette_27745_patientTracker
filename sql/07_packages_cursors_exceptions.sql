---EXPLICIT CURSOR
CREATE OR REPLACE PROCEDURE list_frequent_patients AS
    CURSOR c_patients IS
        SELECT p.patient_id, p.first_name, p.last_name, COUNT(a.appointment_id) AS total_visits
        FROM patients p JOIN appointments a ON p.patient_id = a.patient_id
        GROUP BY p.patient_id, p.first_name, p.last_name HAVING COUNT(a.appointment_id) > 3;
    v_id patients.patient_id%TYPE; v_fn patients.first_name%TYPE; v_ln patients.last_name%TYPE; v_count NUMBER;
BEGIN
    OPEN c_patients;
    LOOP
        FETCH c_patients INTO v_id, v_fn, v_ln, v_count;
        EXIT WHEN c_patients%NOTFOUND;
        DBMS_OUTPUT.PUT_LINE('Patient: ' || v_fn || ' ' || v_ln || ' | Total Visits: ' || v_count);
    END LOOP;
    CLOSE c_patients;
END;
/

---CURSOR FOR LOOP
CREATE OR REPLACE PROCEDURE doctor_visit_summary AS
    CURSOR c_doctors IS
        SELECT d.doctor_id, d.first_name || ' ' || d.last_name AS doctor_name, COUNT(a.appointment_id) AS total_appointments
        FROM doctors d LEFT JOIN appointments a ON d.doctor_id = a.doctor_id
        GROUP BY d.doctor_id, d.first_name, d.last_name;
BEGIN
    FOR doc IN c_doctors LOOP
        DBMS_OUTPUT.PUT_LINE('Doctor: ' || doc.doctor_name || ' | Appointments: ' || doc.total_appointments);
    END LOOP;
END;
/

---PACKAGE SPECIFICATION & BODY
CREATE OR REPLACE PACKAGE hospital_mgmt_pkg IS
    PROCEDURE add_patient (p_patient_id IN OUT NUMBER, p_first_name IN VARCHAR2, p_last_name IN VARCHAR2, p_gender IN VARCHAR2, p_phone IN VARCHAR2, p_message OUT VARCHAR2);
    PROCEDURE schedule_appointment (p_patient_id IN NUMBER, p_doctor_id IN NUMBER, p_date IN DATE, p_notes IN VARCHAR2, p_status OUT VARCHAR2);
    PROCEDURE update_appointment_status (p_appointment_id IN NUMBER, p_new_status IN VARCHAR2, p_feedback OUT VARCHAR2);
    FUNCTION get_patient_age (p_patient_id IN NUMBER) RETURN NUMBER;
    FUNCTION doctor_exists (p_doctor_id IN NUMBER) RETURN NUMBER;
    FUNCTION count_patient_appointments (p_patient_id IN NUMBER) RETURN NUMBER;
    PROCEDURE bulk_insert_daily_visits;
END hospital_mgmt_pkg;
/

CREATE OR REPLACE PACKAGE BODY hospital_mgmt_pkg IS
    PROCEDURE add_patient (p_patient_id IN OUT NUMBER, p_first_name IN VARCHAR2, p_last_name IN VARCHAR2, p_gender IN VARCHAR2, p_phone IN VARCHAR2, p_message OUT VARCHAR2) AS
    BEGIN
        INSERT INTO patients (first_name, last_name, gender, phone) VALUES (p_first_name, p_last_name, p_gender, p_phone) RETURNING patient_id INTO p_patient_id;
        p_message := 'Patient ' || p_first_name || ' added successfully.';
    EXCEPTION WHEN DUP_VAL_ON_INDEX THEN p_message := 'Duplicate patient or phone number.'; WHEN OTHERS THEN p_message := 'Error: ' || SQLERRM;
    END add_patient;
    PROCEDURE schedule_appointment (p_patient_id IN NUMBER, p_doctor_id IN NUMBER, p_date IN DATE, p_notes IN VARCHAR2, p_status OUT VARCHAR2) AS
    BEGIN
        INSERT INTO appointments (patient_id, doctor_id, appointment_date, reason) VALUES (p_patient_id, p_doctor_id, p_date, p_notes);
        p_status := 'Appointment booked successfully';
    EXCEPTION WHEN OTHERS THEN p_status := 'Error: ' || SQLERRM;
    END schedule_appointment;
    PROCEDURE update_appointment_status (p_appointment_id IN NUMBER, p_new_status IN VARCHAR2, p_feedback OUT VARCHAR2) AS
    BEGIN
        UPDATE appointments SET status = p_new_status WHERE appointment_id = p_appointment_id;
        IF SQL%ROWCOUNT = 0 THEN p_feedback := 'Appointment not found.'; ELSE p_feedback := 'Status updated successfully.'; END IF;
    EXCEPTION WHEN OTHERS THEN p_feedback := 'Error: ' || SQLERRM;
    END update_appointment_status;
    FUNCTION get_patient_age (p_patient_id IN NUMBER) RETURN NUMBER IS v_age NUMBER;
    BEGIN
        SELECT TRUNC(MONTHS_BETWEEN(SYSDATE, date_of_birth) / 12) INTO v_age FROM patients WHERE patient_id = p_patient_id;
        RETURN v_age;
    EXCEPTION WHEN NO_DATA_FOUND THEN RETURN -1; WHEN OTHERS THEN RETURN -2;
    END get_patient_age;
    FUNCTION doctor_exists (p_doctor_id IN NUMBER) RETURN NUMBER IS v_count NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_count FROM doctors WHERE doctor_id = p_doctor_id;
        RETURN CASE WHEN v_count > 0 THEN 1 ELSE 0 END;
    EXCEPTION WHEN OTHERS THEN RETURN -1;
    END doctor_exists;
    FUNCTION count_patient_appointments (p_patient_id IN NUMBER) RETURN NUMBER IS v_total NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_total FROM appointments WHERE patient_id = p_patient_id;
        RETURN v_total;
    EXCEPTION WHEN OTHERS THEN RETURN -1;
    END count_patient_appointments;
    PROCEDURE bulk_insert_daily_visits AS
        TYPE visit_rec IS RECORD (patient_id NUMBER, doctor_id NUMBER, visit_date DATE);
        TYPE visit_table IS TABLE OF visit_rec;
        v_visits visit_table := visit_table();
    BEGIN
        v_visits.EXTEND(3);
        v_visits(1) := visit_rec(101, 5, SYSDATE); v_visits(2) := visit_rec(102, 3, SYSDATE); v_visits(3) := visit_rec(110, 4, SYSDATE);
        FORALL i IN 1..v_visits.COUNT
            INSERT INTO appointments (patient_id, doctor_id, appointment_date, reason) VALUES (v_visits(i).patient_id, v_visits(i).doctor_id, v_visits(i).visit_date, 'BULK INSERT');
        DBMS_OUTPUT.PUT_LINE('Bulk insert completed: ' || v_visits.COUNT || ' records.');
    END bulk_insert_daily_visits;
END hospital_mgmt_pkg;
/

---ERROR LOGGING TABLE
CREATE TABLE system_error_log (
    log_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    error_message VARCHAR2(4000),
    module_name VARCHAR2(100),
    operation_type VARCHAR2(50),
    error_date DATE DEFAULT SYSDATE
);
