-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Phase V: Test the explicit cursor, BULK COLLECT and FORALL procedure.

SET SERVEROUTPUT ON
SET FEEDBACK ON

SELECT USER AS connected_user,
       SYS_CONTEXT('USERENV', 'CON_NAME') AS connected_pdb
FROM dual;

SAVEPOINT sp_phase5_bulk_test;

DECLARE
    v_updated_count PLS_INTEGER;
BEGIN
    pr_deactivate_expired_members(
        p_as_of_date    => DATE '1900-01-01',
        p_updated_count => v_updated_count
    );

    IF v_updated_count <> 0 THEN
        RAISE_APPLICATION_ERROR(-20301, 'No member should have an expired enrollment in 1900.');
    END IF;

    DBMS_OUTPUT.PUT_LINE('PASS: no-expired-member boundary returned zero updates.');

    pr_deactivate_expired_members(
        p_as_of_date    => DATE '2099-12-31',
        p_updated_count => v_updated_count
    );

    IF v_updated_count <= 0 THEN
        RAISE_APPLICATION_ERROR(-20302, 'Expected at least one expired active member in the 2099 test.');
    END IF;

    DBMS_OUTPUT.PUT_LINE('PASS: bulk expiry updated ' || v_updated_count || ' member(s).');
END;
/

ROLLBACK TO sp_phase5_bulk_test;
PROMPT Bulk-processing test changes rolled back.
