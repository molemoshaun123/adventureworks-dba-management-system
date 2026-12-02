USE AdventureWorks2022;
GO

-- Permissions for SalesRole
GRANT SELECT, INSERT, UPDATE, DELETE ON SCHEMA::Sales TO SalesRole;
GRANT SELECT ON SCHEMA::Person TO SalesRole;
GRANT SELECT ON SCHEMA::Production TO SalesRole;
DENY SELECT ON SCHEMA::HumanResources TO SalesRole;
PRINT 'Permissions assigned to SalesRole';

-- Permissions for HRRole
GRANT SELECT, INSERT, UPDATE, DELETE ON SCHEMA::HumanResources TO HRRole;
GRANT SELECT ON Person.Person TO HRRole;
DENY SELECT ON Sales.SalesOrderHeader TO HRRole;
DENY SELECT ON Sales.SalesOrderDetail TO HRRole;
PRINT 'Permissions assigned to HRRole';

-- Permissions for DBA_Role
GRANT CONTROL ON DATABASE::AdventureWorks2022 TO DBA_Role;
PRINT 'Permissions assigned to DBA_Role';

-- Demonstration of REVOKE
-- Assume we had mistakenly granted SELECT on SalesOrderHeader to HRRole earlier
REVOKE SELECT ON Sales.SalesOrderHeader FROM HRRole;
PRINT 'REVOKE demonstrated: removed SELECT on SalesOrderHeader from HRRole';