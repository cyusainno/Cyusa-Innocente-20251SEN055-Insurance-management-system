-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Phase V: Count claims associated with a member through the enrollment table.

CREATE OR REPLACE FUNCTION fn_member_claim_count (
    p_member_id IN members.member_id%TYPE
) RETURN PLS_INTEGER
IS
    v_member_exists NUMBER;
    v_claim_count   PLS_INTEGER;
BEGIN
    IF p_member_id IS NULL THEN
        RAISE_APPLICATION_ERROR(-20130, 'Member ID is required.');
    END IF;

    SELECT 1
    INTO v_member_exists
    FROM members
    WHERE member_id = p_member_id;

    SELECT COUNT(*)
    INTO v_claim_count
    FROM claims c
    JOIN enrollments e
      ON e.enrollment_id = c.enrollment_id
    WHERE e.member_id = p_member_id;

    RETURN v_claim_count;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(
            -20131,
            'Member ' || p_member_id || ' does not exist.'
        );
    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20999 AND -20000 THEN
            RAISE;
        END IF;
        RAISE_APPLICATION_ERROR(
            -20132,
            'Member claim count could not be retrieved: ' || SQLERRM
        );
END fn_member_claim_count;
/

SHOW ERRORS FUNCTION fn_member_claim_count;
