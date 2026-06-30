CREATE TABLE providers (
    provider_id     SERIAL PRIMARY KEY,
    provider_name   VARCHAR(150) NOT NULL,
    specialty        VARCHAR(100),
    npi_number      VARCHAR(20) UNIQUE,
    network_status  VARCHAR(20) CHECK (network_status IN ('IN_NETWORK','OUT_OF_NETWORK')),
    created_at      TIMESTAMP DEFAULT NOW()
);

CREATE TABLE members (
    member_id        SERIAL PRIMARY KEY,
    member_name      VARCHAR(150) NOT NULL,
    date_of_birth    DATE,
    gender           VARCHAR(10),
    plan_type        VARCHAR(50),
    eligibility_status VARCHAR(20) CHECK (eligibility_status IN ('ACTIVE','INACTIVE','PENDING')),
    enrollment_date  DATE,
    created_at       TIMESTAMP DEFAULT NOW()
);

CREATE TABLE claims (
    claim_id         SERIAL PRIMARY KEY,
    member_id        INT REFERENCES members(member_id),
    provider_id      INT REFERENCES providers(provider_id),
    claim_date       DATE NOT NULL,
    claim_amount     NUMERIC(10,2) NOT NULL,
    claim_status     VARCHAR(20) CHECK (claim_status IN ('SUBMITTED','APPROVED','REJECTED','PENDING')),
    diagnosis_code   VARCHAR(20),
    procedure_code   VARCHAR(20),
    is_flagged       BOOLEAN DEFAULT FALSE,
    flag_reason      VARCHAR(200),
    created_at       TIMESTAMP DEFAULT NOW()
);

CREATE TABLE claim_status_history (
    history_id       SERIAL PRIMARY KEY,
    claim_id         INT REFERENCES claims(claim_id),
    old_status       VARCHAR(20),
    new_status       VARCHAR(20),
    changed_at       TIMESTAMP DEFAULT NOW(),
    changed_by       VARCHAR(100)
);
