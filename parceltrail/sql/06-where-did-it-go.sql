-- Episode 17: questions about rows in order
USE ParcelTrail;
GO
-- Where is each parcel now? Number the scans of each parcel, newest first, and keep number 1.
WITH Newest AS
(
    SELECT ParcelId, DepotId, Event, ScannedAt,
           ROW_NUMBER() OVER (PARTITION BY ParcelId ORDER BY ScannedAt DESC) AS RowNo
    FROM dbo.Scans
)
SELECT TOP (5) p.TrackingNo, d.City, n.Event, n.ScannedAt
FROM Newest AS n
JOIN dbo.Parcels AS p ON p.ParcelId = n.ParcelId
JOIN dbo.Depots  AS d ON d.DepotId = n.DepotId
WHERE n.RowNo = 1 AND p.Status = 'OnTheWay'
ORDER BY n.ScannedAt;
GO
-- One parcel's story: how long after the scan before it?
SELECT s.ScannedAt, d.City, s.Event,
       DATEDIFF(HOUR, LAG(s.ScannedAt) OVER (ORDER BY s.ScannedAt), s.ScannedAt) AS HoursSinceLastScan
FROM dbo.Scans AS s
JOIN dbo.Depots AS d ON d.DepotId = s.DepotId
WHERE s.ParcelId = 654032
ORDER BY s.ScannedAt;
GO
-- Where do parcels wait too long? A wait of more than two days, by the depot where it happened.
WITH Waits AS
(
    SELECT DepotId, ScannedAt,
           LEAD(ScannedAt) OVER (PARTITION BY ParcelId ORDER BY ScannedAt) AS NextScan
    FROM dbo.Scans
)
SELECT d.City, COUNT(*) AS LongWaits, MAX(DATEDIFF(HOUR, w.ScannedAt, w.NextScan)) AS LongestHours
FROM Waits AS w
JOIN dbo.Depots AS d ON d.DepotId = w.DepotId
WHERE DATEDIFF(HOUR, w.ScannedAt, w.NextScan) > 48
GROUP BY d.City
ORDER BY LongWaits DESC;
GO
