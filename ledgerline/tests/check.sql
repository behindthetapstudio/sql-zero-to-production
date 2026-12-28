USE LedgerLine;
GO
IF (SELECT SUM(Balance) FROM dbo.Accounts) <> 0
    THROW 51001, 'All balances together should be zero.', 1;

IF EXISTS (SELECT TransferId FROM dbo.Entries GROUP BY TransferId HAVING SUM(Amount) <> 0 OR COUNT(*) <> 2)
    THROW 51002, 'Every transfer needs two entries that add up to zero.', 1;

IF EXISTS (SELECT * FROM dbo.Transfers AS t WHERE NOT EXISTS (SELECT * FROM dbo.Entries AS e WHERE e.TransferId = t.TransferId))
    THROW 51003, 'A transfer has no entries.', 1;

IF EXISTS (SELECT * FROM dbo.Accounts AS a
           WHERE a.Balance <> (SELECT COALESCE(SUM(e.Amount), 0) FROM dbo.Entries AS e WHERE e.AccountId = a.AccountId))
    THROW 51004, 'A balance doesn''t match its entries.', 1;

IF (SELECT COUNT(*) FROM dbo.Transfers WHERE Note = N'Gift') <> 1
    THROW 51005, 'The payment that was sent twice should be saved once.', 1;

IF (SELECT COUNT(*) FROM dbo.Customers FOR SYSTEM_TIME ALL WHERE FullName = N'Imran Sheikh') <> 2
    THROW 51006, 'Both versions of Imran''s phone number should be there.', 1;
GO
-- A customer sees two of the six accounts, and can't change a balance
CREATE USER CheckCustomer WITHOUT LOGIN;
ALTER ROLE LedgerCustomers ADD MEMBER CheckCustomer;
EXEC sp_set_session_context N'CustomerId', 1;
EXECUTE AS USER = 'CheckCustomer';
DECLARE @Seen int = (SELECT COUNT(*) FROM dbo.Accounts), @MayUpdate int = HAS_PERMS_BY_NAME('dbo.Accounts', 'OBJECT', 'UPDATE');
REVERT;
DROP USER CheckCustomer;
IF @Seen <> 2      THROW 51007, 'Customer 1 should see two accounts.', 1;
IF @MayUpdate <> 0 THROW 51008, 'A customer must not be able to change a balance.', 1;

PRINT 'All checks passed.';
GO
