-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Phase V: Approve or reject a claim that is currently Submitted.

CREATE OR REPLACE PROCEDURE pr_review_claim (
    p_claim_id        IN     claims.claim_id%TYPE,
    p_decision        IN OUT claims.claim_status%TYPE,
    p_previous_status OUT    claims.claim_status%TYPE
)
IS
    v_decision VARCHAR2(12);
BEGIN
    p_previous_status := NULL;

    IF p_claim_id IS NULL THEN
        RAISE_APPLICATION_ERROR(-20180, 'Claim ID is required.');
    END IF;

    IF p_decision IS NULL THEN
        RAISE_APPLICATION_ERROR(-20181, 'Decision is required.');
    END IF;

    v_decision := UPPER(TRIM(p_decision));

    IF v_decision NOT IN ('APPROVED', 'REJECTED') THEN
        RAISE_APPLICATION_ERROR(-20181, 'Decision must be Approved or Rejected.');
    END IF;

    SELECT claim_status
    INTO p_previous_status
    FROM claims
    WHERE claim_id = p_claim_id
    FOR UPDATE;

    IF p_previous_status <> 'Submitted' THEN
        RAISE_APPLICATION_ERROR(
            -20182,
            'Only Submitted claims can be reviewed. Current status: ' || p_previous_status
        );
    END IF;

    IF v_decision = 'APPROVED' THEN
        p_decision := 'Approved';
    ELSE
        p_decision := 'Rejected';
    END IF;

    UPDATE claims
    SET claim_status = p_decision
    WHERE claim_id = p_claim_id;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20183, 'Claim ' || p_claim_id || ' does not exist.');
    WHEN VALUE_ERROR THEN
        RAISE_APPLICATION_ERROR(-20184, 'Invalid claim decision value.');
    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20999 AND -20000 THEN
            RAISE;
        END IF;
        RAISE_APPLICATION_ERROR(
            -20185,
            'Claim review failed: ' || SQLERRM
        );
END pr_review_claim;
/

SHOW ERRORS PROCEDURE pr_review_claim;
