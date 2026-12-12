-- V7: immutable audit trail for every stock movement.

CREATE TABLE stock_audit_log (
    id          BIGSERIAL PRIMARY KEY,
    product_id  BIGINT       NOT NULL REFERENCES products (id) ON DELETE CASCADE,
    variant_id  BIGINT       REFERENCES product_variants (id) ON DELETE SET NULL,
    delta       INTEGER      NOT NULL,
    stock_after INTEGER      NOT NULL CHECK (stock_after >= 0),
    reason      VARCHAR(40)  NOT NULL,
    created_at  TIMESTAMP(6) WITH TIME ZONE NOT NULL
);

CREATE INDEX idx_stock_audit_product ON stock_audit_log (product_id, created_at DESC);
CREATE INDEX idx_stock_audit_created ON stock_audit_log (created_at DESC);
