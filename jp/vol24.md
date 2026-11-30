---
title: "AI自律型サイバー防御システム 構築マニュアル 第1巻"
subtitle: "第24部　監査ログが保存されない原因を突き止める"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第1巻の第24部です。第23部で、Wazuh Indexer（OpenSearch）のセキュリティの監査ログは「有効」なのに、保存先が見つからないことがわかりました。ここでは、設定は変えずに**読み取りだけで**、その理由を突き止めます。

調べ方は次の3段階です。

1. 管理者の API で、監査の設定・インデックス・Data Stream・クラスターの設定を確かめる
2. Indexer に付いている JDK の `javap`（Java のクラスを逆アセンブルする道具）で、Security プラグインのコードを読み、監査ログの出力先（Sink）がどう選ばれるかを調べる
3. 動いている Indexer の JVM に `jcmd` で接続し、読み込まれているクラスを確かめる（読み取りだけ）

わかった結論は次のとおりです。

- 監査ログの出力先は、設定 `plugins.security.audit.type` で選ばれる。**この設定には既定の値がない**
- 設定がないと、主の出力先（default Sink）が作られず、監査のメッセージを配る仕組み（ルーター）が無効になる
- ルーターが無効だと、監査の API で `enabled: true` になっていても、**監査のイベントはどこにも保存されない**
- この環境では、設定ファイル・クラスターの設定・起動の引数・環境変数のどこにも、出力先の指定がなかった

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は **security-core VM 220（root）** です。
- 管理者の証明書（`admin.pem`・`admin-key.pem`）は Indexer に読み取りの問い合わせをするためだけに使い、中身は表示しません。
- `javap` の出力はとても長いので、本書では結果の要点だけを書きます。

# 第1章　APIで確かめる

## 1.1　インデックスの一覧

```bash
python3 - <<'PY'
import json
import ssl
import urllib.request

ctx = ssl.create_default_context(cafile="/etc/wazuh-indexer/certs/root-ca.pem")
ctx.load_cert_chain(
    certfile="/etc/wazuh-indexer/certs/admin.pem",
    keyfile="/etc/wazuh-indexer/certs/admin-key.pem"
)

url = (
    "https://127.0.0.1:9200/_cat/indices"
    "?format=json&h=index,health,status,docs.count,store.size&s=index"
)
req = urllib.request.Request(url)

with urllib.request.urlopen(req, context=ctx, timeout=10) as res:
    indices = json.loads(res.read())
    print("HTTP_STATUS:", res.status)
    for item in indices:
        name = item.get("index", "")
        if any(word in name.lower() for word in ("audit", "security", "compliance")):
            print(json.dumps(item, ensure_ascii=False))
PY
```

`auditlog6` や `auditlog6-YYYY.MM.dd` のような、監査ログのためのインデックスはありませんでした。

## 1.2　監査の設定

```bash
python3 - <<'PY'
import json
import ssl
import urllib.request

ctx = ssl.create_default_context(cafile="/etc/wazuh-indexer/certs/root-ca.pem")
ctx.load_cert_chain(
    certfile="/etc/wazuh-indexer/certs/admin.pem",
    keyfile="/etc/wazuh-indexer/certs/admin-key.pem"
)

url = "https://127.0.0.1:9200/_plugins/_security/api/audit"
req = urllib.request.Request(url)

with urllib.request.urlopen(req, context=ctx, timeout=10) as res:
    data = json.loads(res.read())
    audit = data.get("audit", {})
    print("HTTP_STATUS:", res.status)
    for key in (
        "enabled",
        "enable_rest",
        "enable_transport",
        "log_request_body",
        "resolve_indices",
        "disabled_rest_categories",
        "disabled_transport_categories",
    ):
        if key in audit:
            print(f"{key}: {json.dumps(audit[key], ensure_ascii=False)}")
    print("OTHER_TOP_LEVEL_KEYS:", sorted(k for k in data if k not in ("audit", "_readonly")))
PY
```

`HTTP_STATUS: 200` でしたが、設定は `config` の内側にあるため、このプログラムでは値が表示されませんでした。`config` の中を見ます。

