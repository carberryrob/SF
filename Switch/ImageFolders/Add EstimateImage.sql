BEGIN TRANSACTION;

DECLARE @FileType varchar(50) = 'Estimate Folder';
DECLARE @OrderNumber varchar(50) = '[Job.PrivateData:Key="quote_number"]';
DECLARE @Folder varchar(256) = LEFT('\\sf-file18\CurrentYear\QIP\' + @OrderNumber, 256);

-- Remove estimate images (scoped to this job)
DELETE FROM dbo.EstimateImage
WHERE EstimateNumber = @OrderNumber;

-- Insert record
INSERT INTO dbo.EstimateImage
    (EstimateNumber, ComponentNumber, FileName, FileType, FileSize, ImageTypeCode, Createdatim)
VALUES
    (@OrderNumber, 1, @Folder, @FileType, 0, '050', GETDATE());

COMMIT TRANSACTION;



SET NOCOUNT ON;
SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @FileType varchar(50) = 'Estimate Folder';

    -- IMPORTANT: match table size
    DECLARE @OrderNumber varchar(50) =
        LTRIM(RTRIM('[Job.PrivateData:Key="quote_number"]'));

    -- Guardrails: blank or Switch token didn't expand
    IF (@OrderNumber = '' OR @OrderNumber LIKE '%[Job.PrivateData:%')
        THROW 50001, 'quote_number PD is blank or was not expanded by Switch.', 1;

    -- Prevent two Switch jobs racing the same EstimateNumber
    DECLARE @lockResult int;
    EXEC @lockResult = sp_getapplock
        @Resource  = 'EstimateImage|' + @OrderNumber,
        @LockMode  = 'Exclusive',
        @LockOwner = 'Transaction',
        @LockTimeout = 15000;

    IF (@lockResult < 0)
        THROW 50002, 'Could not acquire applock for EstimateNumber (timeout).', 1;

    -- Build and cap to FileName column size (256)
    DECLARE @Folder varchar(256) =
        LEFT('\\sf-file18\CurrentYear\QIP\' + @OrderNumber, 256);

    DELETE FROM dbo.EstimateImage
    WHERE EstimateNumber = @OrderNumber;

    INSERT INTO dbo.EstimateImage
        (EstimateNumber, ComponentNumber, FileName, FileType, FileSize, ImageTypeCode, Createdatim)
    VALUES
        (@OrderNumber, 1, @Folder, @FileType, 0, '050', GETDATE());

    COMMIT TRANSACTION;

    -- Optional: makes it easier to see what got written if Switch logs result sets
    SELECT 'OK' AS Status, @OrderNumber AS EstimateNumber, @Folder AS FileNameWritten;

END TRY
BEGIN CATCH
    IF (XACT_STATE() <> 0) ROLLBACK TRANSACTION;
    DECLARE @msg nvarchar(4000) = ERROR_MESSAGE();
    RAISERROR('EstimateImage insert failed: %s', 16, 1, @msg);
END CATCH;



SET NOCOUNT ON;
SET XACT_ABORT ON;

BEGIN TRANSACTION;

-- Prevent two Switch jobs racing the same EstimateNumber
DECLARE @lockResult int;
EXEC @lockResult = sp_getapplock
    @Resource  = 'EstimateImage|[Job.PrivateData:Key="quote_number"]',
    @LockMode  = 'Exclusive',
    @LockOwner = 'Transaction',
    @LockTimeout = 15000;

IF (@lockResult < 0)
    THROW 50002, 'Could not acquire applock for EstimateNumber (timeout).', 1;


-- Remove estimate images (scoped to this job)
DELETE FROM EstimateImage
WHERE EstimateNumber = '[Job.PrivateData:Key="quote_number"]';

-- Insert record
INSERT INTO EstimateImage
    (EstimateNumber, ComponentNumber, FileName, FileType, FileSize, ImageTypeCode, Createdatim)
VALUES
    ('[Job.PrivateData:Key="quote_number"]', 1, '\\sf-file18\CurrentYear\QIP\[Job.PrivateData:Key="quote_number"]', 'Estimate Folder', 0, '050', GETDATE());

COMMIT TRANSACTION;



BEGIN TRANSACTION;

-- Remove estimate images (scoped to this job)
DELETE FROM EstimateImage
WHERE EstimateNumber = '[Job.PrivateData:Key="quote_number"]';

-- Insert record
INSERT INTO EstimateImage
    (EstimateNumber, ComponentNumber, FileName, FileType, FileSize, ImageTypeCode, Createdatim)
VALUES
    ('[Job.PrivateData:Key="quote_number"]', 1, '\\sf-file18\CurrentYear\QIP\[Job.PrivateData:Key="quote_number"]', 'Estimate Folder', 0, '050', GETDATE());

COMMIT TRANSACTION;
