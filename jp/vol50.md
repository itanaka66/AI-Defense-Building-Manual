---
title: "AI自律型サイバー防御システム 構築マニュアル 第3巻"
subtitle: "第50部　新しいコードの反映とVM 230の固定のアドレス"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第3巻の第50部です。第49部までで、VM 220 の Relay と VM 230 の AI Defense Manager のコードを直し、Relay だけを再起動しました。ここでは次のことを行います。

1. VM 230 の `ai-defense-manager.service` を再起動し、新しいコードを読み込ませる
2. VM 230 のアドレスを、DHCP の `192.168.0.33` から、固定の `192.168.0.221` に変える（DHCP は使わない）
3. VM 220 の Relay に残っていた古いアドレス（接続を許すクライアント）を、新しいアドレスに直す

VM 220（`192.168.0.220`）と並びの番号にすると、管理しやすくなります。

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）
  - **VM 230（コンソール）**：Proxmox の画面の VM 230 の Console から root でログインしたもの
  - **VM 220**：security-core（root）

# 第1章　AI Defense Manager を再起動する

## 1.1　再起動

AI Defense Manager のサービスだけを再起動します。この時点ではアドレスは `192.168.0.33` のままです。

> **実行先：VM 230**

```bash
echo "===== VM230: APPROVED AI DEFENSE MANAGER RESTART ====="

echo
echo "--- Restart service ---"
systemctl restart ai-defense-manager.service
echo "RESTART_EXIT=$?"

echo
echo "--- Active state ---"
systemctl is-active ai-defense-manager.service

echo
echo "--- Service status ---"
systemctl status ai-defense-manager.service --no-pager -l

echo
echo "--- Process metadata ---"
systemctl show ai-defense-manager.service \
  -p MainPID \
  -p ActiveState \
  -p SubState \
  -p User \
  -p WorkingDirectory

echo
echo "--- Local health endpoint ---"
curl --max-time 5 -sS -i http://127.0.0.1:8000/health

echo
echo "NETWORK_CONFIGURATION_CHANGED=NO"
echo "WAZUH_RELAY_REQUEST=NO"
echo "OLLAMA_REQUEST=NO"
echo "DATABASE_ACCESSED=NO"
```

再起動は成功し、systemd は `active (running)` でしたが、`/health` にはつながりませんでした。再起動してから約 15ms で確かめたため、Uvicorn がポート 8000 で待ち受けを始める前だったと考えられます。

## 1.2　起動を確かめる

> **実行先：VM 230**

```bash
echo "===== VM230: POST-RESTART API HEALTH VERIFICATION ====="

echo
echo "--- Service state ---"
systemctl is-active ai-defense-manager.service

echo
echo "--- Listener port 8000 ---"
ss -lntp '( sport = :8000 )'

echo
echo "--- Health endpoint retry ---"
for i in 1 2 3 4 5; do
  echo "ATTEMPT=$i"
  curl --max-time 3 -sS -i http://127.0.0.1:8000/health
  CURL_STATUS=$?
  echo "CURL_EXIT=$CURL_STATUS"
  if [ "$CURL_STATUS" -eq 0 ]; then
    break
  fi
  sleep 2
done

echo
echo "--- Recent service logs ---"
journalctl -u ai-defense-manager.service -n 40 --no-pager

echo
echo "--- Process metadata ---"
systemctl show ai-defense-manager.service \
  -p MainPID -p ActiveState -p SubState

echo
echo "WAZUH_RELAY_REQUEST=NO"
echo "OLLAMA_REQUEST=NO"
echo "DATABASE_ACCESSED=NO"
```

| 項目 | 結果 |
|---|---|
| systemd | `active (running)` |
| MainPID | `1640` |
| Uvicorn の起動・アプリケーションの起動 | 成功 |
| 待ち受け | `127.0.0.1:8000` |
| `/health` | `HTTP 200` |
| バージョン | `0.1.0` |

これで VM 220 と VM 230 の両方で、第48部・第49部で直したコードが動いています。

# 第2章　VM 230 のアドレスを固定する

## 2.1　いまの設定

> **実行先：VM 230**

