-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Business question: How does monthly contribution collection change by payment method?

SET PAGESIZE 100
SET LINESIZE 180

WITH monthly_contributions AS (
    SELECT
        payment_method,
        TRUNC(payment_date, 'MM') AS contribution_month,
        SUM(amount_rwf) AS monthly_total_rwf
    FROM contributions
    GROUP BY payment_method, TRUNC(payment_date, 'MM')
),
compared_months AS (
    SELECT
        payment_method,
        contribution_month,
        monthly_total_rwf,
        LAG(monthly_total_rwf) OVER (
            PARTITION BY payment_method
            ORDER BY contribution_month
        ) AS previous_month_total_rwf
    FROM monthly_contributions
)
SELECT
    payment_method,
    contribution_month,
    monthly_total_rwf,
    previous_month_total_rwf,
    monthly_total_rwf - previous_month_total_rwf AS change_from_previous_month_rwf
FROM compared_months
ORDER BY payment_method, contribution_month;
