-- Window 1: account 1 pays account 2. Start this one first.
USE LedgerLine;
SET XACT_ABORT ON;
BEGIN TRANSACTION;
UPDATE dbo.PracticeAccounts SET Balance = Balance - 100 WHERE AccountId = 1;
WAITFOR DELAY '00:00:05';
UPDATE dbo.PracticeAccounts SET Balance = Balance + 100 WHERE AccountId = 2;
COMMIT;
PRINT 'Window 1 finished.';
GO
