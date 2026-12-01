---
title: "AI自律型サイバー防御システム 構築マニュアル 第4巻"
subtitle: "第89部　メールの中継のサーバーを整える"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第4巻の第89部です。第88部で、通知を送る前の置き場（Outbox）を作りました。ここでは、通知の送り先を決め、メールを中継するサーバーを使える状態にします。

| 決めたこと | 内容 |
|---|---|
| 通知の方式 | メール（SMTP） |
| 中継のサーバー | 既存の Postfix（`192.168.0.155`）。外部のメールのサービスや新しい SMTP のサーバーは足さない |
| 暗号化 | 587番ポートの STARTTLS。証明書を検証する |
| 認証情報 | DB には保存せず、専用のファイルで管理する |

この部では、Postfix の側の起動の失敗を直し、VM 230 から TLS でつながることを確かめるところまでを行います。メールは送りません。

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）
  - **Postfix のサーバー**：`192.168.0.155`（root。プロンプトは `root@postfix`）

> **注意：** Postfix の設定の確認（`postconf` など）は Postfix のサーバーで、接続の確認は VM 230 で行います。プロンプトで実行先を確かめてください。

# 第1章　送り方を決める

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== CONFIGURATION SOURCE ====="
sed -n '1,180p' app/core/config.py

echo
echo "===== EXISTING HTTP SERVICE PATTERN ====="
sed -n '140,215p' app/services/wazuh_relay.py

echo
echo "===== CONFIGURATION TESTS ====="
find tests -maxdepth 1 -type f -name '*config*' -printf '%f\n' | sort

echo
echo "===== ENVIRONMENT FILE METADATA ONLY ====="
for f in .env /etc/ai-defense-manager/credentials; do
  if [ -e "$f" ]; then
    stat -c '%n type=%F mode=%a owner=%U:%G' "$f"
  fi
done

echo
echo "===== PYTEST CONFIGURATION ====="
ls -l pytest.ini pyproject.toml setup.cfg 2>/dev/null
```

通知の送信には、既存の `httpx 0.28.1` が使えますが、通知先や通知用の認証情報を管理する仕組みはありませんでした。設定は `AIDM_` で始まる環境変数で渡せ、`.env` のファイルには頼っていません。構築時は、最初の通知先を**メール（SMTP）**にし、`192.168.0.155` で動いている Postfix を中継のサーバーとして使うことにしました。

# 第2章　Postfix につながらない原因

## 2.1　VM 230 からの接続

> **実行先：VM 230**

```bash
echo "===== SMTP PORT CONNECTIVITY ====="
for port in 25 465 587; do
  timeout 3 bash -c ":</dev/tcp/192.168.0.155/$port" \
    >/dev/null 2>&1
  rc=$?
  case "$rc" in
    0) echo "192.168.0.155:$port TCP=OPEN" ;;
    *) echo "192.168.0.155:$port TCP=UNAVAILABLE" ;;
  esac
done

echo
echo "===== SMTP GREETING (PORT 25) ====="
timeout 4 bash -c '
  exec 3<>/dev/tcp/192.168.0.155/25
  IFS= read -r -t 3 line <&3
  printf "%s\n" "$line"
' 2>/dev/null | head -3

echo
echo "===== POSTFIX RELATED LOCAL CONFIG (NO SECRETS) ====="
grep -R -nE '^(myhostname|myorigin|mydestination|mynetworks|inet_interfaces|smtpd_tls_security_level|smtpd_sasl_auth_enable|relayhost)[[:space:]]*=' \
  /etc/postfix/main.cf 2>/dev/null \
  | sed -E 's/^(mynetworks|relayhost)=.*/\1=<configured>/' \
  | head -30
```

VM 230（`192.168.0.221`）から Postfix（`192.168.0.155`）の SMTP のポート 25・465・587 のどれにもつながりませんでした。

## 2.2　Postfix の状態

> **実行先：Postfix のサーバー**

```bash
echo "===== POSTFIX SERVICE ====="
systemctl is-active postfix
systemctl status postfix --no-pager -l | head -25

echo
echo "===== SMTP LISTEN SOCKETS ====="
ss -lntp | grep -E ':(25|465|587)\b' || true

echo
echo "===== POSTFIX CONFIGURATION ====="
postconf -n 2>/dev/null | grep -E \
'^(myhostname|myorigin|mydestination|mynetworks|inet_interfaces|inet_protocols|smtpd_tls_security_level|smtpd_sasl_auth_enable|submission|smtps|relayhost)[[:space:]]*=' \
| sed -E 's/^(mynetworks|relayhost)[[:space:]]*=.*/\1 = <configured>/'

echo
echo "===== HOST IP ADDRESSES ====="
ip -brief address
```

Postfix は起動に失敗していました。原因は次の設定です。

```text
inet_interfaces = 192.168.0.155, 127.0.0.1
fatal: parameter inet_interfaces: no local interface found for 192.168.0.155
```

Postfix が起動したときに、`192.168.0.155` がまだインターフェースに割り当てられていなかったためです。今は `eth0` に `192.168.0.155/24` が割り当てられています。

> **実行先：Postfix のサーバー**

```bash
echo "===== CURRENT POSTFIX CHECK ====="
postfix check
echo "POSTFIX_CHECK_EXIT=$?"

