-- Episode 14: this works on an empty table, and fails on a table with rows in it
USE [$(Database)];
GO
ALTER TABLE dbo.Transfers ADD Category varchar(20) NOT NULL;
GO
