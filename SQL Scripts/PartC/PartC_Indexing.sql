USE AdventureWorks2022;
GO

-- PART C.1: Indexing – Identify slow query and add index

-- Enable statistics to measure performance
SET STATISTICS TIME ON;
SET STATISTICS IO ON;

PRINT '=== BEFORE INDEX: Query performance ===';

-- Slow query: monthly sales summary for a territory range and date range
SELECT 
    YEAR(OrderDate) AS OrderYear,
    MONTH(OrderDate) AS OrderMonth,
    TerritoryID,
    COUNT(*) AS OrderCount,
    SUM(SubTotal) AS TotalSales
FROM Sales.SalesOrderHeader
WHERE OrderDate BETWEEN '2013-01-01' AND '2014-12-31'
  AND TerritoryID IN (1, 2, 3, 4)
GROUP BY YEAR(OrderDate), MONTH(OrderDate), TerritoryID
ORDER BY OrderYear, OrderMonth, TerritoryID;

-- Record logical reads and CPU time from Messages tab

PRINT '=== Creating index ===';

-- Drop index if exists (clean start)
DROP INDEX IF EXISTS IX_SalesOrderHeader_OrderDate_TerritoryID ON Sales.SalesOrderHeader;

-- Create index on the columns used in WHERE and GROUP BY
CREATE INDEX IX_SalesOrderHeader_OrderDate_TerritoryID 
ON Sales.SalesOrderHeader (OrderDate, TerritoryID)
INCLUDE (SubTotal);

PRINT 'Index IX_SalesOrderHeader_OrderDate_TerritoryID created.';

PRINT '=== AFTER INDEX: Query performance ===';

-- Run the same query again
SELECT 
    YEAR(OrderDate) AS OrderYear,
    MONTH(OrderDate) AS OrderMonth,
    TerritoryID,
    COUNT(*) AS OrderCount,
    SUM(SubTotal) AS TotalSales
FROM Sales.SalesOrderHeader
WHERE OrderDate BETWEEN '2013-01-01' AND '2014-12-31'
  AND TerritoryID IN (1, 2, 3, 4)
GROUP BY YEAR(OrderDate), MONTH(OrderDate), TerritoryID
ORDER BY OrderYear, OrderMonth, TerritoryID;

SET STATISTICS TIME OFF;
SET STATISTICS IO OFF;

PRINT '=== Comparison: Logical reads and CPU time should be significantly lower ===';