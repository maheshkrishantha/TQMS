-- Run only after taking a production backup.
-- First inspect the connected target with:
-- SELECT current_database(), inet_server_addr(), inet_server_port();
-- Replace both expected values below with the verified production values.
-- This preserves users, master data, and audit logs.

BEGIN;

DO $guard$
DECLARE
    expected_database_name text := 'REPLACE_WITH_PRODUCTION_DATABASE_NAME';
    expected_server_address inet := NULL;
BEGIN
    IF expected_database_name = 'REPLACE_WITH_PRODUCTION_DATABASE_NAME'
       OR expected_server_address IS NULL THEN
        RAISE EXCEPTION 'Set the verified production database name and server address before running cleanup';
    END IF;

    IF current_database() <> expected_database_name
       OR inet_server_addr() IS DISTINCT FROM expected_server_address THEN
        RAISE EXCEPTION 'Connected database does not match the configured production target';
    END IF;
END
$guard$;

DELETE FROM "Notification"
WHERE "referenceId" IN (
    SELECT "id" FROM "Tender"
    UNION
    SELECT "id" FROM "Registration"
    UNION
    SELECT "id" FROM "Quotation"
    UNION
    SELECT "id" FROM "PurchaseOrder"
    UNION
    SELECT "id" FROM "SupplierPrice"
);

TRUNCATE TABLE "Registration", "Tender" CASCADE;

SELECT
    (SELECT COUNT(*) FROM "Registration") AS registrations_remaining,
    (SELECT COUNT(*) FROM "Tender") AS tenders_remaining;

COMMIT;
