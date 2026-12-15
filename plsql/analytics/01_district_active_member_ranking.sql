-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Business question: Which districts have the largest and smallest active member populations?

SET PAGESIZE 100
SET LINESIZE 180

WITH district_member_totals AS (
    SELECT
        d.district_id,
        d.district_name,
        d.province,
        COUNT(m.member_id) AS registered_members,
        COUNT(CASE WHEN m.member_status = 'Active' THEN m.member_id END) AS active_members
    FROM districts d
    LEFT JOIN households h
      ON h.district_id = d.district_id
    LEFT JOIN members m
      ON m.household_id = h.household_id
    GROUP BY d.district_id, d.district_name, d.province
)
SELECT
    district_id,
    district_name,
    province,
    registered_members,
    active_members,
    DENSE_RANK() OVER (ORDER BY active_members DESC) AS active_member_rank
FROM district_member_totals
ORDER BY active_member_rank, district_name;
