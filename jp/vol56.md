---
title: "AI自律型サイバー防御システム 構築マニュアル 第3巻"
subtitle: "第56部　APIの認証の点検と設計"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第3巻の第56部です。第55部までで、VM 230 の AI Defense Manager の入力・出力・大量の要求への備えを整えました。残っていた大きな課題は、**API に認証が無い**ことです。ここでは、認証を作る前に、読み取りだけで次のことを点検し、設計を決めます。

1. API の認証・認可と、API に届く経路
2. ローカルのアカウントの権限と、認証の情報・DB の保護
3. ネットワークの境目（ファイアウォール・IPv6・SSH）
4. 認証を組み込む場所と、トークンの方式

構築の途中で、次のことを決めました。

- API は、将来は**別の VM の Web UI や管理の端末からも使う**前提で設計する
- Web UI の VM はまだ決めていないので、接続元の IP の制限は、決まってから行う

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）

# 第1章　API の認証と届く経路

## 1.1　認証・認可

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: API AUTHENTICATION AND AUTHORIZATION AUDIT ====="

echo
echo "--- 1. API route files ---"
find app/api -maxdepth 3 -type f -name '*.py' -print | sort

echo
echo "--- 2. Analysis API ---"
if [ -f app/api/analysis.py ]; then
    nl -ba app/api/analysis.py
fi

echo
echo "--- 3. Wazuh API ---"
if [ -f app/api/wazuh.py ]; then
    nl -ba app/api/wazuh.py
fi

echo
echo "--- 4. Main application and middleware ---"
nl -ba app/main.py

echo
echo "--- 5. Authentication and authorization references ---"
grep -RInE \
'AuthenticationMiddleware|BaseHTTPMiddleware|HTTPBearer|HTTPBasic|OAuth2|APIKey|Depends\(|Security\(|authenticate|authorize|permission|current_user|CORS|allow_origins' \
app --include='*.py' \
| grep -vE '(__pycache__|test_)' || true

echo
echo "--- 6. Route declarations ---"
grep -RInE \
'@router\.(get|post|put|delete|patch)|@app\.(get|post|put|delete|patch)' \
app --include='*.py' || true

echo
echo "--- 7. OpenAPI security declaration ---"
./venv/bin/python - <<'PY'
from app.main import app

schema = app.openapi()
print("GLOBAL_SECURITY =", schema.get("security", []))
print("SECURITY_SCHEMES =", schema.get("components", {}).get("securitySchemes", {}))

for path, methods in sorted(schema.get("paths", {}).items()):
    for method, operation in sorted(methods.items()):
        if method.lower() in {"get", "post", "put", "patch", "delete"}:
            print(
                method.upper(),
                path,
                "SECURITY =", operation.get("security", "<not declared>")
            )
PY

echo
echo "--- 8. Runtime exposure ---"
ss -lntp | grep ':8000' || true
systemctl is-active ai-defense-manager.service

