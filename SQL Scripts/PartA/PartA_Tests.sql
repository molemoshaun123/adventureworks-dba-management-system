USE AdventureWorks2022;
GO


-- TEST 1: sp_AddNewCustomer

-- Add a customer
EXECUTE sp_AddNewCustomer 
    @FirstName = 'Samuel',
    @LastName = 'Mothapo',
    @EmailAddress = 'samuelmothapo18@gmail.com',
    @PhoneNumber = '0815475917',
    @PersonType = 'IN';

-- Check the result – you will see new PersonID and CustomerID
GO

-- Verify the inserted data
SELECT 
    p.BusinessEntityID AS PersonID,
    p.FirstName,
    p.LastName,
    p.PersonType,
    e.EmailAddress,
    c.CustomerID
   
FROM Person.Person p
JOIN Person.EmailAddress e ON p.BusinessEntityID = e.BusinessEntityID
JOIN Sales.Customer c ON p.BusinessEntityID = c.PersonID
WHERE p.FirstName = 'Samuel' AND p.LastName = 'Mothapo';


-- TEST 2: sp_UpdateProductPrice


-- Show current price of ProductID = 360
SELECT ProductID, Name, ListPrice 
FROM Production.Product 
WHERE ProductID = 363;

-- Update price
EXEC sp_UpdateProductPrice 363, 60.00;

-- Show updated price
SELECT ProductID, Name, ListPrice 
FROM Production.Product 
WHERE ProductID = 363;



-- TEST 3: sp_ArchiveInactiveCustomers
-- Requires a test customer with no orders (already created in Test 1)

-- Test 1: Archive customers with no orders in the last 10 years (if data only up to 2014)
-- For AdventureWorks2022, orders stop around 2014. So use a range after that.
EXECUTE sp_ArchiveInactiveCustomers @StartDate = '2015-01-01', @EndDate = '2026-12-31';
GO

-- Test 2: Archive customers with no orders in a specific year (e.g., 2013)
-- But careful – if they did order in 2013, they will NOT be archived.
EXECUTE sp_ArchiveInactiveCustomers @StartDate = '2012-01-01', @EndDate = '2012-12-31';
GO

-- Check archive table
SELECT * FROM Sales.CustomerArchive ORDER BY ArchiveID DESC;
GO

-- See which customers were deactivated
SELECT CustomerID, IsActive FROM Sales.Customer WHERE IsActive = 0;
GO



-- TEST 4: sp_MonthlySalesReport


EXECUTE sp_MonthlySalesReport @StartDate = '2013-01-01', @EndDate = '2014-12-31';


-- TEST 5: sp_Top10BestSellingProducts

-- Without date range
EXECUTE sp_Top10BestSellingProducts;

-- With date range (year 2013)
EXECUTE sp_Top10BestSellingProducts @StartDate = '2013-01-01', @EndDate = '2013-12-31';


-- TEST 6: sp_EmployeePerformanceSummary


-- Without date range (all time)
EXECUTE sp_EmployeePerformanceSummary;

-- With date range (year 2013)
EXECUTE sp_EmployeePerformanceSummary @StartDate = '2013-01-01', @EndDate = '2013-12-31';
