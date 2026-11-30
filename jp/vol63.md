---
title: "AI自律型サイバー防御システム 構築マニュアル 第3巻"
subtitle: "第63部　FSSの検証の鍵をProxmoxのホストに移す"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第3巻の第63部です。第62部で作った FSS の検証の鍵を、VM 230 の外の **Proxmox のホスト `pve` の `/root`**（root 専用）に移します。

1. 移す先の `pve` と、VM 230 からの経路を確かめる
2. `pve` の SSH のホストの鍵を、コンソールで見た値と照らし合わせてから、VM 230 に登録する
3. VM 230 に、`pve` へ移すためだけの SSH の鍵を作り、公開鍵を `pve` に制限付き（`restrict`）で登録する
4. 検証の鍵を移し、SHA-256 で一致を確かめる

SSH のホストの鍵の確認を無効にする方法は使いません。

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）
  - **pve**：Proxmox のホスト（root）。Proxmox の画面のノード `pve` の Shell（コンソール）

> **注意：** VM 230 のコマンドは、プロンプトが `root@ai-defense-manager` であることを確かめてから実行します。`pve` で実行すると、`pve` 自身への接続の確認になってしまいます。一般のユーザー（`aidefense`）で実行すると、root 専用の鍵が読めずに失敗します。

# 第1章　移す先と経路

## 1.1　`pve` の側

> **実行先：pve**

```bash
echo "===== PVE: FSS VERIFICATION KEY DESTINATION PREFLIGHT ====="

echo
echo "--- 1. Host identity ---"
hostname
id

echo
echo "--- 2. Network addresses ---"
ip -brief address

echo
echo "--- 3. SSH service state ---"
systemctl show ssh.service \
  -p ActiveState -p SubState -p MainPID 2>/dev/null ||
systemctl show sshd.service \
  -p ActiveState -p SubState -p MainPID 2>/dev/null

echo
echo "--- 4. SSH listening sockets ---"
ss -lntp | grep -E '(:22[[:space:]]|:22$)' || true

echo
echo "--- 5. Root directory permissions ---"
stat -c '%A %a %U:%G %n' /root

echo
echo "FSS_KEY_TRANSFERRED=NO"
echo "FILES_CREATED=NO"
echo "CONFIGURATION_MODIFIED=NO"
```

| 項目 | 結果 |
|---|---|
| `pve` の IP アドレス | `192.168.0.240` |
| VM 230 の IP アドレス | `192.168.0.221` |
| `pve` の SSH | 動いている、TCP 22 で待ち受け |
| `/root` | `root:root`・`700` |

## 1.2　VM 230 の側

> **実行先：VM 230**

```bash
echo "===== VM230: HOST IDENTITY AND PVE ROUTE CHECK ====="

echo
echo "--- 1. Confirm execution host ---"
hostname
ip -brief address

echo
echo "--- 2. Route to PVE ---"
ip route get 192.168.0.240

echo
echo "--- 3. Existing SSH identity metadata ---"
for f in /root/.ssh/id_ed25519 /root/.ssh/id_rsa \
         /root/.ssh/known_hosts; do
    if [ -e "$f" ]; then
        stat -c '%A %a %U:%G %s bytes %n' "$f"
    else
        echo "ABSENT: $f"
    fi
done

echo
echo "FSS_KEY_TRANSFERRED=NO"
echo "REMOTE_FILES_CREATED=NO"
echo "SSH_CONFIGURATION_MODIFIED=NO"
```

VM 230 から `pve`（`192.168.0.240`）に直接届きます。VM 230 の root に SSH の鍵は無く、`known_hosts` に `pve` の ED25519 のホストの鍵は登録されていませんでした。

# 第2章　`pve` のホストの鍵を確かめて登録する

## 2.1　コンソールでフィンガープリントを見る

信頼できる値として、`pve` のコンソールでフィンガープリントを取ります。

> **実行先：pve**

