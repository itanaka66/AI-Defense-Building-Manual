---
title: "AI自律型サイバー防御システム 構築マニュアル 第3巻"
subtitle: "第68部　直したルールを隔離した環境で確かめる"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第3巻の第68部です。第67部で、`local_rules.xml` を直した候補のファイルを `/tmp` に作りました。本番に置く前に、Wazuh 自身の検査（`wazuh-analysisd -t`）で、候補をルールとして受け入れるかを確かめます。

`wazuh-analysisd -t` は、ふつうは本番の設定のディレクトリを読みます。`wazuh-logtest` も本番のルールを読み込みます。そこで、`wazuh-analysisd` の `-D`（指定したディレクトリに `chroot` する）を使い、**`/tmp` に作った隔離した環境**で検査します。

- 標準のルール・デコーダー・リストと、候補の `local_rules.xml` だけを置く
- 本番の `ossec.conf` には認証の情報（TLS の証明書と秘密の鍵・CA・パスワードなど）が入るので、丸ごとは写さず、秘密を含まない最小の設定を作る
- 本番の Wazuh Manager は起動・再起動しない

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 220**：security-core（root）

> **注意：** Wazuh の検査のコマンドは root でしか動きません（一般のユーザー `ag` では `Permission denied` や終了コード 126 になります）。`ag` でログインしているときは、次で root になってから実行します。

```bash
sudo -i
```

# 第1章　隔離した環境に要るもの

## 1.1　ルールを読み込む場所

> **実行先：VM 220**

```bash
set -u

echo "===== VM220: ISOLATED RULE VALIDATION PREFLIGHT ====="

echo
echo "--- 1. Wazuh directory layout ---"
for p in \
  /var/ossec \
  /var/ossec/etc \
  /var/ossec/etc/rules \
  /var/ossec/etc/decoders \
  /var/ossec/ruleset \
  /var/ossec/ruleset/rules \
  /var/ossec/ruleset/decoders \
  /var/ossec/bin
do
  if [ -e "$p" ]; then
    stat -c '%F %U:%G %a %n' "$p"
  else
    echo "MISSING: $p"
  fi
done

echo
echo "--- 2. Main configuration ruleset references ---"
grep -nE '<ruleset>|<rule_dir>|<decoder_dir>|<rule_exclude>|<decoder_exclude>' \
  /var/ossec/etc/ossec.conf || true

echo
echo "--- 3. Ruleset size and file counts ---"
du -sh /var/ossec/etc /var/ossec/ruleset 2>/dev/null
find /var/ossec/ruleset/rules -maxdepth 1 -type f | wc -l
find /var/ossec/ruleset/decoders -maxdepth 1 -type f | wc -l

echo
echo "--- 4. Candidate and production file hashes ---"
sha256sum \
  /var/ossec/etc/rules/local_rules.xml \
  /tmp/local_rules.xml.candidate-20261124

echo
echo "READ_ONLY_PREFLIGHT=YES"
echo "PRODUCTION_RULES_MODIFIED=NO"
echo "WAZUH_MANAGER_RESTARTED=NO"
```

```bash
set -u

echo "===== VM220: ANALYSISD ISOLATION REQUIREMENTS ====="

echo
echo "--- 1. Ruleset configuration block ---"
sed -n '255,290p' /var/ossec/etc/ossec.conf

echo
echo "--- 2. Analysisd executable dependencies ---"
ldd /var/ossec/bin/wazuh-analysisd

echo
echo "--- 3. Analysisd version ---"
/var/ossec/bin/wazuh-analysisd -V 2>&1

echo
echo "--- 4. Wazuh directory sizes ---"
du -sh /var/ossec/bin /var/ossec/etc /var/ossec/ruleset \
  /var/ossec/framework /var/ossec/queue 2>/dev/null || true

echo
echo "--- 5. Required configuration files ---"
find /var/ossec/etc -maxdepth 2 -type f \
  \( -name 'ossec.conf' -o -name 'local_rules.xml' \
     -o -name 'local_decoder.xml' \) \
  -printf '%p (%s bytes)\n'

echo
echo "READ_ONLY_ISOLATION_AUDIT=YES"
echo "PRODUCTION_RULES_MODIFIED=NO"
echo "WAZUH_MANAGER_RESTARTED=NO"
```

