-- Calculates the main punctuality KPIs for September 2026.
WITH delayed_table AS (
  SELECT
    betriebstag,
    betreiber_abk,
    produkt_id,
    sloid,
    linien_text,
    DATETIME_DIFF(an_prognose, ankunftszeit, SECOND) AS delay_seconds,
  FROM
    `excellent-tide-500319-i2.zurich_transport_data.ISTDATEN_09_2026`
  WHERE
    an_prognose_status = "REAL" AND
    ankunftszeit IS NOT NULL AND
    an_prognose IS NOT NULL),
total AS(
  SELECT
    COUNT(*) AS total_records
  FROM
    `excellent-tide-500319-i2.zurich_transport_data.ISTDATEN_09_2026`), 
timing_table AS(
  SELECT *,
  (CASE
    WHEN delay_seconds <= 180 THEN "IN TIME"
   ELSE "LATE"
    END) AS timing
  FROM delayed_table)
SELECT
  DATE "2026-09-01" AS month,
  MAX(total_records) AS total_records,
  COUNT(*) AS total_arrivals,
  ROUND(
    COUNTIF(timing = "IN TIME") / COUNT(*) * 100,
    2
  ) AS percentage_INTIME,
  ROUND(
    COUNTIF(timing = "LATE") / COUNT(*) * 100,
    2
  ) AS percentage_LATE,
  ROUND(AVG(delay_seconds), 2) AS avg_delay_seconds,
  APPROX_QUANTILES(delay_seconds, 100)[OFFSET(50)] AS median_delay_seconds
FROM timing_table
CROSS JOIN total
