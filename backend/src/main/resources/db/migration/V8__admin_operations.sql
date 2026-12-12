-- V8: admin operations (Phase B, chunk 4).
-- Adds internal notes to orders and indexes used by the dashboard/reporting.

ALTER TABLE orders ADD COLUMN admin_notes TEXT;

CREATE INDEX idx_orders_created_at ON orders (created_at DESC);
CREATE INDEX idx_order_items_product ON order_items (product_id);

-- Promo codes are always a percentage between 1 and 100.
ALTER TABLE promo_codes ADD CONSTRAINT promo_codes_discount_check
    CHECK (discount_percent BETWEEN 1 AND 100);