```bash
echo "===== PVE: SSH HOST KEY FINGERPRINTS ====="

echo
echo "--- ED25519 host key ---"
if [ -f /etc/ssh/ssh_host_ed25519_key.pub ]; then
    ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub
else
    echo "ED25519_HOST_KEY=ABSENT"
fi

echo
echo "--- RSA host key ---"
if [ -f /etc/ssh/ssh_host_rsa_key.pub ]; then
    ssh-keygen -lf /etc/ssh/ssh_host_rsa_key.pub
else
    echo "RSA_HOST_KEY=ABSENT"
fi

echo
echo "--- ECDSA host key ---"
if [ -f /etc/ssh/ssh_host_ecdsa_key.pub ]; then
    ssh-keygen -lf /etc/ssh/ssh_host_ecdsa_key.pub
else
    echo "ECDSA_HOST_KEY=ABSENT"
fi

echo
echo "PRIVATE_HOST_KEY_DISPLAYED=NO"
echo "SSH_CONFIGURATION_MODIFIED=NO"
echo "FSS_KEY_TRANSFERRED=NO"
```

## 2.2　VM 230 から見た値と比べる

> **実行先：VM 230**

```bash
echo "===== VM230: PVE SSH HOST KEY FINGERPRINT COMPARISON ====="

echo
echo "--- 1. Console-verified ED25519 fingerprint ---"
echo "SHA256:fK1KIJ/SzYtX7qbjGn1siW1vV2zIdpv9HdsR28wCFWA"

echo
echo "--- 2. Network-observed ED25519 fingerprint ---"
ssh-keyscan -T 5 -t ed25519 192.168.0.240 2>/dev/null |
    ssh-keygen -lf -

echo
echo "--- 3. Existing known_hosts entry ---"
ssh-keygen -F 192.168.0.240 \
    -f /root/.ssh/known_hosts 2>/dev/null ||
    echo "NO_EXISTING_IP_ENTRY"

echo
echo "KNOWN_HOSTS_MODIFIED=NO"
echo "SSH_AUTHENTICATION_ATTEMPTED=NO"
echo "FSS_KEY_TRANSFERRED=NO"
```

コンソールで見た値と、VM 230 からネットワークを通して取った ED25519 のフィンガープリントが完全に一致しました。

> **注意：** このスクリプトには、構築したときのフィンガープリントが書かれています。自分の環境では、2.1 で見た値に置き換えます。

## 2.3　`known_hosts` に登録する

> **実行先：VM 230**

```bash
echo "===== VM230: REGISTER VERIFIED PVE SSH HOST KEY ====="

EXPECTED="SHA256:fK1KIJ/SzYtX7qbjGn1siW1vV2zIdpv9HdsR28wCFWA"
KNOWN_HOSTS="/root/.ssh/known_hosts"

KEY_LINE="$(ssh-keyscan -T 5 -t ed25519 192.168.0.240 2>/dev/null |
    awk '$2 == "ssh-ed25519" {print; exit}')"

if [ -z "$KEY_LINE" ]; then
    echo "HOST_KEY_FETCH=FAIL"
    exit 1
fi

ACTUAL="$(printf '%s\n' "$KEY_LINE" | ssh-keygen -lf - | awk '{print $2}')"

if [ "$ACTUAL" != "$EXPECTED" ]; then
    echo "HOST_KEY_MATCH=FAIL"
    exit 1
fi

install -d -m 700 -o root -g root /root/.ssh
touch "$KNOWN_HOSTS"
chmod 600 "$KNOWN_HOSTS"

if ssh-keygen -F 192.168.0.240 -f "$KNOWN_HOSTS" >/dev/null 2>&1; then
    echo "EXISTING_ENTRY=PRESENT"
else
    printf '%s\n' "$KEY_LINE" >> "$KNOWN_HOSTS"
    echo "HOST_KEY_REGISTERED=YES"
fi

echo
echo "--- Registration verification ---"
ssh-keygen -F 192.168.0.240 -f "$KNOWN_HOSTS" |
    ssh-keygen -lf -

echo
stat -c '%A %a %U:%G %n' /root/.ssh "$KNOWN_HOSTS"

echo
echo "HOST_KEY_CONTENT_DISPLAYED=NO"
echo "SSH_AUTHENTICATION_ATTEMPTED=NO"
echo "FSS_KEY_TRANSFERRED=NO"
```

