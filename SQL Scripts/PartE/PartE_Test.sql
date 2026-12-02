USE AdventureWorks2022;
GO
--Testing Product Triggers

--Test for insert trigger
INSERT INTO Production.Product 
(Name, ProductNumber, MakeFlag, FinishedGoodsFlag, SafetyStockLevel, ReorderPoint, StandardCost, ListPrice, DaysToManufacture, SellStartDate)
VALUES 
('Test Product', 'TP-001', 1, 1, 100, 50, 10, 20, 0, GETDATE());


 --Test for Update trigger
 UPDATE Production.Product
SET ListPrice = ListPrice * 1.2
WHERE Name = 'Test Product';

--Test for delete trigger
DELETE FROM Production.Product
WHERE Name = 'Test Product';

--Display the the AuditTable
Select * From AuditTable;

--Testing Trigers for Customers

--Test for insert trigger
INSERT INTO Sales.Customer (PersonID, StoreID, TerritoryID)
VALUES (1, NULL, 1);

--Test for delete trigger
DELETE FROM Sales.Customer
WHERE CustomerID = (SELECT MAX(CustomerID) FROM Sales.Customer);

select * from AuditTable;
