USE master;
GO

-- PART D: Backup & Recovery (No xp_cmdshell required)

-- Step 1: Set recovery model to FULL (required for log backups)
ALTER DATABASE AdventureWorks2022 SET RECOVERY FULL;
PRINT 'Recovery model set to FULL.';
GO

-- Step 2: Full backup
PRINT 'Creating FULL backup...';
BACKUP DATABASE AdventureWorks2022
TO DISK = 'C:\Program Files\Microsoft SQL Server\MSSQL16.SQLEXPRESS\MSSQL\Backup\AdventureWorks2022_Full.bak'
WITH INIT, NAME = 'AdventureWorks2022-FullBackup';
PRINT 'Full backup completed.';
GO

-- Step 3: Make a small change (so differential has data to capture)
UPDATE AdventureWorks2022.Production.Product 
SET ModifiedDate = GETDATE() 
WHERE ProductID = 1;
PRINT 'Test change made for differential backup.';
GO

-- Step 4: Differential backup
PRINT 'Creating DIFFERENTIAL backup...';
BACKUP DATABASE AdventureWorks2022
TO DISK = 'C:\Program Files\Microsoft SQL Server\MSSQL16.SQLEXPRESS\MSSQL\Backup\AdventureWorks2022_Diff.bak'
WITH DIFFERENTIAL, NAME = 'AdventureWorks2022-DiffBackup';
PRINT 'Differential backup completed.';
GO

-- Step 5: Transaction log backup
PRINT 'Creating TRANSACTION LOG backup...';
BACKUP LOG AdventureWorks2022
TO DISK = 'C:\Program Files\Microsoft SQL Server\MSSQL16.SQLEXPRESS\MSSQL\Backup\AdventureWorks2022_Log.trn'
WITH NAME = 'AdventureWorks2022-LogBackup';
PRINT 'Transaction log backup completed.';
GO

PRINT 'ALL BACKUPS COMPLETED SUCCESSFULLY.';
PRINT 'Backup files saved to: C:\Backups\';
PRINT '  - AdventureWorks2022_Full.bak';
PRINT '  - AdventureWorks2022_Diff.bak';
PRINT '  - AdventureWorks2022_Log.trn';
