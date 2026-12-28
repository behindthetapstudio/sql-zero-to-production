USE ClinicDesk;
GO

-- Episode 4: keep cancelled appointments, and free the slot.
ALTER TABLE dbo.Appointments
ADD Status varchar(12) NOT NULL
    CONSTRAINT DF_Appointments_Status DEFAULT 'Booked'
    CONSTRAINT CK_Appointments_Status
        CHECK (Status IN ('Booked', 'Completed', 'Cancelled', 'NoShow'));
GO

-- Imran cancels. Expect exactly one row.
BEGIN TRANSACTION;

UPDATE dbo.Appointments
SET Status = 'Cancelled'
WHERE DoctorId = 1 AND StartsAt = '2027-01-04T10:30:00';

IF @@ROWCOUNT = 1
    COMMIT;
ELSE
    ROLLBACK;
GO

-- Asha asks for 10:30. Meant to fail: the old rule still counts the cancelled row.
INSERT INTO dbo.Appointments (DoctorId, PatientId, StartsAt)
VALUES (1, 2, '2027-01-04T10:30:00');
GO

-- The new rule ignores cancelled appointments
BEGIN TRANSACTION;

ALTER TABLE dbo.Appointments
DROP CONSTRAINT UQ_Appointments_DoctorSlot;

CREATE UNIQUE INDEX UX_Appointments_DoctorSlot
ON dbo.Appointments (DoctorId, StartsAt)
WHERE Status <> 'Cancelled';

COMMIT;
GO

-- Asha gets the slot
INSERT INTO dbo.Appointments (DoctorId, PatientId, StartsAt)
VALUES (1, 2, '2027-01-04T10:30:00');
GO

-- Meant to fail: the slot is taken again
INSERT INTO dbo.Appointments (DoctorId, PatientId, StartsAt)
VALUES (1, 5, '2027-01-04T10:30:00');
GO

SELECT p.FullName, a.StartsAt, a.Status
FROM dbo.Appointments AS a
JOIN dbo.Patients AS p ON p.PatientId = a.PatientId
WHERE a.DoctorId = 1 AND a.StartsAt = '2027-01-04T10:30:00'
ORDER BY a.Status DESC;
GO
