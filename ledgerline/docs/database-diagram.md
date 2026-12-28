# LedgerLine database

```mermaid
erDiagram
    Customers |o--o{ Accounts : "owns"
    Accounts ||--o{ Transfers : "pays"
    Accounts ||--o{ Transfers : "receives"
    Transfers ||--|{ Entries : "has two"
    Accounts ||--o{ Entries : "has"

    Customers {
        int CustomerId PK
        nvarchar FullName
        varchar Phone
    }
    Accounts {
        int AccountId PK
        char AccountNo UK
        int CustomerId FK "empty for the bank's cash desk"
        nvarchar Name
        decimal Balance "never below zero for a customer"
    }
    Transfers {
        bigint TransferId PK
        uniqueidentifier RequestId UK "one ID, one payment"
        int FromAccountId FK
        int ToAccountId FK
        decimal Amount
        nvarchar Note
        datetime2 CreatedAt
    }
    Entries {
        bigint EntryId PK
        bigint TransferId FK
        int AccountId FK
        decimal Amount "the two entries add up to zero"
        decimal BalanceAfter
    }
```

`Customers` also has a history table, `CustomersHistory`, that SQL Server fills by itself.
