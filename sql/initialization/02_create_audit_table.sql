CREATE TABLE IF NOT EXISTS raw.ingestion_audit (
    audit_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    run_id UUID NOT NULL,

    source_file VARCHAR(255) NOT NULL,

    target_table VARCHAR(255) NOT NULL,

    status VARCHAR(20) NOT NULL,

    rows_loaded BIGINT DEFAULT 0,

    started_at TIMESTAMPTZ NOT NULL,

    completed_at TIMESTAMPTZ,

    error_message TEXT,

    CONSTRAINT valid_ingestion_status
        CHECK (status IN ('STARTED', 'SUCCESS', 'FAILED'))
);

CREATE INDEX IF NOT EXISTS idx_ingestion_audit_run_id
    ON raw.ingestion_audit(run_id);

CREATE INDEX IF NOT EXISTS idx_ingestion_audit_status
    ON raw.ingestion_audit(status);
