---
title: "AI自律型サイバー防御システム 構築マニュアル 第4巻"
subtitle: "第91部　障害の検知と Outbox を本番でつなぐ"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第4巻の第91部です。第90部で、メールを送る部品と通知のワーカーを作り、テストのメールを届けました。ここでは次のことを行います。

1. 送る部品で、つなぐ先の IP アドレスと、証明書で確かめるホスト名を分ける
2. 一時的な DB で、通知の登録から送った印までと、やり直し・Dead Letter（送れなかった通知の置き場）を確かめる
3. 見張りの CLI に `--enqueue-notifications` を足す
4. 本番の DB に Outbox の表を作り、5分ごとの見張りから Outbox に登録するようにする

SMTP は、この部でもまだ無効（`AIDM_SMTP_ENABLED=false`）のままです。通知のワーカーも、まだ動かしません。

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）

# 第1章　今の作りを確かめる

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== OUTBOX SCHEMA / INITIALIZATION ====="
grep -nE '^(SCHEMA|def |class )|CREATE TABLE|CREATE INDEX|initialize|executescript' \
  app/services/notification_outbox.py

echo
echo "===== DEPENDENCY HISTORY INTEGRATION ====="
grep -nE 'def record_dependency_check|enqueue_notifications|enqueue_dependency_transition|commit|rollback' \
  app/services/dependency_history.py

echo
echo "===== DEPENDENCY MONITOR CALL SITES ====="
grep -RInE 'record_dependency_check|enqueue_notifications' \
  app/services app/cli --include='*.py' | head -35

echo
echo "===== WORKER ENTRY POINT ====="
grep -nE '^def |^class |smtp_enabled|claim_due_notifications|send_notification|mark_notification' \
  app/services/notification_worker.py app/cli/notification_worker.py

echo
echo "===== DATABASE INITIALIZATION REFERENCES ====="
grep -RInE 'notification_outbox|initialize_database|initialize.*schema' \
  app --include='*.py' | head -35
```

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== DEPENDENCY MONITOR CLI ====="
sed -n '1,180p' app/cli/dependency_monitor.py

echo
echo "===== DEPENDENCY HISTORY TRANSACTION ====="
sed -n '55,190p' app/services/dependency_history.py

echo
echo "===== NOTIFICATION WORKER ====="
sed -n '1,150p' app/services/notification_worker.py

echo
echo "===== WORKER CLI ====="
sed -n '1,140p' app/cli/notification_worker.py

echo
echo "===== DATABASE PATH CONFIG ====="
grep -nE 'db_path|DATABASE|SQLITE|data/' app/core/config.py | head -35

echo
echo "===== ACTIVE DEPENDENCY MONITOR TIMER ====="
systemctl list-timers --all --no-pager | grep -i dependency || true
```

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== DEPENDENCY CLI TESTS ====="
grep -RInE 'run_monitor_with_history|dependency_monitor|enqueue_notifications' tests \
  --include='test_*.py' | head -60

echo
echo "===== OUTBOX INTEGRATION TESTS ====="
sed -n '1,260p' tests/test_notification_outbox_integration.py

echo
echo "===== DEPENDENCY MONITOR CLI TEST FILES ====="
find tests -maxdepth 2 -type f -iname '*dependency*' -o -iname '*notification*' \
  | sort | head -50

echo
echo "===== HISTORY SCHEMA INITIALIZATION ====="
sed -n '1,65p' app/services/dependency_history.py
```

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== ACTIVE MONITOR SERVICE ====="
systemctl cat ai-defense-dependency-monitor.service

echo
echo "===== ACTIVE MONITOR TIMER ====="
systemctl cat ai-defense-dependency-monitor.timer

echo
echo "===== CLI TESTS ====="
sed -n '1,150p' tests/test_dependency_monitor_cli.py

echo
echo "===== HISTORY INTEGRATION TESTS ====="
sed -n '1,150p' tests/test_dependency_monitor_history_integration.py

echo
echo "===== CURRENT PRODUCTION DB METADATA ====="
stat -c 'size=%s bytes mode=%a owner=%U:%G' data/ai-defense.db
```

Outbox の表には専用の初期化の関数があり、見張りの履歴からの登録は `enqueue_notifications=False` が既定でした。今の見張りの CLI は `record_dependency_check()` を呼んでいますが、Outbox への登録の指定を渡していないので、5分ごとの見張りは履歴を記録するだけで、通知のイベントは作りません。通知のイベントは `up → down` と `down → up` のときだけ作られ、障害の判定は既定で続けて2回です。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== SMTP NOTIFICATION IMPLEMENTATION ====="
sed -n '1,240p' app/services/smtp_notification.py

echo
echo "===== SMTP CONFIGURATION ====="
grep -n -A18 -B4 'smtp_enabled' app/core/config.py

echo
echo "===== SMTP TESTS ====="
sed -n '1,260p' tests/test_smtp_notification.py

