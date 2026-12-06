# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check whether HttpUrl accepts both HTTP and HTTPS
# Changes: none

/opt/ai-defense-manager/venv/bin/python -c 'from pydantic import HttpUrl, TypeAdapter; adapter = TypeAdapter(HttpUrl); values = ["http://192.0.2.1:8765/", "https://192.0.2.1:8765/"]; [(print(value, "=>", adapter.validate_python(value).scheme)) for value in values]'
