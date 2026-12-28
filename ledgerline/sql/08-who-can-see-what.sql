-- Episode 12: customers see their own accounts, staff see all of them, and nobody edits a balance by hand
USE LedgerLine;
GO
CREATE ROLE LedgerCustomers;
CREATE ROLE LedgerStaff;
CREATE USER LedgerEngine WITHOUT LOGIN;
GO
CREATE FUNCTION dbo.MaySeeCustomer (@CustomerId int)
RETURNS TABLE
WITH SCHEMABINDING
AS
RETURN
    SELECT 1 AS Allowed
    WHERE @CustomerId = CAST(SESSION_CONTEXT(N'CustomerId') AS int)
       OR IS_ROLEMEMBER('LedgerStaff') = 1
       OR IS_ROLEMEMBER('db_owner') = 1
       OR USER_NAME() = 'LedgerEngine';      -- the transfer procedure has to see both sides
GO
CREATE SECURITY POLICY dbo.OwnAccountsOnly
    ADD FILTER PREDICATE dbo.MaySeeCustomer(CustomerId) ON dbo.Accounts,
    ADD FILTER PREDICATE dbo.MaySeeCustomer(CustomerId) ON dbo.Customers
    WITH (STATE = ON);
GO
CREATE VIEW dbo.Statement
AS
SELECT e.EntryId, e.AccountId, t.CreatedAt, t.Note, e.Amount, e.BalanceAfter
FROM dbo.Entries AS e
JOIN dbo.Accounts AS a ON a.AccountId = e.AccountId      -- the policy filters this table
JOIN dbo.Transfers AS t ON t.TransferId = e.TransferId;
GO
-- What a customer's app asks for: check the owner, then move the money
CREATE PROCEDURE dbo.SendMoney
    @RequestId     uniqueidentifier,
    @FromAccountId int,
    @ToAccountNo   char(6),
    @Amount        decimal(19,2),
    @Note          nvarchar(100) = N''
WITH EXECUTE AS 'LedgerEngine'
AS
SET NOCOUNT, XACT_ABORT ON;

IF NOT EXISTS (SELECT * FROM dbo.Accounts
               WHERE AccountId = @FromAccountId
                 AND CustomerId = CAST(SESSION_CONTEXT(N'CustomerId') AS int))
    THROW 50005, 'You can only send money from your own account.', 1;

DECLARE @ToAccountId int = (SELECT AccountId FROM dbo.Accounts
                            WHERE AccountNo = @ToAccountNo AND CustomerId IS NOT NULL);
IF @ToAccountId IS NULL THROW 50001, 'That account doesn''t exist.', 1;

EXEC dbo.TransferMoney @RequestId, @FromAccountId, @ToAccountId, @Amount, @Note;
GO
GRANT SELECT, UPDATE ON dbo.Accounts  TO LedgerEngine;
GRANT SELECT, INSERT ON dbo.Transfers TO LedgerEngine;
GRANT SELECT, INSERT ON dbo.Entries   TO LedgerEngine;
GRANT EXECUTE        ON dbo.TransferMoney TO LedgerEngine;

GRANT SELECT  ON dbo.Accounts  TO LedgerCustomers;
GRANT SELECT  ON dbo.Statement TO LedgerCustomers;
GRANT EXECUTE ON dbo.SendMoney TO LedgerCustomers;

GRANT SELECT ON dbo.Customers TO LedgerStaff;
GRANT SELECT ON dbo.Accounts  TO LedgerStaff;
GRANT SELECT ON dbo.Statement TO LedgerStaff;
GRANT UPDATE (Phone) ON dbo.Customers TO LedgerStaff;
GO
