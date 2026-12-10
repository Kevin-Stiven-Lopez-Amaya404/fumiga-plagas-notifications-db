--liquibase formatted sql

--changeset fumiga:notifications-002-customer-preference
-- HU-CLI-007: correos que la empresa cliente quiere recibir. Sin fila = todo encendido (valor por defecto).
CREATE TABLE notifications.customer_preference (
    customer_id                 UUID PRIMARY KEY,
    en_route_email              BOOLEAN     NOT NULL DEFAULT TRUE,
    certificate_expiring_email  BOOLEAN     NOT NULL DEFAULT TRUE,
    updated_by                  UUID        NOT NULL,
    updated_at                  TIMESTAMPTZ NOT NULL DEFAULT now()
);
--rollback DROP TABLE notifications.customer_preference;
