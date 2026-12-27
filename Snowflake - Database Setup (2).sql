CREATE DATABASE nit2202_project_db;
USE DATABASE nit2202_project_db;

CREATE SCHEMA project_schema;
USE SCHEMA project_schema;

CREATE OR REPLACE TABLE raw_project_data (
    transaction_id INT,
    customer_name VARCHAR(100),
    sale_amount FLOAT,
    order_date DATE
);

CREATE OR REPLACE FILE FORMAT my_csv_format
  TYPE = 'CSV'
  FIELD_DELIMITER = ','
  SKIP_HEADER = 1
  FIELD_OPTIONALLY_ENCLOSED_BY = '"';

COPY INTO raw_project_data
FROM 's3://nit2202-project1-vaishnavibhoga/Walking_count_surveys.csv'
CREDENTIALS = (AWS_KEY_ID = 'YOUR_ACCESS_KEY' AWS_SECRET_KEY = 'YOUR_SECRET_KEY')
FILE_FORMAT = (FORMAT_NAME = my_csv_format);

CREATE OR REPLACE FILE FORMAT my_csv_format
  TYPE = 'CSV'
  FIELD_DELIMITER = ','
  SKIP_HEADER = 1
  FIELD_OPTIONALLY_ENCLOSED_BY = '"';

  CREATE OR REPLACE STAGE my_public_s3_stage
  URL = 's3://nit2202-project1-vaishnavibhoga/'
  FILE_FORMAT = my_csv_format;

COPY INTO raw_project_data
FROM @my_public_s3_stage
FILES = ('Walking_count_surveys.csv');

-- 1. Delete the incorrect 4-column table
DROP TABLE raw_project_data;

-- 2. Create the correct 27-column staging table
CREATE OR REPLACE TABLE raw_project_data (
    col1 VARCHAR, col2 VARCHAR, col3 VARCHAR, col4 VARCHAR, col5 VARCHAR,
    col6 VARCHAR, col7 VARCHAR, col8 VARCHAR, col9 VARCHAR, col10 VARCHAR,
    col11 VARCHAR, col12 VARCHAR, col13 VARCHAR, col14 VARCHAR, col15 VARCHAR,
    col16 VARCHAR, col17 VARCHAR, col18 VARCHAR, col19 VARCHAR, col20 VARCHAR,
    col21 VARCHAR, col22 VARCHAR, col23 VARCHAR, col24 VARCHAR, col25 VARCHAR,
    col26 VARCHAR, col27 VARCHAR
);
-- 3. Run the load command again
COPY INTO raw_project_data
FROM @my_public_s3_stage
FILES = ('Walking_count_surveys.csv');

SELECT col1, col2, col3, col4, col5 FROM raw_project_data LIMIT 5;

SELECT col1 AS location, col3 AS pedestrian_count
FROM raw_project_data
WHERE TRY_TO_NUMBER(col3) > 100
ORDER BY TRY_TO_NUMBER(col3) DESC;

SELECT col1 AS location, 
       SUM(TRY_TO_NUMBER(col3)) AS total_walking_traffic,
       AVG(TRY_TO_NUMBER(col3)) AS average_traffic
FROM raw_project_data
GROUP BY col1
HAVING total_walking_traffic IS NOT NULL;

SELECT col1 AS location, col2 AS survey_date, col3 AS pedestrian_count,
       RANK() OVER (PARTITION BY col1 ORDER BY TRY_TO_NUMBER(col3) DESC) as traffic_rank
FROM raw_project_data;

SELECT col1, col2, col3, col4, col5 FROM raw_project_data LIMIT 10;

SELECT col1 AS location, col3 AS traffic_count
FROM raw_project_data
WHERE col1 IS NOT NULL 
  AND col3 NOT LIKE '%Count%'   -- Skips the text header row if it exists
ORDER BY col1 ASC;

SELECT col1 AS location, 
       COUNT(col2) AS total_surveys_conducted
FROM raw_project_data
WHERE col1 IS NOT NULL
GROUP BY col1
ORDER BY total_surveys_conducted DESC;

SELECT DISTINCT 
    col1 AS location_id, 
    col2 AS street_name
FROM raw_project_data
WHERE col1 IS NOT NULL 
  AND col1 NOT LIKE '%Location%' -- Skips the header row
ORDER BY TRY_TO_NUMBER(col1) ASC;

SELECT 
    col2 AS street_name, 
    COUNT(col4) AS total_surveys_recorded
FROM raw_project_data
WHERE col2 IS NOT NULL 
  AND col2 NOT LIKE '%Street%' -- Skips header text
GROUP BY col2
ORDER BY total_surveys_recorded DESC;

SELECT 
    col1 AS location_id, 
    col2 AS street_name, 
    col3 AS survey_date,
    ROW_NUMBER() OVER (PARTITION BY col2 ORDER BY col3 ASC) AS log_sequence_number
FROM raw_project_data
WHERE col2 IS NOT NULL 
  AND col2 NOT LIKE '%Street%';

SELECT 
    col4 AS street_name, 
    COUNT(*) AS total_surveys_recorded
FROM raw_project_data
WHERE col4 IS NOT NULL 
  AND col4 NOT LIKE '%Street%'
  AND TRY_TO_NUMBER(col4) IS NULL
GROUP BY col4
ORDER BY total_surveys_recorded DESC;

SELECT 
    col1 AS location_id, 
    col4 AS street_name,
    col5 AS survey_period,
    ROW_NUMBER() OVER (PARTITION BY col4 ORDER BY col5 ASC) AS log_sequence_number
FROM raw_project_data
WHERE col4 IS NOT NULL 
  AND col4 NOT LIKE '%Street%'
  AND TRY_TO_NUMBER(col4) IS NULL;
