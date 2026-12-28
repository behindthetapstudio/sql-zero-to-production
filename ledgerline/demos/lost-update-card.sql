-- Window 2: the card pays 200. Start this while window 1 is waiting.
USE LedgerLine;
DECLARE @Balance decimal(19,2);

BEGIN TRANSACTION;
SELECT @Balance = Balance FROM dbo.PracticeAccounts WHERE AccountId = 1;   -- also reads 1000
UPDATE dbo.PracticeAccounts SET Balance = @Balance - 200 WHERE AccountId = 1;
COMMIT;
GO
