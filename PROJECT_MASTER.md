# ResolveAI — Project Master Document

## 1. Project Overview
ResolveAI is an AI-powered Enterprise IT Service Desk and Workflow Automation Platform.

It helps organizations manage IT support tickets, automate ticket classification, provide AI-powered troubleshooting, and organize company-specific knowledge.

## 2. Project Vision
Build a secure, intelligent, multi-tenant IT service desk platform for small and medium-sized businesses, with an architecture that can support enterprise requirements in the future.

## 3. Target Users
- Small and medium-sized businesses (initial target: 50–100 employees).
- Organizations with approximately 50–500 employees.
- Employees, IT technicians, and organization administrators.

## 4. Core User Roles
### Employee
- Create support tickets.
- Track ticket status.
- Access authorized knowledge resources.
- Provide feedback.

### Technician
- View and manage assigned tickets.
- Update ticket status.
- Add resolution details.
- Use AI troubleshooting assistance.

### Admin
- Configure organization settings.
- Manage users, departments, and roles.
- Assign tickets and monitor performance.
- View dashboards, reports, and audit records.

## 5. Technology Stack

### Frontend
- React
- Tailwind CSS
- React Router
- Axios

### Main Backend
- Node.js
- Express.js
- REST APIs
- JWT Authentication
- Password hashing and validation

### AI Service
- Python
- FastAPI
- LLM API
- Embeddings
- Retrieval-Augmented Generation (RAG)

### Database
- PostgreSQL
- PostgreSQL-compatible vector search solution, subject to evaluation.

### Development Tools
- Visual Studio Code
- Git and GitHub
- Docker when required
- AWS or another suitable cloud platform when required

Prefer free or low-cost services where practical.

## 6. System Architecture

The application will use a modular monolith architecture with a separate Python AI service.

Main flow:

React Frontend
    |
    v
Node.js + Express Backend
    |
    +---- PostgreSQL Database
    |
    +---- Python FastAPI AI Service
                |
                +---- LLM API
                +---- Embedding Model
                +---- Vector Search

The backend is responsible for authentication, authorization, tenant isolation, business logic, and API validation.

The AI service handles classification, embeddings, retrieval, and AI-generated assistance.

## 7. Multi-Tenant Architecture

Multi-tenancy is mandatory from the beginning.

Initial strategy:
- One shared PostgreSQL database.
- Shared database schema.
- Tenant-specific records identified by tenant_id.
- Tenant-aware foreign keys and database constraints.
- PostgreSQL Row-Level Security (RLS) as an additional security layer where appropriate.

Security rules:
- Never trust tenant_id supplied by the frontend.
- Derive tenant context from authenticated server-side identity.
- Verify tenant membership and permissions on protected operations.
- Scope tickets, users, departments, documents, vectors, reports, and other resources to the correct tenant.
- Test cross-tenant access explicitly.
- Configure RLS carefully with connection pooling and transaction-scoped tenant context.

## 8. Authentication and Authorization
- Secure registration and login.
- Password hashing.
- JWT-based authentication.
- Backend-enforced Role-Based Access Control (RBAC).
- Resource-level authorization.
- Tenant membership verification.
- Input validation and secure error handling.

## 9. Ticket Management

Ticket lifecycle:

Open -> Assigned -> In Progress -> Pending -> Resolved -> Closed

Important rules:
- Only authorized users can perform status transitions.
- Preserve ticket history.
- Record assignment and resolution details.
- AI must never close tickets automatically.

Ticket data may include:
- Tenant
- Employee
- Title and description
- Category and priority
- Department and assigned technician
- Status
- SLA information
- Creation and update timestamps
- Resolution details

## 10. AI Features

Priority MVP features:
- Ticket classification.
- Priority recommendation.
- Department recommendation.
- AI-powered troubleshooting assistance.
- Structured and validated AI responses.

AI recommendations must not replace authorized human decisions.