echo
echo "===== SYSTEMD HISTORY DROP-IN ====="
for f in /etc/systemd/system/ai-defense-dependency-monitor.service.d/*.conf; do
  [ -f "$f" ] || continue
  echo "--- $f"
  sed -n '1,100p' "$f"
done
```

# 第2章　つなぐ先と証明書の名前を分ける

## 2.1　送る部品

今の `send_notification()` は `smtplib.SMTP(host, port)` につなぐ先の IP アドレスを渡し、その IP アドレスを TLS の証明書で確かめる名前にも使います。しかし Postfix の証明書は `smtp-relay.easywrider.com` のものです。つなぐ先の IP アドレスと、証明書で確かめる名前を分けます。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

set -e

BACKUP="/root/aidm-smtp-tls-fix-$(date +%Y%m%d-%H%M%S)"
mkdir -m 700 "$BACKUP"
cp -a app/services/smtp_notification.py "$BACKUP/"
cp -a tests/test_smtp_notification.py "$BACKUP/"

echo "BACKUP=$BACKUP"

cat > app/services/smtp_notification.py <<'PY'
"""SMTP notification delivery with mandatory STARTTLS verification."""

import json
import smtplib
import ssl
from email.message import EmailMessage
from typing import Mapping


def build_message(
    event: Mapping,
    sender: str,
    recipient: str,
) -> EmailMessage:
    dependency = str(event["dependency"])
    current = str(event["current_status"])
    occurred_at = str(event["occurred_at"])

    if current not in {"up", "down"}:
        raise ValueError("Invalid notification status")
    if dependency not in {"database", "ollama", "wazuh_relay"}:
        raise ValueError("Invalid dependency")

    label = "障害発生" if current == "down" else "復旧"
    message = EmailMessage()
    message["From"] = sender
    message["To"] = recipient
    message["Subject"] = f"[AI Defense Manager] {label}: {dependency}"
    message.set_content(
        "\n".join([
            "AI Defense Manager dependency notification",
            "",
            f"Dependency: {dependency}",
            f"Previous status: {event['previous_status']}",
            f"Current status: {current}",
            f"Occurred at: {occurred_at}",
            "",
            "This message was generated automatically.",
        ])
    )
    return message


def send_notification(
    event: Mapping,
    *,
    host: str,
    port: int,
    sender: str,
    recipient: str,
    username: str | None = None,
    password: str | None = None,
    timeout: int = 15,
    tls_server_name: str | None = None,
) -> None:
    if not host or not sender or not recipient:
        raise ValueError("SMTP host, sender and recipient are required")
    if bool(username) != bool(password):
        raise ValueError("SMTP username and password must be configured together")

    message = build_message(event, sender, recipient)
    context = ssl.create_default_context()

    with smtplib.SMTP(host, port, timeout=timeout) as client:
        client.ehlo()
        if not client.has_extn("starttls"):
            raise smtplib.SMTPNotSupportedError("STARTTLS is required")

        # Keep the TCP destination independent from the TLS certificate name.
        # smtplib uses _host for SNI and certificate hostname verification.
        if tls_server_name:
            client._host = tls_server_name

        client.starttls(context=context)
        client.ehlo()
        if username:
            client.login(username, password)
        client.send_message(message)
PY

cat > tests/test_smtp_notification.py <<'PY'
import smtplib
import unittest
from unittest.mock import MagicMock, patch

from app.services.smtp_notification import (
    build_message,
    send_notification,
)


EVENT = {
    "dependency": "ollama",
    "previous_status": "up",
    "current_status": "down",
    "occurred_at": "2026-11-27T12:00:00+00:00",
}


class TestSMTPNotification(unittest.TestCase):
    def test_message_contains_incident_details(self):
        msg = build_message(EVENT, "aidm@example.test", "ops@example.test")
        self.assertEqual(msg["From"], "aidm@example.test")
        self.assertEqual(msg["To"], "ops@example.test")
        self.assertIn("障害発生", msg["Subject"])
        self.assertIn("ollama", msg.get_content())
        self.assertIn("2026-11-27", msg.get_content())

    @patch("app.services.smtp_notification.smtplib.SMTP")
    @patch("app.services.smtp_notification.ssl.create_default_context")
    def test_starttls_and_send(self, mock_context, mock_smtp):
        client = MagicMock()
        client.has_extn.return_value = True
        smtp_context = mock_smtp.return_value.__enter__.return_value
        smtp_context.has_extn.return_value = True

        send_notification(
            EVENT,
            host="smtp.example.test",
            port=587,
            sender="aidm@example.test",
            recipient="ops@example.test",
        )

        smtp_context.starttls.assert_called_once_with(
            context=mock_context.return_value
        )
        smtp_context.send_message.assert_called_once()
        smtp_context.login.assert_not_called()

    @patch("app.services.smtp_notification.smtplib.SMTP")
    def test_tls_server_name_is_set_before_starttls(self, mock_smtp):
        client = mock_smtp.return_value.__enter__.return_value
        client.has_extn.return_value = True

        def check_tls_name(context):
            self.assertEqual(client._host, "smtp-relay.example.test")

        client.starttls.side_effect = check_tls_name

        send_notification(
            EVENT,
            host="192.0.2.10",
            port=587,
            sender="aidm@example.test",
            recipient="ops@example.test",
            tls_server_name="smtp-relay.example.test",
        )

        client.starttls.assert_called_once()
        client.send_message.assert_called_once()

    @patch("app.services.smtp_notification.smtplib.SMTP")
    def test_starttls_is_mandatory(self, mock_smtp):
        client = mock_smtp.return_value.__enter__.return_value
        client.has_extn.return_value = False

        with self.assertRaises(smtplib.SMTPNotSupportedError):
            send_notification(
                EVENT,
                host="smtp.example.test",
                port=587,
                sender="aidm@example.test",
                recipient="ops@example.test",
            )
        client.send_message.assert_not_called()

    @patch("app.services.smtp_notification.smtplib.SMTP")
    def test_authentication_requires_both_values(self, mock_smtp):
        with self.assertRaises(ValueError):
            send_notification(
                EVENT,
                host="smtp.example.test",
                port=587,
                sender="aidm@example.test",
                recipient="ops@example.test",
                username="user",
            )
        mock_smtp.assert_not_called()

    def test_invalid_status_rejected(self):
        event = dict(EVENT, current_status="unknown")
        with self.assertRaises(ValueError):
            build_message(event, "a@example.test", "b@example.test")


if __name__ == "__main__":
    unittest.main()
PY

echo
echo "===== SMTP TESTS ====="
/opt/ai-defense-manager/venv/bin/python -m unittest tests.test_smtp_notification -v
```

SMTP の TLS のテスト6件が合格しました。

## 2.2　設定とワーカー

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== SETTINGS CLASS ====="
sed -n '1,100p' app/core/config.py

echo
echo "===== WORKER TESTS ====="
sed -n '1,280p' tests/test_notification_worker.py

echo
echo "===== SMTP SETTINGS FILE METADATA ====="
stat -c 'mode=%a owner=%U:%G size=%s' /etc/ai-defense-manager/smtp.env

echo
echo "===== SMTP ENVIRONMENT KEY NAMES ONLY ====="
sed -n 's/^[[:space:]]*\(AIDM_[A-Z0-9_]*\)=.*/\1=<hidden>/p' \
  /etc/ai-defense-manager/smtp.env
```

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== CONFIGURATION ====="
sed -n '1,65p' app/core/config.py

echo
echo "===== WORKER TESTS ====="
sed -n '1,240p' tests/test_notification_worker.py

echo
echo "===== WORKER SMTP CALL REFERENCES ====="
grep -RIn 'send_notification(' app tests --include='*.py'
```

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== CONFIGURATION CLASS ====="
sed -n '1,75p' app/core/config.py

