import sqlite3
import csv

conn = sqlite3.connect("data/travel.sqlite")
cursor = conn.cursor()

cursor.execute("SELECT * FROM ticket_flights")
headers = [desc[0] for desc in cursor.description]

with open("data/ticket_flights.csv", "w", newline="", encoding="utf-8") as f:
    writer = csv.writer(f)
    writer.writerow(headers)
    total = 0
    while True:
        rows = cursor.fetchmany(50000)
        if not rows:
            break
        writer.writerows(rows)
        total += len(rows)

conn.close()
print(f"Exported ticket_flights.csv ({total} rows)")