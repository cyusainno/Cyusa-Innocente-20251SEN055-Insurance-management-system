-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Phase V: Sum the service quantities recorded for one claim.

CREATE OR REPLACE FUNCTION fn_claim_service_quantity_total (
    p_claim_id IN claims.claim_id%TYPE
) RETURN NUMBER
IS
    v_claim_exists NUMBER;
    v_total        NUMBER;
BEGIN
    IF p_claim_id IS NULL THEN
        RAISE_APPLICATION_ERROR(-20140, 'Claim ID is required.');
    END IF;

    SELECT 1
    INTO v_claim_exists
    FROM claims
    WHERE claim_id = p_claim_id;

    SELECT NVL(SUM(quantity), 0)
    INTO v_total
    FROM claim_services
    WHERE claim_id = p_claim_id;

    RETURN v_total;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(
            -20141,
            'Claim ' || p_claim_id || ' does not exist.'
        );
    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20999 AND -20000 THEN
            RAISE;
        END IF;
        RAISE_APPLICATION_ERROR(
            -20142,
            'Claim service quantity could not be calculated: ' || SQLERRM
        );
END fn_claim_service_quantity_total;
/

SHOW ERRORS FUNCTION fn_claim_service_quantity_total;