VM 230 の `/root/.ssh/known_hosts` に `pve` の ED25519 のホストの鍵を登録し、もう一度照らし合わせて一致しました（ディレクトリ `700`、ファイル `600`）。

# 第3章　移すための SSH の鍵

## 3.1　VM 230 で鍵を作る

VM 230 専用の Ed25519 の鍵を作ります。秘密の鍵は VM 230 の root 専用の場所に置き、表示も転送もしません。

> **実行先：VM 230**

```bash
echo "===== VM230: GENERATE TEMPORARY PVE TRANSFER KEY ====="

KEY="/root/.ssh/id_ed25519_pve_fss"

if [ -e "$KEY" ] || [ -e "$KEY.pub" ]; then
    echo "KEY_PATH_ALREADY_EXISTS=ABORT"
    exit 1
fi

umask 077
ssh-keygen -q -t ed25519 -a 100 -N "" \
    -C "vm230-fss-key-transfer-20261124" \
    -f "$KEY" || exit 1

chmod 600 "$KEY"
chmod 644 "$KEY.pub"

echo
echo "--- Key metadata (private content hidden) ---"
stat -c '%A %a %U:%G %s bytes %n' "$KEY" "$KEY.pub"

echo
echo "--- Public key fingerprint ---"
ssh-keygen -lf "$KEY.pub"

echo
echo "--- Public key (safe to register on PVE) ---"
cat "$KEY.pub"

echo
echo "PRIVATE_KEY_DISPLAYED=NO"
echo "PRIVATE_KEY_TRANSFERRED=NO"
echo "PVE_AUTHORIZED_KEYS_MODIFIED=NO"
echo "FSS_VERIFICATION_KEY_TRANSFERRED=NO"
```

秘密の鍵は `/root/.ssh/id_ed25519_pve_fss`（`600`）、公開鍵は `/root/.ssh/id_ed25519_pve_fss.pub` です。

## 3.2　`pve` の `authorized_keys` の作り

> **実行先：pve**

```bash
echo "===== PVE: SSH ROOT AUTHENTICATION DIAGNOSTICS ====="

echo
echo "--- 1. Effective SSH authentication policy ---"
sshd -T -C user=root,addr=192.168.0.221,host=ai-defense-manager |
  grep -E '^(permitrootlogin|pubkeyauthentication|passwordauthentication|authorizedkeysfile|authenticationmethods|strictmodes|allowusers|denyusers) '

echo
echo "--- 2. Authorized keys metadata ---"
stat -c '%A %a %U:%G %n' \
  /root /root/.ssh /root/.ssh/authorized_keys

echo
echo "--- 3. Registered key fingerprint (matching key only) ---"
ssh-keygen -lf /root/.ssh/authorized_keys 2>/dev/null |
  grep 'eMxXY8eMoiEXClIBdttWHUZXJFYiPFR48m+y2hxQV1s' ||
  echo "EXPECTED_KEY_FINGERPRINT_NOT_FOUND"

echo
echo "--- 4. Recent SSH authentication log (sanitized) ---"
journalctl -u ssh.service --since "-10 minutes" --no-pager -o cat |
  tail -40 |
  sed -E 's/(Accepted|Failed) publickey for [^ ]+ from [^ ]+ port [0-9]+/\1 publickey [REDACTED]/g'

echo
echo "SSH_CONFIGURATION_MODIFIED=NO"
echo "AUTHORIZED_KEYS_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "FSS_VERIFICATION_KEY_TRANSFERRED=NO"
```

