-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Phase VI: Verify table, package and trigger compilation status.

SET PAGESIZE 100
SET LINESIZE 220
SET FEEDBACK ON

SELECT USER AS connected_user,
       SYS_CONTEXT('USERENV', 'CON_NAME') AS connected_pdb
FROM dual;

SELECT object_name,
       object_type,
       status
FROM user_objects
WHERE object_name IN (
    'HOLIDAYS',
    'PHASE6_AUDIT_LOG',
    'PKG_PHASE6_AUDIT',
    'PKG_PHASE6_POLICY',
    'PKG_PHASE6_SECURITY',
    'TRG_P6_DISTRICTS_GUARD',
    'TRG_P6_HOUSEHOLDS_GUARD',
    'TRG_P6_MEMBERS_GUARD',
    'TRG_P6_PROVIDERS_GUARD',
    'TRG_P6_ENROLLMENTS_GUARD',
    'TRG_P6_CONTRIBUTIONS_GUARD',
    'TRG_P6_SERVICES_GUARD',
    'TRG_P6_CLAIM_SERVICES_GUARD',
    'TRG_P6_MEMBER_LANGUAGES_GUARD',
    'TRG_P6_MEMBER_ACCESS_GUARD',
    'TRG_P6_CLAIMS_COMPOUND_GUARD'
)
ORDER BY object_type, object_name;

SELECT name, type, line, position, text
FROM user_errors
WHERE name IN (
    'PKG_PHASE6_AUDIT',
    'PKG_PHASE6_POLICY',
    'PKG_PHASE6_SECURITY',
    'TRG_P6_DISTRICTS_GUARD',
    'TRG_P6_HOUSEHOLDS_GUARD',
    'TRG_P6_MEMBERS_GUARD',
    'TRG_P6_PROVIDERS_GUARD',
    'TRG_P6_ENROLLMENTS_GUARD',
    'TRG_P6_CONTRIBUTIONS_GUARD',
    'TRG_P6_SERVICES_GUARD',
    'TRG_P6_CLAIM_SERVICES_GUARD',
    'TRG_P6_MEMBER_LANGUAGES_GUARD',
    'TRG_P6_MEMBER_ACCESS_GUARD',
    'TRG_P6_CLAIMS_COMPOUND_GUARD'
)
ORDER BY name, sequence;

SELECT role
FROM dba_roles
WHERE role IN (
    'CBHI_P6_EMP_ROLE',
    'CBHI_P6_AUDIT_ROLE',
    'CBHI_P6_HOLIDAY_ROLE',
    'CBHI_P6_READ_ROLE'
)
ORDER BY role;

SELECT grantee, granted_role
FROM dba_role_privs
WHERE grantee IN ('CBHI_P6_EMP', 'CBHI_P6_READ')
ORDER BY grantee, granted_role;