Wazuh のルールは、標準のルール（`/var/ossec/ruleset/rules`）とローカルのルール（`/var/ossec/etc/rules`）の2か所から読み込まれます。候補のファイルだけでなく、標準のルールとデコーダーを含む環境で検査します。

## 1.2　設定の秘密の点検

値は表示せず、秘密の情報に当たりそうな要素の名前だけを数えます。

> **実行先：VM 220**

```bash
echo "===== VM220: ISOLATED CONFIG SECRET-SAFETY PREFLIGHT ====="

python3 - <<'PY'
import xml.etree.ElementTree as ET

path = "/var/ossec/etc/ossec.conf"
root = ET.parse(path).getroot()

sensitive = ("password", "passwd", "secret", "token", "private", "credential", "api_key")
found = []

for elem in root.iter():
    tag = elem.tag.lower()
    if any(word in tag for word in sensitive):
        found.append((elem.tag, bool((elem.text or "").strip())))

print("SENSITIVE_ELEMENT_COUNT=" + str(len(found)))
for tag, has_value in found:
    print(f"ELEMENT={tag} VALUE_PRESENT={'YES' if has_value else 'NO'}")
PY

echo
echo "--- External credential file references (paths only) ---"
grep -nEi '<(password|key|token|certificate|ca|ssl|pem|credential)[^>]*>' \
  /var/ossec/etc/ossec.conf \
  | sed -E 's#>([^<]+)<#>[REDACTED]<#g' || true

echo
echo "READ_ONLY_SECRET_PREFLIGHT=YES"
echo "NO_FILES_CREATED=YES"
echo "NO_SERVICES_RESTARTED=YES"
```

TLS の証明書と秘密の鍵・CA の証明書・認証・パスワードの要素があったので、本番の `ossec.conf` は写しません。

## 1.3　最小の設定に要る項目

> **実行先：VM 220**

```bash
set -euo pipefail

echo "===== VM220: MINIMAL ISOLATED ANALYSISD CONFIG DISCOVERY ====="

echo
echo "--- 1. ossec.conf top-level elements (names only) ---"
python3 - <<'PY'
import xml.etree.ElementTree as ET
root = ET.parse("/var/ossec/etc/ossec.conf").getroot()
for child in root:
    print(child.tag)
PY

echo
echo "--- 2. Relevant analysisd and ruleset element names ---"
python3 - <<'PY'
import xml.etree.ElementTree as ET
root = ET.parse("/var/ossec/etc/ossec.conf").getroot()
for section in ("global", "alerts", "logging", "ruleset", "rule_test"):
    for node in root.findall(section):
        print(f"[{section}]")
        for child in node:
            print("  " + child.tag)
PY

echo
echo "--- 3. Existing analysisd-specific configuration names ---"
grep -nE '^[[:space:]]*<analysisd>|^[[:space:]]*</analysisd>|^[[:space:]]*<[a-zA-Z_][a-zA-Z0-9_-]*>' \
  /var/ossec/etc/ossec.conf | tail -100

echo
echo "--- 4. Isolated candidate remains unchanged ---"
sha256sum /var/ossec/etc/rules/local_rules.xml \
  /tmp/local_rules.xml.candidate-20261124

echo
echo "READ_ONLY_CONFIG_DISCOVERY=YES"
echo "NO_ISOLATION_FILES_CREATED=YES"
echo "PRODUCTION_RULES_MODIFIED=NO"
echo "WAZUH_MANAGER_RESTARTED=NO"
```

# 第2章　隔離した環境を作る

## 2.1　基本のファイルを置く

`wazuh-analysisd` と共有のライブラリ、標準のルール・デコーダー、必要なリスト、秘密を含まない最小の `ossec.conf`、候補の `local_rules.xml` を `/tmp/wazuh-rule-validation-20261124` に置きます。

> **実行先：VM 220**

