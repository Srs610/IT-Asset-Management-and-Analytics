"""Load the CSVs into SQLite and run every KPI query (quick end-to-end check).
Run: python scripts/test_sql.py"""
import sqlite3, csv, os
base = os.path.join(os.path.dirname(__file__), "..")
con = sqlite3.connect(":memory:")
con.executescript(open(f"{base}/sql/01_schema.sql").read())
for t in ["locations", "service_requests", "inventory_snapshots", "assets"]:
    with open(f"{base}/data/{t}.csv") as f:
        r = csv.reader(f); h = next(r)
        rows = [[None if v == "" else v for v in row] for row in r]
        con.executemany(f"INSERT INTO {t} ({','.join(h)}) VALUES ({','.join('?'*len(h))})", rows)
sql = open(f"{base}/sql/02_kpi_queries.sql").read()
for i, q in enumerate([s for s in sql.split(";") if "SELECT" in s], 1):
    cur = con.execute(q)
    print(f"--- query {i}: {[d[0] for d in cur.description]}")
    for row in cur.fetchall()[:6]: print(row)
