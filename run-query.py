import os
import sys
from dotenv import load_dotenv
import psycopg2

# Load environment variables from .env at the root
load_dotenv()  # looks for a .env file in current working directory

# Get the Postgres connection string
conn_str = os.getenv("POSTGRES")
if not conn_str:
    raise ValueError("POSTGRES connection string not found in .env")

# Get SQL file path from the first command-line argument
if len(sys.argv) < 2:
    raise ValueError("Please provide the SQL file path as the first argument")

sql_file_path = sys.argv[1]

# Read the SQL file into a string
with open(sql_file_path, "r", encoding="utf-8") as f:
    sql = f.read()

# Connect to the database using the connection string
conn = psycopg2.connect(conn_str)
cur = conn.cursor()

params = {
    "./appointment-scheduling/queries/demo.sql": {
        "x": 20
    },

    "./appointment-scheduling/queries/get_available.sql": {
        "time_possib_start": '08:00:00',
        "time_possib_end": '20:00:00',
        "time_interval": '00:15:00',
        "appt_date:": "2026-02-20",

        "find_salesperson_from_appt": False,
        "salesperson_id": 1,
        "appt_id": None,

        "include_appt_time_as_available": False,
        "appt_id_whose_time_make_available": None,

        "min_appt_duration": None
    }
}


# ["durata_appt_min", $durata_appt_min, PDO::PARAM_INT]

try:
    cur.execute(sql, params[sys.argv[1]])
except Exception as err:
    print(err)

# Fetch results
rows = cur.fetchall()
for row in rows:
    print(row)

# Clean up
cur.close()
conn.close()
