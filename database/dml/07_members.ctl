OPTIONS (SKIP=1)
LOAD DATA
CHARACTERSET AL32UTF8
INFILE 'data/normalized/members.csv'
REPLACE
INTO TABLE imp_members
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' TRAILING NULLCOLS
(
    member_id,
    household_id,
    sex,
    age_years,
    relationship_to_head,
    member_status
)
