---
title: "AI自律型サイバー防御システム 構築マニュアル 第3巻"
subtitle: "第51部　VM 230からRelayへのTLSと認証を確かめる"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第3巻の第51部です。第50部で、VM 230 を固定のアドレス `192.168.0.221` にし、VM 220 の Relay の許可するクライアントを直しました。ここでは、実際にアラートを取る前に、VM 230 から VM 220 の Relay への接続の条件を確かめます。

1. VM 230 の接続先の設定と、VM 220 の Relay の HTTPS の実装を確かめる
2. Relay のサーバーの証明書が `192.168.0.220` に合っていること、VM 230 が信頼する CA で署名されていることを確かめる
3. Indexer に問い合わせない `/health` を使って、TLS・接続元の IP の制限・Bearer の認証を1回だけ試す

秘密の鍵・Bearer のトークン・Indexer の認証の情報は表示しません。

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）
  - **VM 220**：security-core（root）

# 第1章　接続の設定と HTTPS の実装

## 1.1　VM 230 の接続先

> **実行先：VM 230**

```bash
echo "===== VM230: WAZUH RELAY CONNECTION CONFIGURATION AUDIT ====="

cd /opt/ai-defense-manager || true

echo
echo "--- Relay configuration references (secrets excluded) ---"
grep -RInE \
  '192\.168\.0\.220|8765|WAZUH.*(URL|HOST|PORT)|RELAY.*(URL|HOST|PORT)' \
  app \
  --include='*.py' \
  --exclude='*.pyc' \
  2>/dev/null

echo
echo "--- Relay service implementation: connection and auth structure ---"
grep -n -C 4 -E \
  'urlopen|Request\(|Authorization|Bearer|timeout|https?://' \
  app/services/wazuh_relay.py

echo
echo "--- VM230 process and service state ---"
systemctl is-active ai-defense-manager.service
systemctl show ai-defense-manager.service \
  -p MainPID -p ActiveState -p SubState -p User -p WorkingDirectory

echo
echo "--- Network route to VM220 ---"
ip route get 192.168.0.220

echo
echo "CONFIGURATION_CHANGED=NO"
echo "HTTP_REQUEST=NO"
echo "WAZUH_INDEXER_REQUEST=NO"
echo "OLLAMA_REQUEST=NO"
echo "DATABASE_ACCESSED=NO"
echo "SECRETS_DISPLAYED=NO"
```

| 項目 | 結果 |
|---|---|
| Relay の URL | `https://192.168.0.220:8765/` |
| 経路 | VM 230 `.221` → VM 220 `.220` |
| 認証 | Bearer のトークン |
| TLS の証明書の検証 | 有効（`verify=str(ca_file)`） |

VM 230 の側に、古いアドレス `.33` は残っていませんでした。

## 1.2　Relay の HTTPS の実装

> **実行先：VM 220**

```bash
echo "===== VM220: RELAY TLS IMPLEMENTATION AUDIT ====="

cd /opt/ai-defense-relay || true

echo
echo "--- TLS and server implementation references ---"
grep -n -C 3 -E \
  'ssl|HTTPServer|ThreadingHTTPServer|wrap_socket|certfile|keyfile|load_cert|serve_forever|API_TOKEN' \
  relay.py | sed -E \
  's/(API_TOKEN[[:space:]]*=).*/\1 <REDACTED>/'

echo
echo "--- Relay server startup section ---"
tail -70 relay.py | sed -E \
  's/(API_TOKEN[[:space:]]*=).*/\1 <REDACTED>/'

echo
echo "--- Service unit TLS-related metadata ---"
systemctl show ai-defense-relay.service \
  -p FragmentPath -p ExecStart -p EnvironmentFiles

echo
echo "--- Listener protocol metadata ---"
ss -lntp '( sport = :8765 )'

echo
echo "SOURCE_MODIFIED=NO"
echo "HTTP_REQUEST=NO"
echo "TLS_HANDSHAKE=NO"
echo "WAZUH_INDEXER_REQUEST=NO"
echo "SECRETS_DISPLAYED=NO"
```

Relay は TLS 1.2 以上を必須とする HTTPS のサーバーで、サーバーの証明書と秘密の鍵を systemd の credentials から読み込んでいました。