```bash
echo "===== VM230: NETWORK CONFIGURATION AUDIT ====="

echo
echo "--- Interface addresses ---"
ip -br address

echo
echo "--- Interface MAC ---"
ip link show enp6s18

echo
echo "--- Routing ---"
ip route

echo
echo "--- DHCP client configuration ---"
grep -RniE 'dhcp|192\.168\.0\.33|192\.168\.0\.221' \
  /etc/network/interfaces \
  /etc/network/interfaces.d \
  /etc/systemd/network \
  /etc/NetworkManager/system-connections \
  2>/dev/null

echo
echo "--- Current listener addresses ---"
ss -lntp

echo
echo "NETWORK_CONFIGURATION_CHANGED=NO"
```

VM 230 は DHCP で `192.168.0.33/24` を受け取っていました（NIC は `enp6s18`）。API は `127.0.0.1:8000` だけで待ち受けているので、アドレスを変えても API が外に出ることはありません。ただし、SSH は一時的に切れることがあります。

## 2.2　DNS と管理の方式

> **実行先：VM 230**

```bash
echo "===== VM230: STATIC IPv4 PREPARATION ====="

echo
echo "--- DNS ---"
resolvectl status enp6s18

echo
echo "--- Netplan files ---"
ls -la /etc/netplan 2>/dev/null
grep -RniE 'dhcp4|dhcp6|addresses|routes|gateway|nameservers|renderer' \
  /etc/netplan 2>/dev/null

echo
echo "--- Network management ---"
systemctl is-active systemd-networkd
systemctl is-active NetworkManager

echo
echo "--- Cloud-init ---"
cloud-init status --long 2>/dev/null

echo
echo "--- Current IPv4 and IPv6 ---"
ip -4 address show dev enp6s18
ip -6 address show dev enp6s18

echo
echo "CONFIGURATION_CHANGED=NO"
```

VM 230 は **Netplan と systemd-networkd** で管理され、`/etc/netplan/50-cloud-init.yaml` が `dhcp4: true` でした。DNS は `192.168.0.1`・`2404:1a8:7f01:a::3`・`2404:1a8:7f01:b::3` です。IPv6 はルーターの広告（RA）による自動の設定のまま残し、IPv4 だけを固定にします。

## 2.3　設定の全体と、アドレスの重なり

> **実行先：VM 230**

```bash
echo "===== VM230: STATIC IP PRECHANGE AUDIT ====="

echo
echo "--- Complete Netplan configuration ---"
cat /etc/netplan/50-cloud-init.yaml

echo
echo "--- Netplan configuration validation ---"
netplan get

echo
echo "--- IPv4 and IPv6 routes ---"
ip -4 route
ip -6 route

echo
echo "--- Networkd link status ---"
networkctl status enp6s18 --no-pager

echo
echo "--- Current DNS configuration ---"
resolvectl dns enp6s18
resolvectl domain enp6s18

echo
echo "--- Check whether arping is available ---"
command -v arping

echo
echo "--- Check target address 192.168.0.221 ---"
if command -v arping >/dev/null 2>&1; then
  arping -D -I enp6s18 -c 3 -w 5 192.168.0.221
  echo "ARPING_EXIT=$?"
else
  echo "ARPING_NOT_INSTALLED"
fi

echo
echo "NETWORK_CONFIGURATION_CHANGED=NO"
```

`arping` は入っていなかったので、ping と近隣のキャッシュで確かめます。

> **実行先：VM 230**

```bash
echo "===== VM230: TARGET IPv4 CONFLICT PRECHECK ====="

echo
echo "--- ICMP reachability ---"
ping -c 3 -W 2 192.168.0.221
echo "PING_EXIT=$?"

echo
echo "--- Neighbor cache ---"
ip neigh show 192.168.0.221

echo
echo "--- Current interface and gateway ---"
ip -br address show enp6s18
ip route show default

echo
echo "NETWORK_CONFIGURATION_CHANGED=NO"
```

`192.168.0.221` からは ping の応答が無く、近隣のキャッシュは `FAILED` でした。使われている様子はありません（ICMP に答えない機器や止まっている機器があり得るので、重なりが無いとまでは言えません）。

| 項目 | 変えたあと |
|---|---|
| IPv4 | `192.168.0.221/24`（固定） |
| ゲートウェイ | `192.168.0.1` |
| IPv4 の DHCP | 無効 |
| IPv6 | RA による自動の設定のまま |
| DNS | いまの3つのアドレスのまま |
| DNS の検索のドメイン | `iptvf.jp` のまま |

## 2.4　設定のファイルを作る

設定のファイルを控えてから書き換えます。この段階では**設定を適用せず、インターフェースも再起動しません**。

> **実行先：VM 230**