echo
echo "===== WORKER CONFIG REFERENCES ====="
grep -n 'smtp_' app/services/notification_worker.py
```

`config.py` に `smtp_tls_server_name` を足し、`notification_worker.py` から送る部品に証明書の名前を渡し、テストを足します。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager
set -e

BACKUP="/root/aidm-smtp-worker-tls-$(date +%Y%m%d-%H%M%S)"
mkdir -m 700 "$BACKUP"
cp -a app/core/config.py "$BACKUP/"
cp -a app/services/notification_worker.py "$BACKUP/"
cp -a tests/test_notification_worker.py "$BACKUP/"
cp -a /etc/ai-defense-manager/smtp.env "$BACKUP/smtp.env"

echo "BACKUP=$BACKUP"

 /opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

config = Path("app/core/config.py")
s = config.read_text()
old = '    smtp_timeout_seconds: int = Field(default=15, ge=1, le=60)\n'
new = old + '    smtp_tls_server_name: str | None = None\n'
assert s.count(old) == 1
config.write_text(s.replace(old, new))

worker = Path("app/services/notification_worker.py")
s = worker.read_text()
old = '                timeout=settings.smtp_timeout_seconds,\n'
new = old + '                tls_server_name=settings.smtp_tls_server_name,\n'
assert s.count(old) == 1
worker.write_text(s.replace(old, new))

tests = Path("tests/test_notification_worker.py")
s = tests.read_text()
old = '        self.cfg.smtp_timeout_seconds = 15\n'
new = old + '        self.cfg.smtp_tls_server_name = "smtp-relay.easywrider.com"\n'
assert s.count(old) == 1
s = s.replace(old, new)

old = '        send.assert_called_once()\n'
new = (
    '        send.assert_called_once()\n'
    '        self.assertEqual(\n'
    '            send.call_args.kwargs["tls_server_name"],\n'
    '            "smtp-relay.easywrider.com",\n'
    '        )\n'
)
assert s.count(old) == 1
tests.write_text(s.replace(old, new))

env = Path("/etc/ai-defense-manager/smtp.env")
content = env.read_text()
key = "AIDM_SMTP_TLS_SERVER_NAME="
lines = [line for line in content.splitlines() if line.startswith(key)]
if lines:
    content = "\n".join(
        key + "smtp-relay.easywrider.com"
        if line.startswith(key) else line
        for line in content.splitlines()
    ) + "\n"
else:
    content = content.rstrip("\n") + "\n" + key + "smtp-relay.easywrider.com\n"
env.write_text(content)
PY

chown root:ai-defense /etc/ai-defense-manager/smtp.env
chmod 640 /etc/ai-defense-manager/smtp.env

echo
echo "===== WORKER AND SMTP TESTS ====="
/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_smtp_notification \
  tests.test_notification_worker -v

echo
echo "===== SMTP ENV KEY NAMES ONLY ====="
sed -n 's/^[[:space:]]*\(AIDM_[A-Z0-9_]*\)=.*/\1=<hidden>/p' \
  /etc/ai-defense-manager/smtp.env

echo
echo "===== SMTP ENV FILE PERMISSIONS ====="
stat -c 'mode=%a owner=%U:%G size=%s' /etc/ai-defense-manager/smtp.env
```

> **注意：** 構築時、このスクリプトは設定とワーカーを書き換えたあと、テストのファイルに `send.assert_called_once()` が何か所もあって置き換えの条件（1か所だけ）を満たさず、止まりました。残りのテストの追加は、次の手順で行います。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager
set -e

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

tests = Path("tests/test_notification_worker.py")
s = tests.read_text()

old = '''        self.cfg.smtp_timeout_seconds = 15
'''
new = old + '''        self.cfg.smtp_tls_server_name = "smtp-relay.easywrider.com"
'''
assert s.count(old) == 1
s = s.replace(old, new)

old = '''        self.assertIsNone(self.row()["lease_token"])
        send.assert_called_once()
'''
new = '''        self.assertIsNone(self.row()["lease_token"])
        send.assert_called_once()
        self.assertEqual(
            send.call_args.kwargs["tls_server_name"],
            "smtp-relay.easywrider.com",
        )
'''
assert s.count(old) == 1
tests.write_text(s.replace(old, new))

env = Path("/etc/ai-defense-manager/smtp.env")
content = env.read_text()
key = "AIDM_SMTP_TLS_SERVER_NAME="
assert key not in content
env.write_text(
    content.rstrip("\\n")
    + "\\n"
    + key
    + "smtp-relay.easywrider.com\\n"
)
PY

chown root:ai-defense /etc/ai-defense-manager/smtp.env
chmod 640 /etc/ai-defense-manager/smtp.env

echo "===== SMTP AND WORKER TESTS ====="
/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_smtp_notification \
  tests.test_notification_worker -v

echo
echo "===== ENVIRONMENT KEY NAMES ONLY ====="
sed -n 's/^[[:space:]]*\(AIDM_[A-Z0-9_]*\)=.*/\1=<hidden>/p' \
  /etc/ai-defense-manager/smtp.env

echo
echo "===== ENVIRONMENT FILE PERMISSIONS ====="
stat -c 'mode=%a owner=%U:%G size=%s' /etc/ai-defense-manager/smtp.env
```

SMTP とワーカーのテスト12件が合格しました。

## 2.3　環境ファイルの改行を直す

テストは合格しましたが、環境ファイルのキーの一覧に `AIDM_SMTP_TLS_SERVER_NAME` がありませんでした。ファイルの末尾を調べると、改行ではなく `\n` という文字がそのまま書き込まれていて、TLS の設定が独立した環境変数として読まれていませんでした。その部分だけを直します（パスワードの変更・SMTP の送信・サービスの再起動はしません）。

> **実行先：VM 230**

```bash
set -e

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

p = Path("/etc/ai-defense-manager/smtp.env")
s = p.read_text()

bad = r"\nAIDM_SMTP_TLS_SERVER_NAME=smtp-relay.easywrider.com\n"
good = "\nAIDM_SMTP_TLS_SERVER_NAME=smtp-relay.easywrider.com\n"

assert s.count(bad) == 1, "想定した不正な追記部分が1箇所ではありません"
s = s.replace(bad, good)
p.write_text(s)

assert s.splitlines().count(
    "AIDM_SMTP_TLS_SERVER_NAME=smtp-relay.easywrider.com"
) == 1
PY

chown root:ai-defense /etc/ai-defense-manager/smtp.env
chmod 640 /etc/ai-defense-manager/smtp.env

echo "===== ENVIRONMENT KEYS ====="
sed -n 's/^[[:space:]]*\(AIDM_[A-Z0-9_]*\)=.*/\1=<hidden>/p' \
  /etc/ai-defense-manager/smtp.env

echo
echo "===== TLS NAME VALIDATION ====="
grep -qx 'AIDM_SMTP_TLS_SERVER_NAME=smtp-relay.easywrider.com' \
  /etc/ai-defense-manager/smtp.env \
  && echo "TLS_SERVER_NAME=OK"

echo
stat -c 'mode=%a owner=%U:%G size=%s' /etc/ai-defense-manager/smtp.env
```

`TLS_SERVER_NAME=OK` となり、所有者と権限も `root:ai-defense`・`640` のままでした。

## 2.4　全体のテストと読み込み

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager
set -e

echo "===== FULL TEST SUITE ====="
TEST_LOG="$(mktemp)"
if /opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v >"$TEST_LOG" 2>&1; then
    tail -n 8 "$TEST_LOG"
else
    tail -n 60 "$TEST_LOG"
    rm -f "$TEST_LOG"
    exit 1
fi
rm -f "$TEST_LOG"

echo
echo "===== SMTP SETTINGS LOAD CHECK ====="
set -a
. /etc/ai-defense-manager/smtp.env
set +a

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from app.core.config import Settings

s = Settings()
print(f"SMTP_ENABLED={s.smtp_enabled}")
print(f"SMTP_HOST_CONFIGURED={bool(s.smtp_host)}")
print(f"SMTP_PORT={s.smtp_port}")
print(f"SMTP_USERNAME_CONFIGURED={bool(s.smtp_username)}")
print(f"SMTP_PASSWORD_CONFIGURED={bool(s.smtp_password)}")
print(f"SMTP_FROM_CONFIGURED={bool(s.smtp_from)}")
print(f"SMTP_TO_CONFIGURED={bool(s.smtp_to)}")
print(f"SMTP_TLS_SERVER_NAME={s.smtp_tls_server_name}")
print(f"SMTP_TIMEOUT_SECONDS={s.smtp_timeout_seconds}")
PY
```

