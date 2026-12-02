USE AdventureWorks2022;
GO

-- Test monitoring procedures
EXECUTE sp_DetectLongRunningQueries @ThresholdSeconds = 1;  -- may return nothing if no long queries
EXECUTE sp_CheckDatabaseSize;
EXECUTE sp_MonitorIndexFragmentation;

