# ResolveAI — Database Design

## 1. Database Overview

- Database: PostgreSQL 18.7
- Database Name: `resolveai_db`
- Port: `2004`
- Architecture: Shared Database + Shared Schema
- Multi-tenancy: Tenant-based data isolation using `tenant_id`.
- Primary Security Rule: A user must never access another organization's data.

This document distinguishes between the currently implemented schema and planned database features.

## 2. Database Design Principles

- Use UUID primary keys where appropriate.
- Use `tenant_id` for tenant-specific records.
- Use tenant-aware composite foreign keys.
- Use NOT NULL constraints where required.
- Add indexes for frequently queried columns.
- Use transactions for important operations.
- Enforce tenant isolation in backend queries.
- Use PostgreSQL Row-Level Security (RLS) as an additional security layer.
- Apply least-privilege database permissions.
- Keep database migrations version-controlled.

## 3. Implemented Database Tables

Seven tables have been created and verified through SQL migrations.

### 3.1 tenants

Stores registered organizations.

| Column | Type | Description |
|---|---|---|
| id | UUID | Primary key, generated automatically |
| name | VARCHAR(150) | Organization name |
| slug | VARCHAR(100) | Unique organization identifier |
| status | VARCHAR(20) | active, suspended or inactive |
| created_at | TIMESTAMPTZ | Creation time |
| updated_at | TIMESTAMPTZ | Last update |

Constraints:
- Primary key: `id`
- Unique: `slug`
- Status validation through CHECK constraint.

### 3.2 users

Stores user account information.

| Column | Type | Description |
|---|---|---|
| id | UUID | Primary key |
| full_name | VARCHAR(150) | User's full name |
| email | VARCHAR(255) | Login email |
| password_hash | TEXT | Hashed password |
| is_active | BOOLEAN | Account status |
| created_at | TIMESTAMPTZ | Creation time |
| updated_at | TIMESTAMPTZ | Last update |

Constraints:
- Primary key: `id`
- Case-insensitive unique email index: `users_email_lower_unique`.

A user can belong to multiple organizations through tenant memberships.

### 3.3 tenant_memberships

Connects users with organizations and defines their roles.

| Column | Type | Description |
|---|---|---|
| tenant_id | UUID | Organization reference |
| user_id | UUID | User reference |
| role | VARCHAR(20) | employee, technician or admin |
| status | VARCHAR(20) | active, invited or suspended |
| joined_at | TIMESTAMPTZ | Membership creation time |

Constraints:
- Composite primary key: `(tenant_id, user_id)`.
- Foreign key: `tenant_id` references `tenants(id)`.
- Foreign key: `user_id` references `users(id)`.
- Index: `memberships_user_idx` on `user_id`.

A separate membership UUID is not currently implemented. The tenant and user combination uniquely identifies a membership.

### 3.4 departments

Stores organization-specific departments.

| Column | Type | Description |
|---|---|---|
| id | UUID | Primary key |
| tenant_id | UUID | Organization reference |
| name | VARCHAR(100) | Department name |
| description | TEXT | Department details |
| is_active | BOOLEAN | Department status |
| created_at | TIMESTAMPTZ | Creation time |
| updated_at | TIMESTAMPTZ | Last update |

Constraints:
- Primary key: `id`.
- Unique: `(tenant_id, id)`.
- Unique: `(tenant_id, name)`.
- Foreign key: `tenant_id` references `tenants(id)`.

### 3.5 tickets

Stores IT support tickets.

| Column | Type | Description |
|---|---|---|
| id | UUID | Primary key |
| ticket_number | BIGINT | Automatically generated identity |
| tenant_id | UUID | Organization reference |
| requester_id | UUID | Requesting user's membership |
| department_id | UUID | Assigned department |
| assigned_to_user_id | UUID | Assigned technician membership |
| subject | VARCHAR(200) | Ticket subject |
| description | TEXT | Problem description |
| status | VARCHAR(20) | Current ticket status |
| priority | VARCHAR(20) | Ticket priority |
| created_at | TIMESTAMPTZ | Creation time |
| updated_at | TIMESTAMPTZ | Last update |
| resolved_at | TIMESTAMPTZ | Resolution time |
| closed_at | TIMESTAMPTZ | Closure time |

