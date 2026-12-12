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

--- Open the pdb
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
