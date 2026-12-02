USE AdventureWorks2022;
GO

-- Test 1: SalesRole (student 202235165)
EXECUTE AS USER = '202235165';
SELECT TOP 1 SalesOrderID FROM Sales.SalesOrderHeader;        -- Should succeed
SELECT TOP 1 BusinessEntityID FROM HumanResources.Employee;   -- Should fail (DENY)
REVERT;
GO

-- Test 2: HRRole (student 240097919)
EXECUTE AS USER = '240097919';
SELECT TOP 1 BusinessEntityID FROM HumanResources.Employee;   -- Should succeed
SELECT TOP 1 SalesOrderID FROM Sales.SalesOrderHeader;        -- Should fail (DENY)
REVERT;
GO

-- Test 3: DBA_Role (student 202305783)
EXECUTE AS USER = '202305783';
SELECT TOP 1 SalesOrderID FROM Sales.SalesOrderHeader;        -- Should succeed
SELECT TOP 1 BusinessEntityID FROM HumanResources.Employee;   -- Should succeed
UPDATE HumanResources.Employee SET ModifiedDate = GETDATE() WHERE BusinessEntityID = 1; -- Should succeed
REVERT;
GO

-- Test 4: Verify role membership via system views
SELECT 
    r.name AS RoleName,
    m.name AS UserName
FROM sys.database_role_members rm
JOIN sys.database_principals r ON rm.role_principal_id = r.principal_id
JOIN sys.database_principals m ON rm.member_principal_id = m.principal_id
WHERE m.name IN ('202235165','202040070','202207832','202249042',
                 '240097919','202222839','202338234','201917545',
                 '202305783','240064443','202354142','202222345')
ORDER BY r.name, m.name;