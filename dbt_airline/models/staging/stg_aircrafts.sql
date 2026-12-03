SELECT
  aircraft_code,
  TRY_PARSE_JSON(model):en::STRING AS aircraft_model_en,
  range AS aircraft_range_km
FROM {{ source('airline_raw', 'aircrafts_raw') }}
