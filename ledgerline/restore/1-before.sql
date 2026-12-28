-- Episode 14, step 1: keep every change in the log, and take a full backup
USE master;
ALTER DATABASE LedgerLine SET RECOVERY FULL;
BACKUP DATABASE LedgerLine TO DISK = '/var/opt/mssql/data/LedgerLine-full.bak' WITH INIT, CHECKSUM;
GO
