# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 6: Creating the PVE Dashboard
# Section: 6.1 Checking the Data Source UID
# Run on: LXC 105 lxc-grafana (root)
# Script 1 of chapter 6 in this part

python3 - <<'PY'
import sqlite3

con = sqlite3.connect(
    "file:/var/lib/grafana/grafana.db?mode=ro", uri=True
)

try:
    columns = {
        row[1] for row in
        con.execute("PRAGMA table_info(data_source)").fetchall()
    }

    fields = [
        name for name in
        ("id", "uid", "name", "type", "url", "is_default")
        if name in columns
    ]

    sql = (
        "SELECT " + ", ".join(fields) +
        " FROM data_source WHERE name = ?"
    )

    row = con.execute(sql, ("VictoriaMetrics",)).fetchone()

    print("=== VICTORIAMETRICS DATASOURCE ===")
    if row:
        print(dict(zip(fields, row)))
    else:
        print("Datasource not found")
finally:
    con.close()
PY
