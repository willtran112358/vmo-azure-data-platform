-- GDPR right-to-erasure propagation — mark PII for deletion across medallion layers
-- Run after Purview / privacy workflow approval

DECLARE @subject_id UNIQUEIDENTIFIER = @p_subject_id;
DECLARE @requested_at DATETIME2 = SYSUTCDATETIME();

UPDATE core.dim_customer
SET
    is_deleted = 1,
    deleted_at = @requested_at,
    email = 'REDACTED',
    phone = 'REDACTED',
    full_name = 'REDACTED'
WHERE customer_id = @subject_id;

INSERT INTO governance.privacy_erasure_log (subject_id, table_name, action, requested_at)
VALUES
    (@subject_id, 'core.dim_customer', 'REDACTED', @requested_at),
    (@subject_id, 'silver.customer_events', 'QUEUED_ADLS_PURGE', @requested_at);

-- Downstream: Logic App / ADF pipeline purges ADLS paths tagged with subject_id
