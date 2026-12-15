-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Phase VI: Use static, parameterized SQL so user input is never concatenated into executable SQL.

SET ECHO ON
SET FEEDBACK ON

CREATE OR REPLACE PACKAGE BODY pkg_phase6_security AS

    FUNCTION fn_member_exists_safe (
        p_member_id IN members.member_id%TYPE
    ) RETURN NUMBER
    IS
        v_match_count PLS_INTEGER;
    BEGIN
        SELECT COUNT(*)
          INTO v_match_count
          FROM members
         WHERE member_id = p_member_id;

        IF v_match_count > 0 THEN
            RETURN 1;
        END IF;

        RETURN 0;
    EXCEPTION
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(
                -20640,
                'Safe member lookup failed: ' || SQLERRM
            );
    END fn_member_exists_safe;

END pkg_phase6_security;
/
SHOW ERRORS PACKAGE BODY pkg_phase6_security;
