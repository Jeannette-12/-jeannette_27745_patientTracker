-----AUDIT LOG TABLE-----
CREATE TABLE hospital_audit_log (
    audit_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_name VARCHAR2(50),
    action_type VARCHAR2(10),
    table_name VARCHAR2(40),
    action_date DATE DEFAULT SYSDATE,
    record_id NUMBER
);

-------AUDIT LOGGING PROCEDURE-----
CREATE OR REPLACE PROCEDURE log_hospital_audit (
    p_action      VARCHAR2,
    p_table_name  VARCHAR2,
    p_record_id   VARCHAR2
) IS
BEGIN
   INSERT INTO hospital_audit_log
      (user_name, action_type, table_name, record_id)
   VALUES
      (USER, p_action, p_table_name, TO_NUMBER(p_record_id));
EXCEPTION
   WHEN OTHERS THEN
      DBMS_OUTPUT.PUT_LINE('Audit Log Error: ' || SQLERRM);
END;
/

---PUBLIC HOLIDAYS TABLE---
CREATE TABLE public_holidays (
    holiday_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    holiday_date DATE NOT NULL UNIQUE,
    description VARCHAR2(100)
);

---RESTRICTION CHECK FUNCTION-------
CREATE OR REPLACE FUNCTION hospital_restriction_check RETURN BOOLEAN IS
    v_day_name VARCHAR2(10);
    v_holiday NUMBER;
BEGIN
    v_day_name := TO_CHAR(SYSDATE, 'DY');
    
    SELECT COUNT(*) INTO v_holiday 
    FROM public_holidays 
    WHERE holiday_date >= TRUNC(SYSDATE) AND holiday_date < ADD_MONTHS(TRUNC(SYSDATE), 1);
    
    IF v_holiday > 0 THEN 
        RETURN FALSE; 
    END IF;
    
    RETURN TRUE;
END;
/

-------SIMPLE TRIGGER (APPOINTMENT TABLE)-------
CREATE OR REPLACE TRIGGER trg_appointments_restrict_hospital
BEFORE INSERT OR UPDATE OR DELETE ON appointments
FOR EACH ROW
BEGIN
    IF NOT hospital_restriction_check THEN
        RAISE_APPLICATION_ERROR(-20001, 'Data modification is not allowed today.');
    END IF;

    IF INSERTING THEN
        log_hospital_audit('INSERT', 'APPOINTMENTS', TO_CHAR(:NEW.appointment_id));
    ELSIF UPDATING THEN
        log_hospital_audit('UPDATE', 'APPOINTMENTS', TO_CHAR(:NEW.appointment_id));
    ELSIF DELETING THEN
        log_hospital_audit('DELETE', 'APPOINTMENTS', TO_CHAR(:OLD.appointment_id));
    END IF;
END;
/