# 第2章　証明書と CA を確かめる

## 2.1　サーバーの証明書

公開されている情報だけを見ます。

> **実行先：VM 220**

```bash
echo "===== VM220: RELAY SERVER CERTIFICATE AUDIT ====="

PID=$(systemctl show ai-defense-relay.service -p MainPID --value)
CRED_DIR=$(tr '\0' '\n' < "/proc/${PID}/environ" | sed -n 's/^CREDENTIALS_DIRECTORY=//p' | head -1)

echo
echo "--- Credential directory availability ---"
if [ -n "$CRED_DIR" ] && [ -r "$CRED_DIR/server-cert" ]; then
    echo "SERVER_CERTIFICATE=AVAILABLE"
else
    echo "SERVER_CERTIFICATE=NOT_AVAILABLE"
fi

echo
echo "--- Server certificate public metadata ---"
if [ -n "$CRED_DIR" ] && [ -r "$CRED_DIR/server-cert" ]; then
    openssl x509 -in "$CRED_DIR/server-cert" -noout \
      -subject -issuer -serial -dates -ext subjectAltName
else
    echo "CERTIFICATE_METADATA=NOT_CHECKED"
fi

echo
echo "--- Certificate file metadata ---"
if [ -n "$CRED_DIR" ] && [ -r "$CRED_DIR/server-cert" ]; then
    stat -c 'owner=%U:%G mode=%a size=%s' "$CRED_DIR/server-cert"
fi

echo
echo "PRIVATE_KEY_CONTENT_DISPLAYED=NO"
echo "API_TOKEN_DISPLAYED=NO"
echo "INDEXER_CREDENTIALS_DISPLAYED=NO"
echo "NETWORK_REQUEST=NO"
echo "CONFIGURATION_CHANGED=NO"
```

| 項目 | 結果 |
|---|---|
| SAN | `IP Address:192.168.0.220` |
| 発行者 | `AI-Defense-Relay-Internal-CA` |
| 有効期間 | 2026年11月20日〜2029年2月22日 |

## 2.2　VM 230 が信頼する CA

> **実行先：VM 230**

```bash
echo "===== VM230: RELAY CA TRUST CONFIGURATION AUDIT ====="

cd /opt/ai-defense-manager || true

echo
echo "--- CA file resolution in relay client ---"
grep -n -B 8 -A 12 'ca_file' app/services/wazuh_relay.py

echo
echo "--- Relay TLS settings definitions ---"
grep -n -i -B 3 -A 5 'wazuh_relay' app/core/config.py

echo
echo "--- CA-related configuration names (values excluded) ---"
grep -RInE \
  'ca_file|ca_bundle|ca_cert|certificate|cert_path|ssl_context|verify=' \
  app \
  --include='*.py' \
  --exclude='*.pyc' \
  2>/dev/null | sed -E 's/(=|:)[[:space:]]*["'\''][^"'\'']*["'\'']/=\<VALUE REDACTED\>/g'

echo
echo "--- Relevant CA certificate file metadata ---"
find /etc/ssl /opt/ai-defense-manager \
  -type f \( -iname '*ca*.crt' -o -iname '*ca*.pem' -o -iname '*ca*.cer' \) \
  -printf '%p\n' 2>/dev/null | head -40

echo
echo "CA_PRIVATE_KEY_DISPLAYED=NO"
echo "BEARER_TOKEN_DISPLAYED=NO"
echo "NETWORK_REQUEST=NO"
echo "CONFIGURATION_CHANGED=NO"
```

VM 230 は、内部の CA の証明書を `/etc/ai-defense-manager/credentials/relay-ca.crt` から読み込み、TLS の検証は無効にしていません。

> **実行先：VM 230**

