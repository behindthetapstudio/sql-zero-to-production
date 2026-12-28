-- Episode 19: what the app needs, as procedures. (Episode 21 comes back to DepotSummary.)
USE ParcelTrail;
GO
CREATE INDEX IX_Parcels_Depot ON dbo.Parcels (ToDepotId);

-- Only 1 parcel in 100 is still on the way, so this index is small
CREATE INDEX IX_Parcels_OnTheWay ON dbo.Parcels (ToDepotId, CreatedAt) INCLUDE (TrackingNo, Recipient) WHERE Status = 'OnTheWay';
GO
CREATE PROCEDURE dbo.TrackParcel @TrackingNo char(12)
AS
SET NOCOUNT ON;
SELECT p.TrackingNo, p.Status, d.City AS ToCity, p.CreatedAt
FROM dbo.Parcels AS p
JOIN dbo.Depots AS d ON d.DepotId = p.ToDepotId
WHERE p.TrackingNo = @TrackingNo;

SELECT s.ScannedAt, d.City, s.Event,
       DATEDIFF(HOUR, LAG(s.ScannedAt) OVER (ORDER BY s.ScannedAt), s.ScannedAt) AS HoursSinceLastScan
FROM dbo.Parcels AS p
JOIN dbo.Scans  AS s ON s.ParcelId = p.ParcelId
JOIN dbo.Depots AS d ON d.DepotId = s.DepotId
WHERE p.TrackingNo = @TrackingNo
ORDER BY s.ScannedAt;
GO
CREATE PROCEDURE dbo.DepotSummary @DepotId int
AS
SET NOCOUNT ON;
SELECT COUNT(*) AS Parcels,
       SUM(IIF(Status = 'OnTheWay', 1, 0)) AS OnTheWay,
       MAX(CreatedAt) AS NewestParcel
FROM dbo.Parcels
WHERE ToDepotId = @DepotId;
GO
-- The ten parcels that have waited longest, and where they were seen last
CREATE PROCEDURE dbo.LongestWaiting @DepotId int
AS
SET NOCOUNT ON;
SELECT TOP (10) p.TrackingNo, p.Recipient, d.City AS LastSeenIn, last.ScannedAt AS LastScan
FROM dbo.Parcels AS p
CROSS APPLY (SELECT TOP (1) s.DepotId, s.ScannedAt FROM dbo.Scans AS s WHERE s.ParcelId = p.ParcelId ORDER BY s.ScannedAt DESC) AS last
JOIN dbo.Depots AS d ON d.DepotId = last.DepotId
WHERE p.ToDepotId = @DepotId AND p.Status = 'OnTheWay'
ORDER BY last.ScannedAt, p.TrackingNo;
GO
CREATE PROCEDURE dbo.RecordScan @TrackingNo char(12), @DepotId int, @Event varchar(16)
AS
SET NOCOUNT, XACT_ABORT ON;
DECLARE @ParcelId int, @Status varchar(12), @Now datetime2(0) = SYSUTCDATETIME();

BEGIN TRANSACTION;

SELECT @ParcelId = ParcelId, @Status = Status FROM dbo.Parcels WITH (UPDLOCK) WHERE TrackingNo = @TrackingNo;
IF @ParcelId IS NULL       THROW 50001, 'There''s no parcel with that number.', 1;
IF @Status = 'Delivered'   THROW 50002, 'That parcel is already delivered.', 1;

INSERT INTO dbo.Scans (ParcelId, DepotId, Event, ScannedAt) VALUES (@ParcelId, @DepotId, @Event, @Now);

IF @Event = 'Delivered'
    UPDATE dbo.Parcels SET Status = 'Delivered' WHERE ParcelId = @ParcelId;

COMMIT;
GO
-- The app may run these four procedures, and read the list of depots. Nothing else.
-- Run with sqlcmd, which fills in $(AppPassword):  sqlcmd ... -v AppPassword="..." -i 08-depot-board.sql
CREATE ROLE ParcelApp;
GRANT SELECT  ON dbo.Depots         TO ParcelApp;
GRANT EXECUTE ON dbo.TrackParcel    TO ParcelApp;
GRANT EXECUTE ON dbo.DepotSummary   TO ParcelApp;
GRANT EXECUTE ON dbo.LongestWaiting TO ParcelApp;
GRANT EXECUTE ON dbo.RecordScan     TO ParcelApp;

IF SUSER_ID('parceltrail_app') IS NOT NULL DROP LOGIN parceltrail_app;
CREATE LOGIN parceltrail_app WITH PASSWORD = '$(AppPassword)';
CREATE USER parceltrail_app FOR LOGIN parceltrail_app;
ALTER ROLE ParcelApp ADD MEMBER parceltrail_app;
GO