```bash
echo "===== PVE: AUTHORIZED_KEYS SYMLINK INVESTIGATION ====="

AUTH="/root/.ssh/authorized_keys"

echo
echo "--- 1. Symlink target ---"
readlink "$AUTH"
readlink -e "$AUTH" || true

TARGET="$(readlink -e "$AUTH" || true)"

if [ -n "$TARGET" ]; then
    echo
    echo "--- 2. Target metadata ---"
    namei -l "$AUTH"
    stat -c '%F %A %a %U:%G %s bytes %n' "$TARGET"

    echo
    echo "--- 3. Registered public key presence ---"
    if grep -Fq \
      'AAAAC3NzaC1lZDI1NTE5AAAAIOFOZUEp31Bgv68F0Xh+H4+A/6FGitHwN+VTVTiUTT/f' \
      "$TARGET"; then
        echo "PUBLIC_KEY_PRESENT=YES"
    else
        echo "PUBLIC_KEY_PRESENT=NO"
    fi

    echo
    echo "--- 4. Matching key fingerprint ---"
    awk '
      $0 ~ /AAAAC3NzaC1lZDI1NTE5AAAAIOFOZUEp31Bgv68F0Xh\+H4\+A\/6FGitHwN\+VTVTiUTT\/f/ {
        print $2, $3
      }
    ' "$TARGET" | ssh-keygen -lf - 2>/dev/null ||
      echo "FINGERPRINT_EXTRACTION_FAILED"
fi

echo
echo "--- 5. PVE SSH key management references ---"
grep -RIl --exclude='authorized_keys' \
  'authorized_keys' /etc/ssh /etc/pve 2>/dev/null |
  head -20

echo
echo "AUTHORIZED_KEYS_MODIFIED=NO"
echo "SSH_CONFIGURATION_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "FSS_VERIFICATION_KEY_TRANSFERRED=NO"
```

`pve` の SSH は `PermitRootLogin yes`・`PubkeyAuthentication yes`・`AuthorizedKeysFile .ssh/authorized_keys` でしたが、`/root/.ssh/authorized_keys` は通常のファイルではなく、**`/etc/pve/priv/authorized_keys` へのシンボリックリンク**でした。Proxmox のクラスタのファイルシステム（pmxcfs）が管理するファイルです。

> **実行先：pve**

```bash
echo "===== PVE: PMXCFS AND CLUSTER AUTHORIZED KEYS AUDIT ====="

echo
echo "--- 1. Cluster status ---"
pvecm status 2>&1

echo
echo "--- 2. PVE cluster filesystem service ---"
systemctl show pve-cluster.service \
  -p ActiveState -p SubState -p MainPID -p Result

echo
echo "--- 3. pmxcfs mount ---"
findmnt -T /etc/pve -o TARGET,SOURCE,FSTYPE,OPTIONS

echo
echo "--- 4. Authorized keys file metadata ---"
stat -c '%F %A %a %U:%G %s bytes %n' \
  /etc/pve/priv/authorized_keys

echo
echo "--- 5. Authorized key fingerprints (no key contents) ---"
ssh-keygen -lf /etc/pve/priv/authorized_keys 2>/dev/null ||
  echo "AUTHORIZED_KEYS_FINGERPRINT_READ=FAIL"

echo
echo "--- 6. Recent pmxcfs messages ---"
journalctl -u pve-cluster.service --since "-15 minutes" \
  --no-pager -o cat | tail -30

echo
echo "AUTHORIZED_KEYS_MODIFIED=NO"
echo "SSH_CONFIGURATION_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "FSS_VERIFICATION_KEY_TRANSFERRED=NO"
```

`pve` は Corosync を使うクラスタではなく、1台の構成でした。`pve-cluster` は正常に動き、`/etc/pve` は pmxcfs でマウントされています。

## 3.3　公開鍵を登録する

リンク先の `/etc/pve/priv/authorized_keys` を直接指定して、公開鍵を `restrict`（ポートの転送や PTY などを制限）を付けて足します。既存の RSA の鍵は残します。

> **実行先：pve**

