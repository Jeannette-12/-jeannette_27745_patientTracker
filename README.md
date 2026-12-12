# Patient Appointment and Daily Tracker

**Student:** JEANNETTE  UWIMPAYE
**Student ID:** 27745  
**Course:** INSY 8311 – Database Development with PL/SQL  


## 1. Problem Statement
Healthcare facilities often face challenges in managing patient appointments and tracking daily visits due to fragmented or manual systems. This leads to missed appointments, inefficient use of clinical resources, and difficulties in monitoring performance. This project provides a centralized Oracle database with PL/SQL automation to solve this.

## 2. Objectives
- Automate patient appointment scheduling and daily visit tracking.
- Monitor completed versus missed appointments in real time.
- Maintain accurate and up-to-date active patient records.
- Implement business intelligence and analytics for appointment data.

## 3. Planned Database Tables
- `DEPARTMENTS`: Stores hospital departments.
- `USERS_STAFF`: Stores system users and roles.
- `PATIENTS`: Stores patient profiles.
- `DOCTORS`: Stores doctor profiles.
- `APPOINTMENTS`: Stores scheduled appointments.
- `VISITS`: Stores daily visit records.
- `DAILY_TRACKER`: Stores daily per-department patient counts.
- `HOSPITAL_AUDIT_LOG`: Stores audit trail of user actions.

## 4. Planned PL/SQL Features
- **Procedures:** `add_patient`, `schedule_appointment`, `update_appointment_status`, etc.
- **Functions:** `get_patient_age`, `validate_phone`, `doctor_exists`.
- **Packages:** `hospital_mgmt_pkg` to group related procedures.
- **Cursors:** Explicit cursors to list frequent patients and doctor visit summaries.
- **Triggers:** Compound and simple triggers to enforce rules and log actions to `HOSPITAL_AUDIT_LOG`.
- **Exception Handling:** Handled in all procedures and functions using `WHEN OTHERS`.

## 5. Phase I – Business Process Modeling
- **Tool used:** BPMN.io
- **Published Diagram Link:** *(Paste your BPMN.io link here if you have one)*
- **Supporting Explanation:** [View here](docs/business_process/business_process_explanation.md)

## 6. Phase II – Data Sourcing and Design
- **Dataset:** Synthetic data generated via PL/SQL loops.
- **ER Diagram:** [View here](screenshots/erd.png)
- **Dataset Card:** [View here](data/dataset_card.md)
- **Normalization:** [View here](docs/design/normalization.md)

## 7. Phase III – Database Creation
- **PDB Name:** `JE_PDB_27745`
- **Admin User:** `jeannette_admin`
- **Tablespaces:** `patient_data`, `patient_idx`, `patient_temp`
- **Screenshots:** 
  - [PDB Creation](screenshots/pdb_creation.png)
  - [Tablespaces](screenshots/tablespaces.png)
  - [Admin User](screenshots/admin_user_creation.png)
  -   - [Tables Created](screenshots/tables_creation.png)
  - [Trigger Status](screenshots/triggers_created.png)
  - [Audit Log Success](screenshots/audit_log_success.png)
  - [Procedure Test](screenshots/procedure_test.png)

## 8. SQL Code and Implementation
All SQL files are located in the `sql/` folder:
- [PDB Creation](sql/01_create_pdb_and_users.sql)
- [Tablespace Creation](sql/02_create_tablespaces.sql)
- [Table Creation](sql/03_create_tables.sql)
- [Indexes and Sequences](sql/04_indexes_and_sequences.sql)
- [Sample Data Insertion](sql/05_insert_sample_data.sql)
- [PL/SQL Procedures and Functions](sql/06_plsql_procedures_functions.sql)
- [Packages, Cursors, Exceptions](sql/07_packages_cursors_exceptions.sql)
- [Triggers and Audit Logs](sql/08_triggers_and_audit.sql)

## 9. Innovation (Phase VII)
- **Option chosen:** Analytics Dashboard
- **Tool:** Power BI (Planned)
- **Description:** A live dashboard connected directly to the Oracle PDB to show daily appointment counts, missed appointment rates, and active patients by department.
- - **Screenshot:** [View Dashboard](screenshots/innovation_dashboard.png)
  - http://localhost:8501/

## 10. References (APA)
1. Oracle. (2023). Oracle Database PL/SQL Language Reference.
2. World Health Organization. (2021). Global patient safety action plan.
3. Kaggle. (2024). Medical Appointment No Shows.