AI failures must be handled gracefully and logged for debugging and evaluation.

## 11. RAG Knowledge System

Offline ingestion:

Company documents
    -> Text extraction
    -> Cleaning
    -> Chunking
    -> Embeddings
    -> Vector database

Runtime retrieval:

User question
    -> Query embedding
    -> Tenant-scoped retrieval
    -> Relevant context
    -> LLM
    -> Grounded answer with source references

Important requirements:
- Strict tenant isolation.
- Source citations.
- Uncertainty fallback when evidence is insufficient.
- Document update and deletion support.
- Retrieval and answer-quality evaluation.

## 12. MVP Scope (P0)

1. Company registration and organization setup.
2. Multi-tenant architecture.
3. Authentication and RBAC.
4. Employee, technician, and admin roles.
5. Ticket creation and management.
6. Department and technician assignment.
7. Ticket status workflow.
8. AI ticket classification and recommendations.
9. Company-specific knowledge base.
10. RAG troubleshooting with citations.
11. Basic SLA and overdue tracking.
12. Basic dashboards.
13. Audit records.
14. Essential automated and end-to-end tests.

## 13. Future Features

### P1
- Similar ticket detection.
- Resolution summaries.
- Explainable recommendations.
- AI feedback and evaluation.
- Notifications and SLA escalation.
- Workload analytics.
- Screenshot upload and basic image processing.

### P2
- Advanced permissions and organizational hierarchy.
- SSO and external integrations.
- Advanced compliance and audit.
- Queues and advanced analytics.
- High availability and scaling.
- Custom workflows.

P1 and P2 must not delay the P0 MVP.

## 14. Security and Human Control
- No cross-tenant data access.
- No permission bypass.
- Sensitive actions require authorized human approval.
- No autonomous ticket closure.
- Validate user input and AI output.
- Audit important actions.
- Protect credentials and environment variables.
- Never commit secrets or private company data.

## 15. Development Roadmap

| Days | Development Phase |
|---|---|
| 1–4 | Requirements, architecture, database and tenant isolation |
| 5–10 | Frontend foundation |
| 11–18 | Backend, authentication and security |
| 19–24 | Ticket workflows |
| 25–29 | AI integration and classification |
| 30–35 | RAG implementation |
| 36–40 | SLA and audit |
| 41–44 | Dashboards and integration |
| 45–48 | Testing and security review |
| 49–50 | Documentation, demo and interview preparation |

Timeline is a target, not a reason to compromise quality or security.

## 16. Development Principles
- Build and verify one task at a time.
- Prefer maintainable, modular code.
- Avoid unnecessary dependencies and services.
- Optimize for the available development hardware.
- Use API-based AI instead of local LLM hosting initially.
- Test important functionality before declaring it complete.
- Keep documentation and GitHub updated.
- Do not claim production readiness without proper validation.

## 17. Current Architecture Decisions

| Decision | Current Direction |
|---|---|
| Target market | SMB first |
| Architecture | Modular monolith + separate AI service |
| Frontend | React + Tailwind CSS |
| Main backend | Node.js + Express |
| AI backend | Python + FastAPI |
| Database | PostgreSQL |
| Tenant strategy | Shared database and schema |
| Tenant security | Backend authorization + tenant-aware constraints + carefully configured RLS |
| Initial AI hosting | External API |
| Development environment | VS Code + GitHub |
| Project location | D:\Projects\ResolveAI |

Some technical choices, including vector search, hosting, and external providers, remain subject to evaluation before implementation.

## 18. Project Completion Criteria

The MVP will be considered functionally complete only when:
- Core employee, technician, and admin workflows work.
- Authentication and authorization are tested.
- Cross-tenant isolation tests pass.
- Ticket workflows work correctly.
- AI failures are handled safely.
- RAG answers are grounded and include citations.
- Essential automated and end-to-end tests pass.
- Documentation and demo instructions are available.

Local functionality alone does not establish production readiness.
