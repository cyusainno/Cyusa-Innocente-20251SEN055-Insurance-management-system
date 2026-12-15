-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Business question: Which providers have the highest-value claims, and when is their next claim?

SET PAGESIZE 100
SET LINESIZE 200

SELECT
    p.provider_id,
    p.provider_name,
    c.claim_id,
    c.claim_date,
    c.claim_status,
    c.claimed_amount_rwf,
    RANK() OVER (
        PARTITION BY c.provider_id
        ORDER BY c.claimed_amount_rwf DESC
    ) AS claim_amount_rank_for_provider,
    LEAD(c.claim_date) OVER (
        PARTITION BY c.provider_id
        ORDER BY c.claim_date, c.claim_id
    ) AS next_claim_date_for_provider,
    LEAD(c.claim_date) OVER (
        PARTITION BY c.provider_id
        ORDER BY c.claim_date, c.claim_id
    ) - c.claim_date AS days_until_next_claim
FROM claims c
JOIN providers p
  ON p.provider_id = c.provider_id
ORDER BY p.provider_name, c.claim_date, c.claim_id;
