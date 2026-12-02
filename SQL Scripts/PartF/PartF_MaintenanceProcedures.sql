USE AdventureWorks2022;
GO

-- 1. Index Maintenance Procedure
CREATE OR ALTER PROCEDURE sp_IndexMaintenance
    @RebuildThresholdPercent INT = 30,
    @ReorganizeThresholdPercent INT = 5
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @TableName NVARCHAR(255);
    DECLARE @IndexName NVARCHAR(255);
    DECLARE @FragPercent FLOAT;
    DECLARE @SQL NVARCHAR(MAX);
    DECLARE @Action NVARCHAR(20);
    
    PRINT 'Starting Index Maintenance...';
    PRINT 'Rebuild threshold: ' + CAST(@RebuildThresholdPercent AS VARCHAR) + '%';
    PRINT 'Reorganize threshold: ' + CAST(@ReorganizeThresholdPercent AS VARCHAR) + '%';
    PRINT '';
    
    DECLARE idx_cursor CURSOR FOR
        SELECT 
            OBJECT_SCHEMA_NAME(ps.object_id) + '.' + OBJECT_NAME(ps.object_id) AS TableName,
            i.name AS IndexName,
            ps.avg_fragmentation_in_percent
        FROM sys.dm_db_index_physical_stats(DB_ID(), NULL, NULL, NULL, 'LIMITED') ps
        INNER JOIN sys.indexes i ON ps.object_id = i.object_id AND ps.index_id = i.index_id
        WHERE ps.page_count > 1000
          AND ps.avg_fragmentation_in_percent > @ReorganizeThresholdPercent
        ORDER BY ps.avg_fragmentation_in_percent DESC;

    OPEN idx_cursor;
    FETCH NEXT FROM idx_cursor INTO @TableName, @IndexName, @FragPercent;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        IF @FragPercent >= @RebuildThresholdPercent
        BEGIN
            SET @Action = 'REBUILD';
            SET @SQL = 'ALTER INDEX [' + @IndexName + '] ON [' + @TableName + '] REBUILD;';
        END
        ELSE
        BEGIN
            SET @Action = 'REORGANIZE';
            SET @SQL = 'ALTER INDEX [' + @IndexName + '] ON [' + @TableName + '] REORGANIZE;';
        END
        
        PRINT '   ' + @Action + ' - ' + @TableName + '.' + @IndexName + ' (Fragmentation: ' + CAST(@FragPercent AS VARCHAR) + '%)';
        EXEC sp_executesql @SQL;
        
        FETCH NEXT FROM idx_cursor INTO @TableName, @IndexName, @FragPercent;
    END;

    CLOSE idx_cursor;
    DEALLOCATE idx_cursor;

    PRINT '';
    PRINT 'Index maintenance completed.';
END;
GO

PRINT '1. Created: sp_IndexMaintenance';
PRINT '';
GO   -- <-- Added GO

-- 2. Database Integrity Check Procedure
CREATE OR ALTER PROCEDURE sp_DatabaseIntegrityCheck
AS
BEGIN
    SET NOCOUNT ON;
    
    PRINT 'Starting Database Integrity Check...';
    PRINT '';
    
    IF OBJECT_ID('dbo.IntegrityCheckLog', 'U') IS NULL
    BEGIN
        CREATE TABLE dbo.IntegrityCheckLog (
            LogID INT IDENTITY(1,1) PRIMARY KEY,
            CheckDate DATETIME DEFAULT GETDATE(),
            Message NVARCHAR(4000)
        );
        PRINT 'Created IntegrityCheckLog table.';
    END;

    DECLARE @Output TABLE (Message NVARCHAR(4000));
    
    INSERT INTO @Output
    EXEC ('DBCC CHECKDB (AdventureWorks2022) WITH NO_INFOMSGS, ALL_ERRORMSGS;');
    
    INSERT INTO dbo.IntegrityCheckLog (Message)
    SELECT Message FROM @Output;
    
    IF EXISTS (SELECT 1 FROM @Output WHERE Message LIKE '%error%' OR Message LIKE '%corrupt%')
    BEGIN
        PRINT 'WARNING: Errors found during integrity check!';
        SELECT * FROM @Output WHERE Message LIKE '%error%' OR Message LIKE '%corrupt%';
    END
    ELSE
    BEGIN
        PRINT 'Database integrity check passed with no errors.';
    END
    
    PRINT '';
    PRINT 'Results logged to IntegrityCheckLog table.';
END;
GO

PRINT '2. Created: sp_DatabaseIntegrityCheck';
PRINT '';
GO   -- <-- Added GO

-- 3. Additional Health Check Procedure
CREATE OR ALTER PROCEDURE sp_DatabaseHealthCheck
AS
BEGIN
    SET NOCOUNT ON;
    
    PRINT 'DATABASE HEALTH CHECK REPORT';
    PRINT '';
    
    PRINT '--- DATABASE SIZE ---';
    SELECT 
        DB_NAME() AS DatabaseName,
        SUM(CASE WHEN type_desc = 'ROWS' THEN size * 8 / 1024 ELSE 0 END) AS DataSizeMB,
        SUM(CASE WHEN type_desc = 'LOG' THEN size * 8 / 1024 ELSE 0 END) AS LogSizeMB,
        SUM(size * 8 / 1024) AS TotalSizeMB
    FROM sys.master_files
    WHERE database_id = DB_ID();
    PRINT '';
    
    PRINT '--- INDEX FRAGMENTATION SUMMARY ---';
    SELECT 
        CASE 
            WHEN avg_fragmentation_in_percent < 5 THEN 'Good (<5%)'
            WHEN avg_fragmentation_in_percent BETWEEN 5 AND 30 THEN 'Moderate (5-30%) - Reorganize recommended'
            ELSE 'High (>30%) - Rebuild recommended'
        END AS FragmentationStatus,
        COUNT(*) AS IndexCount
    FROM sys.dm_db_index_physical_stats(DB_ID(), NULL, NULL, NULL, 'LIMITED') ps
    WHERE ps.page_count > 1000
    GROUP BY 
        CASE 
            WHEN avg_fragmentation_in_percent < 5 THEN 'Good (<5%)'
            WHEN avg_fragmentation_in_percent BETWEEN 5 AND 30 THEN 'Moderate (5-30%) - Reorganize recommended'
            ELSE 'High (>30%) - Rebuild recommended'
        END
    ORDER BY FragmentationStatus;
    PRINT '';
    
    PRINT '--- DATABASE STATUS ---';
    SELECT 
        name AS DatabaseName,
        state_desc AS State,
        recovery_model_desc AS RecoveryModel,
        user_access_desc AS UserAccess
    FROM sys.databases
    WHERE database_id = DB_ID();
    PRINT '';
    
    PRINT '--- LAST BACKUP INFORMATION ---';
    SELECT TOP 1
        type AS BackupType,
        backup_start_date,
        backup_finish_date,
        DATEDIFF(MINUTE, backup_start_date, backup_finish_date) AS DurationMinutes
    FROM msdb.dbo.backupset
    WHERE database_name = DB_NAME()
    ORDER BY backup_start_date DESC;
    
    IF @@ROWCOUNT = 0
        PRINT 'No backups found for this database.';
    
    PRINT 'Health Check Complete';
END;
GO

PRINT '3. Created: sp_DatabaseHealthCheck';
PRINT '';
PRINT 'Maintenance Procedures Created Successfully';
GO