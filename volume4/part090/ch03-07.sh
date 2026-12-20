# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 90 — Chapter 3: VM 230 Settings and Connection Checks
# Section: 3.4 Sending One Test Email
# Run on: VM 230
# Script 7 of chapter 3 in this part

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import shlex
import smtplib
import ssl
from email.message import EmailMessage

env = {}
with open("/etc/ai-defense-manager/smtp.env") as f:
    for line in f:
        line = line.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        key, value = line.split("=", 1)
        parsed = shlex.split(value)
        env[key] = parsed[0] if parsed else ""

msg = EmailMessage()
msg["From"] = env["AIDM_SMTP_FROM"]
msg["To"] = env["AIDM_SMTP_TO"]
msg["Subject"] = "[AI Defense Manager] SMTP send test"
msg.set_content(
    "This is an SMTP send test from AI Defense Manager.\n\n"
    "Its purpose is to check TLS certificate verification, SMTP AUTH and the delivery path to Gmail.\n"
    "This mail is a test send, not a failure notification.\n"
)

smtp = smtplib.SMTP(timeout=int(env["AIDM_SMTP_TIMEOUT_SECONDS"]))
try:
    code, _ = smtp.connect(
        env["AIDM_SMTP_HOST"],
        int(env["AIDM_SMTP_PORT"])
    )
    if code != 220:
        raise RuntimeError("SMTP greeting rejected")

    smtp._host = "smtp-relay.easywrider.com"
    code, _ = smtp.ehlo()
    if code != 250:
        raise RuntimeError("EHLO rejected")

    code, _ = smtp.starttls(context=ssl.create_default_context())
    if code != 220:
        raise RuntimeError("STARTTLS rejected")

    code, _ = smtp.ehlo()
    if code != 250:
        raise RuntimeError("EHLO after TLS rejected")

    smtp.login(
        env["AIDM_SMTP_USERNAME"],
        env["AIDM_SMTP_PASSWORD"]
    )

    refused = smtp.send_message(msg)
    if refused:
        print("SMTP_SEND=PARTIALLY_REFUSED")
        print("REFUSED_RECIPIENT_COUNT=", len(refused))
    else:
        print("SMTP_SEND=ACCEPTED")
        print("RECIPIENT=test@gmail.com")
finally:
    try:
        smtp.quit()
    except Exception:
        smtp.close()
PY
