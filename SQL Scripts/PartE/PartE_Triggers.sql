--Customer Trigger
CREATE TRIGGER trg_CustomerAudit 
ON Sales.Customer 
AFTER INSERT, UPDATE, DELETE 
AS
BEGIN
    SET NOCOUNT ON; 

    DECLARE @User NVARCHAR(100) = SYSTEM_USER; 

    -- Log INSERT operations
    INSERT INTO AuditTable (TableName, ActionType, Username, Description)
    SELECT 
        'Customer', 
        'INSERT', 
        @User,
        'Customer added with ID: ' + CAST(i.CustomerID AS NVARCHAR) 
    FROM inserted i;

    -- Log DELETE operations
    INSERT INTO AuditTable (TableName, ActionType, Username, Description)
    SELECT 
        'Customer',
        'DELETE',
        @User,
        'Customer deleted with ID: ' + CAST(d.CustomerID AS NVARCHAR)
    FROM deleted d;
END;
GO

--Product Trigger
CREATE TRIGGER trg_ProductAudit
ON Production.Product
AFTER INSERT, UPDATE, DELETE 
AS
BEGIN
    SET NOCOUNT ON; 

    DECLARE @Action NVARCHAR(10); 
    DECLARE @User NVARCHAR(100) = SYSTEM_USER; 

   
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
        SET @Action = 'UPDATE'; 
    ELSE IF EXISTS (SELECT 1 FROM inserted)
        SET @Action = 'INSERT'; 
    ELSE
        SET @Action = 'DELETE'; 

   
    -- HANDLE UPDATE
    IF @Action = 'UPDATE'
    BEGIN
        INSERT INTO AuditTable (TableName, ActionType, Username, Description)
        SELECT 
            'Product',
            'UPDATE', 
            @User, 
            'ProductID ' + CAST(i.ProductID AS NVARCHAR) + 
            ' price changed from ' + CAST(d.ListPrice AS NVARCHAR) + 
            ' to ' + CAST(i.ListPrice AS NVARCHAR) 
        FROM inserted i 
        JOIN deleted d ON i.ProductID = d.ProductID; 

        -- Check if price change is greater than 10%
        IF EXISTS (
            SELECT 1 
            FROM inserted i
            JOIN deleted d ON i.ProductID = d.ProductID
            WHERE d.ListPrice > 0
              AND ABS((i.ListPrice - d.ListPrice) / d.ListPrice) > 0.10 
        )
        BEGIN
            EXEC msdb.dbo.sp_send_dbmail
                @profile_name = 'DBA_Profile',
                @recipients = 'admin@company.com', 
                @subject = 'Warning: Product Price Changed >10%', 
                @body = 'A product price changed significantly.'; 
        END
    END

    
    -- HANDLE INSERT
    IF @Action = 'INSERT'
    BEGIN
        INSERT INTO AuditTable (TableName, ActionType, Username, Description)
        SELECT 
            'Product',
            'INSERT',
            @User,
            'New Product added with ProductID: ' + CAST(i.ProductID AS NVARCHAR) 
        FROM inserted i;
    END


    -- HANDLE DELETE
    IF @Action = 'DELETE'
    BEGIN
        INSERT INTO AuditTable (TableName, ActionType, Username, Description)
        SELECT 
            'Product',
            'DELETE',
            @User,
            'Product deleted with ProductID: ' + CAST(d.ProductID AS NVARCHAR) 
        FROM deleted d;

        EXEC msdb.dbo.sp_send_dbmail
            @profile_name = 'DBA_Profile',
            @recipients = 'admin@company.com',
            @subject = 'Alert: Product Deleted',
            @body = 'A product record has been deleted.';
    END
END;
GO