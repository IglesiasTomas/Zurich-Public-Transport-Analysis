-- Calculates punctuality by day of week and hour.
-- Uses scheduled arrival timestamps (ankunftszeit) instead of
-- operational service dates to correctly represent overnight services.
WITH delayed_table AS (
  SELECT
    betriebstag,
    betreiber_abk,
    produkt_id,
    sloid,
    linien_text,
    ankunftszeit,
    DATETIME_DIFF(an_prognose, ankunftszeit, SECOND) AS delay_seconds,
  FROM
   `excellent-tide-500319-i2.zurich_transport_data.ISTDATEN_09_2026`
  WHERE
    an_prognose_status = "REAL" AND
    ankunftszeit IS NOT NULL AND
    an_prognose IS NOT NULL),
timing_table AS(
  SELECT *,
  (CASE
    WHEN delay_seconds <= 180 THEN "IN TIME"
    ELSE "LATE"
    END) AS timing
  FROM delayed_table)
SELECT
  EXTRACT(DAYOFWEEK FROM ankunftszeit) AS day_of_week,
  EXTRACT(HOUR FROM ankunftszeit) AS hour,
  ROUND(COUNTIF(timing = "IN TIME") / COUNT(*) * 100,2) AS percentage_INTIME,
  COUNT(*) AS total_arrivals
FROM timing_table
GROUP BY day_of_week, hour
ORDER BY day_of_week, hour
