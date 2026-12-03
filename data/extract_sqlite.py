import sqlite3
import pandas as pd

# Connect to the SQLite database
conn = sqlite3.connect("data/travel.sqlite")

# Tables needed for the Snowflake + dbt pipeline
tables = ["flights", "airports_data", "aircrafts_data", "ticket_flights"]

for table in tables:
    df = pd.read_sql_query(f"SELECT * FROM {table}", conn)
    
    if table == "flights":
        # Split flights into 80% Batch 1 and 20% Batch 2 for CDC testing
        split_idx = int(len(df) * 0.8)
        df.iloc[:split_idx].to_csv("data/flights_batch1.csv", index=False)
        df.iloc[split_idx:].to_csv("data/flights_batch2.csv", index=False)
        print(f"Exported flights_batch1.csv ({split_idx} rows) and flights_batch2.csv ({len(df) - split_idx} rows)")
    else:
        df.to_csv(f"data/{table}.csv", index=False)
        print(f"Exported {table}.csv ({len(df)} rows)")

conn.close()