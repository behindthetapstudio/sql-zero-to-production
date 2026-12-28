-- Step 2: a payment arrives. Then Asha asks for a new name on her holiday account, and the WHERE is missing.
USE LedgerLine;
GO
EXEC dbo.TransferMoney '5f0c1b1e-2a64-4c1d-8a50-0a4f6a1c0014', @FromAccountId = 2, @ToAccountId = 6, @Amount = 150, @Note = N'Beach fund';
WAITFOR DELAY '00:00:02';
SELECT CONVERT(varchar(23), SYSDATETIME(), 126) AS TimeBeforeTheMistake;
WAITFOR DELAY '00:00:02';
GO
UPDATE dbo.Accounts SET Name = N'Goa trip';
SELECT AccountNo, Name FROM dbo.Accounts ORDER BY AccountId;
GO
