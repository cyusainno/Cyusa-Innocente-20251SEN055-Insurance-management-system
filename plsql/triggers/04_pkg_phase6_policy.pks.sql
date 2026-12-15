-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Phase VI: Public date-policy functions and DML guard used by table triggers.

SET ECHO ON
SET FEEDBACK ON

CREATE OR REPLACE PACKAGE pkg_phase6_policy AS
    FUNCTION fn_effective_dml_date
        RETURN DATE;

    FUNCTION fn_dml_restriction_reason (
        p_check_date IN DATE DEFAULT NULL
    ) RETURN VARCHAR2;

    FUNCTION fn_is_dml_prohibited_day (
        p_check_date IN DATE DEFAULT NULL
    ) RETURN NUMBER;

    PROCEDURE set_test_date (
        p_test_date IN DATE
    );

    PROCEDURE clear_test_date;

    PROCEDURE assert_dml_allowed (
        p_table_name IN  VARCHAR2,
        p_operation  IN  VARCHAR2,
        p_audit_id   OUT phase6_audit_log.audit_id%TYPE
    );
END pkg_phase6_policy;
/
SHOW ERRORS PACKAGE pkg_phase6_policy;
