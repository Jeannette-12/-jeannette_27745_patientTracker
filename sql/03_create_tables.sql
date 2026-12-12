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
    last_name VARCHAR2(20) NOT NULL,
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
CREATE TABLE daily_tracker (
    tracker_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    tracker_date DATE NOT NULL,
    department_id NUMBER NOT NULL,
    patient_count NUMBER DEFAULT 0 CHECK (patient_count >= 0),
    created_on DATE DEFAULT SYSDATE NOT NULL,
    created_by NUMBER,
    CONSTRAINT uq_tracker_date_dept UNIQUE (tracker_date, department_id),
    CONSTRAINT fk_tracker_dept FOREIGN KEY (department_id) REFERENCES departments(department_id)
);
