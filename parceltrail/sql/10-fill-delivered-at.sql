-- Episode 20, step 3: fill the old rows, 4,000 at a time, and let other people in between.
-- It's safe to stop and start again: it only touches rows that are still empty.
USE ParcelTrail;
SET NOCOUNT ON;
GO
DECLARE @From int = 1, @Last int = (SELECT MAX(ParcelId) FROM dbo.Parcels);

WHILE @From <= @Last
BEGIN
    UPDATE p
    SET DeliveredAt = s.ScannedAt
    FROM dbo.Parcels AS p
    JOIN dbo.Scans AS s ON s.ParcelId = p.ParcelId AND s.Event = 'Delivered'
    WHERE p.ParcelId >= @From AND p.ParcelId < @From + 4000
      AND p.DeliveredAt IS NULL;

    SET @From += 4000;
END;
GO
-- Step 4: now the database can promise it
ALTER TABLE dbo.Parcels WITH CHECK
ADD CONSTRAINT CK_Parcels_DeliveredAt CHECK (Status <> 'Delivered' OR DeliveredAt IS NOT NULL);
GO
-- Step 5: the rows grew, so pages were split in two. Pack them again, while people keep working.
SELECT used_page_count AS PagesBefore FROM sys.dm_db_partition_stats WHERE object_id = OBJECT_ID('dbo.Parcels') AND index_id = 1;
ALTER INDEX PK_Parcels ON dbo.Parcels REBUILD WITH (ONLINE = ON);
SELECT used_page_count AS PagesAfter FROM sys.dm_db_partition_stats WHERE object_id = OBJECT_ID('dbo.Parcels') AND index_id = 1;
GO
SELECT Status, COUNT(*) AS Parcels, COUNT(DeliveredAt) AS WithDeliveredAt FROM dbo.Parcels GROUP BY Status;
GO
