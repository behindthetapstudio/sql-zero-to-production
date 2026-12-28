-- Episode 20: pretends to be the app. It tracks one parcel after another for 40 seconds, and reports the slowest answer.
USE ParcelTrail;
SET NOCOUNT ON;
DECLARE @Until datetime2 = DATEADD(SECOND, 40, SYSDATETIME()), @Start datetime2, @i int = 0, @Status varchar(12), @TrackingNo char(12);
DECLARE @Times TABLE (Ms int);
WHILE SYSDATETIME() < @Until
BEGIN
    SET @i += 1;
    SET @TrackingNo = 'PT' + RIGHT('0000000000' + CAST((@i * 4999 % 990000 + 1) * CAST(982451653 AS bigint) % 10000000000 AS varchar(10)), 10);
    SET @Start = SYSDATETIME();
    SELECT @Status = Status FROM dbo.Parcels WHERE TrackingNo = @TrackingNo;
    INSERT INTO @Times VALUES (DATEDIFF(MILLISECOND, @Start, SYSDATETIME()));
    WAITFOR DELAY '00:00:00.020';
END;
SELECT COUNT(*) AS Requests, MAX(Ms) AS SlowestMs, SUM(IIF(Ms > 200, 1, 0)) AS SlowerThan200Ms FROM @Times;
GO
