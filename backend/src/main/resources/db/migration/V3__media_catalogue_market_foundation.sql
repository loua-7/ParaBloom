-- V3: media/catalogue/market foundation for Phase B Chunk 1
-- Additive migration; keeps V1/V2 data valid.

CREATE TABLE brands (
    id          BIGSERIAL PRIMARY KEY,
    name        VARCHAR(120) NOT NULL UNIQUE,
    slug        VARCHAR(140) NOT NULL UNIQUE,
    logo_url    VARCHAR(500),
    description TEXT
);

CREATE TABLE categories (
    id          BIGSERIAL PRIMARY KEY,
    name        VARCHAR(60)  NOT NULL UNIQUE,
    slug        VARCHAR(80)  NOT NULL UNIQUE,
    image_url   VARCHAR(500),
    description TEXT
);

CREATE TABLE product_images (
    id         BIGSERIAL PRIMARY KEY,
    product_id BIGINT       NOT NULL REFERENCES products (id) ON DELETE CASCADE,
    url        VARCHAR(500) NOT NULL,
    alt        VARCHAR(255),
    position   INTEGER      NOT NULL DEFAULT 0,
    kind       VARCHAR(30)  NOT NULL DEFAULT 'gallery'
);
CREATE INDEX idx_product_images_product ON product_images (product_id);

CREATE TABLE product_variants (
    id         BIGSERIAL PRIMARY KEY,
    product_id BIGINT         NOT NULL REFERENCES products (id) ON DELETE CASCADE,
    label      VARCHAR(60)    NOT NULL,
    price      NUMERIC(10, 2) NOT NULL CHECK (price >= 0),
    old_price  NUMERIC(10, 2) CHECK (old_price IS NULL OR old_price > 0),
    stock      INTEGER        NOT NULL DEFAULT 0 CHECK (stock >= 0),
    sku        VARCHAR(80)    NOT NULL UNIQUE
);
CREATE INDEX idx_product_variants_product ON product_variants (product_id);

CREATE TABLE banners (
    id         BIGSERIAL PRIMARY KEY,
    title      VARCHAR(180) NOT NULL,
    subtitle   VARCHAR(255),
    image_url  VARCHAR(500) NOT NULL,
    link_type  VARCHAR(30)  NOT NULL DEFAULT 'none',
    link_value VARCHAR(255),
    position   INTEGER      NOT NULL DEFAULT 0,
    active     BOOLEAN      NOT NULL DEFAULT TRUE
);

-- Product extensions
ALTER TABLE products ADD COLUMN brand_id BIGINT REFERENCES brands (id);
ALTER TABLE products ADD COLUMN category_id BIGINT REFERENCES categories (id);
ALTER TABLE products ADD COLUMN description_en TEXT;
ALTER TABLE products ADD COLUMN ingredients TEXT;
ALTER TABLE products ADD COLUMN usage_advice TEXT;
ALTER TABLE products ADD COLUMN precautions TEXT;
ALTER TABLE products ADD COLUMN vat_rate NUMERIC(4, 2) NOT NULL DEFAULT 20.00;
ALTER TABLE products ADD COLUMN loyalty_points INTEGER NOT NULL DEFAULT 0;
ALTER TABLE products ADD COLUMN featured BOOLEAN NOT NULL DEFAULT FALSE;
ALTER TABLE products ADD COLUMN is_new BOOLEAN NOT NULL DEFAULT FALSE;
ALTER TABLE products ADD COLUMN slug VARCHAR(180);

CREATE INDEX idx_products_brand_id ON products (brand_id);
CREATE INDEX idx_products_category_id ON products (category_id);

-- User loyalty
ALTER TABLE users ADD COLUMN loyalty_points INTEGER NOT NULL DEFAULT 0;
ALTER TABLE users ADD COLUMN loyalty_tier VARCHAR(30) NOT NULL DEFAULT 'BRONZE';

-- Order delivery/loyalty/VAT fields
ALTER TABLE orders ADD COLUMN vat_amount NUMERIC(10, 2) NOT NULL DEFAULT 0;
ALTER TABLE orders ADD COLUMN vat_rate NUMERIC(4, 2) NOT NULL DEFAULT 20.00;
ALTER TABLE orders ADD COLUMN delivery_option VARCHAR(30) NOT NULL DEFAULT 'STANDARD';
ALTER TABLE orders ADD COLUMN delivery_fee NUMERIC(10, 2) NOT NULL DEFAULT 0;
ALTER TABLE orders ADD COLUMN pickup_point_id VARCHAR(60);
ALTER TABLE orders ADD COLUMN pickup_point_name VARCHAR(180);
ALTER TABLE orders ADD COLUMN order_notes TEXT;
ALTER TABLE orders ADD COLUMN loyalty_points_earned INTEGER NOT NULL DEFAULT 0;
ALTER TABLE orders ADD COLUMN loyalty_points_redeemed INTEGER NOT NULL DEFAULT 0;

-- Order items variant
ALTER TABLE order_items ADD COLUMN variant_id BIGINT;
ALTER TABLE order_items ADD COLUMN variant_label VARCHAR(60);

ALTER TABLE addresses ADD COLUMN postcode VARCHAR(20);
ALTER TABLE addresses ADD COLUMN country VARCHAR(60) NOT NULL DEFAULT 'France';
ALTER TABLE users ADD COLUMN locale VARCHAR(10) NOT NULL DEFAULT 'fr_FR';
ALTER TABLE users ADD COLUMN market VARCHAR(10) NOT NULL DEFAULT 'FR';