```bash
set -euo pipefail

SRC=/var/ossec
ROOT=/tmp/wazuh-rule-validation-20261124
CANDIDATE=/tmp/local_rules.xml.candidate-20261124

echo "===== VM220: BUILD ISOLATED WAZUH RULE VALIDATION ROOT ====="

test "$(id -u)" -eq 0
test -f "$CANDIDATE"
test ! -e "$ROOT"

mkdir -p "$ROOT"/{var/ossec/{bin,lib,etc/{rules,decoders,lists},ruleset/{rules,decoders}},lib/x86_64-linux-gnu,lib64}

echo
echo "--- 1. Copy analysisd and Wazuh runtime library ---"
cp -a "$SRC/bin/wazuh-analysisd" "$ROOT/var/ossec/bin/"
cp -a "$SRC/lib/libwazuhext.so" "$ROOT/var/ossec/lib/"

echo
echo "--- 2. Copy standard rules and decoders ---"
cp -a "$SRC/ruleset/rules/." "$ROOT/var/ossec/ruleset/rules/"
cp -a "$SRC/ruleset/decoders/." "$ROOT/var/ossec/ruleset/decoders/"
cp -a "$SRC/etc/decoders/." "$ROOT/var/ossec/etc/decoders/"

echo
echo "--- 3. Copy rule lists and local candidate ---"
cp -a "$SRC/etc/lists/." "$ROOT/var/ossec/etc/lists/"
install -o root -g root -m 0644 "$CANDIDATE" \
  "$ROOT/var/ossec/etc/rules/local_rules.xml"

echo
echo "--- 4. Create minimal non-secret analysisd configuration ---"
python3 - "$SRC/etc/ossec.conf" "$ROOT/var/ossec/etc/ossec.conf" <<'PY'
import sys
import xml.etree.ElementTree as ET

source, destination = sys.argv[1:3]
original = ET.parse(source).getroot()
new = ET.Element("ossec_config")

for tag in ("global", "alerts", "logging", "ruleset", "rule_test"):
    for node in original.findall(tag):
        new.append(node)

ET.indent(new, space="  ")
ET.ElementTree(new).write(
    destination, encoding="utf-8", xml_declaration=True
)
print("MINIMAL_CONFIG_CREATED=YES")
print("INCLUDED_SECTIONS=global,alerts,logging,ruleset,rule_test")
PY

echo
echo "--- 5. Copy required shared libraries ---"
ldd "$SRC/bin/wazuh-analysisd" |
awk '
  /=> \// {print $3}
  /^[[:space:]]*\// {print $1}
' | sort -u |
while read -r lib; do
  case "$lib" in
    /var/ossec/lib/*)
      ;;
    *)
      if [ -f "$lib" ]; then
        install -D -m 0755 "$lib" "$ROOT$lib"
      fi
      ;;
  esac
done

echo
echo "--- 6. Validate isolated configuration and candidate XML ---"
python3 - "$ROOT" <<'PY'
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

root = Path(sys.argv[1])
config = ET.parse(root / "var/ossec/etc/ossec.conf").getroot()
rules = ET.parse(root / "var/ossec/etc/rules/local_rules.xml").getroot()

print("ISOLATED_CONFIG_XML=VALID")
print("CANDIDATE_XML=VALID")
print("CANDIDATE_ROOT=" + rules.tag)
print("CANDIDATE_RULE_COUNT=" + str(len(rules.findall("rule"))))
print("CANDIDATE_RULE_IDS=" + ",".join(
    r.attrib["id"] for r in rules.findall("rule")
))
print("ISOLATED_STANDARD_RULE_COUNT=" + str(
    len(list((root / "var/ossec/ruleset/rules").glob("*.xml")))
))
print("ISOLATED_STANDARD_DECODER_COUNT=" + str(
    len(list((root / "var/ossec/ruleset/decoders").glob("*.xml")))
))
PY

echo
echo "--- 7. Run analysisd test inside isolated root ---"
/var/ossec/bin/wazuh-analysisd -t -D "$ROOT"
TEST_STATUS=$?
echo "ISOLATED_ANALYSISD_TEST_EXIT=$TEST_STATUS"

echo
echo "--- 8. Production integrity ---"
sha256sum \
  "$SRC/etc/rules/local_rules.xml" \
  "$CANDIDATE" \
  "$ROOT/var/ossec/etc/rules/local_rules.xml"

echo
echo "ISOLATED_VALIDATION_COMPLETE=YES"
echo "PRODUCTION_RULES_MODIFIED=NO"
echo "WAZUH_MANAGER_RESTARTED=NO"
```

## 2.2　ディレクトリの階層を直す

