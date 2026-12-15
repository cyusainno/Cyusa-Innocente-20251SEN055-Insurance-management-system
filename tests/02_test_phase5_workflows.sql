-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Phase V: Exercise successful contribution, claim, review, payment and bulk workflows.

SET SERVEROUTPUT ON
SET FEEDBACK ON
SET PAGESIZE 100
SET LINESIZE 180

SELECT USER AS connected_user,
       SYS_CONTEXT('USERENV', 'CON_NAME') AS connected_pdb
FROM dual;

SAVEPOINT sp_phase5_workflow_test;

DECLARE
    v_contribution_id contributions.contribution_id%TYPE;
    v_claim_id claims.claim_id%TYPE;
    v_previous_status claims.claim_status%TYPE;
    v_decision claims.claim_status%TYPE := 'approved';
    v_updated_count PLS_INTEGER;
    v_count PLS_INTEGER;
    v_actual_status claims.claim_status%TYPE;
    v_line pkg_cbhi_rules.t_service_line;
    v_lines pkg_cbhi_rules.t_service_lines;
BEGIN
    pr_record_contribution(
        p_enrollment_id   => 'ENR00001',
        p_amount_rwf      => 5000,
        p_payment_method  => 'mobile money',
        p_payment_date    => DATE '2025-02-01',
        p_contribution_id => v_contribution_id
    );

    SELECT COUNT(*) INTO v_count
    FROM contributions
    WHERE contribution_id = v_contribution_id;

    IF v_count <> 1 THEN
        RAISE_APPLICATION_ERROR(-20311, 'Contribution insert could not be verified.');
    END IF;

    DBMS_OUTPUT.PUT_LINE('PASS: contribution inserted as ' || v_contribution_id);

    v_line.service_id := 'SV01';
    v_line.quantity := 1;
    v_lines(1) := v_line;

    pr_submit_claim(
        p_enrollment_id      => 'ENR00001',
        p_provider_id        => 'PRV001',
        p_claim_date         => DATE '2025-02-02',
        p_claimed_amount_rwf => 25000,
        p_service_lines      => v_lines,
        p_claim_id           => v_claim_id
    );

    SELECT claim_status INTO v_actual_status
    FROM claims
    WHERE claim_id = v_claim_id;

    IF v_actual_status <> 'Submitted' THEN
        RAISE_APPLICATION_ERROR(-20312, 'New claim was not saved with Submitted status.');
    END IF;

    DBMS_OUTPUT.PUT_LINE('PASS: claim and service line inserted as ' || v_claim_id);

    pr_review_claim(
        p_claim_id        => v_claim_id,
        p_decision        => v_decision,
        p_previous_status => v_previous_status
    );

    IF v_previous_status <> 'Submitted' OR v_decision <> 'Approved' THEN
        RAISE_APPLICATION_ERROR(-20292, 'Claim review returned an unexpected status.');
    END IF;

    SELECT claim_status INTO v_actual_status
    FROM claims
    WHERE claim_id = v_claim_id;

    IF v_actual_status <> 'Approved' THEN
        RAISE_APPLICATION_ERROR(-20313, 'Reviewed claim status was not updated in the table.');
    END IF;

    DBMS_OUTPUT.PUT_LINE('PASS: claim reviewed from ' || v_previous_status || ' to ' || v_decision);

    pr_mark_claim_paid(
        p_claim_id        => v_claim_id,
        p_previous_status => v_previous_status
    );

    IF v_previous_status <> 'Approved' THEN
        RAISE_APPLICATION_ERROR(-20293, 'Claim payment transition returned an unexpected previous status.');
    END IF;

    SELECT claim_status INTO v_actual_status
    FROM claims
    WHERE claim_id = v_claim_id;

    IF v_actual_status <> 'Paid' THEN
        RAISE_APPLICATION_ERROR(-20314, 'Paid status was not stored in CLAIMS.');
    END IF;

    DBMS_OUTPUT.PUT_LINE('PASS: payment confirmation transitioned Approved to Paid.');

    pr_deactivate_expired_members(
        p_as_of_date    => DATE '2099-12-31',
        p_updated_count => v_updated_count
    );

    IF v_updated_count = 0 THEN
        RAISE_APPLICATION_ERROR(-20294, 'Bulk test expected at least one active expired member.');
    END IF;

    DBMS_OUTPUT.PUT_LINE('PASS: bulk procedure updated ' || v_updated_count || ' expired member(s).');
END;
/

ROLLBACK TO sp_phase5_workflow_test;
PROMPT Successful-workflow test data rolled back by the calling session.
