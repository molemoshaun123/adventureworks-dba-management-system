USE master;
GO

-- PART D: Backup & Recovery – Test Script

DECLARE @BackupPath NVARCHAR(500) = 'C:\Program Files\Microsoft SQL Server\MSSQL16.SQLEXPRESS\MSSQL\Backup\';
DECLARE @FullBackup NVARCHAR(500);
DECLARE @DiffBackup NVARCHAR(500);
DECLARE @LogBackup NVARCHAR(500);

SET @FullBackup = @BackupPath + 'AdventureWorks2022_Full.bak';
SET @DiffBackup = @BackupPath + 'AdventureWorks2022_Diff.bak';
SET @LogBackup = @BackupPath + 'AdventureWorks2022_Log.trn';

PRINT 'PART D: BACKUP VALIDATION';
PRINT '';

-- Test Full backup
PRINT '1. Validating FULL backup...';
RESTORE HEADERONLY FROM DISK = @FullBackup;
PRINT '  FULL backup is valid.';
PRINT '';

-- Test Differential backup
PRINT '2. Validating DIFFERENTIAL backup...';
RESTORE HEADERONLY FROM DISK = @DiffBackup;
PRINT '   DIFFERENTIAL backup is valid.';
PRINT '';

-- Test Log backup
PRINT '3. Validating TRANSACTION LOG backup...';
RESTORE HEADERONLY FROM DISK = @LogBackup;
PRINT '   LOG backup is valid.';
PRINT '';

-- Verify integrity
PRINT '4. Verifying backup integrity...';
RESTORE VERIFYONLY FROM DISK = @FullBackup;
PRINT '   FULL backup integrity check passed.';

RESTORE VERIFYONLY FROM DISK = @DiffBackup;
PRINT '   DIFFERENTIAL backup integrity check passed.';

RESTORE VERIFYONLY FROM DISK = @LogBackup;
PRINT '   LOG backup integrity check passed.';
PRINT '';

PRINT 'ALL BACKUPS ARE VALID';