-- Original (inefficient)
SELECT DISTINCT ProductID, Name
FROM Production.Product
WHERE ProductID IN (SELECT ProductID FROM Sales.SalesOrderDetail WHERE UnitPrice > 1000)
UNION
SELECT DISTINCT ProductID, Name
FROM Production.Product
WHERE ProductID IN (SELECT ProductID FROM Purchasing.PurchaseOrderDetail WHERE UnitPrice > 1000);

-- Optimised
SELECT DISTINCT p.ProductID, p.Name
FROM Production.Product p
WHERE EXISTS (SELECT 1 FROM Sales.SalesOrderDetail sod WHERE sod.ProductID = p.ProductID AND sod.UnitPrice > 1000)
   OR EXISTS (SELECT 1 FROM Purchasing.PurchaseOrderDetail pod WHERE pod.ProductID = p.ProductID AND pod.UnitPrice > 1000);

