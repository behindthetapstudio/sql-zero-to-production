-- Episode 12: SQL Server keeps every old version of a customer's row
USE LedgerLine;
GO
ALTER TABLE dbo.Customers
ADD ValidFrom datetime2(3) GENERATED ALWAYS AS ROW START HIDDEN NOT NULL
        CONSTRAINT DF_Customers_ValidFrom DEFAULT DATEADD(SECOND, -1, SYSUTCDATETIME()),
    ValidTo   datetime2(3) GENERATED ALWAYS AS ROW END   HIDDEN NOT NULL
        CONSTRAINT DF_Customers_ValidTo DEFAULT '9999-12-31 23:59:59.999',
    PERIOD FOR SYSTEM_TIME (ValidFrom, ValidTo);
GO
ALTER TABLE dbo.Customers
SET (SYSTEM_VERSIONING = ON (HISTORY_TABLE = dbo.CustomersHistory));
GO
WAITFOR DELAY '00:00:01';
UPDATE dbo.Customers SET Phone = '+91 00000 20001' WHERE FullName = N'Imran Sheikh';
GO
SELECT FullName, Phone, ValidFrom, ValidTo
FROM dbo.Customers FOR SYSTEM_TIME ALL
WHERE FullName = N'Imran Sheikh'
ORDER BY ValidFrom;
GO
