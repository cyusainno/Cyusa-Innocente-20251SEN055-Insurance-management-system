OPTIONS (SKIP=1)
LOAD DATA
CHARACTERSET AL32UTF8
INFILE 'data/normalized/member_languages.csv'
REPLACE
INTO TABLE imp_member_languages
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' TRAILING NULLCOLS
(
    member_id,
    language
)
