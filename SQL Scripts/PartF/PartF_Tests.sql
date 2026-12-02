USE AdventureWorks2022;
GO

-- Test 1: Run Index Maintenance

PRINT 'TEST 1: Running Index Maintenance';

EXEC sp_IndexMaintenance;
PRINT '';

-- Test 2: Run Database Integrity Check

PRINT 'TEST 2: Running Database Integrity Check';
EXEC sp_DatabaseIntegrityCheck;
PRINT '';

-- Test 3: Run Health Check Report
PRINT 'TEST 3: Running Database Health Check';
EXEC sp_DatabaseHealthCheck;
PRINT '';

-- Test 4: View Integrity Check Log
PRINT 'TEST 4: Integrity Check Log (Last 5 Entries)';

SELECT TOP 5 LogID, CheckDate, Message 
FROM dbo.IntegrityCheckLog 
ORDER BY LogID DESC;
PRINT '';

-- Test 5: Check Index Fragmentation (Manual Query)

PRINT 'TEST 5: Current Index Fragmentation Status';
SELECT 
    OBJECT_NAME(ps.object_id) AS TableName,
    i.name AS IndexName,
    ps.avg_fragmentation_in_percent,
    ps.page_count
FROM sys.dm_db_index_physical_stats(DB_ID(), NULL, NULL, NULL, 'LIMITED') ps
INNER JOIN sys.indexes i ON ps.object_id = i.object_id AND ps.index_id = i.index_id
WHERE ps.page_count > 1000
  AND ps.avg_fragmentation_in_percent > 5
ORDER BY ps.avg_fragmentation_in_percent DESC;
PRINT '';

PRINT 'ALL TESTS COMPLETED';