echo
echo "===== INTERFACE ADDRESS ====="
ip -4 address show dev eth0

echo
echo "===== NETWORK SERVICES ====="
systemctl is-active networking systemd-networkd NetworkManager 2>/dev/null || true

echo
echo "===== POSTFIX STARTUP JOURNAL ====="
journalctl -u postfix -b --no-pager -o short-iso | tail -25

echo
echo "===== POSTFIX SYSTEMD DEPENDENCIES ====="
systemctl show postfix \
  -p After -p Wants -p Requires -p ExecStartPre
```

`postfix check` は今は成功します。

## 2.3　ネットワークの起動の作り

> **実行先：Postfix のサーバー**

```bash
echo "===== WAIT-ONLINE SERVICES ====="
systemctl is-enabled systemd-networkd-wait-online.service 2>/dev/null || true
systemctl is-active systemd-networkd-wait-online.service 2>/dev/null || true
systemctl status systemd-networkd-wait-online.service --no-pager -l 2>/dev/null | head -18

echo
echo "===== NETWORKD WAIT-ONLINE CONFIG ====="
systemctl cat systemd-networkd-wait-online.service 2>/dev/null | head -50

echo
echo "===== NETWORKD CONFIG FILES ====="
find /etc/systemd/network /etc/network -maxdepth 2 -type f \
  \( -name '*.network' -o -name '*.netdev' -o -name 'interfaces' \) \
  -print 2>/dev/null

echo
echo "===== NETWORKD ADDRESS STATE ====="
networkctl status eth0 --no-pager 2>/dev/null | head -30

echo
echo "===== POSTFIX CURRENT STATE ====="
systemctl is-active postfix || true
```

> **実行先：Postfix のサーバー**

```bash
echo "===== INTERFACES CONFIGURATION ====="
cat /etc/network/interfaces

echo
echo "===== NETWORKING SERVICE ====="
systemctl status networking --no-pager -l | head -25
systemctl cat networking | head -60

echo
echo "===== NETWORKD SERVICE ====="
systemctl status systemd-networkd --no-pager -l | head -25

echo
echo "===== NETWORKD MANAGED LINKS ====="
networkctl list --no-pager 2>&1 | head -25

echo
echo "===== NETWORK STARTUP LOG ====="
journalctl -b -u networking -u systemd-networkd \
  --no-pager -o short-iso | tail -45
```

ネットワークの設定は `/etc/network/interfaces`（ifupdown2）にあり、`networking` と `systemd-networkd` の両方が動いていました。さらに、次の設定の誤りがありました。

```text
/etc/network/interfaces: line9:
iface eth0: unsupported address method 'auto'
```

> **実行先：Postfix のサーバー**

```bash
echo "===== IFUPDOWN2 VERSION ====="
ifquery --version 2>&1 | head -5
dpkg-query -W ifupdown2 2>/dev/null

echo
echo "===== IPV6 CONFIGURATION SUPPORT ====="
ifquery --list 2>&1
ifquery eth0 2>&1 | head -35

echo
echo "===== IPV6 ADDRESS AND ROUTE ====="
ip -6 address show dev eth0
ip -6 route show

echo
echo "===== IPV6 SYSCTL ====="
sysctl net.ipv6.conf.eth0.disable_ipv6 \
       net.ipv6.conf.all.disable_ipv6 2>/dev/null

echo
echo "===== NETWORK CONFIGURATION REFERENCES ====="
grep -R -nE 'inet6|accept_ra|dhcp6|slaac|IPv6' \
  /etc/network /etc/ifupdown2 2>/dev/null | head -45
```

IPv4 は ifupdown2 で固定で設定し、IPv6 は `inet6 auto` と書かれていましたが、このサーバーでは IPv6 のアドレスと既定の経路が、ルーターの広告（RA）でカーネルによって正しく設定されていました。

# 第3章　Postfix を直す

## 3.1　IPv6 の設定を直す

`inet6 auto` の行だけを消し、カーネルの RA による自動の設定に任せます。IPv4 の固定のアドレス・ゲートウェイ・IPv6 のアドレス・RA の設定は変えず、ネットワークの再起動もしません。

> **実行先：Postfix のサーバー**

```bash
set -e

FILE=/etc/network/interfaces
BACKUP="/etc/network/interfaces.bak-$(date +%Y%m%d-%H%M%S)"

echo "===== BACKUP ====="
cp -a "$FILE" "$BACKUP"
echo "BACKUP_CREATED=$BACKUP"

echo
echo "===== REMOVE INVALID IPV6 STANZA ====="
sed -i '/^iface eth0 inet6 auto$/d' "$FILE"

echo
echo "===== UPDATED CONFIGURATION ====="
cat "$FILE"

