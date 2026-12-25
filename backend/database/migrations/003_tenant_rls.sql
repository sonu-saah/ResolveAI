
BEGIN;

-- Enable and force RLS on tenant-scoped tables.
ALTER TABLE tenants ENABLE ROW LEVEL SECURITY;
ALTER TABLE tenants FORCE ROW LEVEL SECURITY;

ALTER TABLE tenant_memberships ENABLE ROW LEVEL SECURITY;
ALTER TABLE tenant_memberships FORCE ROW LEVEL SECURITY;

ALTER TABLE departments ENABLE ROW LEVEL SECURITY;
ALTER TABLE departments FORCE ROW LEVEL SECURITY;

ALTER TABLE tickets ENABLE ROW LEVEL SECURITY;
ALTER TABLE tickets FORCE ROW LEVEL SECURITY;

ALTER TABLE ticket_comments ENABLE ROW LEVEL SECURITY;
ALTER TABLE ticket_comments FORCE ROW LEVEL SECURITY;

ALTER TABLE ticket_status_history ENABLE ROW LEVEL SECURITY;
ALTER TABLE ticket_status_history FORCE ROW LEVEL SECURITY;

-- Restrict tenant records to the active tenant context.
CREATE POLICY tenant_isolation_policy ON tenants
FOR ALL
USING (
    id = NULLIF(current_setting('app.current_tenant', TRUE), '')::UUID
)
WITH CHECK (
    id = NULLIF(current_setting('app.current_tenant', TRUE), '')::UUID
);

-- Restrict memberships to the active tenant.
CREATE POLICY membership_isolation_policy ON tenant_memberships
FOR ALL
USING (
    tenant_id = NULLIF(current_setting('app.current_tenant', TRUE), '')::UUID
)
WITH CHECK (
    tenant_id = NULLIF(current_setting('app.current_tenant', TRUE), '')::UUID
);

-- Restrict departments to the active tenant.
CREATE POLICY department_isolation_policy ON departments
FOR ALL
USING (
    tenant_id = NULLIF(current_setting('app.current_tenant', TRUE), '')::UUID
)
WITH CHECK (
    tenant_id = NULLIF(current_setting('app.current_tenant', TRUE), '')::UUID
);

-- Restrict tickets to the active tenant.
CREATE POLICY ticket_isolation_policy ON tickets
FOR ALL
USING (
    tenant_id = NULLIF(current_setting('app.current_tenant', TRUE), '')::UUID
)
WITH CHECK (
    tenant_id = NULLIF(current_setting('app.current_tenant', TRUE), '')::UUID
);

-- Restrict comments to the active tenant.
CREATE POLICY comment_isolation_policy ON ticket_comments
FOR ALL
USING (
    tenant_id = NULLIF(current_setting('app.current_tenant', TRUE), '')::UUID
)
WITH CHECK (
    tenant_id = NULLIF(current_setting('app.current_tenant', TRUE), '')::UUID
);

-- Restrict status history to the active tenant.
CREATE POLICY history_isolation_policy ON ticket_status_history
FOR ALL
USING (
    tenant_id = NULLIF(current_setting('app.current_tenant', TRUE), '')::UUID
)
WITH CHECK (
    tenant_id = NULLIF(current_setting('app.current_tenant', TRUE), '')::UUID
);

-- Grant only the operations currently needed by the application.
GRANT SELECT, INSERT, UPDATE ON tenants TO resolveai_app;
GRANT SELECT, INSERT, UPDATE ON tenant_memberships TO resolveai_app;
GRANT SELECT, INSERT, UPDATE ON departments TO resolveai_app;
GRANT SELECT, INSERT, UPDATE ON tickets TO resolveai_app;
GRANT SELECT, INSERT ON ticket_comments TO resolveai_app;
GRANT SELECT, INSERT ON ticket_status_history TO resolveai_app;

-- Allow access to generated identity sequences.
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO resolveai_app;

COMMIT;