```bash
echo "===== VM230: STATIC IPv4 CONFIGURATION PREPARATION ====="

BACKUP_DIR="/var/backups/ai-defense-manager/netplan-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BACKUP_DIR"

echo
echo "--- Backup original configuration ---"
cp -a /etc/netplan/50-cloud-init.yaml "$BACKUP_DIR/50-cloud-init.yaml"
sha256sum /etc/netplan/50-cloud-init.yaml "$BACKUP_DIR/50-cloud-init.yaml"

echo
echo "--- Write static IPv4 configuration ---"
cat > /tmp/50-cloud-init.yaml.new <<'YAML'
network:
  version: 2
  ethernets:
    enp6s18:
      dhcp4: false
      dhcp6: false
      accept-ra: true
      addresses:
        - 192.168.0.221/24
      routes:
        - to: default
          via: 192.168.0.1
      nameservers:
        addresses:
          - 192.168.0.1
          - 2404:1a8:7f01:a::3
          - 2404:1a8:7f01:b::3
        search:
          - iptvf.jp
YAML

install -o root -g root -m 600 \
  /tmp/50-cloud-init.yaml.new \
  /etc/netplan/50-cloud-init.yaml

echo
echo "--- New configuration ---"
cat /etc/netplan/50-cloud-init.yaml

echo
echo "--- Netplan parse validation ---"
netplan get

echo
echo "--- Netplan generation validation ---"
netplan generate
echo "NETPLAN_GENERATE_EXIT=$?"

echo
echo "--- Backup location ---"
echo "$BACKUP_DIR"

echo
echo "NETWORK_APPLIED=NO"
echo "INTERFACE_RESTARTED=NO"
```

元の設定の控え（SHA256 一致）、Netplan の構文の検査、`netplan generate`（終了コード `0`）は、すべて成功しました。

## 2.5　`netplan try` で適用する

アドレスが変わると SSH が切れるので、**Proxmox の画面の VM 230 の Console** で実行します。`netplan try` は適用したあとに確認を求め、確認しなければ元に戻ります。

> **実行先：VM 230（コンソール）**

```bash
echo "===== VM230: STATIC IPv4 APPLY WITH ROLLBACK ====="

echo
echo "--- Confirm current and target configuration ---"
ip -br address show enp6s18
cat /etc/netplan/50-cloud-init.yaml

echo
echo "--- Apply using netplan try ---"
netplan try --timeout 120

echo
echo "--- Apply command exit status ---"
echo "NETPLAN_TRY_EXIT=$?"

echo
echo "--- Current IPv4 address ---"
ip -4 address show dev enp6s18

echo
echo "--- Default route ---"
ip -4 route show default

echo
echo "CHECK_API_AFTER_NETWORK_CHANGE=REQUIRED"
```

> **重要：** `netplan try` が確認を求めたら、アドレスが `.221` になって通信できることを確かめてから確定します。`.33` のままなら確定しません。

`netplan try` は正常に終わり、設定は確定されました。自動で元に戻ることはありませんでした。

## 2.6　適用したあとを確かめる

> **実行先：VM 230（コンソール）**

```bash
echo "===== VM230: STATIC IPv4 POST-APPLY VERIFICATION ====="

echo
echo "--- IPv4 address ---"
ip -4 address show dev enp6s18

echo
echo "--- DHCP status in Netplan ---"
netplan get

echo
echo "--- Default route ---"
ip -4 route show default

echo
echo "--- IPv6 status ---"
ip -6 address show dev enp6s18
ip -6 route show default

echo
echo "--- DNS ---"
resolvectl status enp6s18

echo
echo "--- Gateway connectivity ---"
ping -c 3 -W 2 192.168.0.1

echo
echo "--- API listener ---"
ss -lntp '( sport = :8000 )'

echo
echo "--- API health ---"
curl --max-time 5 -sS -i http://127.0.0.1:8000/health

echo
echo "--- Service state ---"
systemctl is-active ai-defense-manager.service

echo
echo "NETWORK_CONFIGURATION_CHANGED=YES"
echo "WAZUH_RELAY_REQUEST=NO"
echo "OLLAMA_REQUEST=NO"
echo "DATABASE_ACCESSED=NO"
```

| 確かめたこと | 結果 |
|---|---|
| IPv4 | `192.168.0.221/24`（有効期限 `forever`） |
| IPv4 の DHCP | 無効 |
| 既定の経路 | `192.168.0.1`、ゲートウェイへの ping は 3/3 成功 |
| IPv6 の RA | 正常 |
| DNS | 3つのアドレスで正常 |
| API の待ち受け | `127.0.0.1:8000` |
| `/health` | `HTTP 200` |
| systemd | `active` |