2.1 では `var/ossec/…` の下に置きましたが、`-D` は指定したディレクトリをルートとして、`etc/ossec.conf` などを探します。必要なディレクトリを最上位にも写します。

> **実行先：VM 220**

```bash
set -euo pipefail

ROOT=/tmp/wazuh-rule-validation-20261124
W=/var/ossec

echo "===== VM220: CORRECT ISOLATED CHROOT DIRECTORY LAYOUT ====="

test -f "$ROOT/var/ossec/etc/ossec.conf"
test -f "$ROOT/var/ossec/etc/rules/local_rules.xml"
test -d "$ROOT/var/ossec/ruleset/rules"
test ! -e "$ROOT/etc"

echo
echo "--- 1. Create expected top-level directories ---"
mkdir -p "$ROOT"/{etc,bin,ruleset,logs}

echo
echo "--- 2. Copy isolated configuration and local rules ---"
cp -a "$ROOT/var/ossec/etc/." "$ROOT/etc/"

echo
echo "--- 3. Copy standard ruleset ---"
cp -a "$ROOT/var/ossec/ruleset/." "$ROOT/ruleset/"

echo
echo "--- 4. Verify expected paths ---"
for p in \
  "$ROOT/etc/ossec.conf" \
  "$ROOT/etc/rules/local_rules.xml" \
  "$ROOT/etc/decoders/local_decoder.xml" \
  "$ROOT/ruleset/rules" \
  "$ROOT/ruleset/decoders"
do
  test -e "$p"
  stat -c '%F %U:%G %a %n' "$p"
done

echo
echo "--- 5. Verify candidate rule IDs ---"
python3 - "$ROOT/etc/rules/local_rules.xml" <<'PY'
import sys
import xml.etree.ElementTree as ET
root = ET.parse(sys.argv[1]).getroot()
print("ROOT_TAG=" + root.tag)
print("RULE_COUNT=" + str(len(root.findall("rule"))))
print("RULE_IDS=" + ",".join(x.attrib["id"] for x in root.findall("rule")))
PY

echo
echo "CHROOT_LAYOUT_CORRECTED=YES"
echo "PRODUCTION_RULES_MODIFIED=NO"
echo "WAZUH_MANAGER_RESTARTED=NO"
```

候補の8つのルールの ID は保たれ、本番の `local_rules.xml` と Wazuh Manager は変わっていません。

## 2.3　実行に要るファイル

> **実行先：VM 220**

```bash
set -euo pipefail

ROOT=/tmp/wazuh-rule-validation-20261124
W=/var/ossec

echo "===== VM220: ISOLATED ANALYSISD RUNTIME DEPENDENCY PREFLIGHT ====="

test "$(id -u)" -eq 0

echo
echo "--- 1. Dynamic libraries required by analysisd ---"
ldd "$W/bin/wazuh-analysisd"

echo
echo "--- 2. Wazuh runtime library locations ---"
find "$W/lib" -maxdepth 2 -type f \
  \( -name '*.so' -o -name '*.so.*' \) \
  -printf '%p\n' | sort

echo
echo "--- 3. Internal configuration files ---"
for f in \
  etc/internal_options.conf \
  etc/local_internal_options.conf
do
  if [ -f "$W/$f" ]; then
    stat -c '%F %U:%G %a %s bytes %n' "$W/$f"
  else
    echo "MISSING: $W/$f"
  fi
done

echo
echo "--- 4. Isolated runtime directory presence ---"
for d in \
  "$ROOT/etc" \
  "$ROOT/bin" \
  "$ROOT/lib" \
  "$ROOT/ruleset" \
  "$ROOT/logs" \
  "$ROOT/queue" \
  "$ROOT/var"
do
  if [ -d "$d" ]; then
    stat -c '%F %U:%G %a %n' "$d"
  else
    echo "MISSING: $d"
  fi
done

echo
echo "--- 5. Key isolated files ---"
for f in \
  "$ROOT/etc/ossec.conf" \
  "$ROOT/etc/rules/local_rules.xml" \
  "$ROOT/etc/decoders/local_decoder.xml" \
  "$ROOT/var/ossec/lib/libwazuhext.so" \
  "$ROOT/lib64/ld-linux-x86-64.so.2"
do
  if [ -e "$f" ]; then
    stat -c '%F %U:%G %a %s bytes %n' "$f"
  else
    echo "MISSING: $f"
  fi
done

echo
echo "RUNTIME_PREFLIGHT_COMPLETE=YES"
echo "PRODUCTION_RULES_MODIFIED=NO"
echo "WAZUH_MANAGER_RESTARTED=NO"
```

