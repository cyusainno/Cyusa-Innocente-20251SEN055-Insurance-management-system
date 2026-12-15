-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Phase VI: Create the public-holiday calendar and independent audit log.

SET ECHO ON
SET FEEDBACK ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

DECLARE
    v_con_name VARCHAR2(128) := SYS_CONTEXT('USERENV', 'CON_NAME');
    v_user     VARCHAR2(128) := SYS_CONTEXT('USERENV', 'SESSION_USER');
BEGIN
    IF v_con_name <> 'B_20251SEN055_CYUSA_MS_DB' THEN
        RAISE_APPLICATION_ERROR(-20600,
            'Connect to B_20251SEN055_CYUSA_MS_DB before running Phase VI.');
    END IF;
    IF v_user <> 'CYUSA_ADMIN' THEN
        RAISE_APPLICATION_ERROR(-20600,
            'Run Phase VI setup as CYUSA_ADMIN. Current user: ' || v_user);
    END IF;
END;
/

CREATE TABLE holidays (
    holiday_id         NUMBER GENERATED ALWAYS AS IDENTITY,
    holiday_date       DATE             NOT NULL,
    holiday_name       VARCHAR2(120)    NOT NULL,
    is_public_holiday  CHAR(1) DEFAULT 'Y' NOT NULL,
    created_by         VARCHAR2(128) DEFAULT USER NOT NULL,
    created_at         TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP NOT NULL,
    CONSTRAINT pk_holidays PRIMARY KEY (holiday_id),
    CONSTRAINT ck_holidays_midnight CHECK (holiday_date = TRUNC(holiday_date)),
    CONSTRAINT ck_holidays_public CHECK (is_public_holiday IN ('Y', 'N')),
    CONSTRAINT uq_holidays_date_name UNIQUE (holiday_date, holiday_name)
) TABLESPACE ms_data;

CREATE INDEX ix_p6_holidays_date
    ON holidays (holiday_date, is_public_holiday)
    TABLESPACE ms_idx;

CREATE TABLE phase6_audit_log (
    audit_id           NUMBER GENERATED ALWAYS AS IDENTITY,
    attempted_at       TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP NOT NULL,
    effective_date     DATE             NOT NULL,
    db_user            VARCHAR2(128)    NOT NULL,
    os_user            VARCHAR2(128),
    host_name          VARCHAR2(128),
    client_identifier  VARCHAR2(64),
    module_name        VARCHAR2(48),
    table_name         VARCHAR2(128)    NOT NULL,
    operation          VARCHAR2(10)     NOT NULL,
    result             VARCHAR2(7)      NOT NULL,
    reason             VARCHAR2(1000)   NOT NULL,
    affected_rows      NUMBER(12),
    CONSTRAINT pk_phase6_audit_log PRIMARY KEY (audit_id),
    CONSTRAINT ck_p6_audit_operation
        CHECK (operation IN ('INSERT', 'UPDATE', 'DELETE')),
    CONSTRAINT ck_p6_audit_result
        CHECK (result IN ('ALLOWED', 'DENIED')),
    CONSTRAINT ck_p6_audit_rows
        CHECK (affected_rows IS NULL OR affected_rows >= 0)
) TABLESPACE ms_data;

CREATE INDEX ix_p6_audit_time
    ON phase6_audit_log (attempted_at)
    TABLESPACE ms_idx;

CREATE INDEX ix_p6_audit_table_result
    ON phase6_audit_log (table_name, result, attempted_at)
    TABLESPACE ms_idx;

PROMPT Phase VI tables and indexes created.
SELECT table_name
FROM user_tables
WHERE table_name IN ('HOLIDAYS', 'PHASE6_AUDIT_LOG')
ORDER BY table_name;

SELECT index_name, table_name, status
FROM user_indexes
WHERE index_name IN (
    'IX_P6_HOLIDAYS_DATE',
    'IX_P6_AUDIT_TIME',
    'IX_P6_AUDIT_TABLE_RESULT'
)
ORDER BY index_name;
