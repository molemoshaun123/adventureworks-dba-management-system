USE AdventureWorks2022;
GO

-- Ensure Database Mail profile 'DBAProfile' exists (created in PartE_DatabaseMail.sql)

IF NOT EXISTS (SELECT 1 FROM msdb.dbo.sysmail_profile WHERE name = 'DBAProfile')
BEGIN
    PRINT 'WARNING: Profile "DBAProfile" not found. Please run PartE_DatabaseMail.sql first.';
    PRINT 'Procedures will still be created but email will fail unless profile exists.';
END
ELSE
    PRINT '✓ Profile "DBAProfile" found.';
PRINT '';

GO  -- Batch separator before CREATE PROCEDURE

-- 1. Stored Procedure: sp_SendPriceChangeAlert
--    Sends email when product price changes by more than 10%

CREATE OR ALTER PROCEDURE sp_SendPriceChangeAlert
    @ProductID INT,
    @OldPrice MONEY,
    @NewPrice MONEY,
    @ProductName NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @PercentChange DECIMAL(5,2);
    DECLARE @Subject NVARCHAR(200);
    DECLARE @Body NVARCHAR(500);
    DECLARE @ChangePercent NVARCHAR(20);
    
    -- Calculate percentage change
    IF @OldPrice = 0 
        SET @PercentChange = 100;
    ELSE 
        SET @PercentChange = ((@NewPrice - @OldPrice) / @OldPrice) * 100;
    
    -- Only send if change > 10% (absolute value)
    IF ABS(@PercentChange) > 10
    BEGIN
        SET @ChangePercent = CAST(ROUND(@PercentChange, 2) AS VARCHAR);
        SET @Subject = 'ALERT: Product Price Changed by ' + @ChangePercent + '%';
        SET @Body = 'ProductID: ' + CAST(@ProductID AS VARCHAR) + CHAR(13) +
                    'Product Name: ' + ISNULL(@ProductName, 'N/A') + CHAR(13) +
                    'Old Price: $' + CAST(@OldPrice AS VARCHAR) + CHAR(13) +
                    'New Price: $' + CAST(@NewPrice AS VARCHAR) + CHAR(13) +
                    'Percentage Change: ' + @ChangePercent + '%' + CHAR(13) +
                    'Time of Change: ' + CAST(GETDATE() AS VARCHAR) + CHAR(13) +
                    'User: ' + SYSTEM_USER;
        
        -- Send email using DBAProfile (corrected profile name)
        EXEC msdb.dbo.sp_send_dbmail
            @profile_name = 'DBAProfile',
            @recipients = 'tshilidzijoyne@gmail.com',   -- Change to real email address
            @subject = @Subject,
            @body = @Body;
        
        PRINT 'Price change alert email sent for ProductID: ' + CAST(@ProductID AS VARCHAR);
    END
    ELSE
    BEGIN
        PRINT 'Price change (' + CAST(@PercentChange AS VARCHAR) + '%) is less than 10% - no email sent.';
    END
END;
GO

PRINT '1. Created: sp_SendPriceChangeAlert';
GO

-- 2. Stored Procedure: sp_SendSensitiveDataAlert
--    Sends email when sensitive customer data is modified

CREATE OR ALTER PROCEDURE sp_SendSensitiveDataAlert
    @CustomerID INT,
    @ChangedField NVARCHAR(100),
    @OldValue NVARCHAR(200) = NULL,
    @NewValue NVARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @Subject NVARCHAR(200);
    DECLARE @Body NVARCHAR(500);
    
    SET @Subject = 'ALERT: Sensitive Customer Data Modified';
    SET @Body = 'CustomerID: ' + CAST(@CustomerID AS VARCHAR) + CHAR(13) +
                'Field Changed: ' + @ChangedField + CHAR(13) +
                'Old Value: ' + ISNULL(@OldValue, 'N/A') + CHAR(13) +
                'New Value: ' + ISNULL(@NewValue, 'N/A') + CHAR(13) +
                'Time of Change: ' + CAST(GETDATE() AS VARCHAR) + CHAR(13) +
                'User: ' + SYSTEM_USER;
    
    -- Send email using DBAProfile
    EXEC msdb.dbo.sp_send_dbmail
        @profile_name = 'DBAProfile',
        @recipients = 'tshilidzijoyne@gmail.com',   -- Change to real email address
        @subject = @Subject,
        @body = @Body;
    
    PRINT 'Sensitive data alert email sent for CustomerID: ' + CAST(@CustomerID AS VARCHAR);
END;
GO

PRINT '2. Created: sp_SendSensitiveDataAlert';
GO

-- 3. Stored Procedure: sp_SendDeleteAlert
--    Sends email when a record is deleted

CREATE OR ALTER PROCEDURE sp_SendDeleteAlert
    @TableName NVARCHAR(50),
    @RecordID NVARCHAR(100),
    @Description NVARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @Subject NVARCHAR(200);
    DECLARE @Body NVARCHAR(500);
    
    SET @Subject = 'ALERT: Record Deleted from ' + @TableName;
    SET @Body = 'Table: ' + @TableName + CHAR(13) +
                'Record ID: ' + @RecordID + CHAR(13) +
                'Description: ' + ISNULL(@Description, 'N/A') + CHAR(13) +
                'Time of Deletion: ' + CAST(GETDATE() AS VARCHAR) + CHAR(13) +
                'User: ' + SYSTEM_USER;
    
    EXEC msdb.dbo.sp_send_dbmail
        @profile_name = 'DBAProfile',
        @recipients = 'tshilidzijoyne@gmail.com',   -- Change to real email address
        @subject = @Subject,
        @body = @Body;
    
    PRINT 'Delete alert email sent for ' + @TableName + ' ID: ' + @RecordID;
END;
GO

PRINT '3. Created: sp_SendDeleteAlert';
PRINT '';
GO

-- 4. Test the email procedures (only if profile exists)

-- Test price change alert (change > 10%) – will send email
EXEC sp_SendPriceChangeAlert 
    @ProductID = 707, 
    @OldPrice = 25.00, 
    @NewPrice = 35.00, 
    @ProductName = 'Test Product';
GO

-- Test sensitive data alert
EXEC sp_SendSensitiveDataAlert 
    @CustomerID = 12, 
    @ChangedField = 'PersonID', 
    @OldValue = '1980', 
    @NewValue = '1981';
GO

-- Test delete alert
EXEC sp_SendDeleteAlert 
    @TableName = 'Product', 
    @RecordID = '707', 
    @Description = 'Test product deleted for demonstration';
GO

