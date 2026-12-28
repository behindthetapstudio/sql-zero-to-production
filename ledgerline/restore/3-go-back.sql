-- Step 3: save the log, then build a second database that stops just before the mistake.
-- Run with sqlcmd ... -v StopAt="the time from step 2"
USE master;
BACKUP LOG LedgerLine TO DISK = '/var/opt/mssql/data/LedgerLine-log.trn' WITH INIT, CHECKSUM;

RESTORE DATABASE LedgerLine_Rescue FROM DISK = '/var/opt/mssql/data/LedgerLine-full.bak'
WITH NORECOVERY, REPLACE,
     MOVE 'LedgerLine'     TO '/var/opt/mssql/data/LedgerLine_Rescue.mdf',
     MOVE 'LedgerLine_log' TO '/var/opt/mssql/data/LedgerLine_Rescue.ldf';

RESTORE LOG LedgerLine_Rescue FROM DISK = '/var/opt/mssql/data/LedgerLine-log.trn'
WITH STOPAT = '$(StopAt)', RECOVERY;
GO
SELECT AccountNo, Name, Balance FROM LedgerLine_Rescue.dbo.Accounts ORDER BY AccountId;
GO