SMTP は無効（`False`）のまま、ホスト・587番・認証情報・TLS の名前 `smtp-relay.easywrider.com`・タイムアウト15秒が読み込まれました。

> **実行先：VM 230**

```bash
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
```

TCP・STARTTLS・証明書とホスト名の照合・TLS 1.3・SMTP AUTH がどれも使えることを確かめました（メールは送りません）。

# 第3章　一時的な DB で確かめる

## 3.1　登録から送った印まで

本番から切り離し、一時的なディレクトリに SQLite の DB を作って、通知のイベントの登録 → ワーカーの取り出し → SMTP の送信（模したもの）→ 送った印、を通します。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== OUTBOX INTEGRATION TEST ====="
sed -n '1,240p' tests/test_notification_outbox_integration.py

echo
echo "===== OUTBOX API SIGNATURES ====="
grep -n '^def ' app/services/notification_outbox.py

echo
echo "===== WORKER API SIGNATURES ====="
grep -n '^def ' app/services/notification_worker.py

echo
echo "===== WORKER IMPLEMENTATION ====="
sed -n '1,180p' app/services/notification_worker.py

echo
echo "===== DEPENDENCY TRANSITION FORMAT ====="
grep -n -A35 -B8 'enqueue_dependency_transition' app/services/dependency_history.py
```

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager
set -e

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
import tempfile
from pathlib import Path
from unittest.mock import patch

from app.core import config
from app.services.dependency_history import (
    initialize_dependency_history,
    record_dependency_check,
)
from app.services.notification_outbox import initialize_notification_outbox
from app.services.notification_worker import run_notification_worker

healthy = {
    "database": {"status": "ok", "code": "ready", "latency_ms": 1},
    "ollama": {"status": "ok", "code": "reachable", "latency_ms": 2},
    "wazuh_relay": {"status": "ok", "code": "reachable", "latency_ms": 3},
}
failed = {
    **healthy,
    "ollama": {
        "status": "unavailable",
        "code": "timeout",
        "latency_ms": 3000,
    },
}

with tempfile.TemporaryDirectory(prefix="aidm-worker-e2e-") as tmp:
    db = Path(tmp) / "worker-e2e.db"
    initialize_dependency_history(db)
    initialize_notification_outbox(db)

    with sqlite3.connect(db) as conn:
        conn.execute("""
            CREATE TABLE audit_logs (
                audit_id INTEGER PRIMARY KEY AUTOINCREMENT,
                occurred_at TEXT NOT NULL,
                actor TEXT NOT NULL,
                action TEXT NOT NULL,
                target_type TEXT NOT NULL,
                target_id TEXT NOT NULL
            )
        """)

    record_dependency_check(
        db, healthy, checked_at="2026-11-27T11:50:00+00:00",
        enqueue_notifications=True,
    )
    record_dependency_check(
        db, failed, checked_at="2026-11-27T11:55:00+00:00",
        enqueue_notifications=True,
    )
    transition = record_dependency_check(
        db, failed, checked_at="2026-11-27T12:00:00+00:00",
        enqueue_notifications=True,
    )

    print("TRANSITIONS=", transition["transitions"])

    with patch.multiple(
        config.settings,
        smtp_enabled=True,
        smtp_host="192.168.0.155",
        smtp_port=587,
        smtp_username="test-user",
        smtp_password="test-password",
        smtp_from="noreply@easywrider.com",
        smtp_to="test@example.invalid",
        smtp_timeout_seconds=15,
        smtp_tls_server_name="smtp-relay.easywrider.com",
    ):
        with patch(
            "app.services.notification_worker.send_notification"
        ) as send:
            result = run_notification_worker(db, limit=10)
            print("WORKER_RESULT=", result)
            print("MOCK_SEND_CALL_COUNT=", send.call_count)
            if send.call_count:
                print(
                    "TLS_SERVER_NAME=",
                    send.call_args.kwargs.get("tls_server_name"),
                )
                print(
                    "EVENT_DEPENDENCY=",
                    send.call_args.args[0]["dependency"],
                )

    with sqlite3.connect(db) as conn:
        rows = conn.execute("""
            SELECT event_type, dependency, status, attempts,
                   lease_token, sent_at
            FROM notification_outbox
            ORDER BY id
        """).fetchall()

    print("FINAL_OUTBOX_ROWS=", rows)

    assert transition["transitions"] == [
        {"dependency": "ollama", "from": "up", "to": "down"}
    ]
    assert result == {
        "status": "ok",
        "claimed": 1,
        "sent": 1,
        "failed": 0,
        "unconfirmed": 0,
    }
    assert send.call_count == 1
    assert rows[0][0:4] == ("dependency_down", "ollama", "sent", 1)
    assert rows[0][4] is None and rows[0][5] is not None

    print("INTEGRATION_TEST=PASS")
PY
```

Ollama の障害への移り・Outbox への登録・ワーカーの取り出し・送った印まで、すべて成功しました。

## 3.2　やり直しと Dead Letter

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== FAILURE / RETRY IMPLEMENTATION ====="
sed -n '105,245p' app/services/notification_outbox.py

echo
echo "===== RETRY TESTS ====="
grep -n -A35 -B8 'retry\|dead_letter\|max_attempts\|lease' \
  tests/test_notification_outbox.py

echo
echo "===== WORKER FAILURE TEST ====="
grep -n -A45 -B8 'test_failure_schedules_retry' \
  tests/test_notification_worker.py
