-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Phase V: Demonstrate caller-controlled COMMIT and remove the temporary test row.

SET SERVEROUTPUT ON
SET FEEDBACK ON

SELECT USER AS connected_user,
       SYS_CONTEXT('USERENV', 'CON_NAME') AS connected_pdb
FROM dual;

DECLARE
    v_contribution_id contributions.contribution_id%TYPE;
    v_count PLS_INTEGER;
BEGIN
    pr_record_contribution(
        p_enrollment_id   => 'ENR00001',
        p_amount_rwf      => 5000,
        p_payment_method  => 'Cash',
        p_payment_date    => DATE '2025-02-05',
        p_contribution_id => v_contribution_id
    );

    COMMIT;

    SELECT COUNT(*)
    INTO v_count
    FROM contributions
    WHERE contribution_id = v_contribution_id;

    IF v_count <> 1 THEN
        RAISE_APPLICATION_ERROR(-20310, 'Committed contribution could not be verified.');
    END IF;

    DBMS_OUTPUT.PUT_LINE('PASS: caller committed contribution ' || v_contribution_id || '.');

    DELETE FROM contributions
    WHERE contribution_id = v_contribution_id;

    COMMIT;

    DBMS_OUTPUT.PUT_LINE('PASS: temporary test contribution was removed and cleanup committed.');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;

        IF v_contribution_id IS NOT NULL THEN
            DELETE FROM contributions
            WHERE contribution_id = v_contribution_id;
            COMMIT;
        END IF;

        RAISE;
END;
/
