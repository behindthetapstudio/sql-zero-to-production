-- Episode 11: a payment that must be refused
USE LedgerLine;
DECLARE @RequestId uniqueidentifier = NEWID();
EXEC dbo.TransferMoney @RequestId, @FromAccountId = 5, @ToAccountId = 2, @Amount = 99999;
GO
