-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Phase VI: Safe member lookup interface for SQL-injection demonstration.

SET ECHO ON
SET FEEDBACK ON

CREATE OR REPLACE PACKAGE pkg_phase6_security AS
    FUNCTION fn_member_exists_safe (
        p_member_id IN members.member_id%TYPE
    ) RETURN NUMBER;
END pkg_phase6_security;
/
SHOW ERRORS PACKAGE pkg_phase6_security;
