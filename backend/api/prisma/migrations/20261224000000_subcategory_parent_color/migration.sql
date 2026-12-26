-- MOB-P6-023: subcategories show their parent's colour. Only fills the empty ones; a colour someone picked stays
-- until that parent's colour changes.
UPDATE "Category" AS child
SET "colorToken" = parent."colorToken"
FROM "Category" AS parent
WHERE child."parentId" = parent."id"
  AND child."colorToken" IS NULL
  AND parent."colorToken" IS NOT NULL;
