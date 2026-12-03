ALTER TABLE "Registration"
ADD COLUMN "registeredItems" TEXT[] NOT NULL DEFAULT ARRAY[]::TEXT[];

UPDATE "Registration" AS registration
SET "registeredItems" = COALESCE(
    (
        SELECT array_agg(item."name" ORDER BY item."name")
        FROM "RegistrationItem" AS registration_item
        JOIN "Item" AS item ON item."id" = registration_item."itemId"
        WHERE registration_item."registrationId" = registration."id"
    ),
    ARRAY[]::TEXT[]
);

DROP TABLE "RegistrationItem";
