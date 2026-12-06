/opt/ai-defense-manager/venv/bin/python - <<'PY'
import smtplib
import ssl

host = "192.168.0.155"
tls_name = "smtp-relay.easywrider.com"
port = 587

context = ssl.create_default_context()

with smtplib.SMTP(host, port, timeout=15) as client:
    client.ehlo()
    if not client.has_extn("starttls"):
        raise RuntimeError("STARTTLS_NOT_SUPPORTED")

    client._host = tls_name
    client.starttls(context=context)
    client.ehlo()

    print("TCP_CONNECTION=OK")
    print("STARTTLS=OK")
    print("CERTIFICATE_VERIFICATION=OK")
    print("TLS_VERSION=" + str(client.sock.version()))
    print("SMTP_AUTH_AVAILABLE=" + str(client.has_extn("auth")))
    client.quit()
PY
