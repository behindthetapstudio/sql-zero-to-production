-- Window 1: the phone pays 100. Start this one first.
USE LedgerLine;
DECLARE @Balance decimal(19,2);

BEGIN TRANSACTION;
SELECT @Balance = Balance FROM dbo.PracticeAccounts WHERE AccountId = 1;   -- reads 1000
WAITFOR DELAY '00:00:05';                                                  -- the app is thinking
UPDATE dbo.PracticeAccounts SET Balance = @Balance - 100 WHERE AccountId = 1;
COMMIT;
GO