```bash
echo "===== VM230: RELAY CREDENTIAL FILE AVAILABILITY ====="

echo
echo "--- Credential directory ---"
if [ -d /etc/ai-defense-manager/credentials ]; then
    stat -c 'directory owner=%U:%G mode=%a' \
      /etc/ai-defense-manager/credentials
else
    echo "CREDENTIAL_DIRECTORY=MISSING"
fi

echo
echo "--- Expected CA certificate ---"
if [ -f /etc/ai-defense-manager/credentials/relay-ca.crt ]; then
    stat -c 'CA owner=%U:%G mode=%a size=%s' \
      /etc/ai-defense-manager/credentials/relay-ca.crt
    openssl x509 \
      -in /etc/ai-defense-manager/credentials/relay-ca.crt \
      -noout -subject -issuer -fingerprint -sha256
else
    echo "RELAY_CA_FILE=MISSING"
fi

echo
echo "--- Expected API token file (contents hidden) ---"
if [ -f /etc/ai-defense-manager/credentials/relay-api.token ]; then
    stat -c 'TOKEN_FILE owner=%U:%G mode=%a size=%s' \
      /etc/ai-defense-manager/credentials/relay-api.token
else
    echo "RELAY_TOKEN_FILE=MISSING"
fi

echo
echo "--- Service credential-related metadata (values excluded) ---"
systemctl show ai-defense-manager.service \
  -p User -p Group -p LoadCredential -p LoadCredentialEncrypted

echo
echo "CREDENTIAL_CONTENTS_DISPLAYED=NO"
echo "NETWORK_REQUEST=NO"
echo "CONFIGURATION_CHANGED=NO"
```

| 項目 | 状態 |
|---|---|
| CA の証明書 | あり、読める。発行者は `AI-Defense-Relay-Internal-CA` |
| API のトークン | あり（中身は表示しない） |
| 認証のディレクトリ | `root:ai-defense`・`750` |
| CA・トークンのファイル | `root:ai-defense`・`640` |

VM 230 の CA の証明書の SHA-256 のフィンガープリントは次のとおりでした。

```text
71:E8:CE:68:FA:56:0D:13:98:5A:1C:C5:18:D3:24:4B:BA:DA:6F:29:DE:49:97:71:0C:29:F9:21:D2:84:61:54
```

## 2.3　VM 220 の CA の元のファイル

> **実行先：VM 220**

```bash
echo "===== VM220: INTERNAL CA CERTIFICATE FINGERPRINT AUDIT ====="

PID=$(systemctl show ai-defense-relay.service -p MainPID --value)
CRED_DIR=$(tr '\0' '\n' < "/proc/${PID}/environ" | sed -n 's/^CREDENTIALS_DIRECTORY=//p' | head -1)

echo
echo "--- Credential directory path ---"
if [ -n "$CRED_DIR" ] && [ -d "$CRED_DIR" ]; then
    echo "CREDENTIAL_DIRECTORY=AVAILABLE"
    find "$CRED_DIR" -maxdepth 1 -type f -printf '%f\n' | sort
else
    echo "CREDENTIAL_DIRECTORY=NOT_AVAILABLE"
fi

echo
echo "--- Public certificate fingerprints in credential directory ---"
if [ -n "$CRED_DIR" ] && [ -d "$CRED_DIR" ]; then
    find "$CRED_DIR" -maxdepth 1 -type f \
      \( -iname '*.crt' -o -iname '*.pem' -o -iname '*ca*' \) \
      ! -iname '*key*' -print0 |
    while IFS= read -r -d '' cert; do
        echo "CERTIFICATE_FILE=$(basename "$cert")"
        openssl x509 -in "$cert" -noout \
          -subject -issuer -fingerprint -sha256 2>/dev/null
    done
fi

echo
echo "--- Relay systemd credential declarations (paths only) ---"
systemctl cat ai-defense-relay.service |
  grep -E '^[[:space:]]*(LoadCredential|LoadCredentialEncrypted)=' |
  sed -E 's/:[^ ]*(token|password|key)[^ ]*/:<REDACTED>/Ig'

echo
echo "PRIVATE_KEY_CONTENT_DISPLAYED=NO"
echo "TOKEN_CONTENT_DISPLAYED=NO"
echo "INDEXER_PASSWORD_DISPLAYED=NO"
echo "NETWORK_REQUEST=NO"
echo "CONFIGURATION_CHANGED=NO"
```

VM 220 の credentials の `indexer-ca` は Wazuh Indexer 用で、Relay 用の CA ではありませんでした。Relay 用の CA の元のファイルを探します。

> **実行先：VM 220**

