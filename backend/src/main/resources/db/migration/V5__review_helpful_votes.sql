-- V5: helpful votes on product reviews (Phase B, chunk 2).
ALTER TABLE reviews ADD COLUMN helpful_count INTEGER NOT NULL DEFAULT 0;