```bash
set -euo pipefail

ROOT=/tmp/wazuh-rule-validation-20261124
W=/var/ossec

echo "===== VM220: COMPLETE ISOLATED ANALYSISD RUNTIME FILES ====="

echo
echo "--- 1. Install Wazuh runtime library at chroot path ---"
install -D -o root -g root -m 0755 \
  "$W/lib/libwazuhext.so" \
  "$ROOT/lib/libwazuhext.so"

echo
echo "--- 2. Copy internal options files ---"
install -D -o root -g root -m 0640 \
  "$W/etc/internal_options.conf" \
  "$ROOT/etc/internal_options.conf"

install -D -o root -g root -m 0640 \
  "$W/etc/local_internal_options.conf" \
  "$ROOT/etc/local_internal_options.conf"

echo
echo "--- 3. Verify standard shared libraries in chroot ---"
ldd "$W/bin/wazuh-analysisd" |
awk '
  /=> \// {print $3}
  /^[[:space:]]*\// {print $1}
' |
sort -u |
while IFS= read -r lib; do
  case "$lib" in
    /var/ossec/lib/*) continue ;;
  esac
  test -f "$lib"
  install -D -o root -g root -m 0755 "$lib" "$ROOT$lib"
  echo "INSTALLED: $lib"
done

echo
echo "--- 4. Verify isolated runtime files ---"
for f in \
  "$ROOT/lib/libwazuhext.so" \
  "$ROOT/etc/internal_options.conf" \
  "$ROOT/etc/local_internal_options.conf" \
  "$ROOT/lib/x86_64-linux-gnu/librt.so.1" \
  "$ROOT/lib/x86_64-linux-gnu/libc.so.6" \
  "$ROOT/lib64/ld-linux-x86-64.so.2"
do
  if [ -f "$f" ]; then
    stat -c '%U:%G %a %s bytes %n' "$f"
  else
    echo "MISSING: $f"
  fi
done

echo
echo "ISOLATED_RUNTIME_FILES_READY=YES"
echo "PRODUCTION_RULES_MODIFIED=NO"
echo "WAZUH_MANAGER_RESTARTED=NO"
```

`wazuh-analysisd` が使う OS の共有のライブラリ、Wazuh の `libwazuhext.so`、内部の設定のファイル2つを、隔離した環境の標準の位置に置きました。

## 2.4　`etc/shared` を作る

> **実行先：VM 220**

```bash
set -uo pipefail

ROOT=/tmp/wazuh-rule-validation-20261124
ANALYSISD=/var/ossec/bin/wazuh-analysisd

echo "===== VM220: RETEST WITH ISOLATED SHARED CONFIG DIRECTORY ====="

echo
echo "--- 1. Create isolated shared directory ---"
mkdir -p "$ROOT/etc/shared"
chmod 0750 "$ROOT/etc/shared"
stat -c '%F %U:%G %a %n' "$ROOT/etc/shared"

echo
echo "--- 2. Run isolated analysisd test ---"
"$ANALYSISD" -t -D "$ROOT"
TEST_STATUS=$?

echo
echo "--- 3. Isolated log result ---"
if [ -f "$ROOT/logs/ossec.log" ]; then
  tail -40 "$ROOT/logs/ossec.log"
fi

echo
echo "--- 4. Generated shared config metadata ---"
if [ -f "$ROOT/etc/shared/ar.conf" ]; then
  stat -c '%F %U:%G %a %s bytes %n' "$ROOT/etc/shared/ar.conf"
else
  echo "AR_CONF_NOT_CREATED"
fi

echo
echo "ISOLATED_ANALYSISD_TEST_EXIT=$TEST_STATUS"
if [ "$TEST_STATUS" -eq 0 ]; then
  echo "ISOLATED_ANALYSISD_TEST=PASS"
else
  echo "ISOLATED_ANALYSISD_TEST=FAIL"
fi
echo "PRODUCTION_RULES_MODIFIED=NO"
echo "WAZUH_MANAGER_RESTARTED=NO"

exit 0
```

