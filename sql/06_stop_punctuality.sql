-- Calculates punctuality metrics for each public transport stop in Zürich.
WITH delayed_table AS (
SELECT
    sloid,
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
  FROM delayed_table),
by_stop_table AS (
SELECT
  sloid,
  COUNT(*) AS total_arrivals,
  ROUND(COUNTIF(timing = "IN TIME") / COUNT(*) * 100,2) AS percentage_INTIME,
  ROUND(COUNTIF(timing = "LATE") / COUNT(*) * 100,2) AS percentage_LATE,
  ROUND(AVG(delay_seconds), 2) AS avg_delay_seconds
FROM
  timing_table
GROUP BY
  sloid)
SELECT
    a.sloid,
    b.name,
    a.total_arrivals,
    a.percentage_INTIME,
    a.percentage_LATE,
    a.avg_delay_seconds,
    b.latitude,
    b.longitude
FROM by_stop_table AS a
LEFT JOIN
  `excellent-tide-500319-i2.zurich_transport_data.zurich_haltestellen` AS b
  ON
  a.sloid = b.sloid
ORDER BY 
  a.percentage_INTIME