```bash
python3 - <<'PY'
import json
import ssl
import urllib.request

ctx = ssl.create_default_context(cafile="/etc/wazuh-indexer/certs/root-ca.pem")
ctx.load_cert_chain(
    certfile="/etc/wazuh-indexer/certs/admin.pem",
    keyfile="/etc/wazuh-indexer/certs/admin-key.pem"
)

req = urllib.request.Request(
    "https://127.0.0.1:9200/_plugins/_security/api/audit"
)

with urllib.request.urlopen(req, context=ctx, timeout=10) as res:
    data = json.loads(res.read())
    config = data.get("config", {})
    print("HTTP_STATUS:", res.status)
    print("CONFIG_TYPE:", type(config).__name__)
    if isinstance(config, dict):
        for key, value in config.items():
            if isinstance(value, dict):
                print(f"{key}:")
                for subkey, subvalue in value.items():
                    if any(word in subkey.lower() for word in ("index", "type", "enabled", "log", "audit")):
                        print(f"  {subkey}: {json.dumps(subvalue, ensure_ascii=False)}")
            elif any(word in key.lower() for word in ("index", "type", "enabled", "log", "audit")):
                print(f"{key}: {json.dumps(value, ensure_ascii=False)}")
    else:
        print("CONFIG_VALUE_TYPE:", type(config).__name__)
PY
```

監査は有効で、`log_request_body`（リクエストの本文の記録）が `true` でした。

## 1.3　すべてのインデックス

```bash
python3 - <<'PY'
import json
import ssl
import urllib.request

ctx = ssl.create_default_context(cafile="/etc/wazuh-indexer/certs/root-ca.pem")
ctx.load_cert_chain(
    certfile="/etc/wazuh-indexer/certs/admin.pem",
    keyfile="/etc/wazuh-indexer/certs/admin-key.pem"
)

url = "https://127.0.0.1:9200/_cat/indices?format=json&h=index,docs.count,store.size&s=index"
req = urllib.request.Request(url)

with urllib.request.urlopen(req, context=ctx, timeout=10) as res:
    indices = json.loads(res.read())
    print("HTTP_STATUS:", res.status)
    print("TOTAL_INDICES:", len(indices))
    for item in indices:
        name = item.get("index", "")
        if name.startswith(".") or any(
            word in name.lower()
            for word in ("audit", "security", "compliance", "log")
        ):
            print(json.dumps(item, ensure_ascii=False))
PY
```

全25個のインデックスの中に、監査ログのものと判断できるインデックスはありませんでした。

```bash
journalctl -u wazuh-indexer --since "2026-11-20 00:00:00" --no-pager -o cat | grep -Ei 'audit|compliance|auditlog|opensearch.security.audit|security audit' | sed -E 's/(password|token|authorization)([=: ]+)[^ ]+/\1\2[REDACTED]/Ig' | tail -n 40
```

Indexer のログにも、監査の初期化やエラーの記録はありませんでした。

## 1.4　監査の設定のすべての項目

```bash
python3 - <<'PY'
import json
import ssl
import urllib.request

ctx = ssl.create_default_context(cafile="/etc/wazuh-indexer/certs/root-ca.pem")
ctx.load_cert_chain(
    certfile="/etc/wazuh-indexer/certs/admin.pem",
    keyfile="/etc/wazuh-indexer/certs/admin-key.pem"
)

req = urllib.request.Request(
    "https://127.0.0.1:9200/_plugins/_security/api/audit"
)

with urllib.request.urlopen(req, context=ctx, timeout=10) as res:
    data = json.loads(res.read())
    print("HTTP_STATUS:", res.status)

    def show_keys(obj, prefix=""):
        if isinstance(obj, dict):
            for key, value in obj.items():
                path = f"{prefix}.{key}" if prefix else key
                if isinstance(value, dict):
                    print(path + ":")
                    show_keys(value, path)
                else:
                    print(path, "=", json.dumps(value, ensure_ascii=False))
        else:
            print("CONFIG_TYPE:", type(obj).__name__)

    show_keys(data.get("config", {}))
PY
```

| 項目 | 値 |
|---|---|
| 監査の全体 | 有効 |
| REST・Transport の監査 | 有効 |
| 記録しないカテゴリー | `AUTHENTICATED`・`GRANTED_PRIVILEGES` |
| `compliance.read_metadata_only`・`write_metadata_only` | `true` |

項目の中に、出力先（Sink）を決めるものはありませんでした。

# 第2章　Securityプラグインのコードを読む

## 2.1　プラグインのファイル

