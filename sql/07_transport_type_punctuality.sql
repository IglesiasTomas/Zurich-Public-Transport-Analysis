-- Compares punctuality across public transport types in Zürich.
WITH delayed_table AS (
  SELECT
    produkt_id,
    DATETIME_DIFF(an_prognose, ankunftszeit, SECOND) AS delay_seconds,
  FROM
   `excellent-tide-500319-i2.zurich_transport_data.ISTDATEN_09_2026`
  WHERE
    an_prognose_status = "REAL" AND
    ankunftszeit IS NOT NULL AND
   an_prognose IS NOT NULL)
SELECT
  COALESCE(produkt_id, "Unknown") AS produkt_id,
  COUNT(*) AS total_arrivals,
  ROUND(
    COUNTIF(delay_seconds <= 180) / COUNT(*) * 100,
    2
  ) AS percentage_INTIME,
  ROUND(
    COUNTIF(delay_seconds > 180) / COUNT(*) * 100,
    2
  ) AS percentage_LATE,
  ROUND(AVG(delay_seconds), 2) AS avg_delay_seconds,
  APPROX_QUANTILES(delay_seconds, 100)[OFFSET(50)] AS median_delay_seconds

FROM delayed_table
GROUP BY produkt_id
ORDER BY total_arrivals DESC
