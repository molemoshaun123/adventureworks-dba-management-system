--1. Detect long-running queries Stored Procedure

CREATE PROCEDURE sp_DetectLongRunningQueries
    @ThresholdSeconds INT = 30
AS
BEGIN
    SET NOCOUNT ON;
    SELECT 
        r.session_id,
        r.cpu_time,
        r.total_elapsed_time / 1000 AS ElapsedSeconds,
        r.logical_reads,
        r.status,
        SUBSTRING(t.text, (r.statement_start_offset/2)+1, 
            ((CASE WHEN r.statement_end_offset = -1 THEN DATALENGTH(t.text) ELSE r.statement_end_offset END - r.statement_start_offset)/2)+1) AS QueryText
    FROM sys.dm_exec_requests r
    CROSS APPLY sys.dm_exec_sql_text(r.sql_handle) t
    WHERE r.total_elapsed_time > @ThresholdSeconds * 1000000
      AND r.status NOT IN ('background', 'sleeping')
    ORDER BY r.total_elapsed_time DESC;
END;
GO

--2.Check database size Stored Procedure

CREATE PROCEDURE sp_CheckDatabaseSize
AS
BEGIN
    SELECT 
        DB_NAME() AS DatabaseName,
        SUM(size * 8 / 1024) AS SizeMB
    FROM sys.master_files
    WHERE database_id = DB_ID();
END
GO

--3.Monitor index fragmentation Stored Procedures

CREATE PROCEDURE sp_MonitorIndexFragmentation
    @FragmentationPercent INT = 30
AS
BEGIN
    SELECT 
        OBJECT_NAME(ips.object_id) AS TableName,
        i.name AS IndexName,
        ips.avg_fragmentation_in_percent
    FROM sys.dm_db_index_physical_stats(DB_ID(), NULL, NULL, NULL, 'LIMITED') ips
    JOIN sys.indexes i ON ips.object_id = i.object_id AND ips.index_id = i.index_id
    WHERE ips.avg_fragmentation_in_percent > @FragmentationPercent
    ORDER BY ips.avg_fragmentation_in_percent DESC;
END
GO