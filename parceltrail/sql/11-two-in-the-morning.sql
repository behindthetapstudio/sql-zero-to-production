-- Episode 21: one procedure, two plans. Query Store remembers both.
USE ParcelTrail;
SET NOCOUNT ON;
GO
ALTER DATABASE ParcelTrail SET QUERY_STORE = ON (OPERATION_MODE = READ_WRITE, QUERY_CAPTURE_MODE = ALL, DATA_FLUSH_INTERVAL_SECONDS = 60);
ALTER DATABASE ParcelTrail SET QUERY_STORE CLEAR;
ALTER DATABASE SCOPED CONFIGURATION CLEAR PROCEDURE_CACHE;
GO
PRINT '--- Daytime: Bengaluru asks first';
EXEC dbo.DepotSummary @DepotId = 1;
GO 20
-- At night, the plans are thrown away (a restart, or new statistics), and Leh asks first
EXEC sp_recompile 'dbo.DepotSummary';
GO
PRINT '--- 2 a.m.: Leh asks first, then everybody else gets the plan made for Leh';
EXEC dbo.DepotSummary @DepotId = 8;
GO
EXEC dbo.DepotSummary @DepotId = 1;
GO 20
EXEC sp_query_store_flush_db;
GO
SELECT p.plan_id, SUM(r.count_executions) AS Runs,
       CAST(SUM(r.avg_duration * r.count_executions) / SUM(r.count_executions) / 1000 AS int) AS AvgMs,
       CAST(SUM(r.avg_logical_io_reads * r.count_executions) / SUM(r.count_executions) AS int) AS AvgPagesRead
FROM sys.query_store_plan AS p
JOIN sys.query_store_query AS q ON q.query_id = p.query_id
JOIN sys.query_store_runtime_stats AS r ON r.plan_id = p.plan_id
WHERE q.object_id = OBJECT_ID('dbo.DepotSummary')
GROUP BY p.plan_id
ORDER BY p.plan_id;
GO
