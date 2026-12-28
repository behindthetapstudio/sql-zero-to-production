-- Step 4: copy the names back, and keep the one change that was wanted
USE LedgerLine;
GO
UPDATE a
SET Name = r.Name
FROM dbo.Accounts AS a
JOIN LedgerLine_Rescue.dbo.Accounts AS r ON r.AccountId = a.AccountId
WHERE a.AccountNo <> 'AC1005';

SELECT AccountNo, Name, Balance FROM dbo.Accounts ORDER BY AccountId;
GO
DROP DATABASE LedgerLine_Rescue;
GO
