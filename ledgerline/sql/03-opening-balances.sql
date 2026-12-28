-- Episode 9: four customers, and their first deposits
USE LedgerLine;
SET XACT_ABORT ON;
GO
INSERT INTO dbo.Customers (FullName, Phone)
VALUES (N'Asha Rao',       '+91 00000 10002'),
       (N'Imran Sheikh',   '+91 00000 10001'),
       (N'Meenakshi Iyer', '+91 00000 10005'),
       (N'Joseph D''Souza', '+91 00000 10004');

INSERT INTO dbo.Accounts (AccountNo, CustomerId, Name)
VALUES ('CASH01', NULL, N'Cash desk'),
       ('AC1001', 1, N'Savings'),
       ('AC1002', 2, N'Savings'),
       ('AC1003', 3, N'Savings'),
       ('AC1004', 4, N'Savings'),
       ('AC1005', 1, N'Holiday');

-- Money never appears from nowhere. A deposit is a transfer from the bank's cash desk.
BEGIN TRANSACTION;

INSERT INTO dbo.Transfers (FromAccountId, ToAccountId, Amount, Note)
VALUES (1, 2, 5000, N'Opening deposit'),
       (1, 3, 2000, N'Opening deposit'),
       (1, 4, 3000, N'Opening deposit'),
       (1, 5, 1000, N'Opening deposit');

INSERT INTO dbo.Entries (TransferId, AccountId, Amount, BalanceAfter)
SELECT TransferId, ToAccountId, Amount, Amount FROM dbo.Transfers
UNION ALL
SELECT t.TransferId, t.FromAccountId, -t.Amount,
       -(SELECT SUM(b.Amount) FROM dbo.Transfers AS b WHERE b.TransferId <= t.TransferId)
FROM dbo.Transfers AS t;

UPDATE a
SET Balance = e.Total
FROM dbo.Accounts AS a
JOIN (SELECT AccountId, SUM(Amount) AS Total FROM dbo.Entries GROUP BY AccountId) AS e
    ON e.AccountId = a.AccountId;

COMMIT;

SELECT AccountNo, Name, Balance FROM dbo.Accounts ORDER BY AccountId;
SELECT SUM(Balance) AS EverythingTogether FROM dbo.Accounts;
GO
