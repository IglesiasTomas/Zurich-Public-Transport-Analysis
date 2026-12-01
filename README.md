# Zürich Public Transport Punctuality Analysis

### Project Overview

This project analyzes the punctuality of public transportation services in Zürich, Switzerland, throughout September 2026.

Using SQL in Google BigQuery, approximately 6.35 million transport records were processed to evaluate arrival punctuality across different transport modes, lines, stops, dates, and times of day.

The analysis focuses on identifying patterns in service reliability, highlighting differences between buses, trams, and trains, and exploring temporal and geographic variations in punctuality.

The results are presented through two interactive Tableau Public dashboards, providing an overview of system-wide performance and a more detailed analysis of individual transport services and stops.

**Tools:** Google BigQuery, SQL, Tableau Public

**Period analyzed:** September 2026

**Geographic scope:** Municipality of Zürich, Switzerland

---

## Dataset & Tools

### Data Source

The data used in this project was obtained from **[Open Transport Data Switzerland](https://opentransportdata.swiss/)**, the Swiss public transport open data portal.

The dataset contains public transport operational records, including scheduled arrival times, actual arrival times, transport operators, service lines, and stop identifiers.

The analysis covers **September 2026** and focuses on public transport stops within the municipality of Zürich.

### Tools Used

- **Google BigQuery (SQL):** Used to process, clean, filter, and aggregate the original datasets, calculate punctuality metrics, and prepare analytical tables.
- **Tableau Public:** Used to build interactive dashboards and visualize punctuality patterns across transport modes, lines, stops, and time periods.

---

## Data Preparation & Methodology

### 1. Dataset Construction

The dataset was constructed by combining the daily public transport operational records for every day of September 2026, covering the entire Swiss public transport network.

To narrow the analysis to Zürich, a separate reference table was created using a nationwide dataset of public transport stops. This table was filtered to include only stopping points located within the municipality of Zürich.

Using the **SLOID (Swiss Location ID)** identifiers from this reference table, the nationwide operational dataset was filtered to retain only records associated with Zürich stops. SLOID identifiers were standardized to ensure consistent matching between the datasets.

The resulting dataset contained **6,353,636 records** and was used as the foundation for the analysis.

### 2. Data Quality and Filtering

To ensure the highest possible reliability of the punctuality measurements, only records with an arrival status of **`REAL`** were included in the calculations.

This status indicates that an actual arrival time was recorded, rather than a predicted or estimated arrival time.

Records with missing scheduled or actual arrival timestamps were also excluded.

After applying these criteria, **5,734,457 valid arrival records** remained for the punctuality analysis, representing approximately **90.25%** of the original dataset.

For the **line-level visualizations**, lines with fewer than three recorded arrivals were excluded to avoid drawing conclusions from extremely small numbers of observations. This filter was applied in Tableau and does not affect the underlying dataset or SQL results.

### 3. Punctuality Definition

The analysis adopts a three-minute punctuality threshold, based on the standard used by Swiss Federal Railways (SBB).

Arrival delay was calculated as the difference between the actual and scheduled arrival times, measured in seconds.

For this project, arrivals were classified as:

- **On Time:** Arrival delay of 180 seconds or less, including early arrivals.
- **Late:** Arrival delay greater than 180 seconds.

Punctuality percentages were calculated as the proportion of on-time arrivals among all valid arrivals.

### 4. Temporal Aggregation

Two different approaches were used to aggregate arrival records over time, depending on the purpose of the analysis.

For the **Daily Punctuality** analysis, records were grouped using the operational service date (`betriebstag`). This ensures that services operating after midnight remain associated with their original operational day.

For the **Day-of-Week & Hourly Punctuality** analysis, the scheduled arrival timestamp (`ankunftszeit`) was used instead. This provides a more accurate representation of when arrivals are scheduled to occur, particularly for overnight services.

For example, a service belonging to Friday's operational schedule but arriving at 02:00 on Saturday is included in Friday's daily operational statistics, while appearing under Saturday at 02:00 in the hourly heatmap.

This distinction allows each visualization to reflect the temporal perspective most relevant to its analytical purpose.

---

## Reproducibility

The SQL queries used to prepare and analyze the data are available in the [`sql/`](sql/) directory, organized in the order of the analytical workflow.

The original datasets are not included in this repository due to their size. They can be obtained from **[Open Transport Data Switzerland](https://opentransportdata.swiss/)**.

To reproduce the analysis:

1. **Obtain the source data:** Download the daily operational datasets for September 2026 and the nationwide public transport stops dataset.
2. **Prepare the data in BigQuery:** Combine the daily operational records and load the resulting dataset into BigQuery, together with the stops reference dataset.
3. **Execute the data preparation queries:** Run `01_zurich_stops_reference.sql` and `02_monthly_zurich_arrivals.sql` to create the Zürich stops reference table and the filtered monthly dataset.
4. **Generate the analytical results:** Execute the remaining SQL queries to calculate punctuality metrics across dates, hours, stops, transport modes, and individual lines.
5. **Visualize the results:** Export the analytical query results and import them into Tableau Public to recreate the dashboards.

The SQL files contain references to the original Google BigQuery project and dataset. These references must be adjusted when running the queries in a different environment.

The repository documents the SQL transformations and analyses, while the initial import and combination of the source files must be performed separately.

---

## Dashboards

The results of the analysis are presented through two interactive dashboards developed in Tableau Public.

### 1. Punctuality Overview

This dashboard provides an overview of public transport punctuality in Zürich during September 2026.

It includes:

- Monthly punctuality KPIs and arrival statistics.
- Daily punctuality trends throughout the month.
- A heatmap highlighting punctuality patterns by day of the week and hour.

**[View Punctuality Overview on Tableau Public](https://public.tableau.com/app/profile/tomas.iglesias.campa.a/viz/ZrichPublicTransportPunctualitySeptember2026/Dashboard1)**

![Punctuality Overview](images/punctuality_overview.png)

### 2. Transport Performance & Geographic Analysis

This dashboard explores punctuality differences across transport modes, individual lines, and geographic locations.

It includes:

- An interactive map showing punctuality at individual public transport stops.
- A comparison of punctuality across buses, trams, and trains.
- A line-level analysis with interactive transport type filters.

**[View Transport Performance Dashboard on Tableau Public](https://public.tableau.com/app/profile/tomas.iglesias.campa.a/viz/ZrichPublicTransportPunctualitySeptember2026/Dashboard2)**

![Transport Performance](images/transport_performance.png)

---

## Key Findings

### 1. Buses Show the Lowest Punctuality

Clear differences in punctuality were observed across transport modes:

- **Train:** 95.31%
- **Tram:** 93.44%
- **Bus:** 85.64%

Buses recorded the lowest punctuality, performing **7.80 percentage points below trams** and **9.67 percentage points below trains**.

One possible explanation is that buses are more exposed to external factors, such as road traffic, congestion, and intersections, compared with rail-based transport.

### 2. Punctuality Declines During Peak Hours

The hourly analysis revealed recurring declines in punctuality during weekday peak hours, particularly around **08:00–09:00** and **15:00–17:00**.

Lower punctuality was also observed during Friday and Saturday nights.

These patterns may be associated with increased passenger demand and traffic congestion during busy periods, potentially affecting service reliability.

Daily punctuality fluctuated between approximately **85% and 95%**, with several below-average days concentrated towards the end of September.

### 3. Strong Rail and Tram Performance

The **S4 and S10 railway lines**, operated by SZU, stood out for their exceptionally high punctuality and substantial numbers of recorded arrivals.

In contrast, several international railway services stopping in Zürich showed comparatively lower punctuality. A possible explanation is that longer routes increase exposure to operational disruptions and accumulated delays.

Tram services demonstrated particularly consistent performance, with **all analyzed tram lines achieving punctuality rates above 90%**.

### 4. Considerable Variability Across Bus Lines

Bus lines displayed substantially greater variability than tram lines, with punctuality rates ranging from approximately **50% to 100%**.

Night bus services frequently appeared among the least punctual lines. However, these services generally had fewer recorded arrivals, making their individual percentages more sensitive to variations.

The **B91 and B32** lines also stood out for their relatively low punctuality despite substantial arrival volumes.

### 5. Geographic Differences and the Witikon Area

The geographic analysis revealed noticeable differences in punctuality across Zürich's public transport network.

Several areas farther from the city center showed concentrations of stops with lower punctuality.

A particularly notable pattern was observed in **Witikon**, where a considerable number of stops recorded punctuality substantially below the citywide average of **89.47%**.

This concentration highlights a geographic disparity in service reliability within the analyzed network.

---

## Limitations

While this analysis provides valuable insights into public transport punctuality in Zürich, its findings are based on a single month of operational data and are limited to stops within the municipality of Zürich.

The analysis identifies clear differences and recurring patterns across transport modes, lines, locations, and time periods. However, additional data and further analysis would be necessary to confirm the proposed hypotheses and determine the underlying causes of these variations.

Incorporating information such as traffic conditions, passenger demand, service disruptions, and a longer observation period could provide a more comprehensive understanding of the factors influencing punctuality.
