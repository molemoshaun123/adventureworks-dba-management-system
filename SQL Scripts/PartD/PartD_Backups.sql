USE master;
GO

-- Set recovery model to FULL
ALTER DATABASE AdventureWorks2022 SET RECOVERY FULL;
PRINT 'Recovery model set to FULL.';
GO


-- FULL BACKUP (No COMPRESSION – Express Edition does not support it)

PRINT 'Creating FULL backup...';
BACKUP DATABASE AdventureWorks2022
TO DISK = 'C:\Program Files\Microsoft SQL Server\MSSQL16.SQLEXPRESS\MSSQL\Backup\AdventureWorks2022_Full.bak'
WITH INIT;
GO

-- Make a small change
UPDATE AdventureWorks2022.Production.Product SET ModifiedDate = GETDATE() WHERE ProductID = 1;
GO

-- DIFFERENTIAL BACKUP (No COMPRESSION)

PRINT 'Creating DIFFERENTIAL backup...';
BACKUP DATABASE AdventureWorks2022
TO DISK = 'C:\Program Files\Microsoft SQL Server\MSSQL16.SQLEXPRESS\MSSQL\Backup\AdventureWorks2022_Diff.bak'
WITH DIFFERENTIAL;
GO

-- TRANSACTION LOG BACKUP (No COMPRESSION)

PRINT 'Creating TRANSACTION LOG backup...';
BACKUP LOG AdventureWorks2022
TO DISK = 'C:\Program Files\Microsoft SQL Server\MSSQL16.SQLEXPRESS\MSSQL\Backup\AdventureWorks2022_Log.trn';
GO

