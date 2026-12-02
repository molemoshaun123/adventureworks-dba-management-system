--1.Monthly Sales Report Stored Procedure
CREATE OR ALTER PROCEDURE sp_MonthlySalesReport
    @StartDate DATE,
    @EndDate DATE
AS
BEGIN
    SET NOCOUNT ON;
    SELECT 
        YEAR(OrderDate) AS SalesYear,
        MONTH(OrderDate) AS SalesMonth,
        COUNT(DISTINCT SalesOrderID) AS NumberOfOrders,
        SUM(SubTotal) AS TotalSalesAmount,
        AVG(SubTotal) AS AverageOrderValue
    FROM Sales.SalesOrderHeader
    WHERE OrderDate BETWEEN @StartDate AND @EndDate
    GROUP BY YEAR(OrderDate), MONTH(OrderDate)
    ORDER BY SalesYear, SalesMonth;
END;
GO

--2.Top 10 best-selling products Stored Procedure

CREATE OR ALTER PROCEDURE sp_Top10BestSellingProducts
    @StartDate DATE = NULL,
    @EndDate DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP 10
        p.ProductID,
        p.Name AS ProductName,
        SUM(sod.OrderQty) AS TotalQuantitySold,
        SUM(sod.LineTotal) AS TotalRevenue
    FROM Production.Product p
    INNER JOIN Sales.SalesOrderDetail sod ON p.ProductID = sod.ProductID
    INNER JOIN Sales.SalesOrderHeader soh ON sod.SalesOrderID = soh.SalesOrderID
    WHERE (@StartDate IS NULL OR soh.OrderDate >= @StartDate)
      AND (@EndDate IS NULL OR soh.OrderDate <= @EndDate)
    GROUP BY p.ProductID, p.Name
    ORDER BY TotalQuantitySold DESC;
END;
GO

--3. Employee Performance Summary Stored Procedure

CREATE OR ALTER PROCEDURE sp_EmployeePerformanceSummary
    @StartDate DATE = NULL,
    @EndDate DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT 
        e.BusinessEntityID AS EmployeeID,
        p.FirstName + ' ' + p.LastName AS EmployeeName,
        COUNT(DISTINCT soh.SalesOrderID) AS OrdersProcessed,
        ISNULL(SUM(soh.SubTotal), 0) AS TotalSales,
        ISNULL(AVG(soh.SubTotal), 0) AS AvgOrderValue
    FROM HumanResources.Employee e
    INNER JOIN Person.Person p ON e.BusinessEntityID = p.BusinessEntityID
    LEFT JOIN Sales.SalesPerson sp ON e.BusinessEntityID = sp.BusinessEntityID
    LEFT JOIN Sales.SalesOrderHeader soh ON sp.BusinessEntityID = soh.SalesPersonID
        AND (@StartDate IS NULL OR soh.OrderDate >= @StartDate)
        AND (@EndDate IS NULL OR soh.OrderDate <= @EndDate)
    GROUP BY e.BusinessEntityID, p.FirstName, p.LastName
    ORDER BY TotalSales DESC;
END;
GO