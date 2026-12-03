USE WAREHOUSE AIRLINE_WH;
USE DATABASE AIRLINE_DB;

-- 1. Create target table in PROCESSED and seed with Batch 1
CREATE OR REPLACE TABLE PROCESSED.FLIGHTS_CLEAN LIKE RAW.FLIGHTS_RAW;
INSERT INTO PROCESSED.FLIGHTS_CLEAN SELECT * FROM RAW.FLIGHTS_RAW;

-- 2. Create Stream on RAW.FLIGHTS_RAW
CREATE OR REPLACE STREAM RAW.FLIGHTS_STREAM ON TABLE RAW.FLIGHTS_RAW;

-- 3. Create Task to merge new records when Stream has data
CREATE OR REPLACE TASK PROCESSED.MERGE_FLIGHTS_TASK
  WAREHOUSE = AIRLINE_WH
  SCHEDULE = '5 MINUTE'
  WHEN SYSTEM$STREAM_HAS_DATA('RAW.FLIGHTS_STREAM')
AS
MERGE INTO PROCESSED.FLIGHTS_CLEAN AS target
USING RAW.FLIGHTS_STREAM AS source
ON target.flight_id = source.flight_id
WHEN MATCHED THEN UPDATE SET
  target.status = source.status,
  target.actual_departure = source.actual_departure,
  target.actual_arrival = source.actual_arrival
WHEN NOT MATCHED THEN INSERT (
  flight_id, flight_no, scheduled_departure, scheduled_arrival,
  departure_airport, arrival_airport, status, aircraft_code,
  actual_departure, actual_arrival
) VALUES (
  source.flight_id, source.flight_no, source.scheduled_departure, source.scheduled_arrival,
  source.departure_airport, source.arrival_airport, source.status, source.aircraft_code,
  source.actual_departure, source.actual_arrival
);

-- 4. Activate the Task
ALTER TASK PROCESSED.MERGE_FLIGHTS_TASK RESUME;

COPY INTO RAW.FLIGHTS_RAW FROM @AIRLINE_RAW_STAGE/flights_batch2.csv ON_ERROR = 'CONTINUE';

-- Confirm Stream detected the new Batch 2 rows
SELECT SYSTEM$STREAM_HAS_DATA('RAW.FLIGHTS_STREAM') AS stream_has_data;
select * from FLIGHTS_STREAM;
-- Trigger the Task immediately instead of waiting 5 minutes
EXECUTE TASK PROCESSED.MERGE_FLIGHTS_TASK;

SELECT 'RAW.FLIGHTS_RAW' AS table_name, COUNT(*) AS row_cnt FROM RAW.FLIGHTS_RAW
UNION ALL
SELECT 'PROCESSED.FLIGHTS_CLEAN', COUNT(*) FROM PROCESSED.FLIGHTS_CLEAN;

-- Confirm Stream was consumed
SELECT SYSTEM$STREAM_HAS_DATA('RAW.FLIGHTS_STREAM') AS stream_has_data;

-- Suspend Task to save credits
ALTER TASK PROCESSED.MERGE_FLIGHTS_TASK SUSPEND;