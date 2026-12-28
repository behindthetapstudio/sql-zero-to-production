USE ClinicDesk;
GO

-- Episode 3: a real Monday needs more than one patient.
INSERT INTO dbo.Doctors (FullName)
VALUES (N'Dr. Vikram Sethi'),
       (N'Dr. Meena Pillai');

INSERT INTO dbo.Specialties (Name)
VALUES (N'Children''s health'),
       (N'Skin care');

INSERT INTO dbo.DoctorSpecialties (DoctorId, SpecialtyId)
SELECT d.DoctorId, s.SpecialtyId
FROM (VALUES (N'Dr. Vikram Sethi', N'Children''s health'),
             (N'Dr. Meena Pillai', N'Skin care')) AS v (Doctor, Specialty)
JOIN dbo.Doctors     AS d ON d.FullName = v.Doctor
JOIN dbo.Specialties AS s ON s.Name = v.Specialty;

INSERT INTO dbo.Patients (FullName, Phone, DateOfBirth)
VALUES (N'Fatima Khan',     '+91 00000 10003', '1995-09-30'),
       (N'Joseph D''Souza', '+91 00000 10004', '1971-01-19'),
       (N'Meenakshi Iyer',  '+91 00000 10005', '2001-06-08'),
       (N'Arun Das',        '+91 00000 10006', '2019-11-23');

INSERT INTO dbo.Appointments (DoctorId, PatientId, StartsAt)
VALUES (1, 3, '2027-01-04T09:30:00'),
       (1, 4, '2027-01-04T11:00:00'),
       (2, 6, '2027-01-04T10:00:00'),
       (2, 3, '2027-01-04T10:30:00'),
       (1, 1, '2027-01-05T10:00:00');
GO