echo
echo "CONFIGURATION_CHANGED=NO"
echo "SERVICE_RESTARTED=NO"
echo "OLLAMA_REQUESTED=NO"
echo "WAZUH_REQUESTED=NO"
echo "DATABASE_WRITES=NO"
```

| 項目 | いま | 判定 |
|---|---|---|
| API の認証 | 無い | 対応が要る |
| API の認可 | 無い | 対応が要る |
| OpenAPI の Security | 定義が無い | 対応が要る |
| 待ち受け | `127.0.0.1` だけ | よい |
| `/health` | 認証なし | 内部だけなら許す |
| 本文の大きさの制限 | 256KiB | 対応済み |
| 分析の同時の実行の制限 | 1 | 対応済み |

分析の API は、ローカルのプロセスから認証なしで Ollama の推論と SQLite への書き込みを頼めます。

## 1.2　API に届く経路

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: API INGRESS AND LOCAL CALLER AUDIT ====="

echo
echo "--- 1. All listening TCP sockets ---"
ss -lntp

echo
echo "--- 2. Current connections to API port ---"
ss -tnp | grep -E '(:8000[[:space:]]|:8000$)' || true

echo
echo "--- 3. Local references to AI Defense API ---"
for DIR in \
    /etc/systemd/system \
    /etc/nginx \
    /etc/apache2 \
    /etc/caddy \
    /etc/cloudflared \
    /opt
do
    if [ -d "$DIR" ]; then
        echo "### $DIR"
        grep -RIlE \
            '127\.0\.0\.1:8000|localhost:8000|ai-defense-manager:8000' \
            "$DIR" \
            --exclude='*.pyc' \
            --exclude-dir=venv \
            --exclude-dir=.git \
            --exclude-dir=__pycache__ \
            2>/dev/null | head -80
    fi
done

echo
echo "--- 4. Proxy service status ---"
for SERVICE in nginx apache2 caddy cloudflared; do
    if systemctl list-unit-files "${SERVICE}.service" --no-legend 2>/dev/null | grep -q "${SERVICE}.service"; then
        printf '%s: ' "$SERVICE"
        systemctl is-active "${SERVICE}.service" 2>/dev/null || true
    fi
done

echo
echo "--- 5. Local user accounts with interactive shells ---"
awk -F: '
    $7 ~ /(bash|sh|zsh)$/ {
        print "USER=" $1, "UID=" $3, "SHELL=" $7
    }
' /etc/passwd

echo
echo "--- 6. AI Defense service identity and permissions ---"
systemctl show ai-defense-manager.service \
    -p User -p Group -p MainPID -p ProtectSystem \
    -p ProtectHome -p NoNewPrivileges

namei -l /opt/ai-defense-manager/app/main.py
namei -l /opt/ai-defense-manager/data/ai-defense.db

echo
echo "CONFIGURATION_CHANGED=NO"
echo "SERVICE_RESTARTED=NO"
echo "CREDENTIALS_READ=NO"
echo "DATABASE_ACCESSED=NO"
```

VM 230 に Nginx・Apache・Caddy・Cloudflared は動いておらず、API を呼ぶ既存のクライアントも見つかりませんでした。SSH は IPv4・IPv6 のすべてのインターフェースで待ち受けています。いまの主な脅威は、外からの直接のアクセスより、**VM 230 の中のローカルのアカウントやプロセスによる不正な利用**です。

# 第2章　アカウント・認証の情報・DB

## 2.1　ローカルのアカウントの権限

パスワードや SSH の秘密の鍵は表示しません。

> **実行先：VM 230**

```bash
echo "===== VM230: LOCAL ACCOUNT PRIVILEGE AUDIT ====="

echo
echo "--- 1. Interactive account identity ---"
id aidefense
getent passwd aidefense
passwd -S aidefense

echo
echo "--- 2. Service account identity ---"
id ai-defense
getent passwd ai-defense
passwd -S ai-defense

echo
echo "--- 3. Administrative groups ---"
getent group sudo
getent group adm
getent group docker
getent group lxd

echo
echo "--- 4. Sudo privileges for aidefense ---"
sudo -n -l -U aidefense 2>&1

echo
echo "--- 5. Sudoers configuration references ---"
grep -RInE 'aidefense|ai-defense|ALL[[:space:]]*=' \
    /etc/sudoers /etc/sudoers.d \
    2>/dev/null | sed -E 's/(NOPASSWD:|PASSWD:)/[SUDO_TAG]/g'

echo
echo "--- 6. Relevant running processes ---"
ps -eo user,pid,ppid,comm --sort=user \
    | grep -E '^(USER|root|aidefense|ai-defense)'

echo
echo "--- 7. AI Defense service account isolation ---"
systemctl show ai-defense-manager.service \
    -p User -p Group -p SupplementaryGroups \
    -p NoNewPrivileges -p CapabilityBoundingSet \
    -p AmbientCapabilities -p ProtectSystem \
    -p ProtectHome -p PrivateTmp -p PrivateDevices

echo
echo "CONFIGURATION_CHANGED=NO"
echo "SERVICE_RESTARTED=NO"
echo "CREDENTIAL_CONTENTS_DISPLAYED=NO"
echo "SSH_PRIVATE_KEYS_READ=NO"
```

| アカウント | 権限 |
|---|---|
| `aidefense`（ログインに使う） | `sudo`（root になれる）・`lxd`・`adm` |
| `ai-defense`（サービス用） | `/usr/sbin/nologin`、専用のグループだけ |

`aidefense` は実際には管理者なので、API に認証を足しても、このアカウントが root になることまでは防げません。認証の目的は、一般のユーザーや権限の限られたローカルのプロセスからの不正な呼び出しを防ぐことです。`sudo`・`lxd` は運用に要る可能性があるので変えません。

## 2.2　認証の情報の保護

