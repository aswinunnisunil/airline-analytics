{{ config(materialized='table') }}

SELECT
  f.flight_id,
  f.flight_no,
  DATE(f.scheduled_departure) AS flight_date,
  f.departure_airport,
  dep.city_en AS departure_city,
  f.arrival_airport,
  arr.city_en AS arrival_city,
  f.departure_airport || ' - ' || f.arrival_airport AS route,
  f.status,
  f.aircraft_code,
  ac.aircraft_model_en,
  ac.aircraft_range_km,
  f.departure_delay_mins,
  CASE
    WHEN f.departure_delay_mins IS NULL THEN 'Not Departed'
    WHEN f.departure_delay_mins <= 15 THEN 'On-Time'
    ELSE 'Delayed'
  END AS otp_status,
  COALESCE(t.total_tickets_sold, 0) AS total_tickets_sold,
  COALESCE(t.total_revenue, 0) AS total_revenue
FROM {{ ref('stg_flights') }} f
LEFT JOIN {{ ref('stg_airports') }} dep ON f.departure_airport = dep.airport_code
LEFT JOIN {{ ref('stg_airports') }} arr ON f.arrival_airport = arr.airport_code
LEFT JOIN {{ ref('stg_aircrafts') }} ac ON f.aircraft_code = ac.aircraft_code
LEFT JOIN {{ ref('stg_ticket_flights') }} t ON f.flight_id = t.flight_id
