USE msdb;
GO

-- PART F: SQL Server Agent Scheduled Jobs
-- IMPORTANT: This script requires SQL Server Standard, 
--            Enterprise, or Developer Edition.
--            Express Edition does NOT support SQL Server Agent.

PRINT 'Creating Scheduled Jobs';

-- 1. Weekly Maintenance Job
--    Runs index maintenance and integrity check every Sunday

-- Delete job if already exists
IF EXISTS (SELECT 1 FROM msdb.dbo.sysjobs WHERE name = N'WeeklyDatabaseMaintenance')
BEGIN
    EXEC msdb.dbo.sp_delete_job @job_name = N'WeeklyDatabaseMaintenance';
    PRINT 'Deleted existing job: WeeklyDatabaseMaintenance';
END

-- Create the job
EXEC msdb.dbo.sp_add_job
    @job_name = N'WeeklyDatabaseMaintenance',
    @enabled = 1,
    @description = N'Weekly maintenance: Index rebuild/reorganize and DBCC CHECKDB',
    @category_name = N'Database Maintenance';
PRINT '1a. Created job: WeeklyDatabaseMaintenance';

-- Add job step for index maintenance
EXEC msdb.dbo.sp_add_jobstep
    @job_name = N'WeeklyDatabaseMaintenance',
    @step_name = N'Index Maintenance',
    @step_id = 1,
    @command = N'EXEC AdventureWorks2022.dbo.sp_IndexMaintenance;',
    @database_name = N'AdventureWorks2022',
    @on_success_action = 3,  -- go to next step
    @on_fail_action = 2;     -- quit with failure
PRINT '1b. Added step: Index Maintenance';

-- Add job step for integrity check
EXEC msdb.dbo.sp_add_jobstep
    @job_name = N'WeeklyDatabaseMaintenance',
    @step_name = N'Database Integrity Check',
    @step_id = 2,
    @command = N'EXEC AdventureWorks2022.dbo.sp_DatabaseIntegrityCheck;',
    @database_name = N'AdventureWorks2022',
    @on_success_action = 1,  -- quit with success
    @on_fail_action = 2;     -- quit with failure
PRINT '1c. Added step: Database Integrity Check';

-- Create schedule (Sunday at 1:00 AM)
EXEC msdb.dbo.sp_add_schedule
    @schedule_name = N'Sunday_1AM',
    @freq_type = 8,           -- weekly
    @freq_interval = 1,       -- Sunday
    @freq_recurrence_factor = 1,
    @active_start_time = 10000,  -- 1:00 AM
    @active_end_time = 235959;
PRINT '1d. Created schedule: Sunday_1AM';

-- Attach schedule to job
EXEC msdb.dbo.sp_attach_schedule
    @job_name = N'WeeklyDatabaseMaintenance',
    @schedule_name = N'Sunday_1AM';
PRINT '1e. Attached schedule to job';

-- Assign job to server
EXEC msdb.dbo.sp_add_jobserver
    @job_name = N'WeeklyDatabaseMaintenance',
    @server_name = @@SERVERNAME;
PRINT '1f. Assigned job to server';
PRINT '';

-- 2. Daily Health Check Job
--    Runs health check every morning

IF EXISTS (SELECT 1 FROM msdb.dbo.sysjobs WHERE name = N'DailyHealthCheck')
BEGIN
    EXEC msdb.dbo.sp_delete_job @job_name = N'DailyHealthCheck';
    PRINT 'Deleted existing job: DailyHealthCheck';
END

EXEC msdb.dbo.sp_add_job
    @job_name = N'DailyHealthCheck',
    @enabled = 1,
    @description = N'Daily database health check',
    @category_name = N'Database Maintenance';
PRINT '2a. Created job: DailyHealthCheck';

EXEC msdb.dbo.sp_add_jobstep
    @job_name = N'DailyHealthCheck',
    @step_name = N'Health Check',
    @step_id = 1,
    @command = N'EXEC AdventureWorks2022.dbo.sp_DatabaseHealthCheck;',
    @database_name = N'AdventureWorks2022',
    @on_success_action = 1,
    @on_fail_action = 2;
PRINT '2b. Added step: Health Check';

-- Schedule (every day at 6:00 AM)
EXEC msdb.dbo.sp_add_schedule
    @schedule_name = N'Daily_6AM',
    @freq_type = 4,           -- daily
    @freq_interval = 1,       -- every day
    @freq_recurrence_factor = 1,
    @active_start_time = 60000,  -- 6:00 AM
    @active_end_time = 235959;
PRINT '2c. Created schedule: Daily_6AM';

EXEC msdb.dbo.sp_attach_schedule
    @job_name = N'DailyHealthCheck',
    @schedule_name = N'Daily_6AM';
PRINT '2d. Attached schedule to job';

EXEC msdb.dbo.sp_add_jobserver
    @job_name = N'DailyHealthCheck',
    @server_name = @@SERVERNAME;
PRINT '2e. Assigned job to server';
PRINT '';

PRINT 'Scheduled Jobs Created Successfully';
PRINT '';
PRINT 'Jobs created:';
PRINT '  - WeeklyDatabaseMaintenance (Sunday 1:00 AM)';
PRINT '  - DailyHealthCheck (Daily 6:00 AM)';
PRINT '';
PRINT 'To view jobs in SSMS:';
PRINT '  Object Explorer -> SQL Server Agent -> Jobs';