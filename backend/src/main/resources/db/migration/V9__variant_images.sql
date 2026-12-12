-- Variant-specific packshots.
-- Images with a NULL variant_id keep belonging to the product gallery; images
-- bound to a variant are shown when the customer selects that variant.

ALTER TABLE product_images
    ADD COLUMN variant_id BIGINT REFERENCES product_variants (id) ON DELETE CASCADE;

CREATE INDEX idx_product_images_variant ON product_images (variant_id);

-- Demo mapping: the last two packshots of the first two products become the
-- dedicated views for their two variants. Product gallery keeps view-1/view-2.
UPDATE product_images
SET variant_id = (SELECT id FROM product_variants WHERE product_id = 1 AND label = '50 ml')
WHERE product_id = 1 AND position = 3;

UPDATE product_images
SET variant_id = (SELECT id FROM product_variants WHERE product_id = 1 AND label = '100 ml')
WHERE product_id = 1 AND position = 4;

UPDATE product_images
SET variant_id = (SELECT id FROM product_variants WHERE product_id = 2 AND label = '30 ml')
WHERE product_id = 2 AND position = 3;

UPDATE product_images
SET variant_id = (SELECT id FROM product_variants WHERE product_id = 2 AND label = '50 ml')
WHERE product_id = 2 AND position = 4;