```

やり直しは指数バックオフで、1回目の失敗のあとは30秒、2回目は60秒、3回目は120秒、4回目は240秒あけ、5回目で Dead Letter に移ります。検証の時間を短くするため、試す回数の上限を3回にして確かめます。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager
set -e

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
import tempfile
from pathlib import Path

from app.services.notification_outbox import (
    initialize_notification_outbox,
    enqueue_dependency_transition,
    claim_due_notifications,
    mark_notification_failed,
)

with tempfile.TemporaryDirectory(prefix="aidm-retry-dlq-") as tmp:
    db = Path(tmp) / "retry.db"
    initialize_notification_outbox(db)

    transition = {
        "dependency": "ollama",
        "from": "up",
        "to": "down",
    }

    with sqlite3.connect(db) as conn:
        enqueue_dependency_transition(
            conn, transition, "2026-11-27T12:00:00+00:00"
        )

    attempts = [
        ("2026-11-27T12:00:00+00:00", "2026-11-27T12:00:30+00:00"),
        ("2026-11-27T12:00:30+00:00", "2026-11-27T12:01:30+00:00"),
        ("2026-11-27T12:01:30+00:00", None),
    ]

    for number, (now, next_due) in enumerate(attempts, start=1):
        claimed = claim_due_notifications(db, now, limit=1)
        assert len(claimed) == 1, f"Attempt {number}: claim failed"

        event = claimed[0]
        status = mark_notification_failed(
            db,
            event["id"],
            event["lease_token"],
            "smtp_runtimeerror",
            now,
            max_attempts=3,
            base_delay_seconds=30,
        )

        with sqlite3.connect(db) as conn:
            row = conn.execute("""
                SELECT status, attempts, available_at,
                       lease_until, lease_token, last_error
                FROM notification_outbox WHERE id = ?
            """, (event["id"],)).fetchone()

        print(f"ATTEMPT_{number}: status={status}, row={row}")

        assert row[1] == number
        assert row[3] is None and row[4] is None
        assert row[5] == "smtp_runtimeerror"

        if next_due is not None:
            assert status == "pending"
            assert row[2] == next_due
        else:
            assert status == "dead_letter"

    assert claim_due_notifications(
        db, "2026-11-27T12:10:00+00:00"
    ) == []

    print("RETRY_BACKOFF=PASS")
    print("LEASE_RELEASE=PASS")
    print("DEAD_LETTER=PASS")
PY
```

1回目と2回目の失敗のあとは30秒・60秒あけてやり直しになり、3回目で `dead_letter` に移りました。失敗のたびにリースのトークンと期限は外され、Dead Letter に移ったあとは取り出されません。

# 第4章　見張りの CLI に通知の指定を足す

## 4.1　今の見張りのサービス

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== DEPENDENCY MONITOR CLI ====="
sed -n '1,260p' app/cli/dependency_monitor.py

echo
echo "===== ACTIVE MONITOR TIMER ====="
systemctl list-timers --all --no-pager | grep -E 'dependency|NEXT|LEFT' || true

echo
echo "===== MONITOR SERVICE UNIT ====="
systemctl cat dependency-monitor.service 2>/dev/null || true

echo
echo "===== MONITOR TIMER UNIT ====="
systemctl cat dependency-monitor.timer 2>/dev/null || true

echo
echo "===== SYSTEMD DROP-IN FILES ====="
find /etc/systemd/system -maxdepth 3 -type f \
  \( -iname '*dependency*' -o -path '*/dependency-monitor.service.d/*' \) \
  -print 2>/dev/null

echo
echo "===== PRODUCTION DATABASE METADATA ONLY ====="
stat -c 'path=%n size=%s mode=%a owner=%U:%G' \
  /opt/ai-defense-manager/data/ai-defense.db
```

> **実行先：VM 230**

```bash
echo "===== ACTIVE TIMER UNIT ====="
systemctl cat ai-defense-dependency-monitor.timer

echo
echo "===== ACTIVE SERVICE UNIT ====="
systemctl cat ai-defense-dependency-monitor.service

echo
echo "===== TIMER STATUS ====="
systemctl status ai-defense-dependency-monitor.timer --no-pager -l

echo
echo "===== SERVICE STATUS ====="
systemctl status ai-defense-dependency-monitor.service --no-pager -l | head -35

echo
echo "===== SERVICE EXECUTION PROPERTIES ====="
systemctl show ai-defense-dependency-monitor.service \
  -p User -p Group -p ExecStart -p EnvironmentFiles \
  -p WorkingDirectory -p FragmentPath -p DropInPaths

echo
echo "===== TIMER EXECUTION PROPERTIES ====="
systemctl show ai-defense-dependency-monitor.timer \
  -p OnCalendar -p OnBootSec -p OnUnitActiveSec \
  -p Persistent -p Unit -p ActiveState
```

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== NOTIFICATION WORKER CLI ====="
sed -n '1,220p' app/cli/notification_worker.py

echo
echo "===== CLI MODULE FILE ====="
ls -l app/cli/notification_worker.py

echo
echo "===== OUTBOX SCHEMA ====="
sed -n '1,115p' app/services/notification_outbox.py

echo
echo "===== CREDENTIAL DIRECTORY PERMISSIONS ====="
namei -l /etc/ai-defense-manager/smtp.env
namei -l /opt/ai-defense-manager/data/ai-defense.db

echo
echo "===== AI-DEFENSE USER ACCESS CHECK ====="
runuser -u ai-defense -- test -r /etc/ai-defense-manager/smtp.env \
  && echo "SMTP_ENV_READ=YES" || echo "SMTP_ENV_READ=NO"
runuser -u ai-defense -- test -w /opt/ai-defense-manager/data \
  && echo "DATA_DIR_WRITE=YES" || echo "DATA_DIR_WRITE=NO"
runuser -u ai-defense -- test -r /opt/ai-defense-manager/data/ai-defense.db \
  && echo "PRODUCTION_DB_READ=YES" || echo "PRODUCTION_DB_READ=NO"
runuser -u ai-defense -- test -w /opt/ai-defense-manager/data/ai-defense.db \
  && echo "PRODUCTION_DB_WRITE=YES" || echo "PRODUCTION_DB_WRITE=NO"

echo
echo "===== EXISTING WORKER TIMER / SERVICE ====="
systemctl list-unit-files --no-pager | grep -E 'notification-worker|notification' || true
```

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== DEPENDENCY HISTORY IMPLEMENTATION ====="
sed -n '1,280p' app/services/dependency_history.py

echo
echo "===== HISTORY TABLE REFERENCES ====="
grep -R -n -E \
  'dependency_monitor_history|dependency_monitor_state|record_dependency_check|enqueue_dependency_transition' \
  app/services app/cli tests/test_dependency_history.py \
  | head -100

echo
echo "===== HISTORY TESTS: TRANSITION CASES ====="
grep -n -A18 -B5 -E \
  'transition|down|recovery|enqueue_notifications|notification' \
  tests/test_dependency_history.py | head -160
```

見張りのサービスは `ai-defense` のユーザーで動き、SQLite のデータのディレクトリにだけ書き込めます。`ai-defense` のユーザーは SMTP の環境ファイルを読め、本番の DB とデータのディレクトリにも入れます。

## 4.2　`--enqueue-notifications` を足す

既定の動きは変えず、`--enqueue-notifications` を指定したときだけ `record_dependency_check()` に通知の登録を頼みます。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== DEPENDENCY MONITOR CLI TESTS ====="
sed -n '1,240p' tests/test_dependency_monitor_cli.py

echo
echo "===== CLI FUNCTION REFERENCES ====="
grep -R -n \
  --exclude-dir=__pycache__ \
  -E 'run_monitor_with_history|dependency_monitor\.main|--history-db' \
  app tests

echo
echo "===== WORKING TREE STATUS ====="
git status --short 2>/dev/null || echo "GIT_STATUS_UNAVAILABLE"
```

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

python3 - <<'PY'
from pathlib import Path

p = Path("app/cli/dependency_monitor.py")
s = p.read_text()

