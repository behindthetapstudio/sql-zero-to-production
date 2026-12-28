-- Episode 9: customers, accounts, transfers, and the entries behind every balance
USE LedgerLine;
GO
CREATE TABLE dbo.Customers
(
    CustomerId int IDENTITY CONSTRAINT PK_Customers PRIMARY KEY,
    FullName   nvarchar(100) NOT NULL,
    Phone      varchar(20)   NOT NULL
);

CREATE TABLE dbo.Accounts
(
    AccountId  int IDENTITY CONSTRAINT PK_Accounts PRIMARY KEY,
    AccountNo  char(6)      NOT NULL CONSTRAINT UQ_Accounts_AccountNo UNIQUE,
    CustomerId int          NULL CONSTRAINT FK_Accounts_Customers REFERENCES dbo.Customers (CustomerId),
    Name       nvarchar(50) NOT NULL,
    Balance    decimal(19,2) NOT NULL CONSTRAINT DF_Accounts_Balance DEFAULT 0,
    -- Only the bank's own account, which has no customer, may go below zero
    CONSTRAINT CK_Accounts_Balance CHECK (Balance >= 0 OR CustomerId IS NULL)
);

CREATE TABLE dbo.Transfers
(
    TransferId    bigint IDENTITY CONSTRAINT PK_Transfers PRIMARY KEY,
    FromAccountId int           NOT NULL CONSTRAINT FK_Transfers_From REFERENCES dbo.Accounts (AccountId),
    ToAccountId   int           NOT NULL CONSTRAINT FK_Transfers_To   REFERENCES dbo.Accounts (AccountId),
    Amount        decimal(19,2) NOT NULL CONSTRAINT CK_Transfers_Amount CHECK (Amount > 0),
    Note          nvarchar(100) NOT NULL CONSTRAINT DF_Transfers_Note DEFAULT N'',
    CreatedAt     datetime2(3)  NOT NULL CONSTRAINT DF_Transfers_CreatedAt DEFAULT SYSUTCDATETIME(),
    CONSTRAINT CK_Transfers_TwoAccounts CHECK (FromAccountId <> ToAccountId)
);

-- Every transfer writes two entries, one minus and one plus, that add up to zero
CREATE TABLE dbo.Entries
(
    EntryId      bigint IDENTITY CONSTRAINT PK_Entries PRIMARY KEY,
    TransferId   bigint        NOT NULL CONSTRAINT FK_Entries_Transfers REFERENCES dbo.Transfers (TransferId),
    AccountId    int           NOT NULL CONSTRAINT FK_Entries_Accounts  REFERENCES dbo.Accounts (AccountId),
    Amount       decimal(19,2) NOT NULL,
    BalanceAfter decimal(19,2) NOT NULL,
    CONSTRAINT UQ_Entries_Transfer_Account UNIQUE (TransferId, AccountId)
);
GO
