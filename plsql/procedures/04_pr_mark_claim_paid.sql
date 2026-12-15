-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Phase V: Mark an approved claim as Paid after payout confirmation.

CREATE OR REPLACE PROCEDURE pr_mark_claim_paid (
    p_claim_id        IN  claims.claim_id%TYPE,
    p_previous_status OUT claims.claim_status%TYPE
)
IS
BEGIN
    p_previous_status := NULL;

    IF p_claim_id IS NULL THEN
        RAISE_APPLICATION_ERROR(-20190, 'Claim ID is required.');
    END IF;

    SELECT claim_status
    INTO p_previous_status
    FROM claims
    WHERE claim_id = p_claim_id
    FOR UPDATE;

    IF p_previous_status <> 'Approved' THEN
        RAISE_APPLICATION_ERROR(
            -20191,
            'Only Approved claims can be marked Paid. Current status: ' || p_previous_status
        );
    END IF;

    UPDATE claims
    SET claim_status = 'Paid'
    WHERE claim_id = p_claim_id;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20192, 'Claim ' || p_claim_id || ' does not exist.');
    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20999 AND -20000 THEN
            RAISE;
        END IF;
        RAISE_APPLICATION_ERROR(
            -20193,
            'Claim payment status could not be updated: ' || SQLERRM
        );
END pr_mark_claim_paid;
/

SHOW ERRORS PROCEDURE pr_mark_claim_paid;