# 第3章　隔離した環境で検査する

## 3.1　XML の宣言を外す

隔離した設定の先頭に XML の宣言（`<?xml …?>`）があり、本番の設定には無いことがわかりました。隔離した設定だけから宣言を外して検査します。

> **実行先：VM 220**

```bash
set -uo pipefail

ROOT=/tmp/wazuh-rule-validation-20261124
CONFIG="$ROOT/etc/ossec.conf"
BACKUP="$ROOT/etc/ossec.conf.pre-header-test"

echo "===== VM220: ISOLATED XML HEADER COMPATIBILITY TEST ====="

test "$(id -u)" -eq 0 || exit 10
test -f "$CONFIG" || exit 11
test ! -e "$BACKUP" || exit 12

echo
echo "--- 1. Preserve current isolated config ---"
cp -a "$CONFIG" "$BACKUP"

echo
echo "--- 2. Remove XML declaration from isolated config only ---"
python3 - "$CONFIG" <<'PY'
import sys
from pathlib import Path

p = Path(sys.argv[1])
data = p.read_bytes()
prefix = b"<?xml version='1.0' encoding='utf-8'?>\n"

if not data.startswith(prefix):
    raise SystemExit("UNEXPECTED_HEADER; NO_CHANGE")

p.write_bytes(data[len(prefix):])
print("XML_DECLARATION_REMOVED=YES")
PY

echo
echo "--- 3. Confirm XML remains valid ---"
python3 - "$CONFIG" <<'PY'
import sys
import xml.etree.ElementTree as ET
root = ET.parse(sys.argv[1]).getroot()
print("XML_PARSE=PASS")
print("ROOT_TAG=" + root.tag)
PY

echo
echo "--- 4. Run isolated analysisd test ---"
: > "$ROOT/logs/ossec.log"
 /var/ossec/bin/wazuh-analysisd -t -D "$ROOT"
STATUS=$?

echo
echo "--- 5. Isolated result ---"
tail -30 "$ROOT/logs/ossec.log"
echo "ANALYSISD_TEST_EXIT=$STATUS"

if [ "$STATUS" -eq 0 ]; then
  echo "ISOLATED_ANALYSISD_TEST=PASS"
else
  echo "ISOLATED_ANALYSISD_TEST=FAIL"
fi

echo "ORIGINAL_ISOLATED_CONFIG_BACKUP=$BACKUP"
echo "PRODUCTION_CONFIG_MODIFIED=NO"
echo "PRODUCTION_RULES_MODIFIED=NO"
echo "WAZUH_MANAGER_RESTARTED=NO"

exit 0
```

宣言を外すと、それまでの設定の読み込みのエラー（1226）は出なくなり、次は `internal_options.conf` の `Permission denied` になりました。

## 3.2　内部の設定のファイルの権限

> **実行先：VM 220**

```bash
set -uo pipefail

ROOT=/tmp/wazuh-rule-validation-20261124

echo "===== VM220: ISOLATED WAZUH VALIDATION AS ROOT ====="

echo
echo "--- 1. Execution identity ---"
id

echo
echo "--- 2. Isolated options file permissions ---"
stat -c '%A %U:%G %a %n' \
  "$ROOT/etc/internal_options.conf" \
  "$ROOT/etc/local_internal_options.conf" \
  "$ROOT/etc/ossec.conf"

echo
echo "--- 3. Confirm XML declaration remains absent ---"
if head -c 20 "$ROOT/etc/ossec.conf" | grep -q '<?xml'; then
  echo "XML_DECLARATION_PRESENT=YES"
else
  echo "XML_DECLARATION_PRESENT=NO"
fi

echo
echo "--- 4. Run isolated analysisd test as root ---"
/var/ossec/bin/wazuh-analysisd -t -D "$ROOT"
STATUS=$?

echo
echo "ANALYSISD_TEST_EXIT=$STATUS"
if [ "$STATUS" -eq 0 ]; then
  echo "ISOLATED_ANALYSISD_TEST=PASS"
else
  echo "ISOLATED_ANALYSISD_TEST=FAIL"
fi

echo
echo "--- 5. Isolated log tail ---"
tail -30 "$ROOT/logs/ossec.log" 2>/dev/null || true

echo
echo "PRODUCTION_CONFIG_MODIFIED=NO"
echo "PRODUCTION_RULES_MODIFIED=NO"
echo "WAZUH_MANAGER_RESTARTED=NO"
```

