USE AdventureWorks2022;
GO

--1.Add New Customer Stored Procedure
CREATE PROCEDURE sp_AddNewCustomer
    @FirstName VARCHAR(50),
    @LastName VARCHAR(50),
    @EmailAddress VARCHAR(50),
    @PhoneNumber VARCHAR(25) = NULL,
    @PersonType CHAR(2) = 'SC'   -- CHAR is fine for fixed-length 2
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @BusinessEntityID INT;
    DECLARE @CustomerID INT;

    BEGIN TRY
        IF @FirstName IS NULL OR @LastName IS NULL OR @EmailAddress IS NULL
            THROW 50001, 'First name, last name and email address are required.', 1;
        IF LEN(@PersonType) != 2
            THROW 50002, 'PersonType must be exactly 2 characters (e.g., SC, IN, SP).', 1;

        BEGIN TRANSACTION;

        INSERT INTO Person.BusinessEntity (rowguid, ModifiedDate)
        VALUES (NEWID(), GETDATE());
        SET @BusinessEntityID = SCOPE_IDENTITY();

        -- VARCHAR will be automatically converted to NVARCHAR here
        INSERT INTO Person.Person (BusinessEntityID, PersonType, NameStyle, Title, FirstName, LastName, EmailPromotion, rowguid, ModifiedDate)
        VALUES (@BusinessEntityID, @PersonType, 0, NULL, @FirstName, @LastName, 0, NEWID(), GETDATE());

        INSERT INTO Person.EmailAddress (BusinessEntityID, EmailAddress, rowguid, ModifiedDate)
        VALUES (@BusinessEntityID, @EmailAddress, NEWID(), GETDATE());

        IF @PhoneNumber IS NOT NULL
        BEGIN
            INSERT INTO Person.PersonPhone (BusinessEntityID, PhoneNumber, PhoneNumberTypeID, ModifiedDate)
            VALUES (@BusinessEntityID, @PhoneNumber, 1, GETDATE());
        END

        INSERT INTO Sales.Customer (PersonID, TerritoryID, rowguid, ModifiedDate)
        VALUES (@BusinessEntityID, 1, NEWID(), GETDATE());
        SET @CustomerID = SCOPE_IDENTITY();

        COMMIT TRANSACTION;

        SELECT 'Customer added successfully.' AS Message, @BusinessEntityID AS PersonID, @CustomerID AS CustomerID;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

--2.Update Product Price Stored Procedure

CREATE PROCEDURE sp_UpdateProductPrice
    @ProductID INT,
    @NewListPrice MONEY
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @ProductID IS NULL OR @NewListPrice IS NULL
            THROW 50001, 'ProductID and NewListPrice are required.', 1;
        IF @NewListPrice < 0
            THROW 50002, 'Price cannot be negative.', 1;

        IF NOT EXISTS (SELECT 1 FROM Production.Product WHERE ProductID = @ProductID)
            THROW 50003, 'Product does not exist.', 1;

        BEGIN TRANSACTION;

        UPDATE Production.Product
        SET ListPrice = @NewListPrice,
            ModifiedDate = GETDATE()
        WHERE ProductID = @ProductID;

        COMMIT TRANSACTION;

        SELECT 'Product price updated successfully.' AS Message;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

--3.Archive InactiveCustomers Stored Procedure

CREATE PROCEDURE sp_ArchiveInactiveCustomers
    @StartDate DATE,
    @EndDate DATE
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        -- Input validation
        IF @StartDate IS NULL OR @EndDate IS NULL
            THROW 50001, 'StartDate and EndDate are required.', 1;
        IF @StartDate > @EndDate
            THROW 50002, 'StartDate must be earlier than or equal to EndDate.', 1;

        -- Step 1: Create archive table if it does not exist
        IF OBJECT_ID('Sales.CustomerArchive', 'U') IS NULL
        BEGIN
            CREATE TABLE Sales.CustomerArchive (
                ArchiveID INT IDENTITY(1,1) PRIMARY KEY,
                CustomerID INT NOT NULL,
                ArchivedDate DATETIME NOT NULL DEFAULT GETDATE(),
                Reason NVARCHAR(200) NULL
            );
            PRINT 'Archive table Sales.CustomerArchive created.';
        END

        -- Table variable to hold customers to archive
        DECLARE @InactiveCustomers TABLE (CustomerID INT PRIMARY KEY);

        BEGIN TRANSACTION;

        -- Step 2: Find customers with NO orders in the specified date range
        INSERT INTO @InactiveCustomers (CustomerID)
        SELECT c.CustomerID
        FROM Sales.Customer c
        WHERE NOT EXISTS (
            SELECT 1 
            FROM Sales.SalesOrderHeader soh 
            WHERE soh.CustomerID = c.CustomerID 
              AND soh.OrderDate BETWEEN @StartDate AND @EndDate
        );

        -- Step 3: Insert into archive table
        INSERT INTO Sales.CustomerArchive (CustomerID, Reason)
        SELECT CustomerID, 
               'No orders between ' + CAST(@StartDate AS VARCHAR) + ' and ' + CAST(@EndDate AS VARCHAR)
        FROM @InactiveCustomers;

        COMMIT TRANSACTION;

        -- Step 4: Return result
        SELECT 'Inactive customers archived successfully.' AS Message, 
               (SELECT COUNT(*) FROM @InactiveCustomers) AS ArchivedCount;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
