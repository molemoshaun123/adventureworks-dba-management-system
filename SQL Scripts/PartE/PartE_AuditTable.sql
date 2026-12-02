USE AdventureWorks2022; 
GO 

-- Create a table to store all audit logs
CREATE TABLE AuditTable ( 
    AuditID INT IDENTITY(1,1) PRIMARY KEY,
    TableName NVARCHAR(50), 
    ActionType NVARCHAR(10),
    Username NVARCHAR(100),
    ActionDate DATETIME DEFAULT GETDATE(),
    Description NVARCHAR(MAX) 
);
GO