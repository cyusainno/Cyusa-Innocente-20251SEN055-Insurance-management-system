-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Phase V: Submit a claim and its service lines as one atomic operation.

CREATE OR REPLACE PROCEDURE pr_submit_claim (
    p_enrollment_id      IN  enrollments.enrollment_id%TYPE,
    p_provider_id        IN  providers.provider_id%TYPE,
    p_claim_date         IN  claims.claim_date%TYPE,
    p_claimed_amount_rwf IN  claims.claimed_amount_rwf%TYPE,
    p_service_lines      IN  pkg_cbhi_rules.t_service_lines,
    p_claim_id           OUT claims.claim_id%TYPE
)
IS
    v_provider_id providers.provider_id%TYPE;
    v_next_id NUMBER;
    v_index PLS_INTEGER;
    v_service_line pkg_cbhi_rules.t_service_line;
    v_error_code NUMBER;
    v_error_message VARCHAR2(4000);
BEGIN
    p_claim_id := NULL;

    -- The savepoint protects the claim header and every service line as one unit.
    SAVEPOINT sp_submit_claim;

    IF p_enrollment_id IS NULL OR p_provider_id IS NULL THEN
        RAISE_APPLICATION_ERROR(-20160, 'Enrollment ID and provider ID are required.');
    END IF;

    IF p_claim_date IS NULL THEN
        RAISE_APPLICATION_ERROR(-20161, 'Claim date is required.');
    END IF;

    IF p_claimed_amount_rwf IS NULL OR p_claimed_amount_rwf <= 0 THEN
        RAISE_APPLICATION_ERROR(-20162, 'Claimed amount must be greater than zero.');
    END IF;

    IF p_service_lines.COUNT = 0 THEN
        RAISE_APPLICATION_ERROR(-20163, 'At least one claim service line is required.');
    END IF;

    IF pkg_cbhi_rules.fn_is_coverage_active(p_enrollment_id, p_claim_date) <> 1 THEN
        RAISE_APPLICATION_ERROR(
            -20164,
            'The enrollment is not active for the submitted claim date.'
        );
    END IF;

    SELECT provider_id
    INTO v_provider_id
    FROM providers
    WHERE provider_id = p_provider_id;

    SELECT seq_cbhi_claim_id.NEXTVAL
    INTO v_next_id
    FROM dual;

    IF v_next_id > 99999 THEN
        RAISE_APPLICATION_ERROR(-20165, 'Claim ID capacity has been reached.');
    END IF;

    p_claim_id := 'CLM' || LPAD(TO_CHAR(v_next_id), 5, '0');

    INSERT INTO claims (
        claim_id,
        enrollment_id,
        provider_id,
        claim_date,
        claim_status,
        claimed_amount_rwf
    ) VALUES (
        p_claim_id,
        p_enrollment_id,
        v_provider_id,
        TRUNC(p_claim_date),
        'Submitted',
        p_claimed_amount_rwf
    );

    -- Insert the detail lines after the header; any failed line triggers rollback to the savepoint.
    v_index := p_service_lines.FIRST;
    WHILE v_index IS NOT NULL LOOP
        v_service_line := p_service_lines(v_index);

        IF v_service_line.service_id IS NULL THEN
            RAISE_APPLICATION_ERROR(-20166, 'Every claim service line requires a service ID.');
        END IF;

        IF v_service_line.quantity IS NULL OR v_service_line.quantity <= 0 THEN
            RAISE_APPLICATION_ERROR(-20167, 'Service quantity must be greater than zero.');
        END IF;

        INSERT INTO claim_services (
            claim_id,
            service_id,
            quantity
        ) VALUES (
            p_claim_id,
            v_service_line.service_id,
            v_service_line.quantity
        );

        v_index := p_service_lines.NEXT(v_index);
    END LOOP;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK TO sp_submit_claim;
        RAISE_APPLICATION_ERROR(-20169, 'Provider ' || p_provider_id || ' does not exist. No claim data was saved.');
    WHEN DUP_VAL_ON_INDEX THEN
        ROLLBACK TO sp_submit_claim;
        RAISE_APPLICATION_ERROR(
            -20168,
            'A service may appear only once in a claim. No claim data was saved.'
        );
    WHEN OTHERS THEN
        v_error_code := SQLCODE;
        v_error_message := SQLERRM;
        ROLLBACK TO sp_submit_claim;

        IF v_error_code BETWEEN -20999 AND -20000 THEN
            RAISE;
        ELSIF v_error_code = -2291 THEN
            RAISE_APPLICATION_ERROR(
                -20175,
                'One of the service IDs does not exist. No claim data was saved.'
            );
        ELSE
            RAISE_APPLICATION_ERROR(
                -20170,
                'Claim submission failed and was rolled back: ' || v_error_message
            );
        END IF;
END pr_submit_claim;
/

SHOW ERRORS PROCEDURE pr_submit_claim;
