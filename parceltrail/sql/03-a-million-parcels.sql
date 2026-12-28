-- Episode 15: one million parcels and four million scans, all invented. This takes a minute or so.
USE ParcelTrail;
SET NOCOUNT ON;
GO
INSERT INTO dbo.Depots VALUES
    (1, N'Bengaluru'), (2, N'Mumbai'), (3, N'Delhi'), (4, N'Chennai'), (5, N'Kochi'), (6, N'Pune'), (7, N'Mysuru'), (8, N'Leh');

-- n decides everything, so everybody who runs this file gets the same parcels.
-- Bengaluru gets about half of them, and Leh gets 100.
INSERT INTO dbo.Parcels WITH (TABLOCK) (TrackingNo, Recipient, ToDepotId, Status, CreatedAt)
SELECT 'PT' + RIGHT('0000000000' + CAST(n * CAST(982451653 AS bigint) % 10000000000 AS varchar(10)), 10),
       CHOOSE(n % 8 + 1, N'Asha', N'Imran', N'Meenakshi', N'Joseph', N'Fatima', N'Arun', N'Leela', N'Vikram') + N' ' +
       CHOOSE(n / 8 % 7 + 1, N'Rao', N'Sheikh', N'Iyer', N'D''Souza', N'Khan', N'Das', N'Nair'),
       CASE WHEN n % 10000 = 7 THEN 8 WHEN n % 2 = 0 THEN 1 ELSE n / 2 % 6 + 2 END,
       CASE WHEN n <= 990000 THEN 'Delivered' ELSE 'OnTheWay' END,
       DATEADD(SECOND, n * 31, '2026-01-01')
FROM (SELECT CAST(value AS bigint) AS n FROM GENERATE_SERIES(1, 1000000)) AS s
ORDER BY n;

-- Collected, sorted at the next depot, out for delivery, delivered. A few parcels wait
-- much longer than the others, and most of those are in one depot. Episode 17 finds it.
INSERT INTO dbo.Scans WITH (TABLOCK) (ParcelId, DepotId, Event, ScannedAt)
SELECT p.ParcelId,
       CASE e.Step WHEN 1 THEN p.ParcelId % 7 + 1 WHEN 2 THEN p.ParcelId / 7 % 7 + 1 ELSE p.ToDepotId END,
       e.Event,
       DATEADD(MINUTE, e.Step * 600 + (p.ParcelId * e.Step) % 500 + 
           IIF(e.Step >= 3 AND (p.ParcelId % 997 = 0 OR (p.ParcelId % 97 = 0 AND p.ParcelId / 7 % 7 = 4)), 5000, 0), p.CreatedAt)
FROM dbo.Parcels AS p
CROSS JOIN (VALUES (1, 'Collected'), (2, 'Sorted'), (3, 'OutForDelivery'), (4, 'Delivered')) AS e (Step, Event)
WHERE p.Status = 'Delivered' OR e.Step <= 2
ORDER BY p.ParcelId, e.Step;
GO
SELECT (SELECT COUNT(*) FROM dbo.Parcels) AS Parcels, (SELECT COUNT(*) FROM dbo.Scans) AS Scans;
SELECT d.City, COUNT(*) AS Parcels FROM dbo.Parcels AS p JOIN dbo.Depots AS d ON d.DepotId = p.ToDepotId GROUP BY d.City ORDER BY Parcels DESC;
GO