```bash
echo "===== VM220: RELAY CA SOURCE FILE AUDIT ====="

echo
echo "--- Candidate CA certificate files ---"
find /etc/credstore /etc/ssl /usr/local/share/ca-certificates \
  -maxdepth 3 -type f \
  \( -iname '*relay*ca*' -o -iname '*defense*ca*' -o -iname '*internal*ca*' \) \
  -printf '%p\n' 2>/dev/null

echo
echo "--- Systemd credential source declarations ---"
systemctl cat ai-defense-relay.service |
  grep -E '^[[:space:]]*LoadCredential(Encrypted)?=' |
  sed -E 's/:[^ ]*(token|password|key)[^ ]*/:<REDACTED>/Ig'

echo
echo "--- Server certificate issuer and SAN ---"
PID=$(systemctl show ai-defense-relay.service -p MainPID --value)
CRED_DIR=$(tr '\0' '\n' < "/proc/${PID}/environ" |
  sed -n 's/^CREDENTIALS_DIRECTORY=//p' | head -1)

openssl x509 -in "$CRED_DIR/server-cert" -noout \
  -issuer -subject -ext subjectAltName

echo
echo "PRIVATE_KEY_DISPLAYED=NO"
echo "CREDENTIAL_CONTENTS_DISPLAYED=NO"
echo "NETWORK_REQUEST=NO"
echo "CONFIGURATION_CHANGED=NO"
```

Relay 専用の CA は `/etc/credstore/ai-defense-relay-ca` にありました。

## 2.4　フィンガープリントと署名を照らし合わせる

> **実行先：VM 220**

```bash
echo "===== VM220: RELAY CA CRYPTOGRAPHIC VERIFICATION ====="

CA=/etc/credstore/ai-defense-relay-ca

PID=$(systemctl show ai-defense-relay.service -p MainPID --value)
CRED_DIR=$(tr '\0' '\n' < "/proc/${PID}/environ" |
  sed -n 's/^CREDENTIALS_DIRECTORY=//p' | head -1)

echo
echo "--- Relay CA file metadata ---"
stat -c 'owner=%U:%G mode=%a size=%s' "$CA"

echo
echo "--- Relay CA identity and fingerprint ---"
openssl x509 -in "$CA" -noout \
  -subject -issuer -serial -fingerprint -sha256

echo
echo "--- Server certificate verification against Relay CA ---"
openssl verify -CAfile "$CA" "$CRED_DIR/server-cert"

echo
echo "--- Server certificate fingerprint ---"
openssl x509 -in "$CRED_DIR/server-cert" -noout -fingerprint -sha256

echo
echo "PRIVATE_KEY_DISPLAYED=NO"
echo "CREDENTIAL_CONTENTS_DISPLAYED=NO"
echo "NETWORK_REQUEST=NO"
echo "CONFIGURATION_CHANGED=NO"
```

| 確かめたこと | 結果 |
|---|---|
| VM 220 の CA の SHA-256 | `71:E8:CE:68:…:84:61:54` |
| VM 230 の CA の SHA-256 | 同じ |
| CA の Subject | `AI-Defense-Relay-Internal-CA` |
| CA によるサーバーの証明書の検証 | `OK` |
| サーバーの証明書の SAN | `192.168.0.220` |
| TLS の最低のバージョン | TLS 1.2 |

発行者の名前が同じというだけでなく、暗号の上でも信頼の関係が正しいことを確かめました。

# 第3章　`/health` で試す

## 3.1　Indexer に問い合わせないエンドポイント

`/v1/alerts` を呼ぶと Wazuh Indexer に問い合わせます。まず、問い合わせないエンドポイントがあるかを確かめます。

> **実行先：VM 220**

```bash
echo "===== VM220: RELAY NON-INDEXER TEST ENDPOINT AUDIT ====="

cd /opt/ai-defense-relay || true

echo
echo "--- HTTP handler routes and response paths ---"
grep -n -E \
  'def do_|urlsplit|parse_qs|send_json|indexer|alerts|health|status|method_not_allowed' \
  relay.py

echo
echo "--- Route dispatch context ---"
sed -n '125,265p' relay.py |
  sed -E 's/(API_TOKEN|INDEXER_PASSWORD|INDEXER_AUTH)[[:space:]]*=.*/\1 = <REDACTED>/'

echo
echo "SOURCE_MODIFIED=NO"
echo "HTTP_REQUEST=NO"
echo "WAZUH_INDEXER_REQUEST=NO"
echo "DATABASE_ACCESSED=NO"
echo "CREDENTIALS_DISPLAYED=NO"
```

