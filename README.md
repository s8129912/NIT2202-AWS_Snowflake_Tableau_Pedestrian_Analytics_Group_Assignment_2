**Sydney Pedestrian Traffic Cloud Data Pipeline & Executive Dashboard**

An end-to-end cloud data engineering and business intelligence pipeline analyzing 5,453 multi-year urban pedestrian survey records (2013–2026) across Sydney street corridors (79M+ total pedestrian movements).
🔗 View Interactive Dashboard on Tableau Public

Architecture

1. Cloud Storage (AWS S3): Ingested raw open-data survey logs (Walking_count_surveys.csv) into an Amazon S3 bucket.
2. Data Warehousing (Snowflake): Configured a custom CSV file format and external S3 stage to load records into Snowflake via COPY INTO.
3. SQL Transformation & Analytics: Built analytical queries using filtering, GROUP BY aggregations, and ROW_NUMBER() window functions to clean header anomalies, sequence survey logs, and rank high-traffic corridors.
4. Business Intelligence (Tableau): Built an interactive executive dashboard featuring location rankings, multi-year traffic trends (including 2020 lockdown drops and post-pandemic recovery), and weekday vs. weekend volume distribution.

Dashboard Preview


Repository Files

• Snowflake - Database Setup.sql — Database, schema, file format, external S3 stage, COPY INTO ingestion, and analytical SQL queries.
