-- Lets the web app into the Azure database, with no password.
-- $(AppName) is the web app's name. Azure proves who it is.
CREATE USER [$(AppName)] FROM EXTERNAL PROVIDER;

GRANT SELECT ON dbo.Doctors           TO [$(AppName)];
GRANT SELECT ON dbo.Specialties       TO [$(AppName)];
GRANT SELECT ON dbo.DoctorSpecialties TO [$(AppName)];
GRANT SELECT ON dbo.Patients          TO [$(AppName)];
GRANT SELECT, INSERT, UPDATE ON dbo.Appointments TO [$(AppName)];
GO
