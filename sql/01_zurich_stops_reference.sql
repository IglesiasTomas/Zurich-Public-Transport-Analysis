-- Creates a reference table of public transport stops in Zürich.
CREATE OR REPLACE TABLE
  `excellent-tide-500319-i2.zurich_transport_data.zurich_haltestellen` AS
SELECT
  sloid,
  ANY_VALUE(designationOfficial) AS name,
  ANY_VALUE(wgs84East) AS longitude,
  ANY_VALUE(wgs84North) AS latitude
FROM `excellent-tide-500319-i2.zurich_transport_data.schweiz_haltestellen` 
WHERE municipalityName = "Zürich" AND stopPoint = True
GROUP BY sloid
