
# ResolveAI — Database Design

## 1. Database Overview

Database: PostgreSQL

Architecture: Shared Database + Shared Schema

Multi-tenancy: Every organization-specific record belongs to a tenant.

Primary security rule:
A user must never access another organization's data.

## 2. Database Design Principles

- Use UUID primary keys.
- Use tenant_id for tenant-specific records.
- Use foreign keys to maintain relationships.
- Use NOT NULL constraints where required.
- Add indexes for frequently queried columns.
- Use transactions for important operations.
- Enforce tenant isolation in backend queries.
- Use PostgreSQL Row-Level Security (RLS) as an additional layer.

## 3. Core Database Tables

### 3.1 tenants

Stores registered organizations.

| Column | Type | Description |
|---|---|---|
| id | UUID | Primary key |
| name | VARCHAR | Organization name |
| slug | VARCHAR | Unique organization identifier |
| created_at | TIMESTAMP | Creation time |
| updated_at | TIMESTAMP | Last update |

### 3.2 users

Stores user account information.

| Column | Type | Description |
|---|---|---|
| id | UUID | Primary key |
| name | VARCHAR | User name |
| email | VARCHAR | Login email |
| password_hash | VARCHAR | Hashed password |
| created_at | TIMESTAMP | Creation time |
| updated_at | TIMESTAMP | Last update |

Email must be unique according to the chosen account policy.

### 3.3 tenant_memberships

Connects users with organizations.

| Column | Type | Description |
|---|---|---|
| id | UUID | Primary key |
| tenant_id | UUID | Organization reference |
| user_id | UUID | User reference |
| role | VARCHAR | Employee, Technician or Admin |
| is_active | BOOLEAN | Membership status |
| created_at | TIMESTAMP | Creation time |

A user can belong to multiple organizations.

A membership must belong to exactly one tenant.

Role must be validated against allowed roles.

Important constraints:
- UNIQUE (tenant_id, user_id)
- UNIQUE (tenant_id, id)
- Foreign key to tenants(id).
- Foreign key to users(id).

### 3.4 departments

Stores organization-specific departments.

| Column | Type | Description |
|---|---|---|
| id | UUID | Primary key |
| tenant_id | UUID | Organization reference |
| name | VARCHAR | Department name |
| description | TEXT | Department details |
| created_at | TIMESTAMP | Creation time |

Department names should be unique within an organization.

### 3.5 tickets

Stores IT support tickets.

| Column | Type | Description |
|---|---|---|
| id | UUID | Primary key |
| tenant_id | UUID | Organization reference |
| ticket_number | VARCHAR | Tenant-specific ticket number |
| created_by_membership_id | UUID | Employee membership |
| assigned_to_membership_id | UUID | Assigned technician |
| department_id | UUID | Assigned department |
| title | VARCHAR | Ticket title |
| description | TEXT | Problem description |
| category | VARCHAR | Ticket category |
| priority | VARCHAR | Low, Medium, High, Critical |
| status | VARCHAR | Current ticket status |
| sla_due_at | TIMESTAMP | SLA deadline |
| resolved_at | TIMESTAMP | Resolution time |
| closed_at | TIMESTAMP | Closure time |
| created_at | TIMESTAMP | Creation time |
| updated_at | TIMESTAMP | Last update |

Important constraints:
- UNIQUE (tenant_id, ticket_number).
- Tenant-aware foreign keys for membership and department references.
- Validate status and priority values.
- Only authorized users can update ticket assignments and status.

### 3.6 ticket_comments

Stores ticket conversations and updates.

| Column | Type | Description |
|---|---|---|
| id | UUID | Primary key |
| tenant_id | UUID | Organization reference |
| ticket_id | UUID | Ticket reference |
| author_membership_id | UUID | Comment author |
| message | TEXT | Comment content |
| created_at | TIMESTAMP | Creation time |

### 3.7 ticket_status_history

Maintains ticket status changes.