```bash
set -euo pipefail

ROOT=/tmp/wazuh-rule-validation-20261124

echo "===== VM220: ISOLATED OPTIONS ACCESS TEST ====="

echo
echo "--- 1. Root access ---"
if test -r "$ROOT/etc/internal_options.conf"; then
  echo "ROOT_READ=PASS"
else
  echo "ROOT_READ=FAIL"
fi

echo
echo "--- 2. Wazuh user access ---"
if runuser -u wazuh -- test -r "$ROOT/etc/internal_options.conf"; then
  echo "WAZUH_USER_READ=PASS"
else
  echo "WAZUH_USER_READ=FAIL"
fi

echo
echo "--- 3. Wazuh user directory traversal ---"
for p in "$ROOT" "$ROOT/etc"; do
  if runuser -u wazuh -- test -x "$p"; then
    echo "TRAVERSE_PASS=$p"
  else
    echo "TRAVERSE_FAIL=$p"
  fi
done

echo
echo "--- 4. Confirm file hash and metadata unchanged ---"
sha256sum "$ROOT/etc/internal_options.conf"
stat -c '%A %U:%G %a %n' "$ROOT/etc/internal_options.conf"

echo
echo "PRODUCTION_FILES_MODIFIED=NO"
echo "WAZUH_MANAGER_RESTARTED=NO"
```

隔離した環境の `internal_options.conf` は `root:root`・`640` で、Wazuh が内部で使う `wazuh` のユーザーから読めないことが原因でした。

## 3.3　権限を直す

隔離した環境の中の2つのファイルだけを `root:wazuh`・`640` にします。

> **実行先：VM 220**

```bash
set -euo pipefail

ROOT=/tmp/wazuh-rule-validation-20261124

echo "===== VM220: ISOLATED OPTIONS PERMISSION CORRECTION ====="

echo
echo "--- 1. Confirm target files ---"
test -f "$ROOT/etc/internal_options.conf"
test -f "$ROOT/etc/local_internal_options.conf"

echo
echo "--- 2. Change isolated group ownership only ---"
chgrp wazuh \
  "$ROOT/etc/internal_options.conf" \
  "$ROOT/etc/local_internal_options.conf"

chmod 640 \
  "$ROOT/etc/internal_options.conf" \
  "$ROOT/etc/local_internal_options.conf"

echo
echo "--- 3. Verify metadata ---"
stat -c '%A %U:%G %a %n' \
  "$ROOT/etc/internal_options.conf" \
  "$ROOT/etc/local_internal_options.conf"

echo
echo "--- 4. Verify Wazuh user read access ---"
runuser -u wazuh -- test -r "$ROOT/etc/internal_options.conf"
runuser -u wazuh -- test -r "$ROOT/etc/local_internal_options.conf"
echo "WAZUH_USER_READ=PASS"

echo
echo "PRODUCTION_FILES_MODIFIED=NO"
echo "WAZUH_MANAGER_RESTARTED=NO"
```

`wazuh` のユーザーから読めるようになりました。

## 3.4　もう一度検査する

> **実行先：VM 220**

```bash
set -uo pipefail

ROOT=/tmp/wazuh-rule-validation-20261124

echo "===== VM220: ISOLATED ANALYSISD CONFIGURATION RETEST ====="

echo
echo "--- 1. Confirm execution identity ---"
id

echo
echo "--- 2. Confirm isolated options access ---"
runuser -u wazuh -- test -r "$ROOT/etc/internal_options.conf"
runuser -u wazuh -- test -r "$ROOT/etc/local_internal_options.conf"
echo "OPTIONS_ACCESS=PASS"

echo
echo "--- 3. Run isolated analysisd test ---"
/var/ossec/bin/wazuh-analysisd -t -D "$ROOT"
STATUS=$?

echo
echo "--- 4. Isolated result ---"
echo "ANALYSISD_TEST_EXIT=$STATUS"
if [ "$STATUS" -eq 0 ]; then
  echo "ISOLATED_ANALYSISD_TEST=PASS"
else
  echo "ISOLATED_ANALYSISD_TEST=FAIL"
fi

echo
echo "--- 5. Latest isolated log entries ---"
tail -35 "$ROOT/logs/ossec.log" 2>/dev/null || true

echo
echo "PRODUCTION_CONFIG_MODIFIED=NO"
echo "PRODUCTION_RULES_MODIFIED=NO"
echo "WAZUH_MANAGER_RESTARTED=NO"

exit 0
```

