-- Episode 15: one search, before and after an index
USE ParcelTrail;
SET NOCOUNT ON;
SET STATISTICS IO, TIME ON;      -- how many 8 KB pages did SQL Server read, and how long did it take?
GO
PRINT '--- 1. No index';
SELECT ParcelId, Recipient, Status FROM dbo.Parcels WHERE TrackingNo = 'PT8748042613';
GO
SET STATISTICS IO, TIME OFF;
CREATE UNIQUE INDEX UX_Parcels_TrackingNo ON dbo.Parcels (TrackingNo);
SET STATISTICS IO, TIME ON;
GO
PRINT '--- 2. With an index on TrackingNo';
SELECT ParcelId, Recipient, Status FROM dbo.Parcels WHERE TrackingNo = 'PT8748042613';
GO
PRINT '--- 3. The scans of that parcel, no index';
SELECT DepotId, Event, ScannedAt FROM dbo.Scans WHERE ParcelId = 654321 ORDER BY ScannedAt;
GO
SET STATISTICS IO, TIME OFF;
CREATE INDEX IX_Scans_Parcel ON dbo.Scans (ParcelId, ScannedAt) INCLUDE (DepotId, Event);
SET STATISTICS IO, TIME ON;
GO
PRINT '--- 4. With an index that holds everything the query needs';
SELECT DepotId, Event, ScannedAt FROM dbo.Scans WHERE ParcelId = 654321 ORDER BY ScannedAt;
GO