> **実行先：VM 230**

```bash
echo "===== VM230: SERVICE CREDENTIAL PERMISSION AUDIT ====="

echo
echo "--- 1. Service credential configuration ---"
systemctl show ai-defense-manager.service \
    -p LoadCredential \
    -p LoadCredentialEncrypted \
    -p EnvironmentFiles

echo
echo "--- 2. Credential directory metadata ---"
for DIR in \
    /etc/ai-defense-manager \
    /etc/ai-defense-manager/credentials \
    /run/credentials/ai-defense-manager.service
do
    if [ -e "$DIR" ]; then
        stat -c '%A %a %U:%G %n' "$DIR"
        namei -l "$DIR"
    else
        echo "NOT_FOUND=$DIR"
    fi
done

echo
echo "--- 3. Credential file metadata only ---"
for DIR in \
    /etc/ai-defense-manager/credentials \
    /run/credentials/ai-defense-manager.service
do
    if [ -d "$DIR" ]; then
        find "$DIR" -maxdepth 1 -type f \
            -printf '%M %u:%g %s bytes %f\n'
    fi
done

echo
echo "--- 4. Access checks as service account ---"
for PATH_TO_CHECK in \
    /etc/ai-defense-manager/credentials \
    /run/credentials/ai-defense-manager.service
do
    if [ -e "$PATH_TO_CHECK" ]; then
        runuser -u aidefense -- test -r "$PATH_TO_CHECK"
        echo "AIDEFENSE_READ_ACCESS $PATH_TO_CHECK=$?"
    fi
done

echo
echo "--- 5. Access checks as service identity ---"
for PATH_TO_CHECK in \
    /etc/ai-defense-manager/credentials \
    /run/credentials/ai-defense-manager.service
do
    if [ -e "$PATH_TO_CHECK" ]; then
        runuser -u ai-defense -- test -r "$PATH_TO_CHECK"
        echo "AI_DEFENSE_READ_ACCESS $PATH_TO_CHECK=$?"
    fi
done

echo
echo "--- 6. Service executable and application permissions ---"
namei -l /opt/ai-defense-manager/venv/bin/uvicorn
namei -l /opt/ai-defense-manager/app/services/ai_analysis.py

echo
echo "CREDENTIAL_CONTENTS_DISPLAYED=NO"
echo "CONFIGURATION_CHANGED=NO"
echo "SERVICE_RESTARTED=NO"
```

| 対象 | 状態 |
|---|---|
| `/etc/ai-defense-manager/credentials` | `root:ai-defense`・`750` |
| Relay のトークン・CA の証明書 | `640` |
| `ai-defense` の読み取り | できる |
| `aidefense` の読み取り（ふつうの権限） | できない |
| アプリケーションの Python のソース | `root:ai-defense`・`640` |

## 2.3　認証の情報の渡し方と DB

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: SYSTEMD CREDENTIAL DELIVERY INSPECTION ====="

echo
echo "--- 1. LoadCredential directives (paths only) ---"
systemctl cat ai-defense-manager.service \
  | grep -E '^[[:space:]]*LoadCredential(Encrypted)?=' \
  | sed -E 's/(:[^:]*\/[^:]*)$/:[PATH_REDACTED]/'

echo
echo "--- 2. Credential environment variable ---"
PID="$(systemctl show ai-defense-manager.service -p MainPID --value)"
python3 - "$PID" <<'PY'
import pathlib
import sys

pid = sys.argv[1]
env = pathlib.Path(f"/proc/{pid}/environ").read_bytes().split(b"\0")
for item in env:
    if item.startswith(b"CREDENTIALS_DIRECTORY="):
        print("CREDENTIALS_DIRECTORY is configured")
        print("PATH=" + item.split(b"=", 1)[1].decode(errors="replace"))
        break
else:
    print("CREDENTIALS_DIRECTORY is NOT present")
PY

echo
echo "--- 3. Config credential handling (values redacted) ---"
sed -n '1,45p' app/core/config.py \
  | sed -E \
    -e '/wazuh_relay_token/s/=.*/=[REDACTED]/' \
    -e '/password/s/=.*/=[REDACTED]/' \
    -e '/secret/s/=.*/=[REDACTED]/'

echo
echo "--- 4. Relay credential loading implementation ---"
sed -n '110,155p' app/services/wazuh_relay.py \
  | sed -E \
    -e 's/(token[[:space:]]*=[[:space:]]*).*/\1[REDACTED]/' \
    -e 's/(read_text|read_bytes).*/\1([REDACTED])/'

