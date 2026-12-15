OPTIONS (SKIP=1)
LOAD DATA
CHARACTERSET AL32UTF8
INFILE 'data/normalized/households.csv'
REPLACE
INTO TABLE imp_households
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' TRAILING NULLCOLS
(
    household_id,
    district_id,
    residence_type,
    household_size
)
