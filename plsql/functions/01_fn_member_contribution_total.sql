-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Phase V: Return a member's contribution total for an optional date range.

CREATE OR REPLACE FUNCTION fn_member_contribution_total (
    p_member_id IN members.member_id%TYPE,
    p_from_date IN DATE DEFAULT NULL,
    p_to_date   IN DATE DEFAULT NULL
) RETURN NUMBER
IS
    v_member_exists NUMBER;
    v_total         NUMBER(14,2);
BEGIN
    IF p_member_id IS NULL THEN
        RAISE_APPLICATION_ERROR(-20120, 'Member ID is required.');
    END IF;

    IF p_from_date IS NOT NULL
       AND p_to_date IS NOT NULL
       AND TRUNC(p_from_date) > TRUNC(p_to_date) THEN
        RAISE_APPLICATION_ERROR(-20121, 'From date cannot be later than to date.');
    END IF;

    SELECT 1
    INTO v_member_exists
    FROM members
    WHERE member_id = p_member_id;

    SELECT NVL(SUM(c.amount_rwf), 0)
    INTO v_total
    FROM contributions c
    JOIN enrollments e
      ON e.enrollment_id = c.enrollment_id
    WHERE e.member_id = p_member_id
      AND (p_from_date IS NULL OR c.payment_date >= TRUNC(p_from_date))
      AND (p_to_date IS NULL OR c.payment_date < TRUNC(p_to_date) + 1);

    RETURN v_total;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(
            -20122,
            'Member ' || p_member_id || ' does not exist.'
        );
    WHEN VALUE_ERROR THEN
        RAISE_APPLICATION_ERROR(-20123, 'Invalid value supplied to contribution total.');
    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20999 AND -20000 THEN
            RAISE;
        END IF;
        RAISE_APPLICATION_ERROR(
            -20124,
            'Contribution total could not be calculated: ' || SQLERRM
        );
END fn_member_contribution_total;
/

SHOW ERRORS FUNCTION fn_member_contribution_total;
