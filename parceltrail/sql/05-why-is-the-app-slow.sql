-- Episode 16: the index is there, and the app is still slow. Compare the plans of the first two queries.
USE ParcelTrail;
SET NOCOUNT ON;
SET STATISTICS IO, TIME ON;
GO
PRINT '--- 1. What we tried by hand';
EXEC sp_executesql N'SELECT ParcelId, Status FROM dbo.Parcels WHERE TrackingNo = @t', N'@t char(12)', 'PT8748042613';
GO
PRINT '--- 2. What the app sends: .NET strings are nvarchar';
EXEC sp_executesql N'SELECT ParcelId, Status FROM dbo.Parcels WHERE TrackingNo = @t', N'@t nvarchar(4000)', N'PT8748042613';
GO
SET STATISTICS IO, TIME OFF;
CREATE INDEX IX_Parcels_CreatedAt ON dbo.Parcels (CreatedAt);
SET STATISTICS IO, TIME ON;
GO
PRINT '--- 3. Parcels from 24 December, with a function around the column';
SELECT COUNT(*) AS Parcels FROM dbo.Parcels WHERE CONVERT(char(10), CreatedAt, 120) = '2026-12-24';
GO
PRINT '--- 4. The same question, with the column left alone';
SELECT COUNT(*) AS Parcels FROM dbo.Parcels WHERE CreatedAt >= '2026-12-24' AND CreatedAt < '2026-12-25';
GO
