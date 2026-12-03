SELECT
  flight_id,
  COUNT(ticket_no) AS total_tickets_sold,
  SUM(amount) AS total_revenue
FROM {{ source('airline_raw', 'ticket_flights_raw') }}
GROUP BY flight_id
