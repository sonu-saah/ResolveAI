
BEGIN;

-- Create two test tenants.
INSERT INTO tenants (id, name, slug)
VALUES
(
    '10000000-0000-0000-0000-000000000001',
    'Tenant A Test',
    'tenant-a-test'
),
(
    '20000000-0000-0000-0000-000000000002',
    'Tenant B Test',
    'tenant-b-test'
);

-- Create two test users.
INSERT INTO users (id, full_name, email, password_hash)
VALUES
(
    '10000000-0000-0000-0000-000000000011',
    'User A',
    'user-a-test@example.com',
    'test_hash'
),
(
    '20000000-0000-0000-0000-000000000022',
    'User B',
    'user-b-test@example.com',
    'test_hash'
);

-- Create tenant memberships.
INSERT INTO tenant_memberships (tenant_id, user_id, role)
VALUES
(
    '10000000-0000-0000-0000-000000000001',
    '10000000-0000-0000-0000-000000000011',
    'employee'
),
(
    '20000000-0000-0000-0000-000000000002',
    '20000000-0000-0000-0000-000000000022',
    'employee'
);

-- Create one department for each tenant.
INSERT INTO departments (id, tenant_id, name)
VALUES
(
    '10000000-0000-0000-0000-000000000101',
    '10000000-0000-0000-0000-000000000001',
    'IT Tenant A'
),
(
    '20000000-0000-0000-0000-000000000202',
    '20000000-0000-0000-0000-000000000002',
    'IT Tenant B'
);

-- Create a valid ticket for Tenant A.
INSERT INTO tickets (
    id,
    tenant_id,
    requester_id,
    department_id,
    subject,
    description
)
VALUES (
    '10000000-0000-0000-0000-000000000301',
    '10000000-0000-0000-0000-000000000001',
    '10000000-0000-0000-0000-000000000011',
    '10000000-0000-0000-0000-000000000101',
    'Tenant A Test Ticket',
    'Testing tenant isolation'
);

-- Test that Tenant A cannot use Tenant B department.
DO $$
BEGIN
    BEGIN
        INSERT INTO tickets (
            tenant_id,
            requester_id,
            department_id,
            subject,
            description
        )
        VALUES (
            '10000000-0000-0000-0000-000000000001',
            '10000000-0000-0000-0000-000000000011',
            '20000000-0000-0000-0000-000000000202',
            'Invalid Department Test',
            'This insert must fail'
        );

        RAISE EXCEPTION 'TEST FAILED: Cross-tenant department was accepted';

    EXCEPTION
        WHEN foreign_key_violation THEN
            RAISE NOTICE 'PASS: Cross-tenant department blocked';
    END;
END $$;

-- Test that Tenant A cannot assign Tenant B user.
DO $$
BEGIN
    BEGIN
        INSERT INTO tickets (
            tenant_id,
            requester_id,
            department_id,
            assigned_to_user_id,
            subject,
            description
        )
        VALUES (
            '10000000-0000-0000-0000-000000000001',
            '10000000-0000-0000-0000-000000000011',
            '10000000-0000-0000-0000-000000000101',
            '20000000-0000-0000-0000-000000000022',
            'Invalid Assignee Test',
            'This insert must fail'
        );

        RAISE EXCEPTION 'TEST FAILED: Cross-tenant assignee was accepted';

    EXCEPTION
        WHEN foreign_key_violation THEN
            RAISE NOTICE 'PASS: Cross-tenant assignee blocked';
    END;
END $$;

-- Test that Tenant B user cannot comment on Tenant A ticket.
DO $$
BEGIN
    BEGIN
        INSERT INTO ticket_comments (
            tenant_id,
            ticket_id,
            user_id,
            comment
        )
        VALUES (
            '10000000-0000-0000-0000-000000000001',
            '10000000-0000-0000-0000-000000000301',
            '20000000-0000-0000-0000-000000000022',
            'This comment must fail'
        );

        RAISE EXCEPTION 'TEST FAILED: Cross-tenant comment was accepted';

    EXCEPTION
        WHEN foreign_key_violation THEN
            RAISE NOTICE 'PASS: Cross-tenant comment blocked';
    END;
END $$;

-- Remove all test data.
ROLLBACK;
