
BEGIN;

-- Create two temporary test tenants.
INSERT INTO tenants (id, name, slug)
VALUES
(
    'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa',
    'RLS Tenant A',
    'rls-tenant-a-test'
),
(
    'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb',
    'RLS Tenant B',
    'rls-tenant-b-test'
);

-- Create one department for each tenant.
INSERT INTO departments (tenant_id, name)
VALUES
(
    'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa',
    'Tenant A Department'
),
(
    'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb',
    'Tenant B Department'
);

-- Test RLS using the actual application database role.
SET LOCAL ROLE resolveai_app;

-- Set Tenant A as the active tenant.
SELECT set_config(
    'app.current_tenant',
    'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa',
    TRUE
);

-- Verify Tenant A can see only its own records.
DO $$
DECLARE
    tenant_count INTEGER;
    department_count INTEGER;
BEGIN
    SELECT COUNT(*) INTO tenant_count FROM tenants;
    SELECT COUNT(*) INTO department_count FROM departments;

    IF tenant_count <> 1 OR department_count <> 1 THEN
        RAISE EXCEPTION 'FAIL: Tenant A visibility check';
    END IF;

    RAISE NOTICE 'PASS: Tenant A can see only its own records';
END $$;

-- Verify Tenant A cannot insert a Tenant B department.
DO $$
BEGIN
    BEGIN
        INSERT INTO departments (tenant_id, name)
        VALUES (
            'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb',
            'Unauthorized Department'
        );

        RAISE EXCEPTION 'FAIL: Cross-tenant insert was allowed';

    EXCEPTION
        WHEN insufficient_privilege THEN
            RAISE NOTICE 'PASS: Cross-tenant insert blocked';
    END;
END $$;

-- Switch the active tenant to Tenant B.
SELECT set_config(
    'app.current_tenant',
    'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb',
    TRUE
);

-- Verify Tenant B cannot read or update Tenant A records.
DO $$
DECLARE
    tenant_count INTEGER;
    department_count INTEGER;
    updated_count INTEGER;
BEGIN
    SELECT COUNT(*) INTO tenant_count FROM tenants;
    SELECT COUNT(*) INTO department_count FROM departments;

    UPDATE departments
    SET name = 'Unauthorized Update'
    WHERE tenant_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';

    GET DIAGNOSTICS updated_count = ROW_COUNT;

    IF tenant_count <> 1
       OR department_count <> 1
       OR updated_count <> 0 THEN
        RAISE EXCEPTION 'FAIL: Tenant B isolation check';
    END IF;

    RAISE NOTICE 'PASS: Tenant B cannot access Tenant A records';
END $$;

ROLLBACK;
