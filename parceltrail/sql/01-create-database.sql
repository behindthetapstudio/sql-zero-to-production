-- Episode 15: a courier company. This is a practice database, so running the file again starts from an empty one.
IF DB_ID(N'ParcelTrail') IS NOT NULL
BEGIN
    ALTER DATABASE ParcelTrail SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE ParcelTrail;
END;
CREATE DATABASE ParcelTrail;
ALTER DATABASE ParcelTrail SET RECOVERY SIMPLE;      -- we can create this data again, so we don't need to keep the log
GO
