-- Episode 9: a database for a small bank.
-- This is a practice database, so running the file again starts from an empty one.
IF DB_ID(N'LedgerLine') IS NOT NULL
BEGIN
    ALTER DATABASE LedgerLine SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE LedgerLine;
END;
CREATE DATABASE LedgerLine;
GO
