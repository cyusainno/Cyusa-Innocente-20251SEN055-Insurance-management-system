OPTIONS (SKIP=1)
LOAD DATA
CHARACTERSET AL32UTF8
INFILE 'data/normalized/contributions.csv'
REPLACE
INTO TABLE imp_contributions
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' TRAILING NULLCOLS
(
    contribution_id,
    enrollment_id,
    payment_date,
    amount_rwf,
    payment_method
)
