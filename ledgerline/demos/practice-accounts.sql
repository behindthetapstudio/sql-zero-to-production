-- Episode 10: two practice accounts, separate from the real ledger. Run this before each demo.
USE LedgerLine;
GO
DROP TABLE IF EXISTS dbo.PracticeAccounts;
CREATE TABLE dbo.PracticeAccounts
(
    AccountId int PRIMARY KEY,
    Balance   decimal(19,2) NOT NULL
);
INSERT INTO dbo.PracticeAccounts VALUES (1, 1000), (2, 1000);
GO