```bash
grep -RniE 'auditlog6|internal_opensearch|audit.*index|index.*audit' /usr/share/wazuh-indexer/plugins/opensearch-security 2>/dev/null | head -n 40
```

プラグインは JAR（ZIP 形式）なので、`grep` では中を探せません。

```bash
find /usr/share/wazuh-indexer/plugins/opensearch-security -maxdepth 2 -type f \( -name '*.jar' -o -name 'plugin-descriptor.properties' \) -printf '%f\n' | sort
```

Security プラグインは `opensearch-security-2.19.6.0.jar` でした。`unzip` は入っていないので、パッケージは足さずに、Python の標準のライブラリで JAR の中の一覧を見ます。

```bash
python3 - <<'PY'
from zipfile import ZipFile

path = "/usr/share/wazuh-indexer/plugins/opensearch-security/opensearch-security-2.19.6.0.jar"
keywords = ("audit", "compliance", "indexhandler", "indexmanager", "logsink", "logwriter")

with ZipFile(path) as jar:
    matches = [
        name for name in jar.namelist()
        if any(word in name.lower().replace("_", "") for word in keywords)
    ]

print("MATCH_COUNT:", len(matches))
for name in matches[:80]:
    print(name)
PY
```

監査ログの出力先として、次の実装がありました。

| クラス | 出力先 |
|---|---|
| `InternalOpenSearchSink` | Indexer の中のインデックス |
| `InternalOpenSearchDataStreamSink` | Indexer の中の Data Stream |
| `ExternalOpenSearchSink` | 外部の OpenSearch |
| `Log4JSink` | ログファイル |
| `KafkaSink`・`WebhookSink` | Kafka・Webhook |
| `DebugSink`・`NoopSink` | デバッグ用・何もしない |

```bash
python3 - <<'PY'
from zipfile import ZipFile

path = "/usr/share/wazuh-indexer/plugins/opensearch-security/opensearch-security-2.19.6.0.jar"
with ZipFile(path) as jar:
    print(jar.read("static_config/static_audit.yml").decode("utf-8"))
PY
```

標準の監査設定（`static_audit.yml`）の中身は `_readonly: []` だけで、出力先はわかりませんでした。

## 2.2　設定ファイルに出力先の指定があるか

```bash
grep -RniE 'plugins\.security\.audit\.(type|config\.type|config\.index)|audit\.type|auditlog6|internal_opensearch|external_opensearch' /etc/wazuh-indexer /etc/default 2>/dev/null
```

見つかったのは設定例のファイル（`opensearch.yml.example`）だけでした。

## 2.3　javap

OS に `javap` は入っていませんが、Indexer に付いている JDK にあります。

```bash
find /usr/share/wazuh-indexer /usr/lib/jvm -type f \( -name 'jcmd' -o -name 'jstack' -o -name 'javap' \) -print 2>/dev/null | head -n 30
```

## 2.4　出力先を選ぶ処理（SinkProvider）

```bash
 /usr/share/wazuh-indexer/jdk/bin/javap -classpath /usr/share/wazuh-indexer/plugins/opensearch-security/opensearch-security-2.19.6.0.jar -p -c org.opensearch.security.auditlog.sink.SinkProvider
```

- `plugins.security.audit.type` が出力先を選ぶ
- `internal_opensearch` なら `InternalOpenSearchSink`、`internal_opensearch_data_stream` なら Data Stream に出力する

```bash
journalctl -u wazuh-indexer --since "2026-11-17 00:00:00" --no-pager -o cat | grep -Ei 'SinkProvider|sink .*created|Default endpoint could not be created|Audit logging unavailable|InternalOpenSearchSink|DebugSink|NoopSink'
```

出力先に関するログは0件でした。実際に読み込まれる設定ファイルを確かめます（値は表示しません）。

```bash
python3 - <<'PY'
from pathlib import Path

paths = [
    Path("/etc/wazuh-indexer/opensearch.yml"),
    Path("/usr/share/wazuh-indexer/config/opensearch.yml"),
]

for path in paths:
    print(f"\nFILE: {path}")
    print("EXISTS:", path.exists())
    if not path.exists():
        continue

    for number, line in enumerate(path.read_text(errors="replace").splitlines(), 1):
        stripped = line.strip()
        if "plugins.security.audit" in stripped:
            print(f"{number}: {stripped.split(':', 1)[0]}: [VALUE HIDDEN]")
PY
```

