# Normalization Process

The database was designed to achieve Third Normal Form (3NF) to reduce data redundancy.

1. **Unnormalized Form (UNF):** The initial raw data contained patient details, doctor details, and appointment details in a single view.
2. **First Normal Form (1NF):** We separated repeating groups. For example, a patient with multiple visits now has one row per visit in the `visits` table, linked by `patient_id`.
3. **Second Normal Form (2NF):** We ensured that all non-key attributes are fully functional dependent on the primary key. For example, in the `appointments` table, the `doctor_name` was removed and replaced with `doctor_id` to avoid partial dependencies.
4. **Third Normal Form (3NF):** We removed transitive dependencies. For instance, in the `doctors` table, the `department_name` depends on `department_id`, not directly on `doctor_id`. Thus, we created a separate `departments` table and linked it using a foreign key.