echo
echo "--- 5. Credential directory and files ---"
find /etc/ai-defense-manager/credentials \
  -maxdepth 1 -type f \
  -printf '%M %u:%g %s bytes %f\n'

echo
echo "--- 6. Current service state ---"
systemctl is-active ai-defense-manager.service
ss -lntp | grep '127.0.0.1:8000' || true

echo
echo "CREDENTIAL_VALUES_DISPLAYED=NO"
echo "CONFIGURATION_CHANGED=NO"
echo "SERVICE_RESTARTED=NO"
```

- systemd の `LoadCredential` は使っておらず、動いているプロセスに `CREDENTIALS_DIRECTORY` もない
- Relay の認証の情報は `/etc/ai-defense-manager/credentials/` から直接読み、ファイルの権限で守っている
- `aidefense` は、Relay の認証の情報のディレクトリにも、DB のファイル・ディレクトリにも、直接はアクセスできない

API の認証のトークンは、Relay のトークンとは別に管理します。

# 第3章　ネットワークの境目

## 3.1　インターフェースと待ち受け

> **実行先：VM 230**

```bash
echo "===== VM230: INTERNAL API NETWORK BOUNDARY AUDIT ====="

echo
echo "--- 1. Network interfaces ---"
ip -br address

echo
echo "--- 2. IPv4 routes ---"
ip -4 route show

echo
echo "--- 3. IPv6 routes ---"
ip -6 route show

echo
echo "--- 4. Neighbor table ---"
ip neigh show

echo
echo "--- 5. Firewall service status ---"
for SERVICE in ufw firewalld nftables; do
    printf '%s: ' "$SERVICE"
    systemctl is-active "${SERVICE}.service" 2>/dev/null || true
done

echo
echo "--- 6. UFW status ---"
if command -v ufw >/dev/null 2>&1; then
    ufw status verbose
else
    echo "UFW_NOT_INSTALLED"
fi

echo
echo "--- 7. nftables ruleset (if available) ---"
if command -v nft >/dev/null 2>&1; then
    nft list ruleset
else
    echo "NFT_NOT_INSTALLED"
fi

echo
echo "--- 8. Current listening sockets ---"
ss -lntup

echo
echo "NETWORK_CONFIGURATION_CHANGED=NO"
echo "FIREWALL_CONFIGURATION_CHANGED=NO"
echo "SERVICE_RESTARTED=NO"
```

VM 230 は `192.168.0.221/24` で、API は `127.0.0.1:8000` だけで待ち受けています。ほかの VM から 8000 番に直接はつながりません。API を `0.0.0.0:8000` にいきなり変えることはしません。

## 3.2　ファイアウォールと IPv6

> **実行先：VM 230**

```bash
echo "===== VM230: KERNEL FIREWALL AND IPV6 SECURITY AUDIT ====="

echo
echo "--- 1. IPv4 iptables rules ---"
if command -v iptables-save >/dev/null 2>&1; then
    iptables-save
else
    echo "IPTABLES_SAVE_NOT_AVAILABLE"
fi

echo
echo "--- 2. IPv6 ip6tables rules ---"
if command -v ip6tables-save >/dev/null 2>&1; then
    ip6tables-save
else
    echo "IP6TABLES_SAVE_NOT_AVAILABLE"
fi

echo
echo "--- 3. Firewall backend ---"
iptables --version 2>/dev/null || true
ip6tables --version 2>/dev/null || true

echo
echo "--- 4. UFW unit details ---"
systemctl show ufw.service \
  -p ActiveState -p SubState -p UnitFileState -p ExecStart \
  --no-pager

echo
echo "--- 5. IPv4/IPv6 forwarding settings ---"
sysctl net.ipv4.ip_forward \
       net.ipv6.conf.all.forwarding \
       net.ipv6.conf.default.forwarding \
       net.ipv6.conf.enp6s18.forwarding

echo
echo "--- 6. IPv6 address scope ---"
ip -6 address show dev enp6s18