# 第3章　Relay の許可するアドレスを直す

## 3.1　古いアドレスが残っているところ

VM 220 の Relay は VM 230 から接続される側なので、VM 230 の古いアドレスが設定に残っていないかを調べます。

> **実行先：VM 220**

```bash
echo "===== VM220: VM230 OLD IP REFERENCE AUDIT ====="

echo
echo "--- Relay application references ---"
grep -RInE \
  '192\.168\.0\.(33|221)' \
  /opt/ai-defense-relay \
  --exclude='*.pyc' \
  2>/dev/null

echo
echo "--- Systemd unit references ---"
grep -nE '192\.168\.0\.(33|221)' \
  /etc/systemd/system/ai-defense-relay.service \
  /etc/systemd/system/ai-defense-relay.service.d/* \
  2>/dev/null

echo
echo "--- Relay service metadata (environment values excluded) ---"
systemctl show ai-defense-relay.service \
  -p MainPID \
  -p ActiveState \
  -p SubState \
  -p User \
  -p WorkingDirectory \
  -p FragmentPath

echo
echo "--- Current Relay listener ---"
ss -lntp '( sport = :8765 )'

echo
echo "CONFIGURATION_CHANGED=NO"
echo "NETWORK_REQUESTS=NO"
echo "CREDENTIALS_DISPLAYED=NO"
```

`/opt/ai-defense-relay/relay.py` の16行目に、`ALLOWED_CLIENT = "192.168.0.33"` が残っていました。

## 3.2　どう使われているか

> **実行先：VM 220**

```bash
echo "===== VM220: RELAY CLIENT IP AUTHORIZATION AUDIT ====="

cd /opt/ai-defense-relay || true

echo
echo "--- ALLOWED_CLIENT definition and references ---"
grep -n -C 8 'ALLOWED_CLIENT' relay.py

echo
echo "--- Request client address handling ---"
grep -n -C 5 -E 'client\.host|remote_addr|X-Forwarded-For|request\.client' relay.py

echo
echo "--- Source metadata and current hash ---"
stat -c 'owner=%U:%G mode=%a size=%s' relay.py
sha256sum relay.py

echo
echo "SOURCE_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
```

Relay は次の2段でクライアントを確かめています。

1. 接続元の IP アドレスが `ALLOWED_CLIENT` と一致すること
2. `Authorization: Bearer ...` のトークンが一致すること

いまのままでは、VM 230 の新しいアドレスからの接続が断られます。変えるのは `relay.py` の1行だけで、API のトークン・Wazuh の設定・許可した項目・待ち受けのアドレスとポートは変えません。

## 3.3　1行を直して再起動する

控えを作り、変わったのが1行だけであること・Python の構文・ファイルの権限を確かめてから、Relay を再起動します。

> **実行先：VM 220**

