-- V6: retention, communication and account features (Phase B, chunk 3).

-- Orders can now be cancelled while still RECEIVED.
ALTER TABLE orders DROP CONSTRAINT IF EXISTS orders_status_check;
ALTER TABLE orders ADD CONSTRAINT orders_status_check CHECK (
    status IN ('RECEIVED', 'PREPARING', 'IN_DELIVERY', 'DELIVERED', 'CANCELLED')
);

CREATE TABLE order_status_history (
    id         BIGSERIAL PRIMARY KEY,
    order_id   BIGINT      NOT NULL REFERENCES orders (id) ON DELETE CASCADE,
    status     VARCHAR(20) NOT NULL CHECK (
        status IN ('RECEIVED', 'PREPARING', 'IN_DELIVERY', 'DELIVERED', 'CANCELLED')
    ),
    changed_at TIMESTAMP(6) WITH TIME ZONE NOT NULL
);
CREATE INDEX idx_order_status_history_order ON order_status_history (order_id);

-- Existing orders get a synthetic first event so their timeline is never empty.
INSERT INTO order_status_history (order_id, status, changed_at)
SELECT id, status, created_at FROM orders;

CREATE TABLE notifications (
    id         BIGSERIAL PRIMARY KEY,
    user_id    BIGINT      NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    order_id   BIGINT      REFERENCES orders (id) ON DELETE CASCADE,
    type       VARCHAR(40) NOT NULL,
    status     VARCHAR(20),
    reference  VARCHAR(20),
    read_at    TIMESTAMP(6) WITH TIME ZONE,
    created_at TIMESTAMP(6) WITH TIME ZONE NOT NULL
);
CREATE INDEX idx_notifications_user ON notifications (user_id, created_at DESC);

CREATE TABLE password_reset_tokens (
    id         BIGSERIAL PRIMARY KEY,
    user_id    BIGINT      NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    token_hash VARCHAR(64) NOT NULL UNIQUE,
    expires_at TIMESTAMP(6) WITH TIME ZONE NOT NULL,
    used       BOOLEAN     NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP(6) WITH TIME ZONE NOT NULL
);
CREATE INDEX idx_password_reset_user ON password_reset_tokens (user_id);

CREATE TABLE pickup_points (
    id       BIGSERIAL PRIMARY KEY,
    name     VARCHAR(180) NOT NULL,
    address  VARCHAR(200) NOT NULL,
    city     VARCHAR(120) NOT NULL,
    postcode VARCHAR(20)  NOT NULL,
    hours    VARCHAR(255) NOT NULL,
    active   BOOLEAN      NOT NULL DEFAULT TRUE
);

INSERT INTO pickup_points (name, address, city, postcode, hours) VALUES
    ('ParaBloom Paris République', '18 boulevard de la République', 'Paris', '75011', 'Lun-Sam 9h-20h · Dim 10h-13h'),
    ('ParaBloom Lyon Part-Dieu', '7 rue du Docteur Bouchut', 'Lyon', '69003', 'Lun-Sam 8h30-19h30'),
    ('ParaBloom Marseille Prado', '245 avenue du Prado', 'Marseille', '13008', 'Lun-Sam 9h-19h'),
    ('ParaBloom Lille Grand Place', '12 rue Nationale', 'Lille', '59000', 'Lun-Sam 9h30-19h');

-- Loyalty promo codes are tied to the customer who redeemed them.
ALTER TABLE promo_codes ADD COLUMN user_id BIGINT REFERENCES users (id) ON DELETE CASCADE;
ALTER TABLE promo_codes ADD COLUMN points_cost INTEGER NOT NULL DEFAULT 0;
CREATE INDEX idx_promo_codes_user ON promo_codes (user_id);