Allowed statuses:
- open
- assigned
- in_progress
- pending
- resolved
- closed

Allowed priorities:
- low
- medium
- high
- critical

Constraints:
- Primary key: `id`.
- Unique: `(tenant_id, ticket_number)`.
- Unique: `(tenant_id, id)`.
- Tenant-aware foreign keys for requester, assignee and department.
- Ticket status and priority CHECK constraints.

Note: `ticket_number` currently uses a database identity sequence. Its generated values are global, not separately numbered for each tenant.

### 3.6 ticket_comments

Stores ticket conversations and internal notes.

| Column | Type | Description |
|---|---|---|
| id | UUID | Primary key |
| tenant_id | UUID | Organization reference |
| ticket_id | UUID | Ticket reference |
| user_id | UUID | Comment author's membership |
| comment | TEXT | Comment content |
| is_internal | BOOLEAN | Internal note indicator |
| created_at | TIMESTAMPTZ | Creation time |

Constraints:
- Primary key: `id`.
- Tenant-aware composite foreign key to tickets.
- Tenant-aware composite foreign key to tenant memberships.

### 3.7 ticket_status_history

Maintains ticket status change records.

| Column | Type | Description |
|---|---|---|
| id | UUID | Primary key |
| tenant_id | UUID | Organization reference |
| ticket_id | UUID | Ticket reference |
| old_status | VARCHAR(20) | Previous status |
| new_status | VARCHAR(20) | New status |
| changed_by_user_id | UUID | User who changed status |
| change_note | TEXT | Reason or additional information |
| created_at | TIMESTAMPTZ | Change time |

Constraints:
- Primary key: `id`.
- Tenant-aware composite foreign key to tickets.
- Tenant-aware composite foreign key to tenant memberships.
- Previous and new status validation through CHECK constraints.
- `changed_by_user_id` can be NULL for system-generated changes.

## 4. Planned Database Tables

The following tables are part of the planned architecture but have not been created yet.

### 4.1 knowledge_documents

Will store company-specific knowledge document metadata.

Planned fields include:
- id
- tenant_id
- uploaded_by_user_id
- title
- file_path
- status
- created_at
- updated_at

Document chunks and embeddings will be designed separately after evaluating the vector search solution.

### 4.2 audit_logs

Will record important application activities.

Planned fields include:
- id
- tenant_id
- actor_user_id
- action
- resource_type
- resource_id
- details (JSONB)
- created_at

Audit records must be tenant-scoped and protected from unauthorized modification.

## 5. Main Relationships

- One tenant can have many memberships.
- One user can have many tenant memberships.
- One tenant can have many departments.
- One tenant can have many tickets.
- One membership can request many tickets.
- One technician membership can be assigned many tickets.
- One department can have many tickets.
- One ticket can have many comments.
- One ticket can have many status history records.
- Planned: One tenant can have many knowledge documents.
- Planned: One tenant can have many audit records.

## 6. Tenant Isolation Strategy

Every tenant-specific table must contain `tenant_id`.

Tenant-aware composite foreign keys prevent records from referencing another tenant's related records.

Example:

```sql
FOREIGN KEY (tenant_id, department_id)
REFERENCES departments(tenant_id, id)
```

Ticket requester and assignee relationships use:

```sql
FOREIGN KEY (tenant_id, requester_id)
REFERENCES tenant_memberships(tenant_id, user_id)
```

The same tenant-aware relationship is applied to ticket comments and status history.

### Backend Security Rules

