-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Phase VI: Seed the upcoming January 2027 Rwanda public-holiday calendar.

SET ECHO ON
SET FEEDBACK ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

DECLARE
    v_con_name VARCHAR2(128) := SYS_CONTEXT('USERENV', 'CON_NAME');
    v_user     VARCHAR2(128) := SYS_CONTEXT('USERENV', 'SESSION_USER');
BEGIN
    IF v_con_name <> 'B_20251SEN055_CYUSA_MS_DB'
       OR v_user <> 'CYUSA_ADMIN' THEN
        RAISE_APPLICATION_ERROR(
            -20620,
            'Run this calendar seed as CYUSA_ADMIN in the assigned PDB.'
        );
    END IF;
END;
/

-- Presidential Order No. 062/01 of 19/10/2022:
-- Article 27 lists 1 January (New Year's Day) and 2 January (Day after New Year's Day).
-- Article 28 moves a public holiday that falls on a weekend to the following working day.
-- In January 2027, 2 January is Saturday; 4 January is the following working day.
-- Official Gazette n° Special of 21/10/2022, Chapter IV, Articles 27-28.
-- Source: https://www.mifotra.gov.rw/fileadmin/user_upload/Mifotra/Publication/4.PRESIDENTIAL_ORDERS/PO_on_Mission__delegations_of_powers_and_public_holidays_2022__1_.pdf

MERGE INTO holidays h
USING (
    SELECT DATE '2027-01-01' AS holiday_date,
           'New Year''s Day' AS holiday_name
    FROM dual
    UNION ALL
    SELECT DATE '2027-01-02',
           'Day after New Year''s Day'
    FROM dual
    UNION ALL
    SELECT DATE '2027-01-04',
           'Day after New Year''s Day (observed)'
    FROM dual
) src
ON (
    h.holiday_date = src.holiday_date
    AND h.holiday_name = src.holiday_name
)
WHEN NOT MATCHED THEN
    INSERT (holiday_date, holiday_name, is_public_holiday)
    VALUES (src.holiday_date, src.holiday_name, 'Y');

COMMIT;

PROMPT January 2027 Rwanda public holidays loaded.
SELECT holiday_date, holiday_name, is_public_holiday, created_by
FROM holidays
WHERE holiday_date >= DATE '2027-01-01'
  AND holiday_date < DATE '2027-02-01'
ORDER BY holiday_date;