| Column | Type | Description |
|---|---|---|
| id | UUID | Primary key |
| tenant_id | UUID | Organization reference |
| ticket_id | UUID | Ticket reference |
| changed_by_membership_id | UUID | User who changed status |
| old_status | VARCHAR | Previous status |
| new_status | VARCHAR | New status |
| changed_at | TIMESTAMP | Change time |

Status history must be preserved.

### 3.8 knowledge_documents

Stores company-specific knowledge document metadata.

| Column | Type | Description |
|---|---|---|
| id | UUID | Primary key |
| tenant_id | UUID | Organization reference |
| uploaded_by_membership_id | UUID | Uploader |
| title | VARCHAR | Document title |
| file_path | TEXT | Storage reference |
| status | VARCHAR | Processing status |
| created_at | TIMESTAMP | Creation time |
| updated_at | TIMESTAMP | Last update |

Document chunks and embeddings will be designed separately after selecting the vector search solution.

### 3.9 audit_logs

Records important application activities.

| Column | Type | Description |
|---|---|---|
| id | UUID | Primary key |
| tenant_id | UUID | Organization reference |
| actor_membership_id | UUID | User performing action |
| action | VARCHAR | Action name |
| resource_type | VARCHAR | Resource category |
| resource_id | UUID | Resource identifier |
| details | JSONB | Additional event information |
| created_at | TIMESTAMP | Event time |

Audit records must be tenant-scoped and protected from unauthorized modification.

## 4. Main Relationships

- One tenant can have many memberships.
- One user can have many tenant memberships.
- One tenant can have many departments.
- One tenant can have many tickets.
- One membership can create many tickets.
- One technician membership can be assigned many tickets.
- One department can have many tickets.
- One ticket can have many comments.
- One ticket can have many status history records.
- One tenant can have many knowledge documents.
- One tenant can have many audit records.

## 5. Tenant Isolation Strategy

Every tenant-specific table must contain tenant_id.

Important implementation rule:

A foreign key containing only a record ID is not sufficient for tenant isolation.

For example, tickets should reference departments using:

FOREIGN KEY (tenant_id, department_id)
REFERENCES departments (tenant_id, id)

Similarly, ticket membership references must use:

FOREIGN KEY (tenant_id, membership_id)
REFERENCES tenant_memberships (tenant_id, id)

This prevents a ticket belonging to one organization from referencing another organization's department or membership.

Backend must derive tenant identity from authenticated server-side context.

Frontend-supplied tenant_id must never be trusted.

## 6. Database Indexing Plan

Initial indexes to evaluate:

- users(email)
- tenant_memberships(tenant_id, user_id)
- departments(tenant_id, name)
- tickets(tenant_id, status)
- tickets(tenant_id, priority)
- tickets(tenant_id, created_at)
- tickets(tenant_id, assigned_to_membership_id)
- ticket_comments(tenant_id, ticket_id)
- ticket_status_history(tenant_id, ticket_id)
- knowledge_documents(tenant_id, status)
- audit_logs(tenant_id, created_at)

Indexes will be finalized after query patterns are implemented and tested.

## 7. Ticket Status Workflow

Open → Assigned → In Progress → Pending → Resolved → Closed

Only authorized transitions are allowed.

AI cannot automatically close tickets.

All important status changes must be recorded in ticket_status_history.

## 8. Security Requirements

- Enforce authentication and RBAC in the backend.
- Verify tenant membership on every protected operation.
- Use tenant-aware database queries and foreign keys.
- Configure PostgreSQL RLS carefully.
- Set tenant context transactionally when using RLS.
- Test cross-tenant access attempts.
- Never expose password hashes or sensitive data.
- Use transactions for ticket updates and history records.

## 9. Pending Design Decisions

- Final UUID generation strategy.
- Database migration tool.
- PostgreSQL version.
- Vector search technology.
- File storage provider.
- Exact SLA policy.
- Detailed permission matrix.
- RLS policies and connection-pooling configuration.

These decisions must be evaluated before implementation.

## 10. Implementation Status

This document describes the proposed database architecture.

No database tables have been created yet.

No database security policies have been implemented or tested.

The schema must be reviewed before SQL migrations are written.
