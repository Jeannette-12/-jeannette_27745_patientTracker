---1. validate_phone Function
CREATE OR REPLACE FUNCTION validate_phone (
    p_phone IN VARCHAR2
) RETURN NUMBER 
IS
BEGIN
    IF REGEXP_LIKE(p_phone, '^[0-9]{10,13}$') THEN 
        RETURN 1;
    ELSE 
        RETURN 0; 
    END IF;
END;
/

---2. add_patient Procedure
CREATE OR REPLACE PROCEDURE add_patient (
  p_patient_id IN OUT NUMBER,
  p_first_name IN VARCHAR2,
  p_last_name IN VARCHAR2,
  p_gender IN VARCHAR2,
  p_phone IN VARCHAR2,
  p_message OUT VARCHAR2
) AS
BEGIN
  IF p_patient_id IS NULL THEN
    SELECT patients_seq.NEXTVAL INTO p_patient_id FROM dual;
  END IF;

  DECLARE
    v_exists NUMBER;
  BEGIN
    SELECT COUNT(*) INTO v_exists FROM patients WHERE phone = p_phone;
    IF v_exists > 0 THEN
      p_message := 'Error: Duplicate phone number.';
      RETURN;
    END IF;
  END;

  IF validate_phone(p_phone) = 0 THEN
    p_message := 'Error: Invalid phone format. Must be 10-13 digits.';
    RETURN;
  END IF;

  INSERT INTO patients (patient_id, first_name, last_name, gender, phone)
  VALUES (p_patient_id, p_first_name, p_last_name, p_gender, p_phone);

  p_message := 'Patient added successfully with ID: ' || p_patient_id;
  
EXCEPTION
  WHEN OTHERS THEN
    p_message := 'Unexpected error: ' || SQLERRM;
END;
/

---3. schedule_appointment Procedure
CREATE OR REPLACE PROCEDURE SCHEDULE_APPOINTMENT (
    p_appointment_id IN OUT NUMBER,
    p_patient_id IN NUMBER,
    p_doctor_id IN NUMBER,
    p_appointment_date IN DATE,
    p_message OUT VARCHAR2
) AS
BEGIN
    IF p_appointment_id IS NULL THEN
        SELECT appointments_seq.NEXTVAL INTO p_appointment_id FROM dual;
    END IF;

    INSERT INTO appointments (appointment_id, patient_id, doctor_id, appointment_date)
    VALUES (p_appointment_id, p_patient_id, p_doctor_id, p_appointment_date);

    p_message := 'Appointment scheduled successfully with ID ' || p_appointment_id;
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        p_message := 'Error: Duplicate appointment ID or data exists.';
    WHEN OTHERS THEN
        p_message := 'Unexpected error: ' || SQLERRM;
END;
/

---4. update_appointment_status Procedure
CREATE OR REPLACE PROCEDURE update_appointment_status (
    p_appointment_id IN NUMBER,
    p_new_status IN VARCHAR2,
    p_feedback OUT VARCHAR2
) AS
BEGIN
    UPDATE appointments
    SET status = p_new_status
    WHERE appointment_id = p_appointment_id;

    IF SQL%ROWCOUNT = 0 THEN
        p_feedback := 'No appointment found with the given ID.';
    ELSE
        p_feedback := 'Appointment updated successfully.';
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        p_feedback := 'Error occurred: ' || SQLERRM;
END;
/

---5. delete_patient Procedure
CREATE OR REPLACE PROCEDURE delete_patient (
    p_patient_id IN NUMBER,
    p_result OUT VARCHAR2
) AS
    v_count NUMBER;
BEGIN
    SELECT COUNT(*)
    INTO v_count
    FROM appointments
    WHERE patient_id = p_patient_id;

    IF v_count > 0 THEN
        p_result := 'Cannot delete patient. Existing appointments found.';
        RETURN;
    END IF;

    DELETE FROM patients WHERE patient_id = p_patient_id;

    IF SQL%ROWCOUNT = 0 THEN
        p_result := 'Patient not found.';
    ELSE
        p_result := 'Patient deleted successfully.';
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        p_result := 'Error: ' || SQLERRM;
END;
/

---6. daily_visit_count Procedure
CREATE OR REPLACE PROCEDURE daily_visit_count (
    p_date IN DATE,
    p_total OUT NUMBER
) AS
BEGIN
    SELECT COUNT(*)
    INTO p_total
    FROM appointments
    WHERE TRUNC(appointment_date) = TRUNC(p_date);
EXCEPTION
    WHEN OTHERS THEN
        p_total := -1; -- indicates an error
END;
/

---7. get_patient_age Function
CREATE OR REPLACE FUNCTION get_patient_age (
    p_patient_id IN NUMBER
) RETURN NUMBER
IS
    v_age NUMBER;
BEGIN
    SELECT TRUNC(MONTHS_BETWEEN(SYSDATE, date_of_birth) / 12)
    INTO v_age
    FROM patients
    WHERE patient_id = p_patient_id;

    RETURN v_age;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN -1;  -- patient not found
    WHEN OTHERS THEN
        RETURN -2;  -- unexpected error
END;
/

---8. doctor_exists Function
CREATE OR REPLACE FUNCTION doctor_exists (
    p_doctor_id IN NUMBER
) RETURN NUMBER
IS
    v_count NUMBER := 0;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM doctors
    WHERE doctor_id = p_doctor_id;

    IF v_count > 0 THEN
        RETURN 1;
    ELSE
        RETURN 0;
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        RETURN -1;  -- unexpected error
END;
/

---9. count_patient_appointments Function
CREATE OR REPLACE FUNCTION count_patient_appointments (
    p_patient_id IN NUMBER
) RETURN NUMBER
IS
    v_total NUMBER := 0;
BEGIN
    SELECT COUNT(*) INTO v_total
    FROM appointments
    WHERE patient_id = p_patient_id;

    RETURN v_total;
EXCEPTION
    WHEN OTHERS THEN
        RETURN -1;
END;
/

---10. get_doctor_name Function
CREATE OR REPLACE FUNCTION get_doctor_name (
    p_doctor_id IN NUMBER
) RETURN VARCHAR2
IS
    v_name VARCHAR2(200);
BEGIN
    SELECT first_name || ' ' || last_name
    INTO v_name
    FROM doctors
    WHERE doctor_id = p_doctor_id;

    RETURN v_name;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 'DOCTOR NOT FOUND';
    WHEN OTHERS THEN
        RETURN 'ERROR';
END;
/
