-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Phase V: Verify compilation status and report all stored-object errors.

SET PAGESIZE 100
SET LINESIZE 180
SET FEEDBACK ON

SELECT USER AS connected_user,
       SYS_CONTEXT('USERENV', 'CON_NAME') AS connected_pdb
FROM dual;

SELECT object_name, object_type, status
FROM user_objects
WHERE object_name IN (
    'PKG_CBHI_RULES',
    'FN_MEMBER_CONTRIBUTION_TOTAL',
    'FN_MEMBER_CLAIM_COUNT',
    'FN_CLAIM_SERVICE_QUANTITY_TOTAL',
    'FN_PROVIDER_CLAIM_TOTAL',
    'PR_RECORD_CONTRIBUTION',
    'PR_SUBMIT_CLAIM',
    'PR_REVIEW_CLAIM',
    'PR_MARK_CLAIM_PAID',
    'PR_DEACTIVATE_EXPIRED_MEMBERS'
)
AND object_type IN ('PACKAGE', 'PACKAGE BODY', 'FUNCTION', 'PROCEDURE')
ORDER BY object_type, object_name;

SELECT name, type, line, position, text
FROM user_errors
WHERE name IN (
    'PKG_CBHI_RULES',
    'FN_MEMBER_CONTRIBUTION_TOTAL',
    'FN_MEMBER_CLAIM_COUNT',
    'FN_CLAIM_SERVICE_QUANTITY_TOTAL',
    'FN_PROVIDER_CLAIM_TOTAL',
    'PR_RECORD_CONTRIBUTION',
    'PR_SUBMIT_CLAIM',
    'PR_REVIEW_CLAIM',
    'PR_MARK_CLAIM_PAID',
    'PR_DEACTIVATE_EXPIRED_MEMBERS'
)
ORDER BY name, sequence;
