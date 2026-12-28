-- Episode 6: the app signs in as itself, never as sa.
-- Run with sqlcmd, which fills in $(AppPassword):  sqlcmd ... -v AppPassword="..." -i 10-app-login.sql
CREATE LOGIN clinicdesk_app WITH PASSWORD = '$(AppPassword)';
GO

USE ClinicDesk;
GO

CREATE USER clinicdesk_app FOR LOGIN clinicdesk_app;

-- Only what the app needs. It can't delete a row, and it can't change a table.
GRANT SELECT ON dbo.Doctors           TO clinicdesk_app;
GRANT SELECT ON dbo.Specialties       TO clinicdesk_app;
GRANT SELECT ON dbo.DoctorSpecialties TO clinicdesk_app;
GRANT SELECT ON dbo.Patients          TO clinicdesk_app;
GRANT SELECT, INSERT, UPDATE ON dbo.Appointments TO clinicdesk_app;
GO