s = s.replace(
    "def run_monitor_with_history(db_path: Path) -> dict:",
    "def run_monitor_with_history(\n"
    "    db_path: Path, enqueue_notifications: bool = False\n"
    ") -> dict:"
)
s = s.replace(
    "history_result = record_dependency_check(db_path, dependencies)",
    "history_result = record_dependency_check(\n"
    "        db_path,\n"
    "        dependencies,\n"
    "        enqueue_notifications=enqueue_notifications,\n"
    "    )"
)
s = s.replace(
    '    args = parser.parse_args(argv)\n',
    '    parser.add_argument(\n'
    '        "--enqueue-notifications",\n'
    '        action="store_true",\n'
    '        help="Enqueue incident transitions in the notification outbox",\n'
    '    )\n'
    '    args = parser.parse_args(argv)\n'
)
s = s.replace(
    "result = run_monitor_with_history(args.history_db)",
    "result = run_monitor_with_history(\n"
    "                args.history_db,\n"
    "                enqueue_notifications=args.enqueue_notifications,\n"
    "            )"
)

p.write_text(s)

p = Path("tests/test_dependency_monitor_cli.py")
s = p.read_text()

s = s.replace(
    "        history_monitor.assert_called_once_with(\n"
    "            Path(\"/tmp/test-history.db\")\n"
    "        )",
    "        history_monitor.assert_called_once_with(\n"
    "            Path(\"/tmp/test-history.db\"),\n"
    "            enqueue_notifications=False,\n"
    "        )"
)

insert = '''
    @patch("app.cli.dependency_monitor.run_monitor")
    @patch("app.cli.dependency_monitor.run_monitor_with_history")
    def test_enqueue_notifications_option_is_opt_in(
        self, history_monitor, monitor
    ):
        from pathlib import Path

        history_monitor.return_value = self.healthy
        self.assertEqual(
            dependency_monitor.main([
                "--history-db",
                "/tmp/test-history.db",
                "--enqueue-notifications",
            ]),
            0,
        )
        history_monitor.assert_called_once_with(
            Path("/tmp/test-history.db"),
            enqueue_notifications=True,
        )
        monitor.assert_not_called()

'''
marker = '    @patch("app.cli.dependency_monitor.run_monitor")\\n    @patch("app.cli.dependency_monitor.run_monitor_with_history")\\n    def test_default_mode_does_not_write_history('
if marker not in s:
    raise SystemExit("TEST_INSERT_MARKER_NOT_FOUND")
s = s.replace(marker, insert + marker)

p.write_text(s)
print("CLI_AND_TEST_FILES_UPDATED")
PY

echo
echo "===== CHANGED CLI ====="
sed -n '1,115p' app/cli/dependency_monitor.py

echo
echo "===== RUN CLI TESTS ====="
/opt/ai-defense-manager/venv/bin/python -m unittest tests.test_dependency_monitor_cli -v
```

> **注意：** 構築時、このスクリプトは CLI を書き換えたあと、テストのファイルに足す位置が見つからずに止まりました。CLI だけが書き換わった状態です。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== CLI CURRENT CONTENT ====="
sed -n '1,110p' app/cli/dependency_monitor.py

echo
echo "===== TEST CURRENT CONTENT ====="
sed -n '45,105p' tests/test_dependency_monitor_cli.py

echo
echo "===== CLI SYNTAX CHECK ====="
/opt/ai-defense-manager/venv/bin/python -m py_compile \
  app/cli/dependency_monitor.py tests/test_dependency_monitor_cli.py
echo "PY_COMPILE_EXIT=$?"

echo
echo "===== CLI TESTS (CURRENT STATE) ====="
/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_dependency_monitor_cli -v
```

CLI は書き換わり、構文の確認も成功しましたが、テストは7件中1件が失敗しました。既存のテストが前の呼び方（引数1つ）を期待しているのに、CLI が `enqueue_notifications=False` をいつも渡していたためです。指定が無いときは前の呼び方で、指定されたときだけ新しい引数を渡すように直します。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

python3 - <<'PY'
from pathlib import Path

p = Path("app/cli/dependency_monitor.py")
s = p.read_text()

old = '''            result = run_monitor_with_history(
                args.history_db,
                enqueue_notifications=args.enqueue_notifications,
            )'''
new = '''            if args.enqueue_notifications:
                result = run_monitor_with_history(
                    args.history_db,
                    enqueue_notifications=True,
                )
            else:
                result = run_monitor_with_history(args.history_db)'''

if old not in s:
    raise SystemExit("CLI_TARGET_NOT_FOUND")
p.write_text(s.replace(old, new))

p = Path("tests/test_dependency_monitor_cli.py")
s = p.read_text()

marker = '''    @patch("app.cli.dependency_monitor.run_monitor")
    @patch("app.cli.dependency_monitor.run_monitor_with_history")
    def test_default_mode_does_not_write_history('''

test = '''    @patch("app.cli.dependency_monitor.run_monitor")
    @patch("app.cli.dependency_monitor.run_monitor_with_history")
    def test_enqueue_notifications_option_is_opt_in(
        self, history_monitor, monitor
    ):
        from pathlib import Path

        history_monitor.return_value = self.healthy
        self.assertEqual(
            dependency_monitor.main([
                "--history-db",
                "/tmp/test-history.db",
                "--enqueue-notifications",
            ]),
            0,
        )
        history_monitor.assert_called_once_with(
            Path("/tmp/test-history.db"),
            enqueue_notifications=True,
        )
        monitor.assert_not_called()

'''
if marker not in s:
    raise SystemExit("TEST_INSERT_MARKER_NOT_FOUND")
p.write_text(s.replace(marker, test + marker))

print("CLI_COMPATIBILITY_FIX=APPLIED")
print("OPT_IN_TEST=ADDED")
PY

echo
echo "===== CLI TESTS ====="
/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_dependency_monitor_cli -v

echo
echo "===== HISTORY INTEGRATION TEST ====="
/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_dependency_monitor_history_integration -v
```

CLI のテスト8件と履歴の結合のテスト3件、計11件が合格しました。

## 4.3　通知の関係のテスト

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== HISTORY INTEGRATION TEST ====="
sed -n '1,220p' tests/test_dependency_monitor_history_integration.py

echo
echo "===== OUTBOX INTEGRATION TEST ====="
sed -n '1,240p' tests/test_notification_outbox_integration.py

echo
echo "===== AUDIT LOG SCHEMA REFERENCES ====="
grep -R -n --exclude-dir=__pycache__ \
  -E 'CREATE TABLE.*audit_logs|CREATE TABLE IF NOT EXISTS audit_logs' \
  app tests

echo
echo "===== OUTBOX INITIALIZER REFERENCES ====="
grep -R -n --exclude-dir=__pycache__ \
  'initialize_notification_outbox' app tests
```

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== AVAILABLE NOTIFICATION TEST FILES ====="
find tests -maxdepth 1 -type f -name 'test_*notification*.py' -printf '%f\n' | sort

