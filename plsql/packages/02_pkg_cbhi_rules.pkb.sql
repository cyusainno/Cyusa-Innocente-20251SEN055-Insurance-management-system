-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Phase V: Implementation of shared CBHI validation rules.

CREATE OR REPLACE PACKAGE BODY pkg_cbhi_rules AS
    -- Kept private because callers should use the public coverage-validation function.
    FUNCTION fn_enrollment_exists (
        p_enrollment_id IN enrollments.enrollment_id%TYPE
    ) RETURN BOOLEAN
    IS
        v_found NUMBER;
    BEGIN
        SELECT 1
        INTO v_found
        FROM enrollments
        WHERE enrollment_id = p_enrollment_id;

        RETURN TRUE;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN FALSE;
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(
                -20110,
                'Enrollment lookup failed: ' || SQLERRM
            );
    END fn_enrollment_exists;

    FUNCTION fn_is_coverage_active (
        p_enrollment_id IN enrollments.enrollment_id%TYPE,
        p_as_of_date    IN DATE
    ) RETURN NUMBER
    IS
        v_active NUMBER(1);
    BEGIN
        IF p_enrollment_id IS NULL THEN
            RAISE_APPLICATION_ERROR(-20111, 'Enrollment ID is required.');
        END IF;

        IF p_as_of_date IS NULL THEN
            RAISE_APPLICATION_ERROR(-20112, 'Coverage check date is required.');
        END IF;

        IF NOT fn_enrollment_exists(p_enrollment_id) THEN
            RAISE_APPLICATION_ERROR(
                -20113,
                'Enrollment ' || p_enrollment_id || ' does not exist.'
            );
        END IF;

        -- Project rule: coverage is active only for Paid or Waived enrollment dates.
        SELECT CASE
                   WHEN payment_status IN ('Paid', 'Waived')
                    AND start_date IS NOT NULL
                    AND TRUNC(p_as_of_date) BETWEEN TRUNC(start_date) AND TRUNC(end_date)
                   THEN 1
                   ELSE 0
               END
        INTO v_active
        FROM enrollments
        WHERE enrollment_id = p_enrollment_id;

        RETURN v_active;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(
                -20113,
                'Enrollment ' || p_enrollment_id || ' does not exist.'
            );
        WHEN OTHERS THEN
            IF SQLCODE BETWEEN -20999 AND -20000 THEN
                RAISE;
            END IF;
            RAISE_APPLICATION_ERROR(
                -20114,
                'Coverage validation failed: ' || SQLERRM
            );
    END fn_is_coverage_active;
END pkg_cbhi_rules;
/

SHOW ERRORS PACKAGE BODY pkg_cbhi_rules;
