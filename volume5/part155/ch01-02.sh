# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 155 — Chapter 1: Creating the State DB
# Section: 1.2 Creating the DB
# Run on: LXC401
# Script 2 of chapter 1 in this part

umask 077; python3 -c 'import sqlite3; p="/var/lib/firewall-executor/state.db"; c=sqlite3.connect(p); c.execute("PRAGMA journal_mode=DELETE"); c.execute("PRAGMA synchronous=FULL"); c.execute("PRAGMA foreign_keys=ON"); c.executescript("""CREATE TABLE operations (operation_id TEXT PRIMARY KEY, ip TEXT NOT NULL, created_at INTEGER NOT NULL, expires_at INTEGER NOT NULL, status TEXT NOT NULL CHECK(status IN ("authorized","active","expired","failed","recovery_required","revoked")), approval_id TEXT NOT NULL, audit_id TEXT NOT NULL, request_digest TEXT NOT NULL UNIQUE, authorization_jti TEXT NOT NULL UNIQUE, CHECK(expires_at > created_at)); CREATE TABLE audit_events (event_id INTEGER PRIMARY KEY AUTOINCREMENT, operation_id TEXT NOT NULL REFERENCES operations(operation_id), event_type TEXT NOT NULL, event_at INTEGER NOT NULL, actor TEXT NOT NULL, details_json TEXT NOT NULL CHECK(json_valid(details_json))); CREATE TABLE metadata (key TEXT PRIMARY KEY, value TEXT NOT NULL); INSERT INTO metadata(key,value) VALUES ("schema_version","1"); PRAGMA user_version=1;"""); c.close()'
