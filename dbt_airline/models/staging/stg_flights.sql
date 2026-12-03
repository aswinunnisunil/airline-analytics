SELECT
  flight_id,
  flight_no,
  scheduled_departure,
  scheduled_arrival,
  departure_airport,
  arrival_airport,
  status,
  aircraft_code,
  actual_departure,
  actual_arrival,
  DATEDIFF('minute', scheduled_departure, actual_departure) AS departure_delay_mins
FROM {{ source('airline_processed', 'flights_clean') }}
