-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Phase VI: Create the secure session context used only by the trusted policy package.

SET ECHO ON
SET FEEDBACK ON
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

DECLARE
    v_con_name VARCHAR2(128) := SYS_CONTEXT('USERENV', 'CON_NAME');
    v_user     VARCHAR2(128) := SYS_CONTEXT('USERENV', 'SESSION_USER');
BEGIN
    IF v_con_name <> 'B_20251SEN055_CYUSA_MS_DB'
       OR v_user <> 'CYUSA_ADMIN' THEN
        RAISE_APPLICATION_ERROR(
            -20620,
            'Run this script as CYUSA_ADMIN in B_20251SEN055_CYUSA_MS_DB.'
        );
    END IF;
END;
/

CREATE CONTEXT cbhi_phase6_ctx USING pkg_phase6_policy;

PROMPT Secure session context CBHI_PHASE6_CTX created.
