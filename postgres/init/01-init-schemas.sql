-- OneTrah ODR Platform - PostgreSQL Schema Initialization
-- Each service gets its own schema for logical separation
-- while sharing the same database instance.

-- ── Auth Schema ──────────────────────────────────────────
CREATE SCHEMA IF NOT EXISTS auth;

CREATE TABLE IF NOT EXISTS auth.users (
    id              BIGSERIAL PRIMARY KEY,
    username        VARCHAR(100) NOT NULL,
    email           VARCHAR(255) NOT NULL UNIQUE,
    password_hash   VARCHAR(255) NOT NULL,
    phone_number    VARCHAR(15),
    organisation    VARCHAR(255),
    role            VARCHAR(50) NOT NULL CHECK (role IN ('ARBITRATOR', 'MEDIATOR', 'ARBITRATION_USER', 'MEDIATION_USER', 'CASE_MANAGER', 'ADMIN')),
    is_active       BOOLEAN DEFAULT TRUE,
    created_at      TIMESTAMP DEFAULT NOW(),
    updated_at      TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_auth_users_email ON auth.users(email);
CREATE INDEX idx_auth_users_role ON auth.users(role);

-- ── Cases Schema ─────────────────────────────────────────
CREATE SCHEMA IF NOT EXISTS cases;

CREATE TABLE IF NOT EXISTS cases.cases (
    id                      BIGSERIAL PRIMARY KEY,
    case_reference_id       VARCHAR(50) NOT NULL UNIQUE,
    borrower_name           VARCHAR(255) NOT NULL,
    bank_name               VARCHAR(255),
    loan_account_number     VARCHAR(100) UNIQUE,
    case_status             VARCHAR(50) NOT NULL DEFAULT 'NEW' CHECK (case_status IN ('NEW', 'IN_PROCESS', 'SETTLED', 'PENDING_ARBITRATION', 'CLOSED')),
    submission_date         TIMESTAMP DEFAULT NOW(),
    hearing_date            TIMESTAMP,
    notice_issued           BOOLEAN DEFAULT FALSE,
    borrower_response       TEXT,
    outstanding_dues        DECIMAL(15,2),
    arbitrator_id           BIGINT,
    mediator_id             BIGINT,
    case_manager_id         BIGINT,
    created_at              TIMESTAMP DEFAULT NOW(),
    updated_at              TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS cases.case_documents (
    id              BIGSERIAL PRIMARY KEY,
    case_id         BIGINT NOT NULL REFERENCES cases.cases(id) ON DELETE CASCADE,
    file_name       VARCHAR(255) NOT NULL,
    file_path       VARCHAR(500) NOT NULL,
    file_type       VARCHAR(50),
    file_size       BIGINT,
    uploaded_by     BIGINT,
    uploaded_at     TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS cases.case_comments (
    id              BIGSERIAL PRIMARY KEY,
    case_id         BIGINT NOT NULL REFERENCES cases.cases(id) ON DELETE CASCADE,
    user_id         BIGINT NOT NULL,
    message         TEXT NOT NULL,
    created_at      TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_cases_status ON cases.cases(case_status);
CREATE INDEX idx_cases_arbitrator ON cases.cases(arbitrator_id);
CREATE INDEX idx_cases_mediator ON cases.cases(mediator_id);
CREATE INDEX idx_cases_reference ON cases.cases(case_reference_id);
CREATE INDEX idx_case_documents_case ON cases.case_documents(case_id);
CREATE INDEX idx_case_comments_case ON cases.case_comments(case_id);

-- ── Admin Schema ─────────────────────────────────────────
CREATE SCHEMA IF NOT EXISTS admin;

CREATE TABLE IF NOT EXISTS admin.excel_imports (
    id                      BIGSERIAL PRIMARY KEY,
    sr_no                   INTEGER,
    pool                    VARCHAR(100),
    lender_name             VARCHAR(255),
    account_number          VARCHAR(100) UNIQUE,
    loan_amount             DECIMAL(15,2),
    loan_disbursement_date  DATE,
    card_last_four          VARCHAR(4),
    assignment_date         DATE,
    customer_name           VARCHAR(255),
    borrower_address        TEXT,
    city                    VARCHAR(100),
    pincode                 VARCHAR(10),
    outstanding_dues        DECIMAL(15,2),
    outstanding_date        DATE,
    customer_email          VARCHAR(255),
    customer_phone          VARCHAR(15),
    status                  VARCHAR(20) DEFAULT 'PENDING' CHECK (status IN ('PENDING', 'ASSIGNED')),
    case_reference_id       VARCHAR(50),
    uploaded_at             TIMESTAMP DEFAULT NOW(),
    created_at              TIMESTAMP DEFAULT NOW(),
    updated_at              TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_excel_status ON admin.excel_imports(status);
CREATE INDEX idx_excel_account ON admin.excel_imports(account_number);

-- ── Notifications Schema ─────────────────────────────────
CREATE SCHEMA IF NOT EXISTS notifications;

CREATE TABLE IF NOT EXISTS notifications.notification_log (
    id              BIGSERIAL PRIMARY KEY,
    recipient_id    BIGINT NOT NULL,
    recipient_email VARCHAR(255),
    type            VARCHAR(50) NOT NULL CHECK (type IN ('EMAIL', 'SMS', 'IN_APP')),
    subject         VARCHAR(500),
    body            TEXT,
    status          VARCHAR(20) DEFAULT 'PENDING' CHECK (status IN ('PENDING', 'SENT', 'FAILED')),
    related_case_id BIGINT,
    sent_at         TIMESTAMP,
    created_at      TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_notifications_recipient ON notifications.notification_log(recipient_id);
CREATE INDEX idx_notifications_status ON notifications.notification_log(status);