設定ファイルは `/etc/wazuh-indexer/opensearch.yml` で、`plugins.security.audit.*` の指定はありませんでした。

## 2.5　設定の既定の値

設定の登録の部分を見ます。

```bash
 /usr/share/wazuh-indexer/jdk/bin/javap -classpath '/usr/share/wazuh-indexer/lib/*:/usr/share/wazuh-indexer/plugins/opensearch-security/*' -p -c org.opensearch.security.OpenSearchSecurityPlugin | grep -n -B 5 -A 8 'plugins.security.audit.type'
```

```bash
/usr/share/wazuh-indexer/jdk/bin/javap -classpath '/usr/share/wazuh-indexer/lib/*:/usr/share/wazuh-indexer/plugins/opensearch-security/*' -p -c org.opensearch.security.OpenSearchSecurityPlugin | sed -n '2400,2455p'
```

`plugins.security.audit.type` は `Setting.simpleString()` で登録されていて、**既定の値が渡されていません**。設定ファイルに書かなければ、`internal_opensearch` などが自動で選ばれることはありません。

```bash
/usr/share/wazuh-indexer/jdk/bin/javap -classpath '/usr/share/wazuh-indexer/lib/*:/usr/share/wazuh-indexer/plugins/opensearch-security/*' -p -c org.opensearch.security.auditlog.sink.SinkProvider | grep -n -B 12 -A 18 -E 'DebugSink|NoopSink|createSink|Default endpoint could not be created|Audit logging unavailable'
```

- 出力先の種類が指定されていないと、`createSink()` は `null` を返す
- `DebugSink` は、主の出力先の代わりではなく、保存に失敗したときの予備（fallback）として作られる
- 主の出力先が作れなければ、エラーを記録して初期化を終える

# 第3章　ほかの経路で設定されていないか

## 3.1　Data Stream

```bash
python3 - <<'PY'
import json
import ssl
import urllib.request
import urllib.error

ctx = ssl.create_default_context(cafile="/etc/wazuh-indexer/certs/root-ca.pem")
ctx.load_cert_chain(
    certfile="/etc/wazuh-indexer/certs/admin.pem",
    keyfile="/etc/wazuh-indexer/certs/admin-key.pem"
)

for path in ("/_data_stream", "/_cat/data_streams?format=json"):
    req = urllib.request.Request("https://127.0.0.1:9200" + path)
    try:
        with urllib.request.urlopen(req, context=ctx, timeout=10) as r:
            data = json.loads(r.read())
            if path == "/_data_stream":
                names = [x.get("name") for x in data.get("data_streams", [])]
            else:
                names = [x.get("name") for x in data]
            print(path, "HTTP", r.status)
            print("DATA_STREAM_NAMES:", names)
    except urllib.error.HTTPError as e:
        print(path, "HTTP", e.code)
    except Exception as e:
        print(path, "ERROR:", type(e).__name__)
PY
```

`/_data_stream` は `HTTP 200` で、Data Stream は0件でした（`_cat/data_streams` は `400` でしたが、前者で空とわかります）。

## 3.2　起動の引数と環境変数

```bash
pid=$(systemctl show wazuh-indexer -p MainPID --value); if [ "$pid" -gt 0 ]; then tr '\0' '\n' < "/proc/$pid/cmdline" | grep -Ei 'audit|opensearch.yml|config' | sed -E 's/(password|token|secret)([^=]*)=.*/\1\2=[REDACTED]/I'; else echo "Indexer PID not found"; fi
```

環境変数は、名前だけを表示します（値は隠します）。

```bash
pid=$(systemctl show wazuh-indexer -p MainPID --value); if [ "$pid" -gt 0 ]; then tr '\0' '\n' < "/proc/$pid/environ" | grep -Ei 'audit|opensearch|config' | sed -E 's/=.*/=[VALUE HIDDEN]/'; else echo "Indexer PID not found"; fi
```

どちらにも、監査の出力先の指定はありませんでした。

## 3.3　クラスターの設定

永続の設定・一時の設定・既定の値のすべてから、`plugins.security.audit` を含むものを探します。

