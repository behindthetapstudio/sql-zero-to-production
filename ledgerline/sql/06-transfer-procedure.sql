-- Episode 10: one procedure for every transfer. It always locks the lower account ID first,
-- so two transfers in opposite directions can't wait for each other.
USE LedgerLine;
GO
CREATE OR ALTER PROCEDURE dbo.TransferMoney
    @FromAccountId int,
    @ToAccountId   int,
    @Amount        decimal(19,2),
    @Note          nvarchar(100) = N''
AS
SET NOCOUNT, XACT_ABORT ON;

BEGIN TRANSACTION;

DECLARE @Locked int;
SELECT @Locked = AccountId FROM dbo.Accounts WITH (UPDLOCK) WHERE AccountId = LEAST(@FromAccountId, @ToAccountId);
SELECT @Locked = AccountId FROM dbo.Accounts WITH (UPDLOCK) WHERE AccountId = GREATEST(@FromAccountId, @ToAccountId);

INSERT INTO dbo.Transfers (FromAccountId, ToAccountId, Amount, Note)
VALUES (@FromAccountId, @ToAccountId, @Amount, @Note);
DECLARE @TransferId bigint = SCOPE_IDENTITY();

UPDATE dbo.Accounts SET Balance = Balance - @Amount WHERE AccountId = @FromAccountId;
UPDATE dbo.Accounts SET Balance = Balance + @Amount WHERE AccountId = @ToAccountId;

INSERT INTO dbo.Entries (TransferId, AccountId, Amount, BalanceAfter)
SELECT @TransferId, AccountId, IIF(AccountId = @FromAccountId, -@Amount, @Amount), Balance
FROM dbo.Accounts
WHERE AccountId IN (@FromAccountId, @ToAccountId);

COMMIT;
GO
EXEC dbo.TransferMoney @FromAccountId = 3, @ToAccountId = 4, @Amount = 250, @Note = N'Books';
GO
