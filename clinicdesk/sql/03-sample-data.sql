USE ClinicDesk;
GO

INSERT INTO dbo.Doctors (FullName, Specialty)
VALUES (N'Dr. Leela Nair', N'General medicine');

INSERT INTO dbo.Patients (FullName, Phone, DateOfBirth)
VALUES (N'Imran Sheikh', '+91 00000 10001', '1988-04-12'),
       (N'Asha Rao',     '+91 00000 10002', NULL);

SELECT PatientId, FullName, Phone
FROM dbo.Patients;
GO