echo
echo "FIREWALL_CONFIGURATION_CHANGED=NO"
echo "NETWORK_CONFIGURATION_CHANGED=NO"
```

| 項目 | 結果 | 評価 |
|---|---|---|
| API の待ち受け | `127.0.0.1:8000` | よい |
| IPv4 の iptables | ルールなし | 対策が要る |
| IPv6 の ip6tables | ルールなし | 対策が要る |
| nftables | iptables 互換、実際のルールなし | — |
| UFW | 有効だが `inactive` と表示 | 調べる |
| IPv4・IPv6 の転送 | 0（無効） | よい |
| IPv6 のアドレス | グローバル | 注意 |

VM 230 の中に、受信をふるい分ける設定は確かめられませんでした。Proxmox や上のルーターのファイアウォールまで無効とは言えません。VM 230 の中にファイアウォールは入れない方針です（運用マニュアルの第6章）。

## 3.3　SSH

> **実行先：VM 230**

```bash
echo "===== VM230: SSH EXPOSURE AND AUTHENTICATION AUDIT ====="

echo
echo "--- 1. SSH effective authentication settings ---"
sshd -T 2>/dev/null | grep -E \
'^(port|addressfamily|listenaddress|permitrootlogin|passwordauthentication|pubkeyauthentication|kbdinteractiveauthentication|authenticationmethods|allowusers|allowgroups|denyusers|denygroups) '

echo
echo "--- 2. SSH configuration files (security settings only) ---"
grep -RniE \
'^[[:space:]]*(PermitRootLogin|PasswordAuthentication|PubkeyAuthentication|KbdInteractiveAuthentication|AuthenticationMethods|AllowUsers|AllowGroups|DenyUsers|DenyGroups|ListenAddress|Port)[[:space:]]' \
/etc/ssh/sshd_config /etc/ssh/sshd_config.d 2>/dev/null

echo
echo "--- 3. Current SSH connections ---"
ss -tnp state established '( sport = :22 or dport = :22 )'

echo
echo "--- 4. SSH service status ---"
systemctl is-active ssh.service 2>/dev/null || \
systemctl is-active sshd.service 2>/dev/null

echo
echo "--- 5. SSH listening sockets ---"
ss -lntp '( sport = :22 )'

echo
echo "--- 6. Proxmox guest firewall configuration visibility ---"
if command -v systemd-detect-virt >/dev/null 2>&1; then
    systemd-detect-virt
fi

echo
echo "SSH_CONFIGURATION_CHANGED=NO"
echo "FIREWALL_CONFIGURATION_CHANGED=NO"
```

`PermitRootLogin no`・`PasswordAuthentication no`（`00-local-hardening.conf`）・`PubkeyAuthentication yes`・`KbdInteractiveAuthentication no` でした。

> **実行先：VM 230**

```bash
echo "===== VM230: SSH SYSTEMD SOCKET ACTIVATION AUDIT ====="

echo
echo "--- 1. SSH-related units ---"
systemctl list-units --all --no-legend | grep -E 'ssh|sshd' || true

echo
echo "--- 2. SSH socket status ---"
systemctl status ssh.socket sshd.socket --no-pager 2>&1

echo
echo "--- 3. SSH socket unit configuration ---"
systemctl cat ssh.socket sshd.socket 2>&1

echo
echo "--- 4. Socket properties ---"
for UNIT in ssh.socket sshd.socket; do
    echo "[$UNIT]"
    systemctl show "$UNIT" \
      -p LoadState -p ActiveState -p SubState \
      -p Listen -p BindIPv6Only -p Triggers \
      --no-pager 2>/dev/null
done

echo
echo "--- 5. SSH daemon binary and configuration validation ---"
command -v sshd
/usr/sbin/sshd -t 2>&1
echo "SSHD_CONFIG_TEST_EXIT=$?"

echo
echo "--- 6. Effective SSH configuration ---"
/usr/sbin/sshd -T 2>&1 | grep -E \
'^(port|addressfamily|listenaddress|permitrootlogin|passwordauthentication|pubkeyauthentication|kbdinteractiveauthentication|authenticationmethods) '
echo "SSHD_EFFECTIVE_CONFIG_PIPE_EXIT=${PIPESTATUS[0]}"

echo
echo "SSH_CONFIGURATION_CHANGED=NO"
echo "SOCKET_CONFIGURATION_CHANGED=NO"
echo "SERVICE_RESTARTED=NO"
```

VM 230 では `ssh.service` が常に動くのではなく、`ssh.socket` がポート 22 を持ち、接続が来たときに `ssh.service` を起動する作りでした（IPv4 `0.0.0.0:22`、IPv6 `[::]:22`）。`ssh.service` が `inactive` でも、SSH が止まっているわけではありません。

> **実行先：VM 230**

```bash
echo "===== VM230: SSH SERVICE RUNTIME CONFIGURATION AUDIT ====="