```bash
echo "===== VM220: UPDATE ALLOWED CLIENT IP ====="

cd /opt/ai-defense-relay || true

echo
echo "--- Create verified backup and update exactly one line ---"

python3 - <<'PY'
from pathlib import Path
from datetime import datetime
import shutil
import hashlib
import os
import sys

src = Path("/opt/ai-defense-relay/relay.py")
backup_dir = Path("/var/backups/ai-defense-relay/20261123-client-ip-1403")
backup = backup_dir / "relay.py"

if not src.is_file():
    print("ERROR: source file missing")
    sys.exit(1)

original = src.read_text(encoding="utf-8")
old = 'ALLOWED_CLIENT = "192.168.0.33"'
new = 'ALLOWED_CLIENT = "192.168.0.221"'

if original.count(old) != 1:
    print(f"ERROR: expected exactly one old setting, found {original.count(old)}")
    sys.exit(1)

if 'ALLOWED_CLIENT = "192.168.0.221"' in original:
    print("ERROR: target setting already exists")
    sys.exit(1)

backup_dir.mkdir(parents=True, exist_ok=False)
shutil.copy2(src, backup)

original_hash = hashlib.sha256(src.read_bytes()).hexdigest()
backup_hash = hashlib.sha256(backup.read_bytes()).hexdigest()

if original_hash != backup_hash:
    print("ERROR: backup hash mismatch; source not changed")
    sys.exit(1)

updated = original.replace(old, new, 1)
compile(updated, str(src), "exec")

tmp = src.with_suffix(".py.tmp")
tmp.write_text(updated, encoding="utf-8")
os.chown(tmp, src.stat().st_uid, src.stat().st_gid)
os.chmod(tmp, src.stat().st_mode)
os.replace(tmp, src)

final = src.read_text(encoding="utf-8")
if final.count(new) != 1 or old in final:
    print("ERROR: post-write verification failed")
    sys.exit(1)

print("BACKUP_PATH=" + str(backup))
print("BACKUP_SHA256=" + backup_hash)
print("ORIGINAL_SHA256=" + original_hash)
print("UPDATED_SHA256=" + hashlib.sha256(src.read_bytes()).hexdigest())
print("CLIENT_IP_CHANGE=192.168.0.33 -> 192.168.0.221")
print("PYTHON_SYNTAX=PASS")
print("FILE_METADATA=" + str(src.stat().st_mode & 0o777))
print("BACKUP_INTEGRITY=PASS")
print("SOURCE_UPDATE=PASS")
PY

PATCH_STATUS=$?
echo "PATCH_EXIT=$PATCH_STATUS"

if [ "$PATCH_STATUS" -eq 0 ]; then
    echo
    echo "--- Restart approved Relay service ---"
    systemctl restart ai-defense-relay.service
    echo "RESTART_EXIT=$?"

    echo
    echo "--- Service state ---"
    systemctl is-active ai-defense-relay.service
    systemctl status ai-defense-relay.service --no-pager -l | head -25

    echo
    echo "--- Listener ---"
    ss -lntp '( sport = :8765 )'

    echo
    echo "--- Final source verification ---"
    grep -n '^ALLOWED_CLIENT' /opt/ai-defense-relay/relay.py
    sha256sum /opt/ai-defense-relay/relay.py
else
    echo "SERVICE_RESTARTED=NO"
fi

echo
echo "WAZUH_INDEXER_REQUEST=NO"
echo "VM230_API_REQUEST=NO"
echo "DATABASE_ACCESSED=NO"
```

`ALLOWED_CLIENT = "192.168.0.221"` に変わり、控えの SHA256 は一致、構文の検査は合格、権限は `640` のまま、再起動は終了コード `0`、状態は `active` でした。

## 3.4　待ち受けを確かめる

再起動の直後の `ss` には 8765 の待ち受けがまだ出ていなかったので、少し待ってから確かめます。

> **実行先：VM 220**

```bash
echo "===== VM220: RELAY POST-RESTART LISTENER VERIFICATION ====="

echo
echo "--- Wait briefly for service initialization ---"
sleep 3

echo
echo "--- Service state and process ---"
systemctl is-active ai-defense-relay.service
systemctl show ai-defense-relay.service \
  -p MainPID -p ActiveState -p SubState

echo
echo "--- TCP listener ---"
ss -lntp '( sport = :8765 )'

echo
echo "--- Recent service journal ---"
journalctl -u ai-defense-relay.service -n 20 --no-pager

echo
echo "--- Authorized client setting ---"
grep -n '^ALLOWED_CLIENT' /opt/ai-defense-relay/relay.py

echo
echo "SOURCE_MODIFIED=NO"
echo "WAZUH_INDEXER_REQUEST=NO"
echo "VM230_API_REQUEST=NO"
echo "DATABASE_ACCESSED=NO"
```

| 項目 | 結果 |
|---|---|
| Relay | `active (running)`、MainPID `17962` |
| 待ち受け | `192.168.0.220:8765` |
| 許可するクライアント | `192.168.0.221` |

# おわりに

第50部で、新しいコードを VM 230 に反映し、VM 230 を固定のアドレスにしました。

| 項目 | 結果 |
|---|---|
| VM 230 のサービス | 再起動し、新しいコードで動いている（`/health` は `HTTP 200`） |
| VM 230 のアドレス | `192.168.0.221/24`（固定、DHCP は使わない）。設定の控えは `/var/backups/ai-defense-manager/netplan-…` |
| Relay の許可するクライアント | `192.168.0.33` → `192.168.0.221` |
| 構成 | VM 220 `192.168.0.220`（Wazuh・Relay :8765）、VM 230 `192.168.0.221`（AI Defense Manager :8000、localhost だけ） |

次の第51部では、VM 230 から VM 220 への TLS と認証を確かめ、実際のアラートを取ってみます。
