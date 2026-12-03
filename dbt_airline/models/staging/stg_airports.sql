SELECT
  airport_code,
  TRY_PARSE_JSON(airport_name):en::STRING AS airport_name_en,
  TRY_PARSE_JSON(city):en::STRING AS city_en,
  timezone
FROM {{ source('airline_raw', 'airports_raw') }}