echo
echo "===== NOTIFICATION TEST DISCOVERY ====="
/opt/ai-defense-manager/venv/bin/python -m unittest discover \
  -s tests -p 'test_*notification*.py' -v

echo
echo "===== DEPENDENCY MONITOR TESTS ====="
/opt/ai-defense-manager/venv/bin/python -m unittest -v \
  tests.test_dependency_monitor_cli \
  tests.test_dependency_monitor_history_integration
```

通知の関係21件と見張りの CLI・履歴の関係11件、計32件が合格しました。

# 第5章　本番の DB に Outbox を作る

## 5.1　事前の確認とバックアップ

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== DATABASE PREFLIGHT ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import os
import sqlite3
from pathlib import Path

db = Path("/opt/ai-defense-manager/data/ai-defense.db")
print("DB_EXISTS:", db.is_file())

if not db.is_file():
    raise SystemExit("ABORT: production DB not found")

st = db.stat()
print("DB_SIZE_BYTES:", st.st_size)
print("DB_MODE:", oct(st.st_mode & 0o777))
print("DB_OWNER_UID:", st.st_uid, "GID:", st.st_gid)

vfs = os.statvfs(db.parent)
print("DATA_FREE_BYTES:", vfs.f_bavail * vfs.f_frsize)

uri = f"file:{db}?mode=ro"
with sqlite3.connect(uri, uri=True) as conn:
    print("JOURNAL_MODE:", conn.execute(
        "PRAGMA journal_mode"
    ).fetchone()[0])
    print("INTEGRITY_CHECK:", conn.execute(
        "PRAGMA integrity_check"
    ).fetchone()[0])

    tables = {
        row[0] for row in conn.execute("""
            SELECT name FROM sqlite_master
            WHERE type='table'
        """)
    }
    indexes = {
        row[0] for row in conn.execute("""
            SELECT name FROM sqlite_master
            WHERE type='index'
        """)
    }

    for name in (
        "dependency_monitor_history",
        "dependency_monitor_state",
        "audit_logs",
        "notification_outbox",
    ):
        print(f"TABLE_{name}:", "PRESENT" if name in tables else "ABSENT")

    for name in (
        "dependency_monitor_history",
        "dependency_monitor_state",
        "audit_logs",
        "notification_outbox",
    ):
        if name in tables:
            count = conn.execute(
                f'SELECT COUNT(*) FROM "{name}"'
            ).fetchone()[0]
            print(f"ROWS_{name}:", count)

    print("OUTBOX_INDEXES:",
          sorted(x for x in indexes if "notification" in x or "outbox" in x))
PY

echo
echo "===== OUTBOX SCHEMA INITIALIZER ====="
sed -n '1,100p' app/services/notification_outbox.py
```

| 確認した項目 | 結果 |
|---|---|
| `integrity_check` | `ok` |
| WAL | 有効 |
| 既存のデータ | 履歴246件・状態3件・監査ログ4件 |
| Outbox の表 | まだ無い |
| DB のファイルの権限 | `600` |
| データの領域の空き | 約41.4 GB |

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import os
import sqlite3
from datetime import datetime
from pathlib import Path

source = Path("/opt/ai-defense-manager/data/ai-defense.db")
stamp = datetime.now().strftime("%Y%m%d-%H%M%S")
backup = Path(f"/root/ai-defense.db.pre-notification-{stamp}")

if not source.is_file():
    raise SystemExit("ABORT: source DB missing")
if backup.exists():
    raise SystemExit("ABORT: backup destination already exists")

with sqlite3.connect(f"file:{source}?mode=ro", uri=True) as src:
    before = {}
    for table in (
        "dependency_monitor_history",
        "dependency_monitor_state",
        "audit_logs",
    ):
        before[table] = src.execute(
            f'SELECT COUNT(*) FROM "{table}"'
        ).fetchone()[0]

    with sqlite3.connect(backup) as dst:
        src.backup(dst)
        dst.commit()

os.chmod(backup, 0o600)

with sqlite3.connect(f"file:{backup}?mode=ro", uri=True) as check:
    integrity = check.execute("PRAGMA integrity_check").fetchone()[0]
    after = {
        table: check.execute(
            f'SELECT COUNT(*) FROM "{table}"'
        ).fetchone()[0]
        for table in before
    }

print("BACKUP_PATH:", backup)
print("BACKUP_SIZE_BYTES:", backup.stat().st_size)
print("BACKUP_MODE:", oct(backup.stat().st_mode & 0o777))
print("INTEGRITY_CHECK:", integrity)
print("SOURCE_COUNTS:", before)
print("BACKUP_COUNTS:", after)
print("COUNTS_MATCH:", before == after)

if integrity != "ok" or before != after:
    raise SystemExit("BACKUP VERIFICATION FAILED")
print("BACKUP_VERIFICATION=PASS")
PY
```

バックアップ `/root/ai-defense.db.pre-notification-20261127-193413` を作り、既存の3つの表の件数が本番の DB と一致することを確かめました。

## 5.2　表を作る

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
from pathlib import Path
from app.services.notification_outbox import initialize_notification_outbox

db = Path("/opt/ai-defense-manager/data/ai-defense.db")
uri = f"file:{db}?mode=ro"
preserved_tables = (
    "dependency_monitor_history",
    "dependency_monitor_state",
    "audit_logs",
)

def read_counts():
    with sqlite3.connect(uri, uri=True) as conn:
        return {
            table: conn.execute(
                f'SELECT COUNT(*) FROM "{table}"'
            ).fetchone()[0]
            for table in preserved_tables
        }

before = read_counts()
initialize_notification_outbox(db)

with sqlite3.connect(uri, uri=True) as conn:
    integrity = conn.execute("PRAGMA integrity_check").fetchone()[0]
    tables = {
        row[0] for row in conn.execute(
            "SELECT name FROM sqlite_master WHERE type='table'"
        )
    }
    indexes = {
        row[0] for row in conn.execute(
            "SELECT name FROM sqlite_master WHERE type='index'"
        )
    }
    columns = [
        row[1] for row in conn.execute(
            "PRAGMA table_info(notification_outbox)"
        )
    ]
    outbox_rows = conn.execute(
        "SELECT COUNT(*) FROM notification_outbox"
    ).fetchone()[0]

after = read_counts()

print("OUTBOX_TABLE:", "PRESENT" if "notification_outbox" in tables else "ABSENT")
print("OUTBOX_INDEX:", "PRESENT" if "idx_notification_outbox_due" in indexes else "ABSENT")
print("OUTBOX_COLUMNS:", columns)
print("OUTBOX_ROWS:", outbox_rows)
print("INTEGRITY_CHECK:", integrity)
print("PRESERVED_COUNTS_BEFORE:", before)
print("PRESERVED_COUNTS_AFTER:", after)
print("EXISTING_DATA_UNCHANGED:", before == after)

if (
    "notification_outbox" not in tables
    or "idx_notification_outbox_due" not in indexes
    or outbox_rows != 0
    or integrity != "ok"
    or before != after
):
    raise SystemExit("SCHEMA_VERIFICATION=FAILED")

print("SCHEMA_VERIFICATION=PASS")
PY
```

