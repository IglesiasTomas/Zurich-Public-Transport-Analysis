-- Create table of filtered Zurich records for September 2026.
CREATE OR REPLACE TABLE
  `excellent-tide-500319-i2.zurich_transport_data.ISTDATEN_09_2026`
PARTITION BY betriebstag AS
WITH temp_table AS (
  SELECT  
    SAFE.PARSE_DATE("%d.%m.%Y", BETRIEBSTAG) AS betriebstag,
    BETREIBER_ABK AS betreiber_abk,
    PRODUKT_ID AS produkt_id,
    LINIEN_ID AS linien_id,
    LINIEN_TEXT AS linien_text,
    VERKEHRSMITTEL_TEXT AS verkehrsmittel_text,
    CAST (FAELLT_AUS_TF AS BOOL) AS faellt_aus,
    HALTESTELLEN_NAME AS haltestellen_name,
    PARSE_DATETIME("%d.%m.%Y %H:%M",ANKUNFTSZEIT) AS ankunftszeit,
    PARSE_DATETIME("%d.%m.%Y %H:%M:%S",AN_PROGNOSE) AS an_prognose,
    AN_PROGNOSE_STATUS AS an_prognose_status,
    REGEXP_EXTRACT(SLOID, r"(ch:1:sloid:\d+)") AS sloid
  FROM
    `excellent-tide-500319-i2.zurich_transport_data.ISTDATEN_09_2026_RAW_EXTERNAL`)
SELECT *
FROM temp_table
WHERE sloid IN (
    SELECT sloid
    FROM `excellent-tide-500319-i2.zurich_transport_data.zurich_haltestellen`)