echo
echo "--- 1. SSH service unit ---"
systemctl cat ssh.service

echo
echo "--- 2. SSH service effective properties ---"
systemctl show ssh.service \
  -p LoadState \
  -p ActiveState \
  -p SubState \
  -p ExecStart \
  -p ExecStartPre \
  -p RuntimeDirectory \
  -p RuntimeDirectoryMode \
  -p User \
  -p Group \
  --no-pager

echo
echo "--- 3. Runtime privilege separation directory ---"
if [ -e /run/sshd ]; then
    stat -c '%A %U:%G %n' /run/sshd
else
    echo "/run/sshd DOES NOT EXIST"
fi

echo
echo "--- 4. SSH configuration include order ---"
grep -nE '^[[:space:]]*(Include|Match|Port|AddressFamily|ListenAddress|PermitRootLogin|PasswordAuthentication|PubkeyAuthentication|KbdInteractiveAuthentication|AuthenticationMethods)' \
  /etc/ssh/sshd_config \
  /etc/ssh/sshd_config.d/*.conf 2>/dev/null

echo
echo "--- 5. SSH socket activation dependencies ---"
systemctl list-dependencies ssh.socket --no-pager

echo
echo "SSH_CONFIGURATION_CHANGED=NO"
echo "RUNTIME_DIRECTORY_CREATED=NO"
echo "SERVICE_RESTARTED=NO"
```

`/run/sshd` は、`ssh.service` が起動するときに systemd が作ります（`RuntimeDirectory`）。設定のファイルは `00-local-hardening.conf`、`50-cloud-init.conf` の順に読まれ、OpenSSH は最初に設定された値を使うので、`PasswordAuthentication no` が優先されます。SSH の設定は変えません。

# 第4章　認証の設計

## 4.1　組み込む場所

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: API AUTHENTICATION IMPLEMENTATION PRECHECK ====="

echo
echo "--- 1. Main application structure ---"
sed -n '1,260p' app/main.py

echo
echo "--- 2. API route declarations ---"
grep -RniE \
'^[[:space:]]*(@router\.|router[[:space:]]*=|include_router|def |async def )' \
app/api app/main.py 2>/dev/null

echo
echo "--- 3. Authentication and security references ---"
grep -RniE \
'HTTPBearer|HTTPAuthorizationCredentials|OAuth2|APIKey|Depends|Security\(|middleware|exception_handler|status_code' \
app --include='*.py' 2>/dev/null

echo
echo "--- 4. API schema files ---"
find app/schemas -maxdepth 2 -type f -name '*.py' -printf '%p\n' | sort

echo
echo "--- 5. Test directory structure ---"
find . -maxdepth 3 -type f \
  \( -path './tests/*' -o -name 'conftest.py' \) \
  -printf '%p\n' | sort | head -200

echo
echo "--- 6. Existing API test references ---"
grep -RniE \
'/api/v1/analysis|/api/v1/wazuh|/health|TestClient|AsyncClient|Authorization|401|403' \
tests --include='*.py' 2>/dev/null | head -200

echo
echo "--- 7. Installed test dependencies ---"
./venv/bin/python -m pip show pytest pytest-asyncio httpx fastapi pydantic-settings 2>/dev/null \
  | grep -E '^(Name|Version):'

echo
echo "--- 8. Service status ---"
systemctl is-active ai-defense-manager.service
systemctl show ai-defense-manager.service -p MainPID -p ActiveState -p SubState --no-pager

echo
echo "SOURCE_FILES_CHANGED=NO"
echo "TESTS_EXECUTED=NO"
echo "DATABASE_ACCESSED=NO"
echo "OLLAMA_ACCESSED=NO"
echo "WAZUH_RELAY_ACCESSED=NO"
```

- API のルーターは2つ（`/api/v1`：AI の分析、`/api/v1/wazuh`：Wazuh のイベントの取得・分析）
- 認証のミドルウェア・`Depends`・`HTTPBearer` などはまだ無い
- `/health` はルーターの外にあり、認証から切り離せる
- 本文の大きさの制限のミドルウェアは残せる
- `tests/` のディレクトリは無い

## 4.2　決めた設計

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: API AUTHENTICATION DESIGN AUDIT ====="

echo
echo "--- 1. Analysis API ---"
sed -n '1,220p' app/api/analysis.py

echo
echo "--- 2. Wazuh API ---"
sed -n '1,240p' app/api/wazuh.py

echo
echo "--- 3. Application settings (secret values redacted) ---"
sed -n '1,180p' app/core/config.py \
  | sed -E '/token|secret|password|credential|api_key/I s/(=).*/\1[REDACTED]/'

