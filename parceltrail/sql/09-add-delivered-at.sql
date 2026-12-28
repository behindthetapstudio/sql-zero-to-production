-- Episode 20, step 1: add an empty column. The old app doesn't know about it, and doesn't mind.
USE ParcelTrail;
GO
ALTER TABLE dbo.Parcels ADD DeliveredAt datetime2(0) NULL;
GO
-- Step 2: from now on, every new delivery fills it in
ALTER PROCEDURE dbo.RecordScan @TrackingNo char(12), @DepotId int, @Event varchar(16)
AS
SET NOCOUNT, XACT_ABORT ON;
DECLARE @ParcelId int, @Status varchar(12), @Now datetime2(0) = SYSUTCDATETIME();

BEGIN TRANSACTION;

SELECT @ParcelId = ParcelId, @Status = Status FROM dbo.Parcels WITH (UPDLOCK) WHERE TrackingNo = @TrackingNo;
IF @ParcelId IS NULL       THROW 50001, 'There''s no parcel with that number.', 1;
IF @Status = 'Delivered'   THROW 50002, 'That parcel is already delivered.', 1;

INSERT INTO dbo.Scans (ParcelId, DepotId, Event, ScannedAt) VALUES (@ParcelId, @DepotId, @Event, @Now);

IF @Event = 'Delivered'
    UPDATE dbo.Parcels SET Status = 'Delivered', DeliveredAt = @Now WHERE ParcelId = @ParcelId;

COMMIT;
GO
