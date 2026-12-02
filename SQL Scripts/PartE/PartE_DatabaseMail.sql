USE msdb;
GO

-- 1. Enable Database Mail XPs (if not already enabled)
PRINT 'Step 1: Enabling Database Mail XPs...';
EXEC sp_configure 'show advanced options', 1;
RECONFIGURE;
EXEC sp_configure 'Database Mail XPs', 1;
RECONFIGURE;
PRINT 'âœ“ Database Mail XPs enabled.';
PRINT '';

-- 2. Clean up any existing conflicting accounts and profile links
PRINT 'Step 2: Cleaning up old Database Mail configuration...';

-- Remove profile-account links for DBAProfile (if any)
IF EXISTS (SELECT 1 FROM msdb.dbo.sysmail_profile WHERE name = 'DBAProfile')
BEGIN
    EXEC msdb.dbo.sysmail_delete_profileaccount_sp @profile_name = 'DBAProfile';
    PRINT '  - Removed all account links from DBAProfile.';
END

-- Delete duplicate/incorrect accounts
DECLARE @accName NVARCHAR(128);

DECLARE account_cursor CURSOR FOR
    SELECT name FROM msdb.dbo.sysmail_account
    WHERE name IN ('DBA_MailAccount', 'DBAMailAccount');

OPEN account_cursor;
FETCH NEXT FROM account_cursor INTO @accName;

WHILE @@FETCH_STATUS = 0
BEGIN
    BEGIN TRY
        EXEC msdb.dbo.sysmail_delete_account_sp @account_name = @accName;
        PRINT '  - Deleted account: ' + @accName;
    END TRY
    BEGIN CATCH
        PRINT '  - Account ' + @accName + ' not found or could not be deleted.';
    END CATCH
    FETCH NEXT FROM account_cursor INTO @accName;
END

CLOSE account_cursor;
DEALLOCATE account_cursor;

-- Delete the profile itself if it exists (to start fresh)
IF EXISTS (SELECT 1 FROM msdb.dbo.sysmail_profile WHERE name = 'DBAProfile')
BEGIN
    EXEC msdb.dbo.sysmail_delete_profile_sp @profile_name = 'DBAProfile';
    PRINT '  - Deleted profile: DBAProfile.';
END

PRINT 'âœ“ Cleanup completed.';
PRINT '';

-- 3. Create a new mail profile
PRINT 'Step 3: Creating mail profile "DBAProfile"...';
EXEC msdb.dbo.sysmail_add_profile_sp
    @profile_name = 'DBAProfile',
    @description = 'Profile for SQL Server alerts and notifications (Gmail SMTP)';
PRINT 'âœ“ Profile "DBAProfile" created.';
PRINT '';

-- 4. Create a single, correct mail account with Gmail SMTP

PRINT 'Step 4: Creating mail account "DBAMailAccount" with Gmail SMTP...';
EXEC msdb.dbo.sysmail_add_account_sp
    @account_name = 'DBAMailAccount',
    @email_address = 'molemoshaun373@gmail.com',
    @display_name = 'SQL Server DBA Alerts',
    @mailserver_name = 'smtp.gmail.com',          -- Fixed SMTP server
    @port = 587,
    @enable_ssl = 1,
    @username = 'molemoshaun373@gmail.com',
    @password = '<YOUR_GMAIL_APP_PASSWORD>';               -- App password without spaces
PRINT 'âœ“ Account "DBAMailAccount" created.';
PRINT '';

-- 5. Link the account to the profile
PRINT 'Step 5: Linking account to profile...';
EXEC msdb.dbo.sysmail_add_profileaccount_sp
    @profile_name = 'DBAProfile',
    @account_name = 'DBAMailAccount',
    @sequence_number = 1;
PRINT 'âœ“ Account linked to profile.';
PRINT '';

-- 6. Grant profile access to 'public' (so any user can send mail)
PRINT 'Step 6: Granting profile access to "public"...';
EXEC msdb.dbo.sysmail_add_principalprofile_sp
    @profile_name = 'DBAProfile',
    @principal_name = 'public',
    @is_default = 1;
PRINT 'âœ“ Profile granted to public.';
PRINT '';

-- 7. Restart Database Mail service to clear any stuck queue
PRINT 'Step 7: Restarting Database Mail service...';
EXEC msdb.dbo.sysmail_stop_sp;
EXEC msdb.dbo.sysmail_start_sp;
PRINT 'âœ“ Database Mail restarted.';
PRINT '';

-- 8. Send a test email
PRINT 'Step 8: Sending test email...';
DECLARE @mailitem_id INT;

EXEC msdb.dbo.sp_send_dbmail
    @profile_name = 'DBAProfile',
    @recipients = 'tshilidzijoyne@gmail.com',   -- Change recipient if needed
    @subject = 'Database Mail Test â€“ Successful Configuration',
    @body = 'If you receive this email, Database Mail is correctly configured on your SQL Server using Gmail SMTP.',
    @mailitem_id = @mailitem_id OUTPUT;

PRINT 'âœ“ Test email sent. MailItem ID = ' + CAST(@mailitem_id AS NVARCHAR(10));
PRINT '';

-- 9. Diagnostic check (wait a few seconds for processing)
PRINT 'Step 9: Checking mail status (waiting 10 seconds for delivery attempt)...';
WAITFOR DELAY '00:00:10';
GO

-- Queue status
PRINT '------ Mail Queue Status ------';
EXEC msdb.dbo.sysmail_help_queue_sp @queue_type = 'Mail';
PRINT '';

-- Last 5 log entries (errors or info)
PRINT '------ Last 5 log entries ------';
SELECT TOP 5 log_id, event_type, log_date, description
FROM msdb.dbo.sysmail_event_log
ORDER BY log_date DESC;
PRINT '';

-- Last mail item status
PRINT '------ Most recent mail item ------';
SELECT TOP 1 mailitem_id, sent_status, sent_date, last_mod_date
FROM msdb.dbo.sysmail_allitems
ORDER BY mailitem_id DESC;
PRINT '';

