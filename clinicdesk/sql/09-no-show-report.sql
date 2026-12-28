USE ClinicDesk;
GO

-- Monday evening: record what happened
UPDATE dbo.Appointments
SET Status = CASE WHEN PatientId = 4 THEN 'NoShow' ELSE 'Completed' END
WHERE StartsAt >= '2027-01-04' AND StartsAt < '2027-01-05'
  AND Status = 'Booked';

-- 100.0, not 100: dividing two whole numbers drops everything after the point
SELECT d.FullName,
       COUNT(*) AS Visits,
       SUM(CASE WHEN a.Status = 'NoShow' THEN 1 ELSE 0 END) AS NoShows,
       CAST(100.0 * SUM(CASE WHEN a.Status = 'NoShow' THEN 1 ELSE 0 END)
            / COUNT(*) AS decimal(5,1)) AS NoShowPercent
FROM dbo.Appointments AS a
JOIN dbo.Doctors AS d ON d.DoctorId = a.DoctorId
WHERE a.Status IN ('Completed', 'NoShow')
GROUP BY d.DoctorId, d.FullName
ORDER BY NoShowPercent DESC;
GO
