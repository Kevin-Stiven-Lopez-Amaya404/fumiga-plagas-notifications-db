--liquibase formatted sql

--changeset fumiga:notifications-001-schema
-- Dominio notifications (ADR-004/ADR-007): envia los correos que piden los demas servicios por eventos.
CREATE SCHEMA IF NOT EXISTS notifications;

-- ADR-005: eventos ya procesados (la entrega es "al menos una vez": un evento repetido no manda dos correos)
CREATE TABLE notifications.processed_event (
    event_id      UUID PRIMARY KEY,
    processed_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Bitacora de cada correo: a quien, que, y si salio o fallo (para auditoria y soporte)
CREATE TABLE notifications.email_log (
    id          UUID PRIMARY KEY,
    event_id    UUID,
    event_type  VARCHAR(100) NOT NULL,
    to_address  VARCHAR(254) NOT NULL,
    subject     VARCHAR(200) NOT NULL,
    status      VARCHAR(10)  NOT NULL CHECK (status IN ('sent', 'failed')),
    error       VARCHAR(500),
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT now()
);
CREATE INDEX email_log_created_idx ON notifications.email_log (created_at DESC);
--rollback DROP SCHEMA notifications CASCADE;