| 確認した項目 | 結果 |
|---|---|
| `notification_outbox` | 作成済み（15列、0件） |
| `idx_notification_outbox_due` | 作成済み |
| `integrity_check` | `ok` |
| 既存のデータ | 完全に一致（履歴246・状態3・監査ログ4） |

## 5.3　見張りのサービスに指定を足す

変えるのは drop-in の `20-history-write.conf` だけです。5分ごとのタイマーと `ai-defense-manager.service` は変えません。変えたあとの実行のコマンドは次のとおりです。

```text
/opt/ai-defense-manager/venv/bin/python -m app.cli.dependency_monitor --history-db /opt/ai-defense-manager/data/ai-defense.db --enqueue-notifications
```

> **実行先：VM 230**

```bash
echo "===== CURRENT DROP-IN ====="
systemctl cat ai-defense-dependency-monitor.service

echo
echo "===== EFFECTIVE EXECSTART ====="
systemctl show ai-defense-dependency-monitor.service \
  -p ExecStart --no-pager

echo
echo "===== TIMER STATUS (PRESERVE) ====="
systemctl is-active ai-defense-dependency-monitor.timer
systemctl is-enabled ai-defense-dependency-monitor.timer

echo
echo "===== DROP-IN FILE ====="
ls -l /etc/systemd/system/ai-defense-dependency-monitor.service.d/20-history-write.conf
cat /etc/systemd/system/ai-defense-dependency-monitor.service.d/20-history-write.conf
```

> **実行先：VM 230**

```bash
set -euo pipefail

CONF=/etc/systemd/system/ai-defense-dependency-monitor.service.d/20-history-write.conf
STAMP=$(date +%Y%m%d-%H%M%S)
BACKUP="${CONF}.pre-enqueue-${STAMP}"

echo "===== BACKUP DROP-IN ====="
cp -a "$CONF" "$BACKUP"
echo "BACKUP=$BACKUP"

echo
echo "===== UPDATE EXECSTART ====="
/opt/ai-defense-manager/venv/bin/python - "$CONF" <<'PY'
import sys
from pathlib import Path

path = Path(sys.argv[1])
text = path.read_text()

old = (
    "ExecStart=/opt/ai-defense-manager/venv/bin/python "
    "-m app.cli.dependency_monitor "
    "--history-db /opt/ai-defense-manager/data/ai-defense.db"
)
new = old + " --enqueue-notifications"

if text.count(old) != 1:
    raise SystemExit("ABORT: expected ExecStart line not found exactly once")
if "--enqueue-notifications" in text:
    raise SystemExit("ABORT: option already exists")

path.write_text(text.replace(old, new))
print("DROP_IN_UPDATED=YES")
PY

echo
echo "===== SYSTEMD DAEMON RELOAD ====="
systemctl daemon-reload

echo
echo "===== VERIFY EFFECTIVE EXECSTART ====="
systemctl show ai-defense-dependency-monitor.service -p ExecStart --no-pager

echo
echo "===== VERIFY TIMER PRESERVED ====="
systemctl is-active ai-defense-dependency-monitor.timer
systemctl is-enabled ai-defense-dependency-monitor.timer

echo
echo "===== VERIFY DROP-IN ====="
cat "$CONF"
```

## 5.4　次の定期の実行を確かめる

> **実行先：VM 230**

```bash
echo "===== TIMER ====="
systemctl status ai-defense-dependency-monitor.timer --no-pager -l | head -18

echo
echo "===== LAST MONITOR SERVICE RESULT ====="
systemctl status ai-defense-dependency-monitor.service --no-pager -l | head -24

echo
echo "===== OUTBOX STATUS ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3

db = "/opt/ai-defense-manager/data/ai-defense.db"
with sqlite3.connect(f"file:{db}?mode=ro", uri=True) as conn:
    print("INTEGRITY:", conn.execute(
        "PRAGMA integrity_check"
    ).fetchone()[0])

    print("OUTBOX_TOTAL:", conn.execute(
        "SELECT COUNT(*) FROM notification_outbox"
    ).fetchone()[0])

    print("OUTBOX_BY_STATUS:")
    for row in conn.execute("""
        SELECT status, COUNT(*)
        FROM notification_outbox
        GROUP BY status
        ORDER BY status
    """):
        print(row)

    print("DEPENDENCY_STATES:")
    for row in conn.execute("""
        SELECT dependency, health_status, consecutive_failures
        FROM dependency_monitor_state
        ORDER BY dependency
    """):
        print(row)

    print("LATEST_EVENTS:")
    for row in conn.execute("""
        SELECT event_type, dependency, status, occurred_at
        FROM notification_outbox
        ORDER BY id DESC
        LIMIT 5
    """):
        print(row)
PY
```

設定を変えたのは最後の実行（19:37:09 UTC）のあとなので、次の実行（19:42 ごろ）を待ってから確かめます。

> **実行先：VM 230**

```bash
echo "===== CURRENT UTC ====="
date -u

echo
echo "===== SERVICE EXECUTION ====="
systemctl show ai-defense-dependency-monitor.service \
  -p ExecMainStartTimestamp \
  -p ExecMainExitTimestamp \
  -p ExecMainStatus \
  --no-pager

echo
echo "===== RECENT LOG ====="
journalctl -u ai-defense-dependency-monitor.service \
  --since "5 minutes ago" --no-pager -o short-iso

echo
echo "===== OUTBOX COUNT ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
db = "/opt/ai-defense-manager/data/ai-defense.db"
with sqlite3.connect(f"file:{db}?mode=ro", uri=True) as conn:
    print(conn.execute(
        "SELECT COUNT(*) FROM notification_outbox"
    ).fetchone()[0])
PY
```

| 項目 | 結果 |
|---|---|
| 新しい設定での実行 | 19:42:28 UTC、終了の状態 `0` |
| 見張り | `OK`（Database・Ollama・Wazuh Relay がどれも `up`） |
| Outbox | 0件（障害・回復のイベントが起きていないため） |

# おわりに

第91部で、見張りの障害の検知と通知の Outbox を本番でつなぎました。

| 項目 | 結果 |
|---|---|
| 送る部品 | つなぐ先の IP アドレスと証明書の名前を分けた（`AIDM_SMTP_TLS_SERVER_NAME`） |
| 一時的な DB での確認 | 登録から送った印まで・やり直し・Dead Letter |
| 見張りの CLI | `--enqueue-notifications`（前の呼び方との互換を保つ） |
| 本番の DB | `notification_outbox` を作成（バックアップあり） |
| 本番の見張り | 5分ごとの実行で Outbox への登録が有効 |
| SMTP・ワーカー | まだ無効・まだ動かしていない |

次の第92部では、通知のワーカーを確かめてから本番で動かし、障害と回復のメールを実際に届けます。
