# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 90 — Chapter 3: VM 230 Settings and Connection Checks
# Section: 3.3 An Authenticated Connection
# Run on: VM 230
# Script 6 of chapter 3 in this part

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import shlex
import smtplib
import ssl

env = {}
with open("/etc/ai-defense-manager/smtp.env") as f:
    for line in f:
        line = line.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        key, value = line.split("=", 1)
        parsed = shlex.split(value)
        env[key] = parsed[0] if parsed else ""

ip = env["AIDM_SMTP_HOST"]
port = int(env["AIDM_SMTP_PORT"])
hostname = "smtp-relay.easywrider.com"

smtp = smtplib.SMTP(timeout=10)
try:
    code, _ = smtp.connect(ip, port)
    print(f"TCP_CONNECT={'OK' if code == 220 else 'UNEXPECTED'}")

    smtp._host = hostname
    code, _ = smtp.ehlo()
    print(f"EHLO={'OK' if code == 250 else 'FAILED'}")

    code, _ = smtp.starttls(
        context=ssl.create_default_context()
    )
    print(f"STARTTLS={'OK' if code == 220 else 'FAILED'}")

    code, _ = smtp.ehlo()
    print(f"EHLO_AFTER_TLS={'OK' if code == 250 else 'FAILED'}")

    smtp.login(
        env["AIDM_SMTP_USERNAME"],
        env["AIDM_SMTP_PASSWORD"]
    )
    print("SMTP_AUTH=SUCCESS")
except Exception as exc:
    print(f"SMTP_TEST=FAILED ({type(exc).__name__})")
finally:
    try:
        smtp.quit()
    except Exception:
        smtp.close()
PY
