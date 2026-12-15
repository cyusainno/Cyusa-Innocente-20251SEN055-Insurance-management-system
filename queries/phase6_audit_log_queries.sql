-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Phase VI: Review audit events and the holiday calendar.

SET PAGESIZE 100
SET LINESIZE 220
SET FEEDBACK ON

PROMPT Recent audit activity.
SELECT audit_id,
       attempted_at,
       effective_date,
       db_user,
       table_name,
       operation,
       result,
       reason,
       affected_rows,
       client_identifier
FROM phase6_audit_log
ORDER BY audit_id DESC
FETCH FIRST 100 ROWS ONLY;

PROMPT Denied attempts by user and table.
SELECT db_user,
       table_name,
       operation,
       COUNT(*) AS denied_attempts,
       MAX(attempted_at) AS latest_attempt
FROM phase6_audit_log
WHERE result = 'DENIED'
GROUP BY db_user, table_name, operation
ORDER BY denied_attempts DESC, db_user, table_name;

PROMPT Upcoming-month public holidays.
-- Half-open range handles month-end, December-to-January and leap years.
SELECT holiday_date,
       holiday_name,
       created_by,
       created_at
FROM holidays
WHERE is_public_holiday = 'Y'
  AND holiday_date >= ADD_MONTHS(TRUNC(SYSDATE, 'MM'), 1)
  AND holiday_date <  ADD_MONTHS(TRUNC(SYSDATE, 'MM'), 2)
ORDER BY holiday_date, holiday_name;

PROMPT Phase VI objects and trigger status.
SELECT object_name, object_type, status
FROM user_objects
WHERE object_name IN (
    'PKG_PHASE6_AUDIT',
    'PKG_PHASE6_POLICY',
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

PROMPT Weekday-denial audit event from the employee test account.
SELECT audit_id,
       attempted_at,
       effective_date,
       db_user,
       table_name,
       operation,
       result,
       reason,
       client_identifier
FROM phase6_audit_log
WHERE client_identifier = 'PHASE6_EMPLOYEE_WEEKDAY_TEST'
ORDER BY audit_id DESC;
