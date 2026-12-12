-- ParaBloom schema (PostgreSQL 17).
-- This migration is the single source of truth for the database structure.
-- Hibernate runs with ddl-auto=validate and never creates tables.

CREATE TABLE users (
    id            BIGSERIAL PRIMARY KEY,
    name          VARCHAR(120) NOT NULL,
    email         VARCHAR(180) NOT NULL UNIQUE CHECK (email = LOWER(email)),
    phone         VARCHAR(30),
    password_hash VARCHAR(100) NOT NULL,
    role          VARCHAR(20)  NOT NULL DEFAULT 'USER' CHECK (role IN ('USER', 'ADMIN')),
    active        BOOLEAN      NOT NULL DEFAULT TRUE
);

CREATE INDEX idx_users_email ON users (email);

CREATE TABLE addresses (
    id      BIGSERIAL PRIMARY KEY,
    user_id BIGINT       NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    label   VARCHAR(40)  NOT NULL,
    street  VARCHAR(200) NOT NULL,
    city    VARCHAR(120) NOT NULL,
    phone   VARCHAR(30)  NOT NULL
);

CREATE INDEX idx_addresses_user ON addresses (user_id);

CREATE TABLE products (
    id           BIGSERIAL PRIMARY KEY,
    name         VARCHAR(180)   NOT NULL,
    brand        VARCHAR(120)   NOT NULL,
    category     VARCHAR(60)    NOT NULL,
    price        NUMERIC(10, 2) NOT NULL CHECK (price >= 0),
    old_price    NUMERIC(10, 2) CHECK (old_price IS NULL OR old_price > price),
    rating       NUMERIC(2, 1)  NOT NULL DEFAULT 0 CHECK (rating >= 0 AND rating <= 5),
    review_count INTEGER        NOT NULL DEFAULT 0 CHECK (review_count >= 0),
    stock        INTEGER        NOT NULL DEFAULT 0 CHECK (stock >= 0),
    description  TEXT,
    image_url    VARCHAR(500)
);

CREATE INDEX idx_products_category ON products (category);
CREATE INDEX idx_products_brand ON products (brand);
CREATE INDEX idx_products_price ON products (price);

CREATE TABLE product_needs (
    product_id BIGINT      NOT NULL REFERENCES products (id) ON DELETE CASCADE,
    need       VARCHAR(60) NOT NULL,
    PRIMARY KEY (product_id, need)
);

CREATE TABLE promo_codes (
    id               BIGSERIAL PRIMARY KEY,
    code             VARCHAR(40) NOT NULL UNIQUE,
    discount_percent INTEGER     NOT NULL CHECK (discount_percent BETWEEN 1 AND 100),
    active           BOOLEAN     NOT NULL DEFAULT TRUE
);

CREATE TABLE orders (
    id              BIGSERIAL PRIMARY KEY,
    reference       VARCHAR(20)    NOT NULL UNIQUE,
    user_id         BIGINT         NOT NULL REFERENCES users (id),
    customer_name   VARCHAR(120)   NOT NULL,
    customer_email  VARCHAR(180)   NOT NULL,
    created_at      TIMESTAMP(6) WITH TIME ZONE NOT NULL,
    status          VARCHAR(20)    NOT NULL CHECK (status IN ('RECEIVED', 'PREPARING', 'IN_DELIVERY', 'DELIVERED')),
    pickup          BOOLEAN        NOT NULL DEFAULT FALSE,
    payment_method  VARCHAR(20)    NOT NULL CHECK (payment_method IN ('CARD', 'WALLET', 'COD')),
    subtotal        NUMERIC(10, 2) NOT NULL CHECK (subtotal >= 0),
    discount        NUMERIC(10, 2) NOT NULL CHECK (discount >= 0),
    delivery        NUMERIC(10, 2) NOT NULL CHECK (delivery >= 0),
    total           NUMERIC(10, 2) NOT NULL CHECK (total >= 0),
    promo_code      VARCHAR(40),
    shipping_label  VARCHAR(40),
    shipping_street VARCHAR(200),
    shipping_city   VARCHAR(120),
    shipping_phone  VARCHAR(30)
);

CREATE INDEX idx_orders_user ON orders (user_id);
CREATE INDEX idx_orders_status ON orders (status);

CREATE TABLE order_items (
    id           BIGSERIAL PRIMARY KEY,
    order_id     BIGINT         NOT NULL REFERENCES orders (id) ON DELETE CASCADE,
    product_id   BIGINT         NOT NULL,
    product_name VARCHAR(180)   NOT NULL,
    product_size VARCHAR(30)    NOT NULL,
    quantity     INTEGER        NOT NULL CHECK (quantity > 0),
    unit_price   NUMERIC(10, 2) NOT NULL CHECK (unit_price >= 0)
);

CREATE INDEX idx_order_items_order ON order_items (order_id);

CREATE TABLE reviews (
    id          BIGSERIAL PRIMARY KEY,
    product_id  BIGINT       NOT NULL REFERENCES products (id) ON DELETE CASCADE,
    author_name VARCHAR(120) NOT NULL,
    stars       INTEGER      NOT NULL CHECK (stars BETWEEN 1 AND 5),
    content     TEXT         NOT NULL,
    verified    BOOLEAN      NOT NULL DEFAULT FALSE,
    created_at  TIMESTAMP(6) WITH TIME ZONE NOT NULL
);

CREATE INDEX idx_reviews_product ON reviews (product_id);

CREATE TABLE user_wishlist (
    user_id    BIGINT NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    product_id BIGINT NOT NULL REFERENCES products (id) ON DELETE CASCADE,
    PRIMARY KEY (user_id, product_id)
);