```bash
echo "===== PVE: DIRECT PMXCFS AUTHORIZED KEY REGISTRATION ====="

set -eu

TARGET="/etc/pve/priv/authorized_keys"
KEY_BLOB='AAAAC3NzaC1lZDI1NTE5AAAAIOFOZUEp31Bgv68F0Xh+H4+A/6FGitHwN+VTVTiUTT/f'
KEY_LINE='restrict ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOFOZUEp31Bgv68F0Xh+H4+A/6FGitHwN+VTVTiUTT/f vm230-fss-key-transfer-20261124'

echo
echo "--- 1. Pre-write checks ---"
test -f "$TARGET"
test "$(stat -c '%U' "$TARGET")" = root

if grep -Fq "$KEY_BLOB" "$TARGET"; then
    echo "KEY_ALREADY_PRESENT=YES"
else
    printf '%s\n' "$KEY_LINE" >> "$TARGET"
    echo "DIRECT_APPEND=EXECUTED"
fi

echo
echo "--- 2. Immediate persistence check ---"
if grep -Fq "$KEY_BLOB" "$TARGET"; then
    echo "IMMEDIATE_READBACK=PASS"
else
    echo "IMMEDIATE_READBACK=FAIL"
    exit 1
fi

echo
echo "--- 3. File metadata after write ---"
stat -c 'size=%s modify=%y change=%z inode=%i' "$TARGET"

echo
echo "--- 4. Key fingerprint ---"
ssh-keygen -lf "$TARGET" |
    grep 'eMxXY8eMoiEXClIBdttWHUZXJFYiPFR48m+y2hxQV1s'

echo
echo "--- 5. Re-read through PVE symlink ---"
grep -Fq "$KEY_BLOB" /root/.ssh/authorized_keys
echo "SYMLINK_READBACK=PASS"

echo
echo "EXISTING_KEYS_REMOVED=NO"
echo "SSH_CONFIGURATION_MODIFIED=NO"
echo "SSH_SERVICE_RESTARTED=NO"
echo "FSS_VERIFICATION_KEY_TRANSFERRED=NO"
```

> **注意：** スクリプトの `KEY_BLOB`・`KEY_LINE` は、構築したときの公開鍵です。自分の環境では、3.1 で作った `.pub` の中身に置き換えます。`/root/.ssh/authorized_keys` に書くつもりでほかの方法を使うと、pmxcfs の側に残らないことがありました。

書いた直後の読み戻し、公開鍵のフィンガープリントの一致、`/root/.ssh/authorized_keys` を通した読み戻し、既存の RSA の鍵が残っていること、をすべて確かめました。SSH の設定の変更・再起動はしていません。

## 3.4　認証を試す

root で実行します。

> **実行先：VM 230**

```bash
echo "===== VM230: RETEST PVE SSH AS ROOT ====="

sudo -H ssh \
    -i /root/.ssh/id_ed25519_pve_fss \
    -o IdentitiesOnly=yes \
    -o BatchMode=yes \
    -o StrictHostKeyChecking=yes \
    -o UserKnownHostsFile=/root/.ssh/known_hosts \
    -o ConnectTimeout=5 \
    root@192.168.0.240 \
    'printf "PVE_SSH_AUTH=PASS\n"; hostname; id -u'

STATUS=$?

echo
echo "SSH_EXIT_STATUS=$STATUS"
echo "FSS_VERIFICATION_KEY_TRANSFERRED=NO"
echo "REMOTE_FILES_CREATED=NO"
```

`PVE_SSH_AUTH=PASS`、接続先は `pve`、ユーザーは UID `0` でした。

# 第4章　検証の鍵を移す

秘密の鍵ではなく、検証の鍵を移します。移したあと、権限・所有者・SHA-256 を照らし合わせ、中身は表示しません。

> **実行先：VM 230**

