USE ClinicDesk;
GO

-- 1. Imran gets the slot
INSERT INTO dbo.Appointments (DoctorId, PatientId, StartsAt)
VALUES (1, 1, '2027-01-04T10:30:00');
GO

-- 2. Same doctor, same time, for Asha. This one is meant to fail.
INSERT INTO dbo.Appointments (DoctorId, PatientId, StartsAt)
VALUES (1, 2, '2027-01-04T10:30:00');
GO

-- 3. Patient 99 doesn't exist. This one is meant to fail too.
INSERT INTO dbo.Appointments (DoctorId, PatientId, StartsAt)
VALUES (1, 99, '2027-01-04T11:00:00');
GO

SELECT AppointmentId, DoctorId, PatientId, StartsAt
FROM dbo.Appointments;
GO
