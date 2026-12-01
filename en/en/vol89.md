---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 89: Setting Up the Mail Relay Server"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 89 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". In Part 88 we built a place for notifications before they are sent (the Outbox). Here we decide where notifications go, and get the server that relays mail into a usable state.

| Decision | Details |
|---|---|
| Notification method | email (SMTP) |
| Relay server | the existing Postfix (`192.168.0.155`); no external mail service or new SMTP server is added |
| Encryption | STARTTLS on port 587, with certificate verification |
| Credentials | not stored in the DB; managed in a dedicated file |

In this part we fix Postfix's start failure on its side and go as far as confirming that VM 230 can connect over TLS. No mail is sent.

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root)
  - **Postfix server**: `192.168.0.155` (root; the prompt is `root@postfix`)

> **Caution:** Check Postfix's settings (`postconf` and the like) on the Postfix server, and check connections on VM 230. Confirm where you are from the prompt.

# Chapter 1: Deciding How to Send

> **Run on: VM 230**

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

For sending notifications, the existing `httpx 0.28.1` can be used, but there was no mechanism for managing notification destinations or notification credentials. Settings can be passed as environment variables beginning with `AIDM_`, without relying on a `.env` file. In the original build, the first notification destination was made **email (SMTP)**, using the Postfix running on `192.168.0.155` as the relay server.

# Chapter 2: Why Postfix Cannot Be Reached

## 2.1 Connecting from VM 230

> **Run on: VM 230**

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

From VM 230 (`192.168.0.221`), none of Postfix's (`192.168.0.155`) SMTP ports 25, 465 or 587 could be reached.

## 2.2 The State of Postfix

> **Run on: Postfix server**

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

Postfix had failed to start. The cause was the following setting.

```text
inet_interfaces = 192.168.0.155, 127.0.0.1
fatal: parameter inet_interfaces: no local interface found for 192.168.0.155
```

This was because `192.168.0.155` had not yet been assigned to the interface when Postfix started. Now `192.168.0.155/24` is assigned to `eth0`.

> **Run on: Postfix server**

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

`postfix check` now succeeds.

## 2.3 How the Network Starts

> **Run on: Postfix server**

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

> **Run on: Postfix server**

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

The network settings are in `/etc/network/interfaces` (ifupdown2), and both `networking` and `systemd-networkd` were running. In addition, there was the following configuration error.

```text
/etc/network/interfaces: line9:
iface eth0: unsupported address method 'auto'
```

> **Run on: Postfix server**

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

IPv4 is set statically with ifupdown2, and IPv6 was written as `inet6 auto`, but on this server the IPv6 address and default route were correctly set by the kernel from router advertisements (RA).

# Chapter 3: Fixing Postfix

## 3.1 Fixing the IPv6 Setting

We remove only the `inet6 auto` line and leave it to the kernel's automatic configuration from RA. The static IPv4 address, gateway, IPv6 address and RA settings are not changed, and the network is not restarted.

> **Run on: Postfix server**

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

The `ifquery` error disappeared, and IPv4 `192.168.0.155/24` and the IPv6 address stayed as they were. A backup of the original settings was also taken.

## 3.2 Fixing Postfix's Start Order

> **Run on: Postfix server**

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

Postfix's systemd unit only waited for `network.target`, not for interface configuration to complete. We add an override just for Postfix so that it starts after `networking.service`.

```ini
[Unit]
Wants=networking.service
After=networking.service
```

> **Run on: Postfix server**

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

Postfix became `active (running)` and started listening on the SMTP Submission port **587** (`192.168.0.155:587` and `127.0.0.1:587`). It does not listen on 25 or 465.

# Chapter 4: Checking with TLS

## 4.1 From Inside the Postfix Server

> **Run on: Postfix server**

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

STARTTLS on 587 and TLS 1.3 worked, the certificate matched `smtp-relay.easywrider.com`, and it was `Verification: OK`.

## 4.2 From VM 230

> **Run on: VM 230**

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

| Item checked | Result |
|---|---|
| TCP 587 | reachable |
| TLS | 1.3 |
| Certificate | `smtp-relay.easywrider.com`, verification `OK` |

# Closing Notes

In Part 89 we got the mail relay server (Postfix) into a usable state.

| Item | Result |
|---|---|
| Notification method | email (SMTP, port 587, STARTTLS) |
| Postfix start failure | the `inet_interfaces` address did not exist yet at startup |
| Fix | removed `inet6 auto` from `/etc/network/interfaces`, and made Postfix start after `networking.service` |
| From VM 230 | TCP 587, TLS 1.3 and certificate verification succeeded |

In the next part, Part 90, we build the mail sending component and the notification worker, set up Postfix authentication, and send one test email.