```bash
echo "===== VM230: SECURE FSS VERIFICATION KEY ESCROW TO PVE ====="

set -eu

SOURCE="/root/fss-verification-key-20261124.txt"
DEST="root@192.168.0.240:/root/fss-verification-key-20261124.txt"
REMOTE="/root/fss-verification-key-20261124.txt"

echo
echo "--- 1. Source file preflight ---"
test -f "$SOURCE"
test "$(stat -c '%U:%G' "$SOURCE")" = "root:root"
test "$(stat -c '%a' "$SOURCE")" = "600"
echo "SOURCE_FILE=PASS"
echo "SOURCE_SIZE=$(stat -c '%s' "$SOURCE")"

echo
echo "--- 2. Destination preflight ---"
if ssh -i /root/.ssh/id_ed25519_pve_fss \
    -o IdentitiesOnly=yes -o BatchMode=yes \
    -o StrictHostKeyChecking=yes \
    -o UserKnownHostsFile=/root/.ssh/known_hosts \
    root@192.168.0.240 "test ! -e '$REMOTE'"; then
    echo "DESTINATION_ABSENT=YES"
else
    echo "DESTINATION_ALREADY_EXISTS_OR_CHECK_FAILED"
    exit 1
fi

echo
echo "--- 3. Transfer with source permissions preserved ---"
scp -p \
    -i /root/.ssh/id_ed25519_pve_fss \
    -o IdentitiesOnly=yes \
    -o BatchMode=yes \
    -o StrictHostKeyChecking=yes \
    -o UserKnownHostsFile=/root/.ssh/known_hosts \
    "$SOURCE" "$DEST"

echo
echo "--- 4. Remote ownership and permission enforcement ---"
ssh -i /root/.ssh/id_ed25519_pve_fss \
    -o IdentitiesOnly=yes -o BatchMode=yes \
    -o StrictHostKeyChecking=yes \
    -o UserKnownHostsFile=/root/.ssh/known_hosts \
    root@192.168.0.240 \
    "chown root:root '$REMOTE' && chmod 600 '$REMOTE' && test \"\$(stat -c '%U:%G:%a' '$REMOTE')\" = 'root:root:600' && echo REMOTE_PERMISSIONS=PASS"

echo
echo "--- 5. SHA-256 comparison (key contents not displayed) ---"
LOCAL_HASH="$(sha256sum "$SOURCE" | awk '{print $1}')"
REMOTE_HASH="$(ssh -i /root/.ssh/id_ed25519_pve_fss \
    -o IdentitiesOnly=yes -o BatchMode=yes \
    -o StrictHostKeyChecking=yes \
    -o UserKnownHostsFile=/root/.ssh/known_hosts \
    root@192.168.0.240 \
    "sha256sum '$REMOTE'" | awk '{print $1}')"

if [ "$LOCAL_HASH" = "$REMOTE_HASH" ]; then
    echo "SHA256_MATCH=PASS"
else
    echo "SHA256_MATCH=FAIL"
    exit 1
fi

echo
echo "LOCAL_SOURCE_RETAINED=YES"
echo "FSS_VERIFICATION_KEY_ESCROW=PASS"
echo "JOURNALD_RESTARTED=NO"
echo "FSS_SEALING_ACTIVATION_VERIFIED=NO"
```

| 確かめたこと | 結果 |
|---|---|
| `pve` への SSH の公開鍵の認証 | 成功 |
| 検証の鍵の転送 | 成功 |
| `pve` の側のファイル | `/root/fss-verification-key-20261124.txt`、`root:root`・`600` |
| SHA-256 | 一致 |
| VM 230 の側の元のファイル | 残している |

# おわりに

第63部で、FSS の検証の鍵を VM 230 の外（`pve` の `/root`）に保管しました。

| 項目 | 結果 |
|---|---|
| `pve` のホストの鍵 | コンソールの値と照らし合わせてから `known_hosts` に登録 |
| 移すための鍵 | VM 230 `/root/.ssh/id_ed25519_pve_fss`。`pve` の `/etc/pve/priv/authorized_keys` に `restrict` 付きで登録 |
| 検証の鍵 | `pve` `/root/fss-verification-key-20261124.txt`（`600`、SHA-256 一致） |
| まだのこと | journald に封印の鍵を読み込ませ、封印が始まることを確かめる |

次の第64部で、FSS の封印を動かします。
