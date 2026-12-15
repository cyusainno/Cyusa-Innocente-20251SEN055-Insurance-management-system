-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Business question: How do collections accumulate over time for each payment method?

SET PAGESIZE 100
SET LINESIZE 180

SELECT
    contribution_id,
    payment_date,
    payment_method,
    amount_rwf,
    SUM(amount_rwf) OVER (
        PARTITION BY payment_method
        ORDER BY payment_date, contribution_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_total_by_method_rwf
FROM contributions
ORDER BY payment_method, payment_date, contribution_id;
