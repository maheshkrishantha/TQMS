CREATE TYPE "BidBondType" AS ENUM ('BANK', 'CASH');

ALTER TABLE "Tender"
ADD COLUMN "bidBondType" "BidBondType";

UPDATE "Tender"
SET "bidBondType" = 'BANK'
WHERE "bidBondRequired" = true;
