-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Phase V: Public interface for reusable CBHI business rules.

CREATE OR REPLACE PACKAGE pkg_cbhi_rules AS
    TYPE t_service_line IS RECORD (
        service_id claim_services.service_id%TYPE,
        quantity   claim_services.quantity%TYPE
    );

    TYPE t_service_lines IS TABLE OF t_service_line INDEX BY PLS_INTEGER;

    FUNCTION fn_is_coverage_active (
        p_enrollment_id IN enrollments.enrollment_id%TYPE,
        p_as_of_date    IN DATE
    ) RETURN NUMBER;
END pkg_cbhi_rules;
/

SHOW ERRORS PACKAGE pkg_cbhi_rules;
