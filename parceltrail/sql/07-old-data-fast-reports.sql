-- Episode 18: a report over millions of rows, and a table that forgets a month in no time
USE ParcelTrail;
SET NOCOUNT ON;
SET STATISTICS IO, TIME ON;
GO
PRINT '--- 1. The report: every event in every depot';
SELECT DepotId, Event, COUNT(*) AS Scans
FROM dbo.Scans
GROUP BY DepotId, Event
ORDER BY DepotId, Event;
GO
SET STATISTICS IO, TIME OFF;
CREATE NONCLUSTERED COLUMNSTORE INDEX NCCI_Scans ON dbo.Scans (ParcelId, DepotId, Event, ScannedAt);
SET STATISTICS IO, TIME ON;
GO
PRINT '--- 2. The same report, with a columnstore index';
SELECT DepotId, Event, COUNT(*) AS Scans
FROM dbo.Scans
GROUP BY DepotId, Event
ORDER BY DepotId, Event;
GO
SET STATISTICS IO, TIME OFF;
GO
-- Now a copy of the scans, cut into one piece for each month
CREATE PARTITION FUNCTION ByMonth (datetime2(0)) AS RANGE RIGHT FOR VALUES
    ('2026-02-01', '2026-03-01', '2026-04-01', '2026-05-01', '2026-06-01', '2026-07-01',
     '2026-08-01', '2026-09-01', '2026-10-01', '2026-11-01', '2026-12-01', '2027-01-01');
CREATE PARTITION SCHEME ByMonth AS PARTITION ByMonth ALL TO ([PRIMARY]);

CREATE TABLE dbo.ScansByMonth
(
    ScanId    bigint       NOT NULL,
    ParcelId  int          NOT NULL,
    DepotId   int          NOT NULL,
    Event     varchar(16)  NOT NULL,
    ScannedAt datetime2(0) NOT NULL,
    CONSTRAINT PK_ScansByMonth PRIMARY KEY (ScannedAt, ScanId) ON ByMonth (ScannedAt)
);
INSERT INTO dbo.ScansByMonth WITH (TABLOCK) SELECT ScanId, ParcelId, DepotId, Event, ScannedAt FROM dbo.Scans;

SELECT TOP (3) partition_number AS Month, rows FROM sys.partitions
WHERE object_id = OBJECT_ID('dbo.ScansByMonth') ORDER BY partition_number;
GO
SET STATISTICS TIME ON;
GO
PRINT '--- 3. Delete January, row by row';
BEGIN TRANSACTION;
DELETE FROM dbo.ScansByMonth WHERE ScannedAt < '2026-02-01';
ROLLBACK;
GO
PRINT '--- 4. Empty the January piece';
TRUNCATE TABLE dbo.ScansByMonth WITH (PARTITIONS (1));
GO
SET STATISTICS TIME OFF;
SELECT MIN(ScannedAt) AS OldestScan FROM dbo.ScansByMonth;
GO
