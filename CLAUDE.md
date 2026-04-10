# OneTrah - Online Dispute Resolution Platform

## Overview
OneTrah is an Online Dispute Resolution (ODR) platform that facilitates arbitration and mediation for financial/loan disputes between borrowers and lenders. The platform is being migrated from a monolithic Node.js/React app to a microservices architecture.

## GitHub Organization
- **Org:** [oneTrah](https://github.com/oneTrah)
- **Owner:** the-kashish-goyal (personal GitHub)

## Architecture

### Repositories & Services

| Repo | Tech | Port | Purpose |
|------|------|------|---------|
| `odr-frontend` | React / Tailwind CSS | 3000 | Frontend SPA |
| `odr-auth-service` | Java 21 / Spring Boot 3 | 8081 | Authentication, JWT, role management |
| `odr-case-service` | Java 21 / Spring Boot 3 | 8082 | Case CRUD, lifecycle, documents, comments |
| `odr-admin-service` | Java 21 / Spring Boot 3 | 8083 | Excel import, bulk assignment, analytics |
| `odr-notification-service` | Java 21 / Spring Boot 3 | 8084 | Email/SMS notifications on case events |
| `odr-infrastructure` | Docker / Nginx / SQL | 80 (gateway) | Docker Compose, Nginx gateway, DB init, CI/CD templates |
| `odr-common` | Java 21 | - | Shared DTOs, constants, error codes (Gradle module) |

### Infrastructure Stack
- **Database:** PostgreSQL 16 (single instance, separate schemas per service: `auth`, `cases`, `admin`, `notifications`)
- **Cache:** Redis 7 (session caching, rate limiting)
- **API Gateway:** Nginx (routes `/api/auth/*`, `/api/cases/*`, `/api/admin/*`, `/api/excel/*`, `/api/notifications/*`)
- **CI/CD:** GitHub Actions (per-repo workflows, Docker images pushed to GitHub Container Registry)
- **Containerization:** Docker + Docker Compose for local dev

### Database Schemas
- `auth` — users table (all roles: ARBITRATOR, MEDIATOR, ARBITRATION_USER, MEDIATION_USER, CASE_MANAGER, ADMIN)
- `cases` — cases, case_documents, case_comments
- `admin` — excel_imports (bulk uploaded case data)
- `notifications` — notification_log

### API Routing (via Nginx gateway on port 80)
```
/api/auth/**          → auth-service:8081
/api/cases/**         → case-service:8082
/api/data/**          → case-service:8082
/api/admin/**         → admin-service:8083
/api/excel/**         → admin-service:8083
/api/notifications/** → notification-service:8084
/*                    → frontend:3000
```

## User Roles
- **ADMIN** — manages platform, imports Excel data, assigns resources
- **ARBITRATOR** — handles arbitration cases, views dashboard with charts/analytics
- **MEDIATOR** — handles mediation cases, similar dashboard to arbitrator
- **CASE_MANAGER** — assigned to manage specific cases
- **ARBITRATION_USER** — claimant/respondent in arbitration
- **MEDIATION_USER** — claimant/respondent in mediation

## Case Lifecycle
```
NEW → IN_PROCESS → SETTLED / PENDING_ARBITRATION → CLOSED
```

## Legacy / Original Monolith
- **Repo:** `Online-Dispute-Resolution` (Kashish's personal GitHub)
- **Branch `master`:** Basic monolith (Express + React in same src/)
- **Branch `develop`:** Enhanced with admin dashboard, Excel import, modernized dashboards, redesigned homepage
- **Tech:** React 19, Express.js, PostgreSQL + MongoDB (legacy), Sequelize + Mongoose
- The monolith is NOT being maintained going forward — all new development happens in the org repos

## Migration Plan (from monolith)
1. ~~Infrastructure repo (Docker, Nginx, DB init, CI/CD)~~ — DONE
2. Auth service (Spring Boot) — signup, login, JWT, role management
3. Case service — case CRUD, status lifecycle, documents, comments
4. Admin service — Excel upload, bulk assignment, stats
5. Notification service — email/SMS on case events
6. Frontend — migrate React app, point API calls to gateway, remove Express server

## Local Development

### Start infrastructure only (for developing services locally):
```bash
cd odr-infrastructure
cp .env.example .env   # edit with your values
bash scripts/start-infra.sh
```

### Start everything:
```bash
cd odr-infrastructure
docker compose up -d
```

### Ports
| Service | Port |
|---------|------|
| PostgreSQL | 5432 |
| Redis | 6379 |
| Nginx Gateway | 80 |
| Auth Service | 8081 |
| Case Service | 8082 |
| Admin Service | 8083 |
| Notification Service | 8084 |
| Frontend | 3000 |

## Key Decisions
- **Java/Spring Boot** chosen over Node.js for backend — enterprise/legaltech domain, strong type safety, Spring Security for complex role-based auth
- **PostgreSQL only** — dropping MongoDB, all data is relational
- **Shared DB, separate schemas** — no separate DB per service at this scale, will split later if needed
- **Gradle** as build tool for all Java services
- **GitHub Container Registry (ghcr.io)** for Docker images
