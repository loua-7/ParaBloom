-- Optional device coordinates for delivery addresses.
-- Both columns stay NULL for addresses entered manually; the Flutter app fills
-- them when the customer taps "Use my location" at checkout.
-- The CHECK constraints mirror the @DecimalMin/@DecimalMax validation in the API.

ALTER TABLE addresses
    ADD COLUMN latitude DOUBLE PRECISION,
    ADD COLUMN longitude DOUBLE PRECISION;

ALTER TABLE addresses
    ADD CONSTRAINT chk_addresses_latitude
        CHECK (latitude IS NULL OR (latitude >= -90 AND latitude <= 90)),
    ADD CONSTRAINT chk_addresses_longitude
        CHECK (longitude IS NULL OR (longitude >= -180 AND longitude <= 180));
