--liquibase formatted sql

-- DCL (2026-12-13): el servicio notifications se conecta con su propio rol, notifications_app, que solo puede leer y escribir datos
-- de su esquema. No crea ni cambia tablas (eso lo hace Liquibase con el usuario dueno) ni ve los otros esquemas.
-- La clave del rol NO va aqui: la pone infra (deploy/db-roles.sh) desde el .env del servidor.

--changeset fumiga:notifications-100-app-role splitStatements:false
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'notifications_app') THEN
        CREATE ROLE notifications_app NOLOGIN;
    END IF;
    EXECUTE format('GRANT CONNECT ON DATABASE %I TO notifications_app', current_database());
END
$$;
--rollback DROP OWNED BY notifications_app; DROP ROLE IF EXISTS notifications_app;

--changeset fumiga:notifications-100-app-grants runOnChange:true
GRANT USAGE ON SCHEMA notifications TO notifications_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA notifications TO notifications_app;
GRANT USAGE, SELECT, UPDATE ON ALL SEQUENCES IN SCHEMA notifications TO notifications_app;
-- Las tablas y secuencias que Liquibase cree despues en este esquema quedan con los mismos permisos.
ALTER DEFAULT PRIVILEGES IN SCHEMA notifications GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO notifications_app;
ALTER DEFAULT PRIVILEGES IN SCHEMA notifications GRANT USAGE, SELECT, UPDATE ON SEQUENCES TO notifications_app;
--rollback REVOKE ALL ON ALL TABLES IN SCHEMA notifications FROM notifications_app; REVOKE ALL ON ALL SEQUENCES IN SCHEMA notifications FROM notifications_app; REVOKE USAGE ON SCHEMA notifications FROM notifications_app;
