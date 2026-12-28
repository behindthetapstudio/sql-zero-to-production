-- Episode 14: a default gives the old rows a value too
USE [$(Database)];
GO
ALTER TABLE dbo.Transfers
ADD Category varchar(20) NOT NULL
    CONSTRAINT DF_Transfers_Category DEFAULT 'Other';
GO
