-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Phase V: Bulk-deactivate members whose only enrollment has expired.

CREATE OR REPLACE PROCEDURE pr_deactivate_expired_members (
    p_as_of_date    IN  DATE,
    p_updated_count OUT PLS_INTEGER
)
IS
    CURSOR c_expired_members IS
        SELECT m.member_id
        FROM members m
        JOIN enrollments e
          ON e.member_id = m.member_id
        WHERE m.member_status = 'Active'
          AND e.end_date < TRUNC(p_as_of_date)
        ORDER BY m.member_id;

    TYPE t_member_ids IS TABLE OF members.member_id%TYPE INDEX BY PLS_INTEGER;
    v_member_ids t_member_ids;
    c_batch_limit CONSTANT PLS_INTEGER := 100;
    v_error_code NUMBER;
    v_error_message VARCHAR2(4000);
BEGIN
    SAVEPOINT sp_deactivate_expired;

    p_updated_count := 0;

    IF p_as_of_date IS NULL THEN
        RAISE_APPLICATION_ERROR(-20200, 'As-of date is required.');
    END IF;

    OPEN c_expired_members;

    -- Fetch and update bounded batches instead of issuing one UPDATE per cursor row.
    LOOP
        FETCH c_expired_members
        BULK COLLECT INTO v_member_ids
        LIMIT c_batch_limit;

        EXIT WHEN v_member_ids.COUNT = 0;

        FORALL i IN 1 .. v_member_ids.COUNT
            UPDATE members
            SET member_status = 'Inactive'
            WHERE member_id = v_member_ids(i)
              AND member_status = 'Active';

        p_updated_count := p_updated_count + SQL%ROWCOUNT;
    END LOOP;

    CLOSE c_expired_members;
EXCEPTION
    WHEN OTHERS THEN
        v_error_code := SQLCODE;
        v_error_message := SQLERRM;

        IF c_expired_members%ISOPEN THEN
            CLOSE c_expired_members;
        END IF;

        ROLLBACK TO sp_deactivate_expired;

        IF v_error_code BETWEEN -20999 AND -20000 THEN
            RAISE;
        END IF;

        RAISE_APPLICATION_ERROR(
            -20201,
            'Expired-member batch failed and was rolled back: ' || v_error_message
        );
END pr_deactivate_expired_members;
/

SHOW ERRORS PROCEDURE pr_deactivate_expired_members;
