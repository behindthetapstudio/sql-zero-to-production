-- Episode 21: first stop the pain, then fix the cause
USE ParcelTrail;
SET NOCOUNT ON;
GO
-- Now: tell SQL Server to use the good plan again
DECLARE @Query bigint, @Plan bigint;
SELECT TOP (1) @Query = q.query_id, @Plan = p.plan_id
FROM sys.query_store_query AS q
JOIN sys.query_store_plan AS p ON p.query_id = q.query_id
JOIN sys.query_store_runtime_stats AS r ON r.plan_id = p.plan_id
WHERE q.object_id = OBJECT_ID('dbo.DepotSummary') AND r.count_executions > 1
ORDER BY r.avg_logical_io_reads;
EXEC sp_query_store_force_plan @Query, @Plan;

EXEC sp_recompile 'dbo.DepotSummary';
EXEC dbo.DepotSummary @DepotId = 8;
SET STATISTICS IO, TIME ON;
EXEC dbo.DepotSummary @DepotId = 1;
SET STATISTICS IO, TIME OFF;
EXEC sp_query_store_unforce_plan @Query, @Plan;
GO
-- Later: an index that holds everything the query needs, so there's one good plan for every depot
CREATE INDEX IX_Parcels_Depot ON dbo.Parcels (ToDepotId) INCLUDE (Status, CreatedAt) WITH (DROP_EXISTING = ON);
GO
SET STATISTICS IO, TIME ON;
GO
EXEC dbo.DepotSummary @DepotId = 8;
EXEC dbo.DepotSummary @DepotId = 1;
GO
SET STATISTICS IO, TIME OFF;
GO
