-- Episode 13: the app's own login. It has the customers' permissions and nothing more.
-- Run with sqlcmd, which fills in $(AppPassword):  sqlcmd ... -v AppPassword="..." -i 10-app-login.sql
USE master;
GO
IF SUSER_ID('ledgerline_app') IS NOT NULL DROP LOGIN ledgerline_app;
CREATE LOGIN ledgerline_app WITH PASSWORD = '$(AppPassword)';
GO
USE LedgerLine;
GO
CREATE USER ledgerline_app FOR LOGIN ledgerline_app;
ALTER ROLE LedgerCustomers ADD MEMBER ledgerline_app;
GO
