-- Episode 11: the same payment, sent twice, moves the money once
USE LedgerLine;
GO
ALTER TABLE dbo.Transfers
ADD RequestId uniqueidentifier NOT NULL
    CONSTRAINT DF_Transfers_RequestId DEFAULT NEWID()
    CONSTRAINT UQ_Transfers_RequestId UNIQUE;
GO
CREATE OR ALTER PROCEDURE dbo.TransferMoney
    @RequestId     uniqueidentifier,
    @FromAccountId int,
    @ToAccountId   int,
    @Amount        decimal(19,2),
    @Note          nvarchar(100) = N''
AS
SET NOCOUNT, XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @FromBalance decimal(19,2), @Locked int, @TransferId bigint, @Same bit;

    -- Lower account ID first, always
    SELECT @Locked = AccountId FROM dbo.Accounts WITH (UPDLOCK) WHERE AccountId = LEAST(@FromAccountId, @ToAccountId);
    SELECT @Locked = AccountId FROM dbo.Accounts WITH (UPDLOCK) WHERE AccountId = GREATEST(@FromAccountId, @ToAccountId);

    -- Have we done this one already?
    SELECT @TransferId = TransferId,
           @Same = IIF(FromAccountId = @FromAccountId AND ToAccountId = @ToAccountId AND Amount = @Amount, 1, 0)
    FROM dbo.Transfers
    WHERE RequestId = @RequestId;

    IF @TransferId IS NOT NULL
    BEGIN
        IF @Same = 0 THROW 50004, 'This request ID belongs to a different payment.', 1;
        COMMIT;
        SELECT @TransferId AS TransferId, CAST(1 AS bit) AS AlreadyDone;
        RETURN;
    END;

    SELECT @FromBalance = Balance FROM dbo.Accounts WHERE AccountId = @FromAccountId;

    IF @FromBalance IS NULL OR NOT EXISTS (SELECT * FROM dbo.Accounts WHERE AccountId = @ToAccountId)
        THROW 50001, 'That account doesn''t exist.', 1;
    IF @FromAccountId = @ToAccountId THROW 50002, 'Choose two different accounts.', 1;
    IF @Amount IS NULL OR @Amount <= 0 THROW 50002, 'The amount must be more than zero.', 1;
    IF @FromBalance < @Amount AND EXISTS (SELECT * FROM dbo.Accounts WHERE AccountId = @FromAccountId AND CustomerId IS NOT NULL)
        THROW 50003, 'There isn''t enough money in the account.', 1;

    INSERT INTO dbo.Transfers (FromAccountId, ToAccountId, Amount, Note, RequestId)
    VALUES (@FromAccountId, @ToAccountId, @Amount, @Note, @RequestId);
    SET @TransferId = SCOPE_IDENTITY();

    UPDATE dbo.Accounts SET Balance = Balance - @Amount WHERE AccountId = @FromAccountId;
    UPDATE dbo.Accounts SET Balance = Balance + @Amount WHERE AccountId = @ToAccountId;

    INSERT INTO dbo.Entries (TransferId, AccountId, Amount, BalanceAfter)
    SELECT @TransferId, AccountId, IIF(AccountId = @FromAccountId, -@Amount, @Amount), Balance
    FROM dbo.Accounts
    WHERE AccountId IN (@FromAccountId, @ToAccountId);

    COMMIT;
    SELECT @TransferId AS TransferId, CAST(0 AS bit) AS AlreadyDone;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    THROW;
END CATCH;
GO
-- The phone sends this payment twice. The second answer is the first transfer again.
DECLARE @RequestId uniqueidentifier = '7b1f0c52-3c1e-4f0a-9d55-0a4f6a1c0001';
EXEC dbo.TransferMoney @RequestId, @FromAccountId = 2, @ToAccountId = 4, @Amount = 300, @Note = N'Gift';
EXEC dbo.TransferMoney @RequestId, @FromAccountId = 2, @ToAccountId = 4, @Amount = 300, @Note = N'Gift';
SELECT AccountNo, Balance FROM dbo.Accounts WHERE AccountId IN (2, 4);
GO
