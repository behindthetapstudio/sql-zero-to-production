USE ClinicDesk;
GO

-- 1. The front desk's list for Monday
SELECT CAST(a.StartsAt AS time(0)) AS StartTime,
       d.FullName AS Doctor,
       p.FullName AS Patient,
       p.Phone
FROM dbo.Appointments AS a
JOIN dbo.Doctors  AS d ON d.DoctorId  = a.DoctorId
JOIN dbo.Patients AS p ON p.PatientId = a.PatientId
WHERE a.StartsAt >= '2027-01-04'
  AND a.StartsAt <  '2027-01-05'
ORDER BY a.StartsAt, d.FullName;

-- 2. Patients who have never booked
SELECT p.FullName, p.Phone
FROM dbo.Patients AS p
LEFT JOIN dbo.Appointments AS a ON a.PatientId = p.PatientId
WHERE a.AppointmentId IS NULL
ORDER BY p.FullName;

-- 3. Appointments for each doctor, including doctors with none.
--    COUNT(*) would say 1 for a doctor with no appointments, because it counts rows.
SELECT d.FullName, COUNT(a.AppointmentId) AS Appointments
FROM dbo.Doctors AS d
LEFT JOIN dbo.Appointments AS a ON a.DoctorId = d.DoctorId
GROUP BY d.DoctorId, d.FullName
ORDER BY Appointments DESC;
GO
