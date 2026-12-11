--liquibase formatted sql

--changeset fumiga:notifications-003-monthly-summary-preference
-- HU-CLI-007: el cliente puede apagar el resumen mensual por correo (encendido por defecto, como los demás avisos).
ALTER TABLE notifications.customer_preference ADD COLUMN monthly_summary_email BOOLEAN NOT NULL DEFAULT TRUE;
--rollback ALTER TABLE notifications.customer_preference DROP COLUMN monthly_summary_email;