- Backend must derive tenant identity from authenticated server-side context.
- Frontend-supplied `tenant_id` must never be trusted.
- Every protected operation must verify tenant membership and permissions.
- Database queries must be tenant-scoped.

### Current Limitation

Composite foreign keys prevent invalid cross-tenant relational references. They do not independently prevent unauthorized SELECT queries.

PostgreSQL RLS and backend authorization are still pending.

## 7. Database Indexing

Currently implemented indexes:

| Index | Columns |
|---|---|
| users_email_lower_unique | LOWER(email) |
| memberships_user_idx | user_id |
| departments_tenant_idx | tenant_id |
| tickets_tenant_status_idx | tenant_id, status |
| tickets_tenant_priority_idx | tenant_id, priority |
| tickets_tenant_requester_idx | tenant_id, requester_id |
| tickets_tenant_assignee_idx | tenant_id, assigned_to_user_id |
| tickets_tenant_department_idx | tenant_id, department_id |
| ticket_comments_ticket_idx | tenant_id, ticket_id, created_at |
| ticket_history_ticket_idx | tenant_id, ticket_id, created_at |

Additional indexes will be evaluated when knowledge documents, audit logs and application query patterns are implemented.

## 8. Ticket Status Workflow

Open → Assigned → In Progress → Pending → Resolved → Closed

Requirements:
- Only authorized transitions are allowed.
- Backend must validate status transitions.
- Important status changes must be recorded in `ticket_status_history`.
- Ticket updates and history insertion should use transactions.
- AI cannot automatically close tickets.

Current database CHECK constraints validate allowed status values. They do not yet enforce transition rules.

## 9. Security Requirements

- Backend-enforced authentication and RBAC.
- Server-derived tenant identity.
- Tenant membership verification.
- Tenant-aware database queries and foreign keys.
- PostgreSQL RLS with transaction-scoped tenant context.
- Cross-tenant access tests.
- Secure password hashing.
- No exposure of password hashes or sensitive information.
- Least-privilege database permissions.
- Transactions for important ticket operations.
- Audit logging for important actions.

## 10. Migration and Database Management

Current migration files:

1. `backend/database/migrations/001_initial_schema.sql`
2. `backend/database/migrations/002_ticket_management.sql`

Both migrations have been executed successfully.

Migrations are currently executed manually using PostgreSQL's `psql` command-line tool.

Automated migration tracking and a dedicated migration workflow are pending.

The application database user is separate from the PostgreSQL administrative user. Final application permissions must be granted according to least privilege.

## 11. Pending Design Decisions

- Dedicated migration owner and migration tracking.
- PostgreSQL RLS policies.
- Connection-pooling configuration for tenant context.
- Detailed permission matrix.
- External AI provider.
- Vector search technology.
- File storage provider.
- Exact SLA policy.
- Future knowledge document and audit schema.

## 12. Implementation Status

### Implemented and Verified
- PostgreSQL 18.7 database setup.
- Seven database tables.
- Eleven foreign-key constraints.
- Tenant-aware relational relationships.
- Database CHECK and UNIQUE constraints.
- Tenant-scoped indexes.
- Two SQL migrations.
- Three cross-tenant relational isolation tests.
- Test transaction rollback and cleanup.

### Pending
- PostgreSQL RLS policies.
- Backend authentication and RBAC.
- Backend tenant authorization.
- Automated migration tracking.
- Final application database permissions.
- Knowledge document and audit tables.
- Vector search integration.

**Current Status:** Initial database schema is implemented and tested. Full application-level and database-level tenant isolation is not yet complete.



### Row-Level Security Status

- RLS is enabled and forced on all six tenant-scoped tables.
- Tenant isolation policies use `app.current_tenant`.
- Policies are verified using the `resolveai_app` database role.
- Cross-tenant read, insert, and update tests passed.
- Backend must set tenant context only after validating the
  authenticated user's tenant membership.
- RLS provides tenant isolation; it does not replace RBAC.