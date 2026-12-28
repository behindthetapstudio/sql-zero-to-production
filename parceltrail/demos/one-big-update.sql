-- Episode 20: don't do this while people are using the table. It undoes itself at the end.
USE ParcelTrail;
SET NOCOUNT ON;
BEGIN TRANSACTION;
UPDATE p
SET DeliveredAt = s.ScannedAt
FROM dbo.Parcels AS p
JOIN dbo.Scans AS s ON s.ParcelId = p.ParcelId AND s.Event = 'Delivered';
ROLLBACK;
GO