Relay の処理の順は次のとおりで、`/health` なら Indexer に問い合わせる前に `200 OK` を返します。

1. 接続元の IP アドレスが `192.168.0.221` であることを確かめる
2. Bearer のトークンを確かめる
3. `/health` なら `200 OK` を返して終わる
4. `/v1/alerts` のときだけ Wazuh Indexer に問い合わせる

## 3.2　TLS と Bearer の認証の試験

CA の証明書の検証と Bearer の認証を有効にし、トークンはファイルから読んでメモリの上だけで使います。

> **実行先：VM 230**

```bash
echo "===== VM230 -> VM220: TLS + BEARER AUTH HEALTH TEST ====="

cd /opt/ai-defense-manager || true

venv/bin/python - <<'PY'
from pathlib import Path
import httpx
import sys

base_url = "https://192.168.0.220:8765"
ca_file = Path("/etc/ai-defense-manager/credentials/relay-ca.crt")
token_file = Path("/etc/ai-defense-manager/credentials/relay-api.token")

print("CA_FILE_EXISTS =", ca_file.is_file())
print("TOKEN_FILE_EXISTS =", token_file.is_file())

if not ca_file.is_file() or not token_file.is_file():
    print("RESULT=PRECHECK_FAILED")
    sys.exit(0)

token = token_file.read_text(encoding="utf-8").strip()

if not token:
    print("RESULT=EMPTY_TOKEN")
    sys.exit(0)

try:
    with httpx.Client(
        verify=str(ca_file),
        timeout=10.0,
        follow_redirects=False,
    ) as client:
        response = client.get(
            base_url + "/health",
            headers={"Authorization": "Bearer " + token},
        )

    print("HTTP_STATUS =", response.status_code)
    print("RESPONSE_BODY =", response.text[:512])

    if response.status_code == 200 and response.json() == {"status": "ok"}:
        print("TLS_VERIFICATION=PASS")
        print("BEARER_AUTHENTICATION=PASS")
        print("RELAY_HEALTH=PASS")
        print("RESULT=PASS")
    else:
        print("RESULT=FAIL")

except httpx.ConnectError as exc:
    print("CONNECTION_OR_TLS_ERROR =", type(exc).__name__)
    print("RESULT=FAIL")
except httpx.TimeoutException:
    print("ERROR=TIMEOUT")
    print("RESULT=FAIL")
except Exception as exc:
    print("ERROR_TYPE =", type(exc).__name__)
    print("RESULT=FAIL")

print("TOKEN_DISPLAYED=NO")
print("WAZUH_INDEXER_REQUEST=NO")
print("DATABASE_ACCESSED=NO")
print("OLLAMA_REQUEST=NO")
PY
```

| 確かめたこと | 結果 |
|---|---|
| CA の証明書の読み込み | 合格 |
| TLS の証明書の検証 | 合格 |
| 接続元の IP の制限 | 合格（200 の応答） |
| Bearer の認証 | 合格 |
| Relay の `/health` | `HTTP 200` |
| Wazuh Indexer・PostgreSQL・Ollama へのアクセス | なし |

# おわりに

第51部で、VM 230 から VM 220 の Relay への安全な HTTPS の経路ができていることを確かめました。

| 項目 | 結果 |
|---|---|
| 接続先 | `https://192.168.0.220:8765/`（TLS 1.2 以上） |
| サーバーの証明書 | SAN `192.168.0.220`、`AI-Defense-Relay-Internal-CA` で署名 |
| CA | VM 220 `/etc/credstore/ai-defense-relay-ca` と VM 230 `relay-ca.crt` が同じ |
| 認証 | 接続元の IP（`192.168.0.221`）と Bearer のトークン |
| `/health` | `HTTP 200` |

次の第52部では、実際の Wazuh のアラートを1回だけ取ります。
