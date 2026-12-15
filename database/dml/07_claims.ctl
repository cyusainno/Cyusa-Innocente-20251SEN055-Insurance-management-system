OPTIONS (SKIP=1)
LOAD DATA
CHARACTERSET AL32UTF8
INFILE 'data/normalized/claims.csv'
REPLACE
INTO TABLE imp_claims
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' TRAILING NULLCOLS
(
    claim_id,
    enrollment_id,
    provider_id,
    claim_date,
    claim_status,
    claimed_amount_rwf
)
