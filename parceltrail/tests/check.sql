USE ParcelTrail;
SET NOCOUNT ON;
GO
IF (SELECT COUNT(*) FROM dbo.Parcels) <> 1000000 THROW 52001, 'Expected one million parcels.', 1;
IF (SELECT COUNT(DISTINCT TrackingNo) FROM dbo.Parcels) <> 1000000 THROW 52002, 'Tracking numbers must be unique.', 1;
IF EXISTS (SELECT * FROM dbo.Parcels WHERE Status = 'Delivered' AND DeliveredAt IS NULL) THROW 52003, 'A delivered parcel has no delivery time.', 1;
IF EXISTS (SELECT * FROM dbo.Parcels AS p WHERE p.Status = 'Delivered'
           AND NOT EXISTS (SELECT * FROM dbo.Scans AS s WHERE s.ParcelId = p.ParcelId AND s.Event = 'Delivered'))
    THROW 52004, 'A delivered parcel has no delivery scan.', 1;
IF EXISTS (SELECT * FROM dbo.ScansByMonth WHERE ScannedAt < '2026-02-01') THROW 52005, 'January should be gone.', 1;
IF (SELECT COUNT(*) FROM sys.indexes WHERE name IN ('UX_Parcels_TrackingNo', 'IX_Scans_Parcel', 'NCCI_Scans', 'IX_Parcels_Depot', 'IX_Parcels_OnTheWay')) <> 5
    THROW 52006, 'An index is missing.', 1;
PRINT 'All checks passed.';
GO
