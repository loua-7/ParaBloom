-- Forgot-password requests, shown to administrators in the admin panel ("Demandes").
CREATE TABLE password_reset_requests (
    id            BIGSERIAL PRIMARY KEY,
    user_id       BIGINT,
    email         VARCHAR(255) NOT NULL,
    requested_at  TIMESTAMP(6) WITH TIME ZONE NOT NULL,
    status        VARCHAR(20)  NOT NULL DEFAULT 'PENDING',
    handled_at    TIMESTAMP(6) WITH TIME ZONE,
    handled_by    VARCHAR(255),
    request_count INTEGER      NOT NULL DEFAULT 1,
    CONSTRAINT chk_password_request_status CHECK (status IN ('PENDING', 'DONE', 'DISMISSED'))
);
CREATE INDEX idx_password_requests_status ON password_reset_requests (status, requested_at DESC);
CREATE INDEX idx_password_requests_email ON password_reset_requests (email);
