echo "===== PYTHON VERSION ====="
python3 --version

echo
echo "===== POSTGRESQL PYTHON DRIVERS ====="
python3 - <<'PY'
for name in ("psycopg", "psycopg2"):
    try:
        mod = __import__(name)
        print(name, "INSTALLED", getattr(mod, "__version__", "version unknown"))
    except ImportError:
        print(name, "NOT INSTALLED")
PY

echo
echo "===== APT PACKAGE CANDIDATES ====="
apt-cache policy python3-psycopg python3-psycopg2
