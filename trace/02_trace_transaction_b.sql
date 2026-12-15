-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Phase VI: Trace B — provider claim aggregation and service utilisation workload.

SET ECHO ON
SET FEEDBACK ON
SET PAGESIZE 100
SET LINESIZE 220

SELECT USER AS connected_user,
       SYS_CONTEXT('USERENV', 'CON_NAME') AS connected_pdb
FROM dual;

ALTER SESSION SET TRACEFILE_IDENTIFIER = 'CBHI_P6_TX_B';
ALTER SESSION SET SQL_TRACE = TRUE;

PROMPT Transaction B: aggregate claim volume and total claimed value by provider and status.

SELECT p.provider_id,
       p.provider_name,
       c.claim_status,
       COUNT(c.claim_id) AS total_claims,
       SUM(c.claimed_amount_rwf) AS total_claimed_rwf,
       ROUND(AVG(c.claimed_amount_rwf), 2) AS average_claimed_rwf
FROM providers p
JOIN claims c
  ON c.provider_id = p.provider_id
GROUP BY p.provider_id, p.provider_name, c.claim_status
ORDER BY total_claimed_rwf DESC, p.provider_id, c.claim_status;

PROMPT Transaction B: service quantities used across provider claims.

SELECT p.provider_id,
       p.provider_name,
       s.service_id,
       s.service_name,
       SUM(cs.quantity) AS total_service_quantity
FROM providers p
JOIN claims c
  ON c.provider_id = p.provider_id
JOIN claim_services cs
  ON cs.claim_id = c.claim_id
JOIN services s
  ON s.service_id = cs.service_id
GROUP BY p.provider_id, p.provider_name, s.service_id, s.service_name
ORDER BY p.provider_id, total_service_quantity DESC;

ALTER SESSION SET SQL_TRACE = FALSE;

PROMPT Transaction B trace file. Save this exact path for TKPROF.
SELECT value AS default_trace_file
FROM v$diag_info
WHERE name = 'Default Trace File';
