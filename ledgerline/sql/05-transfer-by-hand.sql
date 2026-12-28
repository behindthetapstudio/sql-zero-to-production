-- Episode 9: the same transfer, done safely. All of it happens, or none of it.
USE LedgerLine;
SET XACT_ABORT ON;    -- any error undoes the whole transaction
GO
DECLARE @From int, @To int, @Amount decimal(19,2) = 500, @TransferId bigint;

SELECT @From = AccountId FROM dbo.Accounts WHERE AccountNo = 'AC1001';
SELECT @To   = AccountId FROM dbo.Accounts WHERE AccountNo = 'AC1002';

BEGIN TRANSACTION;

INSERT INTO dbo.Transfers (FromAccountId, ToAccountId, Amount, Note)
VALUES (@From, @To, @Amount, N'Dinner');
SET @TransferId = SCOPE_IDENTITY();

UPDATE dbo.Accounts SET Balance = Balance - @Amount WHERE AccountId = @From;
UPDATE dbo.Accounts SET Balance = Balance + @Amount WHERE AccountId = @To;

INSERT INTO dbo.Entries (TransferId, AccountId, Amount, BalanceAfter)
SELECT @TransferId, AccountId, IIF(AccountId = @From, -@Amount, @Amount), Balance
FROM dbo.Accounts
WHERE AccountId IN (@From, @To);

COMMIT;

SELECT a.AccountNo, e.Amount, e.BalanceAfter
FROM dbo.Entries AS e
JOIN dbo.Accounts AS a ON a.AccountId = e.AccountId
WHERE e.TransferId = @TransferId
ORDER BY e.EntryId;

SELECT SUM(Balance) AS EverythingTogether FROM dbo.Accounts;
GO
-- More than she has: the CHECK rule stops it
UPDATE dbo.Accounts SET Balance = Balance - 9000 WHERE AccountNo = 'AC1001';
GO