```bash
python3 - <<'PY'
import json
import ssl
import urllib.request

ctx = ssl.create_default_context(cafile="/etc/wazuh-indexer/certs/root-ca.pem")
ctx.load_cert_chain(
    certfile="/etc/wazuh-indexer/certs/admin.pem",
    keyfile="/etc/wazuh-indexer/certs/admin-key.pem"
)

url = "https://127.0.0.1:9200/_cluster/settings?include_defaults=true&flat_settings=true"
req = urllib.request.Request(url)

with urllib.request.urlopen(req, context=ctx, timeout=10) as r:
    data = json.loads(r.read())

for section in ("persistent", "transient", "defaults"):
    settings = data.get(section, {})
    matches = {
        k: ("[VALUE HIDDEN]" if any(x in k.lower() for x in ("password", "token", "secret")) else v)
        for k, v in settings.items()
        if "plugins.security.audit" in k.lower()
    }
    print(section.upper(), json.dumps(matches, ensure_ascii=False))
PY
```

どれにも指定はありませんでした。

## 3.4　出力先が null のとき

```bash
/usr/share/wazuh-indexer/jdk/bin/javap -classpath '/usr/share/wazuh-indexer/lib/*:/usr/share/wazuh-indexer/plugins/opensearch-security/*' -p -c org.opensearch.security.auditlog.sink.SinkProvider | sed -n '251,380p'
```

`createSink()` は、はじめに出力先を `null` にし、種類が `null` ならそのまま戻ります。もう1つの指定の方法（`plugins.security.audit.endpoints`）も確かめます。

```bash
grep -nEi 'plugins\.security\.audit\.(type|endpoints)|audit.*(type|endpoint)' /etc/wazuh-indexer/opensearch.yml /etc/wazuh-indexer/opensearch-security/opensearch.yml 2>/dev/null
```

0件でした。

```bash
/usr/share/wazuh-indexer/jdk/bin/javap -classpath '/usr/share/wazuh-indexer/lib/*:/usr/share/wazuh-indexer/plugins/opensearch-security/*' -p -c org.opensearch.security.auditlog.sink.SinkProvider | sed -n '1,115p'
```

`SinkProvider` の初期化は次のとおりです。

1. 予備（fallback）が指定されていなければ `DebugSink` を作る
2. 主の出力先（default）は `plugins.security.audit.type` から作る
3. 主の出力先が作れなければ、エラーを記録して初期化を終える

```bash
journalctl -u wazuh-indexer --since "2026-11-17 00:00:00" --no-pager -o cat | grep -Ei 'AuditLog|AuditLogger|AuditLogSink|SinkProvider|auditlog|audit logger|audit logging'
```

監査に関するログは0件でした。

# 第4章　イベントが配られる経路

## 4.1　監査のクラス

OS に `jar` は入っていないので、Indexer の JDK の `jar` を使います。

```bash
/usr/share/wazuh-indexer/jdk/bin/jar tf /usr/share/wazuh-indexer/plugins/opensearch-security/opensearch-security-2.19.6.0.jar | grep -Ei 'audit.*(logger|log|sink)|Audit.*(Logger|Log|Sink)|AuditLog'
```

監査のイベントを受け取るのは `AuditLogImpl`、出力先に配るのは `AuditMessageRouter` です。

```bash
/usr/share/wazuh-indexer/jdk/bin/javap -classpath '/usr/share/wazuh-indexer/lib/*:/usr/share/wazuh-indexer/plugins/opensearch-security/*' -p org.opensearch.security.auditlog.impl.AuditLogImpl
```

```bash
/usr/share/wazuh-indexer/jdk/bin/javap -classpath '/usr/share/wazuh-indexer/lib/*:/usr/share/wazuh-indexer/plugins/opensearch-security/*' -p -c org.opensearch.security.auditlog.impl.AuditLogImpl | grep -n -A 45 -B 8 -E 'enableRoutes|save\('
```

バイトコードを読み解くと、保存の処理は次の形です（Java で書き直したもの）。

```text
protected void save(AuditMessage message) {
    if (enabled) {
        messageRouter.route(message);
    }
}
```

## 4.2　ルーター

```bash
/usr/share/wazuh-indexer/jdk/bin/javap -classpath '/usr/share/wazuh-indexer/lib/*:/usr/share/wazuh-indexer/plugins/opensearch-security/*' -p -c org.opensearch.security.auditlog.routing.AuditMessageRouter
```

- 主の出力先が `null` なら、ルーターは無効（`isEnabled()` が false）
- 無効のときにイベントが来ると、`#route(AuditMessage) called but message router is disabled` というエラーを出して終わる