echo
echo "--- 4. Project dependency files ---"
for FILE in pyproject.toml requirements.txt requirements-dev.txt setup.cfg tox.ini pytest.ini; do
    if [ -f "$FILE" ]; then
        echo "[$FILE]"
        grep -niE 'fastapi|starlette|pydantic|httpx|pytest|test|uvicorn|cryptography' "$FILE" \
          | sed -E 's/(token|password|secret|key)[^=]*=.*/\1=[REDACTED]/I'
    fi
done

echo
echo "--- 5. Project root files ---"
find . -maxdepth 2 -type f \
  ! -path './venv/*' \
  ! -path './.git/*' \
  -printf '%p\n' | sort | head -160

echo
echo "--- 6. FastAPI documentation routes ---"
./venv/bin/python - <<'PY'
from app.main import app

for route in app.routes:
    methods = sorted(getattr(route, "methods", []) or [])
    print(
        "PATH=", getattr(route, "path", "[unknown]"),
        "METHODS=", ",".join(methods),
        "NAME=", getattr(route, "name", "[unknown]"),
    )

print("DOCS_URL=", app.docs_url)
print("REDOC_URL=", app.redoc_url)
print("OPENAPI_URL=", app.openapi_url)
PY

echo
echo "--- 7. Test tooling availability ---"
for PACKAGE in pytest pytest_asyncio; do
    ./venv/bin/python -c \
      "import importlib.util; print('$PACKAGE:', 'AVAILABLE' if importlib.util.find_spec('$PACKAGE') else 'NOT_INSTALLED')"
done

echo
echo "--- 8. Service state ---"
systemctl is-active ai-defense-manager.service
ss -lntp '( sport = :8000 )'

echo
echo "SOURCE_FILES_CHANGED=NO"
echo "DATABASE_ACCESSED=NO"
echo "OLLAMA_ACCESSED=NO"
echo "WAZUH_RELAY_ACCESSED=NO"
echo "SERVICE_RESTARTED=NO"
```

| 対象 | いま | 方針 |
|---|---|---|
| AI の分析の API | 認証なし | 認証が要る（`analyze`） |
| Wazuh のイベントの取得 | 認証なし | 認証が要る（`read`） |
| Wazuh の分析 | 認証なし | 認証が要る（`analyze`） |
| `/health` | 認証なし | そのまま |
| `/docs`・`/redoc`・`/openapi.json` | 認証なし | 本番では無効にする |
| クライアントごとの失効 | 無い | 作る |
| 権限の分離 | 無い | 作る（`read`・`analyze`） |

トークンの方式は次のとおりです。

- 推測できない乱数の Bearer のトークンを、クライアントごとに発行する
- SQLite には、トークンそのものではなく SHA-256 のハッシュだけを保存する
- 比べるときは `hmac.compare_digest` を使う
- 有効期限・失効を持たせる
- Relay のトークンとは完全に分ける
- LLM に認証の情報や実行の権限を渡さない
- API は `127.0.0.1:8000` のままにし、ほかの VM から使うときは、TLS のついた入口を別に用意する

# おわりに

第56部で、API の認証を作る前の点検をし、設計を決めました。

| 項目 | 結果 |
|---|---|
| API | 認証・認可が無い。`127.0.0.1:8000` だけ |
| アカウント | `aidefense` は管理者、`ai-defense` はサービス専用（権限は分かれている） |
| 認証の情報 | ファイルの権限で守っている（`root:ai-defense`・`640`） |
| ネットワーク | VM 230 の中にファイアウォールのルールは無い（課題）。SSH はソケットで起動、パスワードの認証は無効 |
| 認証の設計 | クライアントごとの Bearer のトークン（`read`・`analyze`）、ハッシュで保存、失効・期限あり、ドキュメントの API は無効 |

次の第57部で、トークンによる認証を作り、独立した環境で試します。
