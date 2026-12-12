---8.Indexes
CREATE INDEX idx_patients_phone ON patients(phone);
CREATE INDEX idx_doctors_dept ON doctors(department_id);
CREATE INDEX idx_appt_date ON appointments(appointment_date);
CREATE INDEX idx_visits_date ON visits(visit_date);
CREATE INDEX idx_dailytracker_date ON daily_tracker(tracker_date);

---Sequences
CREATE SEQUENCE appointments_seq START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE patients_seq START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