```bash
/usr/share/wazuh-indexer/jdk/bin/javap -classpath '/usr/share/wazuh-indexer/lib/*:/usr/share/wazuh-indexer/plugins/opensearch-security/*' -p -c org.opensearch.security.auditlog.impl.AuditLogImpl | sed -n '1,110p'
```

`setConfig()` は次の形でした。

```text
enabled = auditConfig.isEnabled() && messageRouterEnabled;
```

つまり、監査の API で `enabled: true` でも、主の出力先がなければ `messageRouterEnabled` が false になり、監査は実際には働きません。

## 4.3　起動のときのメッセージ

```bash
journalctl -u wazuh-indexer --since "2026-11-17 00:00:00" --no-pager -o cat | grep -Ei 'Message routing enabled|No default storage available|Default endpoint could not be created|audit log may not work properly|message router is disabled'
```

```bash
grep -RniE 'Message routing enabled|No default storage available|Default endpoint could not be created|message router is disabled|audit log may not work properly' /var/log/wazuh-indexer/ 2>/dev/null
```

journal にもログファイルにも、該当するメッセージはありませんでした。

# 第5章　動いているJVMを見る

## 5.1　起動の時刻

```bash
ps -eo pid,lstart,etime,args | grep '[o]rg.opensearch.bootstrap.OpenSearch'
```

構築時の Indexer は PID 1238 で、2026年11月20日 06:56:11 に起動していました（調べた期間に起動が含まれます）。

## 5.2　jcmd

`jcmd` は動いている JVM に接続して情報を取る道具です。ここでは読み取りのコマンドだけを使います。PID は自分の環境のものに置き換えてください。

```bash
/usr/share/wazuh-indexer/jdk/bin/jcmd 1238 VM.version
```

```bash
/usr/share/wazuh-indexer/jdk/bin/jcmd 1238 help
```

構築時は OpenJDK 21.0.11 でした。読み込まれている監査のクラスを確かめます。

```bash
/usr/share/wazuh-indexer/jdk/bin/jcmd 1238 VM.classes | grep -Ei 'org\.opensearch\.security\.auditlog|SinkProvider|AuditMessageRouter'
```

`AuditLogImpl`・`AuditMessageRouter`・`SinkProvider`・`DebugSink`・`InternalOpenSearchSink`・`ExternalOpenSearchSink` などは読み込まれていました。ただし、クラスが読み込まれていることと、出力先が実際に選ばれて動いていることは別です。

## 5.3　JVM と起動の設定

クラスの継承の関係を見ます。

```bash
/usr/share/wazuh-indexer/jdk/bin/jcmd 1238 VM.class_hierarchy org.opensearch.security.auditlog.impl.AuditLogImpl
```

`AuditLogImpl` は `AbstractAuditLog` を継承した通常の形で、クラスの読み込みの失敗が原因ではありません。

動いている JVM のシステムプロパティに、監査の出力先が渡されていないかを確かめます。

```text
java.lang.Object
└── AbstractAuditLog
    └── AuditLogImpl
```

表示されたのは `opensearch.path.conf=/etc/wazuh-indexer` と `opensearch.path.home=/usr/share/wazuh-indexer` だけで、監査の指定はありませんでした。ヒープ全体を調べる `GC.class_histogram` は負荷が高い（Impact: High）ため使いません。

systemd の起動の設定を確かめます。

```bash
systemctl show wazuh-indexer -p EnvironmentFiles -p Environment -p ExecStart
```

設定のディレクトリは `/etc/wazuh-indexer`、環境の設定のファイルは `/etc/default/wazuh-indexer` で、どちらにも `plugins.security.audit.type` の有効な指定はありません（第2章 2.2）。見つかったのは設定例のファイル（`opensearch.yml.example`）の中の行だけでした。

# おわりに

第24部で突き止めたことは次のとおりです。

| 項目 | 結果 |
|---|---|
| 監査の API の設定 | 有効（`log_request_body: true`） |
| `plugins.security.audit.type` | どこにも指定がない（既定の値もない） |
| 主の出力先（default Sink） | 作られない |
| ルーター | 無効になる |
| 監査ログ | **保存されていない**と考えられる |

次の部では、`plugins.security.audit.type` を設定して監査ログを Indexer の中に保存するようにし、リクエストの本文を記録しないようにします。
