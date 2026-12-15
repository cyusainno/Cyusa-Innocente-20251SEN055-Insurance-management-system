OPTIONS (SKIP=1)
LOAD DATA
CHARACTERSET AL32UTF8
INFILE 'data/normalized/member_accessibility_needs.csv'
REPLACE
INTO TABLE imp_member_accessibility_needs
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' TRAILING NULLCOLS
(
    member_id,
    accessibility_need
)
