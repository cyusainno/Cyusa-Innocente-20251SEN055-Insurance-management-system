OPTIONS (SKIP=1)
LOAD DATA
CHARACTERSET AL32UTF8
INFILE 'data/normalized/claim_services.csv'
REPLACE
INTO TABLE imp_claim_services
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' TRAILING NULLCOLS
(
    claim_id,
    service_id,
    quantity
)
