-- Accent/case-insensitive catalogue search.
-- The application keeps this column up to date from name, brand, category and
-- description; this migration only creates it, then the startup bootstrap
-- fills the existing rows with the same Java folding rules.

ALTER TABLE products ADD COLUMN search_text TEXT;
