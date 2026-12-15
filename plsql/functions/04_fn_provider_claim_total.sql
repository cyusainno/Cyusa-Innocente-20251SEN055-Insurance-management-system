-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Phase V: Calculate total claim value submitted to one provider.

CREATE OR REPLACE FUNCTION fn_provider_claim_total (
    p_provider_id IN providers.provider_id%TYPE,
    p_from_date   IN DATE DEFAULT NULL,
    p_to_date     IN DATE DEFAULT NULL
) RETURN NUMBER
IS
    v_provider_exists NUMBER;
    v_total NUMBER(14,2);
BEGIN
    IF p_provider_id IS NULL THEN
        RAISE_APPLICATION_ERROR(-20170, 'Provider ID is required.');
    END IF;

    IF p_from_date IS NOT NULL
       AND p_to_date IS NOT NULL
       AND TRUNC(p_from_date) > TRUNC(p_to_date) THEN
        RAISE_APPLICATION_ERROR(-20171, 'From date cannot be later than to date.');
    END IF;

    SELECT 1
    INTO v_provider_exists
    FROM providers
    WHERE provider_id = p_provider_id;

    SELECT NVL(SUM(claimed_amount_rwf), 0)
    INTO v_total
    FROM claims
    WHERE provider_id = p_provider_id
      AND (p_from_date IS NULL OR claim_date >= TRUNC(p_from_date))
      AND (p_to_date IS NULL OR claim_date < TRUNC(p_to_date) + 1);

    RETURN v_total;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(
            -20172,
            'Provider ' || p_provider_id || ' does not exist.'
        );
    WHEN VALUE_ERROR THEN
        RAISE_APPLICATION_ERROR(-20173, 'Invalid value supplied to provider claim total.');
    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20999 AND -20000 THEN
            RAISE;
        END IF;
        RAISE_APPLICATION_ERROR(
            -20174,
            'Provider claim total could not be calculated: ' || SQLERRM
        );
END fn_provider_claim_total;
/

SHOW ERRORS FUNCTION fn_provider_claim_total;
