-- Calculates punctuality metrics for each transport line in Zürich.
-- Standardizes line names across buses, trams, and trains,
-- including special handling of night bus identifiers.
-- The only NULL transport type was manually verified as a train
-- service and therefore classified as "Zug".
WITH delayed_table AS (
  SELECT
    COALESCE(produkt_id,"Zug") AS transport_type,
    CASE
      WHEN produkt_id = "Zug" OR produkt_id IS NULL THEN linien_text
      WHEN STARTS_WITH(linien_text, "N") AND verkehrsmittel_text = "BN" THEN CONCAT(verkehrsmittel_text, SUBSTR(linien_text,2))
      ELSE CONCAT(verkehrsmittel_text, linien_text) END AS linien_name,
    DATETIME_DIFF(an_prognose, ankunftszeit, SECOND) AS delay_seconds,
  FROM
   `excellent-tide-500319-i2.zurich_transport_data.ISTDATEN_09_2026`
  WHERE
    an_prognose_status = "REAL" AND
    ankunftszeit IS NOT NULL AND
   an_prognose IS NOT NULL)
SELECT
  transport_type,
  linien_name,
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
GROUP BY transport_type, linien_name
ORDER BY percentage_INTIME