**`wazuh-analysisd -t -D "$ROOT"` は終了コード `0` で終わりました。** 候補のルールを含む設定を、Wazuh が受け入れました。

# 第4章　候補の最後の点検

> **実行先：VM 220**

```bash
set -euo pipefail

ROOT=/tmp/wazuh-rule-validation-20261124
CANDIDATE="$ROOT/etc/rules/local_rules.xml"
PRODUCTION=/var/ossec/etc/rules/local_rules.xml

echo "===== VM220: WAZUH RULE CANDIDATE FINAL INTEGRITY AUDIT ====="

echo
echo "--- 1. Candidate file hash ---"
sha256sum "$CANDIDATE"
EXPECTED_CANDIDATE=57fd6e21310ae595ef7e48e34f22f22f2087cde099b32aa87df249c932af3b8b
ACTUAL_CANDIDATE=$(sha256sum "$CANDIDATE" | awk '{print $1}')
test "$ACTUAL_CANDIDATE" = "$EXPECTED_CANDIDATE"
echo "CANDIDATE_HASH=PASS"

echo
echo "--- 2. Candidate XML structure and rule IDs ---"
python3 - "$CANDIDATE" <<'PY'
import sys
import xml.etree.ElementTree as ET

root = ET.parse(sys.argv[1]).getroot()
rules = root.findall(".//rule")
ids = [r.get("id") for r in rules]
expected = ["100001", "100100", "100101", "100106",
            "100102", "100103", "100104", "100105"]

print("ROOT_TAG=" + root.tag)
print("ROOT_GROUP_COUNT=" + str(len(root.findall("./group"))))
print("RULE_COUNT=" + str(len(rules)))
print("RULE_IDS=" + ",".join(ids))
print("DUPLICATE_IDS=" + str(sorted({x for x in ids if ids.count(x) > 1})))

if root.tag != "group" or len(root.findall("./group")) != 0:
    raise SystemExit("ROOT_STRUCTURE=FAIL")
if ids != expected:
    raise SystemExit("RULE_ID_SET_OR_ORDER=FAIL")
if len(set(ids)) != len(ids):
    raise SystemExit("DUPLICATE_RULE_IDS=FAIL")

print("CANDIDATE_STRUCTURE=PASS")
PY

echo
echo "--- 3. Production file hash ---"
sha256sum "$PRODUCTION"
EXPECTED_PRODUCTION=8c78cf3147f9f81f7610d8ad1da8e1bef7a174ffd885e036abf70c76df65f8c8
ACTUAL_PRODUCTION=$(sha256sum "$PRODUCTION" | awk '{print $1}')
test "$ACTUAL_PRODUCTION" = "$EXPECTED_PRODUCTION"
echo "PRODUCTION_FILE_UNCHANGED=PASS"

echo
echo "ISOLATED_ANALYSISD_TEST=PASS"
echo "PRODUCTION_RULES_REPLACED=NO"
echo "WAZUH_MANAGER_RESTARTED=NO"
```

| 確かめたこと | 結果 |
|---|---|
| 候補の SHA256 | 合格 |
| XML のルートの作り | 合格 |
| ルールの数・ID | 8つすべて一致、重なりなし |
| 隔離した検査 | 合格 |
| 本番のファイル・Wazuh Manager | 変わっていない |

# おわりに

第68部で、直した `local_rules.xml` の候補を、本番に置かずに Wazuh 自身の検査で確かめました。

| 項目 | 結果 |
|---|---|
| 隔離した環境 | `/tmp/wazuh-rule-validation-20261124`（標準のルール・デコーダー・リスト、秘密を含まない最小の設定、候補のルール） |
| 隔離した設定の注意 | XML の宣言を入れない。`internal_options.conf` などは `root:wazuh`・`640` |
| `wazuh-analysisd -t -D` | 終了コード `0` |
| 本番 | まだ変えていない |

次の第69部で、候補を本番に置き、実際のルールの動きを確かめて、Wazuh Manager に読み込ませます。
