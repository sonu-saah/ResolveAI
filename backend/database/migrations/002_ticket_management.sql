
BEGIN;

-- Create departments for each tenant.
CREATE TABLE IF NOT EXISTS departments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_department_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants(id) ON DELETE CASCADE,

    CONSTRAINT departments_tenant_id_unique
        UNIQUE (tenant_id, id),

    CONSTRAINT departments_tenant_name_unique
        UNIQUE (tenant_id, name)
);

-- Create support tickets with tenant-aware relationships.
CREATE TABLE IF NOT EXISTS tickets (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    ticket_number BIGINT GENERATED ALWAYS AS IDENTITY,
    tenant_id UUID NOT NULL,
    requester_id UUID NOT NULL,
    department_id UUID NOT NULL,
    assigned_to_user_id UUID,
    subject VARCHAR(200) NOT NULL,
    description TEXT NOT NULL,

    status VARCHAR(20) NOT NULL DEFAULT 'open'
        CHECK (
            status IN (
                'open',
                'assigned',
                'in_progress',
                'pending',
                'resolved',
                'closed'
            )
        ),

    priority VARCHAR(20) NOT NULL DEFAULT 'medium'
        CHECK (
            priority IN ('low', 'medium', 'high', 'critical')
        ),

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    resolved_at TIMESTAMPTZ,
    closed_at TIMESTAMPTZ,

    CONSTRAINT tickets_tenant_number_unique
        UNIQUE (tenant_id, ticket_number),

    CONSTRAINT tickets_tenant_id_unique
        UNIQUE (tenant_id, id),

    CONSTRAINT fk_ticket_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants(id) ON DELETE CASCADE,

    CONSTRAINT fk_ticket_requester
        FOREIGN KEY (tenant_id, requester_id)
        REFERENCES tenant_memberships(tenant_id, user_id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_ticket_department
        FOREIGN KEY (tenant_id, department_id)
        REFERENCES departments(tenant_id, id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_ticket_assignee
        FOREIGN KEY (tenant_id, assigned_to_user_id)
        REFERENCES tenant_memberships(tenant_id, user_id)
        ON DELETE RESTRICT
);

-- Create ticket comments and internal notes.
CREATE TABLE IF NOT EXISTS ticket_comments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL,
    ticket_id UUID NOT NULL,
    user_id UUID NOT NULL,
    comment TEXT NOT NULL,
    is_internal BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_comment_ticket
        FOREIGN KEY (tenant_id, ticket_id)
        REFERENCES tickets(tenant_id, id)
        ON DELETE CASCADE,

    CONSTRAINT fk_comment_membership
        FOREIGN KEY (tenant_id, user_id)
        REFERENCES tenant_memberships(tenant_id, user_id)
        ON DELETE RESTRICT
);

-- Maintain ticket status change history.
CREATE TABLE IF NOT EXISTS ticket_status_history (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL,
    ticket_id UUID NOT NULL,
    old_status VARCHAR(20),
    new_status VARCHAR(20) NOT NULL,
    changed_by_user_id UUID,
    change_note TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT ticket_history_old_status_check
        CHECK (
            old_status IS NULL OR
            old_status IN (
                'open',
                'assigned',
                'in_progress',
                'pending',
                'resolved',
                'closed'
            )
        ),

    CONSTRAINT ticket_history_new_status_check
        CHECK (
            new_status IN (
                'open',
                'assigned',
                'in_progress',
                'pending',
                'resolved',
                'closed'
            )
        ),

    CONSTRAINT fk_history_ticket
        FOREIGN KEY (tenant_id, ticket_id)
        REFERENCES tickets(tenant_id, id)
        ON DELETE CASCADE,

    CONSTRAINT fk_history_membership
        FOREIGN KEY (tenant_id, changed_by_user_id)
        REFERENCES tenant_memberships(tenant_id, user_id)
        ON DELETE RESTRICT
);

-- Add indexes for tenant-scoped queries.
CREATE INDEX IF NOT EXISTS departments_tenant_idx
ON departments(tenant_id);

CREATE INDEX IF NOT EXISTS tickets_tenant_status_idx
ON tickets(tenant_id, status);

CREATE INDEX IF NOT EXISTS tickets_tenant_priority_idx
ON tickets(tenant_id, priority);

CREATE INDEX IF NOT EXISTS tickets_tenant_requester_idx
ON tickets(tenant_id, requester_id);

CREATE INDEX IF NOT EXISTS tickets_tenant_assignee_idx
ON tickets(tenant_id, assigned_to_user_id);

CREATE INDEX IF NOT EXISTS tickets_tenant_department_idx
ON tickets(tenant_id, department_id);

CREATE INDEX IF NOT EXISTS ticket_comments_ticket_idx
ON ticket_comments(tenant_id, ticket_id, created_at);

CREATE INDEX IF NOT EXISTS ticket_history_ticket_idx
ON ticket_status_history(tenant_id, ticket_id, created_at);

COMMIT;
