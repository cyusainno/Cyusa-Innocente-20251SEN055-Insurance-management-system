-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Phase V: Record one contribution event for an existing enrollment.

CREATE OR REPLACE PROCEDURE pr_record_contribution (
    p_enrollment_id   IN  enrollments.enrollment_id%TYPE,
    p_amount_rwf      IN  contributions.amount_rwf%TYPE,
    p_payment_method  IN  contributions.payment_method%TYPE,
    p_payment_date    IN  contributions.payment_date%TYPE,
    p_contribution_id OUT contributions.contribution_id%TYPE
)
IS
    v_enrollment_id enrollments.enrollment_id%TYPE;
    v_payment_method contributions.payment_method%TYPE;
    v_next_id NUMBER;
BEGIN
    p_contribution_id := NULL;

    IF p_enrollment_id IS NULL THEN
        RAISE_APPLICATION_ERROR(-20150, 'Enrollment ID is required.');
    END IF;

    IF p_amount_rwf IS NULL OR p_amount_rwf <= 0 THEN
        RAISE_APPLICATION_ERROR(-20151, 'Contribution amount must be greater than zero.');
    END IF;

    IF p_payment_date IS NULL THEN
        RAISE_APPLICATION_ERROR(-20152, 'Payment date is required.');
    END IF;

    IF p_payment_method IS NULL THEN
        RAISE_APPLICATION_ERROR(-20153, 'Payment method is required.');
    END IF;

    v_payment_method := INITCAP(TRIM(p_payment_method));

    IF v_payment_method NOT IN ('Bank', 'Cash', 'Mobile Money') THEN
        RAISE_APPLICATION_ERROR(
            -20153,
            'Payment method must be Bank, Cash or Mobile Money.'
        );
    END IF;

    SELECT enrollment_id
    INTO v_enrollment_id
    FROM enrollments
    WHERE enrollment_id = p_enrollment_id
    FOR UPDATE;

    SELECT seq_cbhi_contribution_id.NEXTVAL
    INTO v_next_id
    FROM dual;

    IF v_next_id > 99999 THEN
        RAISE_APPLICATION_ERROR(-20154, 'Contribution ID capacity has been reached.');
    END IF;

    p_contribution_id := 'CON' || LPAD(TO_CHAR(v_next_id), 5, '0');

    INSERT INTO contributions (
        contribution_id,
        enrollment_id,
        payment_date,
        amount_rwf,
        payment_method
    ) VALUES (
        p_contribution_id,
        v_enrollment_id,
        TRUNC(p_payment_date),
        p_amount_rwf,
        v_payment_method
    );
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(
            -20155,
            'Enrollment ' || p_enrollment_id || ' does not exist.'
        );
    WHEN DUP_VAL_ON_INDEX THEN
        RAISE_APPLICATION_ERROR(
            -20156,
            'The generated contribution ID already exists. Contact the database administrator.'
        );
    WHEN VALUE_ERROR THEN
        RAISE_APPLICATION_ERROR(-20157, 'A contribution value is outside the allowed format or size.');
    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20999 AND -20000 THEN
            RAISE;
        END IF;
        RAISE_APPLICATION_ERROR(
            -20158,
            'Contribution could not be recorded: ' || SQLERRM
        );
END pr_record_contribution;
/

SHOW ERRORS PROCEDURE pr_record_contribution;
