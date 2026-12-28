USE ClinicDesk;
GO

IF (SELECT COUNT(*) FROM dbo.Appointments) <> 7
    THROW 50001, 'Expected seven appointments.', 1;

-- The slot belongs to Asha, and Imran's cancelled row is still there.
IF (SELECT COUNT(*) FROM dbo.Appointments
    WHERE DoctorId = 1 AND StartsAt = '2027-01-04T10:30:00' AND Status <> 'Cancelled' AND PatientId = 2) <> 1
    THROW 50002, 'The 10:30 slot should belong to patient 2.', 1;

IF (SELECT COUNT(*) FROM dbo.Appointments
    WHERE DoctorId = 1 AND StartsAt = '2027-01-04T10:30:00' AND Status = 'Cancelled' AND PatientId = 1) <> 1
    THROW 50003, 'The cancelled appointment should be kept.', 1;

IF EXISTS (SELECT 1 FROM dbo.Appointments WHERE PatientId NOT IN (SELECT PatientId FROM dbo.Patients))
    THROW 50004, 'An appointment has no patient.', 1;

IF (SELECT COUNT(*) FROM dbo.DoctorSpecialties WHERE DoctorId = 1) <> 2
    THROW 50005, 'Doctor 1 should have two specialties.', 1;

IF COL_LENGTH('dbo.Doctors', 'Specialty') IS NOT NULL
    THROW 50006, 'The old Specialty column should be gone.', 1;

PRINT 'All checks passed.';
GO
