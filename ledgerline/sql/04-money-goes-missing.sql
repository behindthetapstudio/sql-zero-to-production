-- Episode 9: how money disappears. This file undoes the damage at the end.
USE LedgerLine;
GO
BEGIN TRANSACTION;   -- only so that we can put everything back

UPDATE dbo.Accounts SET Balance = Balance - 500 WHERE AccountNo = 'AC1001';
UPDATE dbo.Accounts SET Balance = Balance + 500 WHERE AccountNo = 'AC1020';   -- typing mistake: no such account

SELECT SUM(Balance) AS EverythingTogether FROM dbo.Accounts;   -- should be zero

ROLLBACK;
GO