echo
echo "===== IFUPDOWN2 CONFIGURATION CHECK ====="
ifquery --list
ifquery eth0

echo
echo "===== IPV4 ADDRESS STILL PRESENT ====="
ip -4 -brief address show dev eth0

echo
echo "===== IPV6 ADDRESS STILL PRESENT ====="
ip -6 -brief address show dev eth0
```

`ifquery` のエラーが消え、IPv4 `192.168.0.155/24` と IPv6 のアドレスはそのままでした。元の設定のバックアップも取りました。

## 3.2　Postfix の起動の順を直す

> **実行先：Postfix のサーバー**

```bash
echo "===== POSTFIX CONFIG CHECK ====="
postfix check 2>&1

echo
echo "===== POSTFIX UNIT ORDERING ====="
systemctl show postfix \
  -p After -p Before -p Wants -p Requires

echo
echo "===== POSTFIX UNIT CONTENT ====="
systemctl cat postfix | head -100

echo
echo "===== NETWORKING UNIT ORDERING ====="
systemctl show networking \
  -p ActiveState -p SubState -p Before -p After -p Wants

echo
echo "===== NETWORK STATUS ====="
systemctl is-active networking
ip -4 -brief address show dev eth0
ip -6 route show default

echo
echo "===== POSTFIX CURRENT STATE ====="
systemctl is-active postfix || true
```

Postfix の systemd のユニットは `network.target` しか待っておらず、インターフェースの設定が済むのを待っていませんでした。Postfix 専用の上書きの設定を足し、`networking.service` のあとに起動するようにします。

```ini
[Unit]
Wants=networking.service
After=networking.service
```

> **実行先：Postfix のサーバー**

```bash
set -e

echo "===== CREATE SYSTEMD OVERRIDE ====="
mkdir -p /etc/systemd/system/postfix.service.d

cat > /etc/systemd/system/postfix.service.d/network.conf <<'EOF'
[Unit]
Wants=networking.service
After=networking.service
EOF

echo
echo "===== RELOAD SYSTEMD ====="
systemctl daemon-reload

echo
echo "===== START POSTFIX ====="
systemctl start postfix

echo
echo "===== POSTFIX STATUS ====="
systemctl status postfix --no-pager -l | head -25

echo
echo "===== SMTP LISTENERS ====="
ss -lntp | grep -E ':(25|465|587)\b' || true

echo
echo "===== SERVICE STATE ====="
systemctl is-active postfix
```

Postfix は `active (running)` になり、SMTP の Submission のポート **587** で待ち受けを始めました（`192.168.0.155:587`・`127.0.0.1:587`）。25番・465番は待ち受けていません。

# 第4章　TLS で確かめる

## 4.1　Postfix のサーバーの中から

> **実行先：Postfix のサーバー**

```bash
echo "===== TCP 587 CONNECTIVITY ====="
timeout 5 bash -c 'cat < /dev/null > /dev/tcp/192.168.0.155/587' \
  && echo "TCP_587=CONNECTED" \
  || echo "TCP_587=FAILED"

echo
echo "===== SMTP STARTTLS TEST ====="
timeout 10 openssl s_client \
  -starttls smtp \
  -connect 192.168.0.155:587 \
  -servername smtp-relay.easywrider.com \
  -brief </dev/null 2>&1 | tail -20
```

587番の STARTTLS と TLS 1.3 が動き、証明書は `smtp-relay.easywrider.com` と一致し、`Verification: OK` でした。

## 4.2　VM 230 から

> **実行先：VM 230**

```bash
echo "===== EXECUTION HOST ====="
hostname -f
ip -4 -brief address

echo
echo "===== TCP 587 FROM VM230 ====="
timeout 5 bash -c 'cat < /dev/null > /dev/tcp/192.168.0.155/587' \
  && echo "TCP_587=CONNECTED" \
  || echo "TCP_587=FAILED"

echo
echo "===== SMTP STARTTLS FROM VM230 ====="
timeout 10 openssl s_client \
  -starttls smtp \
  -connect 192.168.0.155:587 \
  -servername smtp-relay.easywrider.com \
  -brief </dev/null 2>&1 | tail -15
```

| 確認した項目 | 結果 |
|---|---|
| TCP 587 | つながる |
| TLS | 1.3 |
| 証明書 | `smtp-relay.easywrider.com`、検証 `OK` |

# おわりに

第89部で、メールの中継のサーバー（Postfix）を使える状態にしました。

| 項目 | 結果 |
|---|---|
| 通知の方式 | メール（SMTP、587番・STARTTLS） |
| Postfix の起動の失敗 | `inet_interfaces` のアドレスが起動のときにまだ無かった |
| 対処 | `/etc/network/interfaces` の `inet6 auto` を消し、Postfix を `networking.service` のあとに起動 |
| VM 230 から | TCP 587・TLS 1.3・証明書の検証が成功 |

次の第90部では、メールを送る部品と通知のワーカーを作り、Postfix の認証を整えて、テストのメールを1通送ります。
