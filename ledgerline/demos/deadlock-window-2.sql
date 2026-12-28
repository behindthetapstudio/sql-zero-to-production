-- Window 2: account 2 pays account 1. Start this while window 1 is waiting.
USE LedgerLine;
SET XACT_ABORT ON;
BEGIN TRANSACTION;
UPDATE dbo.PracticeAccounts SET Balance = Balance - 50 WHERE AccountId = 2;
UPDATE dbo.PracticeAccounts SET Balance = Balance + 50 WHERE AccountId = 1;
COMMIT;
PRINT 'Window 2 finished.';
GO
