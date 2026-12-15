-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Phase VI: Trace A — member profile and coverage lookup workload.

SET ECHO ON
SET FEEDBACK ON
SET PAGESIZE 100
SET LINESIZE 220

SELECT USER AS connected_user,
       SYS_CONTEXT('USERENV', 'CON_NAME') AS connected_pdb
FROM dual;

ALTER SESSION SET TRACEFILE_IDENTIFIER = 'CBHI_P6_TX_A';
ALTER SESSION SET SQL_TRACE = TRUE;

PROMPT Transaction A: indexed member lookup with household, district and enrollment details.

SELECT m.member_id,
       m.sex,
       m.age_years,
       m.relationship_to_head,
       m.member_status,
       h.household_id,
       h.residence_type,
       d.district_name,
       d.province,
       e.enrollment_id,
       e.coverage_period,
       e.start_date,
       e.end_date,
       e.payment_status
FROM members m
JOIN households h
  ON h.household_id = m.household_id
JOIN districts d
  ON d.district_id = h.district_id
LEFT JOIN enrollments e
  ON e.member_id = m.member_id
WHERE m.member_id = 'MBR00001';

PROMPT Transaction A: contribution history for the same member.

SELECT c.contribution_id,
       c.payment_date,
       c.amount_rwf,
       c.payment_method
FROM contributions c
JOIN enrollments e
  ON e.enrollment_id = c.enrollment_id
WHERE e.member_id = 'MBR00001'
ORDER BY c.payment_date, c.contribution_id;

ALTER SESSION SET SQL_TRACE = FALSE;

PROMPT Transaction A trace file. Save this exact path for TKPROF.
SELECT value AS default_trace_file
FROM v$diag_info
WHERE name = 'Default Trace File';
