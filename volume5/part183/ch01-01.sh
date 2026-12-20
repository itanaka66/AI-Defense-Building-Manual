# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 183 — Chapter 1: The State DB and the Key File
# Run on: LXC401
# Script 1 of chapter 1 in this part

python3 -c '
import os, sqlite3, stat
db = "/var/lib/firewall-executor/state.db"
key = "/etc/firewall-executor/authorization-ed25519.pub"
for path in (key, db):
    s = os.stat(path)
    print("{}: mode={} uid={} gid={} size={}".format(path, stat.filemode(s.st_mode), s.st_uid, s.st_gid, s.st_size))
conn = sqlite3.connect("file:" + db + "?mode=ro", uri=True)
try:
    for table in ("operations", "audit_events"):
        row = conn.execute("SELECT sql FROM sqlite_master WHERE type=? AND name=?", ("table", table)).fetchone()
        print("\n[{}]".format(table))
        print(row[0] if row else "NOT FOUND")
        if row:
            for index in conn.execute("PRAGMA index_list(" + table + ")"):
                print("INDEX", index)
finally:
    conn.close()
'
