-- Calculates daily punctuality metrics for September 2026.
WITH delayed_table AS (
  SELECT
    betriebstag,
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
    END
   ) AS timing
  FROM delayed_table)
SELECT
  betriebstag,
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
GROUP BY betriebstag
ORDER BY betriebstag
