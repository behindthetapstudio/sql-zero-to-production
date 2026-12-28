-- Window 2 again, but it takes the lower account first, like window 1. Now it waits its turn.
USE LedgerLine;
SET XACT_ABORT ON;
BEGIN TRANSACTION;
UPDATE dbo.PracticeAccounts SET Balance = Balance + 50 WHERE AccountId = 1;
UPDATE dbo.PracticeAccounts SET Balance = Balance - 50 WHERE AccountId = 2;
COMMIT;
PRINT 'Window 2 finished.';
GO
