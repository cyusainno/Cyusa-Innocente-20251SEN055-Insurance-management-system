OPTIONS (SKIP=1)
LOAD DATA
CHARACTERSET AL32UTF8
INFILE 'data/normalized/providers.csv'
REPLACE
INTO TABLE imp_providers
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' TRAILING NULLCOLS
(
    provider_id,
    provider_name,
    district_id,
    provider_type
)
