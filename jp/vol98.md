---
title: "AI自律型サイバー防御システム 構築マニュアル 第4巻"
subtitle: "第98部　本物のオーケストレーターの HTTP のテストと差分の監査"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第4巻の第98部です。第97部では、オーケストレーターを模したものにして、レポートが HTTP のレスポンスに入ることを確かめました。ここでは次のことを行います。

1. 本物の `SecurityAnalysisOrchestrator` と `SecurityReportAgent` を通して、シャドウの API に HTTP で分析を頼む
2. 本番とシャドウのソースの差分を監査し、5番目のエージェント以外の意図しない変更が無いことを確かめる
3. テストのレポートの日本語の文字が欠けて見えた件を調べる

LLM の分析だけをテスト用の決まった応答に置き換え、DB への保存は止め、Ollama・Wazuh にはつなぎません。本番のプロセス（PID 724）には触れません。

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）

# 第1章　本番とシャドウのプロセス

> **実行先：VM 230**

```bash
set -e

PID=724

echo "===== PROCESS ====="
ps -p "$PID" -o pid,user,lstart,etime,args

echo
echo "===== PROCESS STATUS ====="
grep -E '^(Name|State|Threads|VmRSS):' "/proc/$PID/status"

echo
echo "===== LOADED PYTHON MODULES ====="
grep -E '/opt/ai-defense-manager/app/(agents|schemas)/' \
  "/proc/$PID/maps" |
  awk '{print $NF}' |
  sort -u |
  head -80

echo
echo "===== NEW AGENT SOURCE FILES ====="
stat -c '%n | modified=%y | size=%s' \
  /opt/ai-defense-manager/app/agents/security_report.py \
  /opt/ai-defense-manager/app/schemas/security_report.py

echo
echo "===== PRODUCTION HEALTH ====="
curl -sS --max-time 3 http://127.0.0.1:8000/health
echo
```

> **実行先：VM 230**

```bash
set -e

PID=724

echo "===== COMMAND LINE ====="
tr '\0' ' ' < "/proc/$PID/cmdline"
echo

echo
echo "===== WORKING DIRECTORY ====="
readlink -f "/proc/$PID/cwd"

echo
echo "===== EXECUTABLE ====="
readlink -f "/proc/$PID/exe"

echo
echo "===== PYTHON ENVIRONMENT (SAFE FIELDS ONLY) ====="
tr '\0' '\n' < "/proc/$PID/environ" |
  grep -E '^(VIRTUAL_ENV|PYTHONPATH|PYTHONHOME|PWD)=' || true

echo
echo "===== SHADOW PROCESS ====="
if test -f /var/tmp/ai-defense-manager-shadow/data/uvicorn.pid; then
  SPID=$(cat /var/tmp/ai-defense-manager-shadow/data/uvicorn.pid)
  ps -p "$SPID" -o pid,user,lstart,etime,args
else
  echo "SHADOW_PID_FILE_MISSING"
fi
```

| 項目 | 本番 | シャドウ |
|---|---|---|
| PID | 724 | 21984 |
| ポート | 8000 | 8001 |
| 作業のディレクトリ | `/opt/ai-defense-manager` | 独立したディレクトリ |
| 実行のユーザー | ai-defense | ai-defense |

本番は `/opt/ai-defense-manager` から `app.main:app` を起動していて、`PYTHONPATH` は設定されていません。`/proc/724/maps` に Python のソースが出ないのは、Python がソースをメモリにマップしないためです。

# 第2章　本物のオーケストレーターを通す

## 2.1　処理の順と外への接続

> **実行先：VM 230**

```bash
set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

echo "===== ORCHESTRATOR ====="
sed -n '1,300p' "$SHADOW/app/agents/security_analysis_orchestrator.py"

echo
echo "===== REPORT AGENT ====="
sed -n '1,260p' "$SHADOW/app/agents/security_report.py"

echo
echo "===== ANALYSIS API ROUTE REFERENCES ====="
grep -R -n -E 'SecurityAnalysisOrchestrator|analyze\(|save_analysis|fetch.*wazuh' \
  "$SHADOW/app/api" "$SHADOW/app/routers" 2>/dev/null |
  head -100 || true
```

> **実行先：VM 230**

```bash
set -e

FILE=/var/tmp/ai-defense-manager-shadow/app/agents/security_analysis_orchestrator.py

echo "===== ORCHESTRATOR SOURCE ====="
sed -n '1,280p' "$FILE"

echo
echo "===== EXTERNAL CALLS IN AGENT PIPELINE ====="
grep -n -E 'await |httpx|requests|ollama|Wazuh|fetch_|save_|SecurityReportAgent|\.generate\(' \
  "$FILE" \
  /var/tmp/ai-defense-manager-shadow/app/agents/log_analysis.py \
  /var/tmp/ai-defense-manager-shadow/app/agents/threat_analysis.py \
  /var/tmp/ai-defense-manager-shadow/app/agents/incident_correlation.py \
  /var/tmp/ai-defense-manager-shadow/app/agents/defense_policy.py \
  2>/dev/null || true
```

オーケストレーターの処理の順は次のとおりです。

1. `IncidentCorrelationAgent.analyze()`：イベントの相関
2. `ThreatAnalysisAgent.analyze()`：脅威の分析
3. `DefensePolicyAgent.evaluate()`：サーバーの側のポリシーの判定
4. `SecurityReportAgent.generate()`：5番目のエージェントのレポート
5. `SecurityAnalysisResult` に4つの結果を入れる

5番目のエージェントはポリシーの判定のあとに動き、操作を実行する処理はありません。脅威の分析はログの分析を `await` で呼び、その先で LLM につなぐので、そこだけを置き換えます。

> **実行先：VM 230**

```bash
set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

echo "===== ANALYSIS ROUTE ====="
sed -n '1,180p' "$SHADOW/app/api/analysis.py"

echo
echo "===== THREAT ANALYSIS ====="
sed -n '1,180p' "$SHADOW/app/agents/threat_analysis.py"

echo
echo "===== LOG ANALYSIS SERVICE ====="
sed -n '1,240p' "$SHADOW/app/agents/log_analysis.py"

echo
echo "===== ANALYSIS REQUEST SCHEMA ====="
sed -n '1,260p' "$SHADOW/app/schemas/analysis.py"

echo
echo "===== PROPOSAL SCHEMA ====="
sed -n '1,280p' "$SHADOW/app/schemas/analysis_proposal.py"
```

> **実行先：VM 230**

```bash
set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

echo "===== SECURITY EVENT SCHEMA ====="
sed -n '1,280p' "$SHADOW/app/schemas/security_event.py"

echo
echo "===== EXISTING HTTP TEST FIXTURE ====="
grep -n -A100 -B15 -E 'SecurityEvent|AIAnalysisRequest|events|HTTP integration|test_' \
  "$SHADOW/data/security_analysis_test_fixtures.py" |
  head -220
```

> **実行先：VM 230**

```bash
set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

echo "===== DEFENSE POLICY ====="
sed -n '1,300p' "$SHADOW/app/agents/defense_policy.py"

echo
echo "===== INCIDENT CORRELATION ====="
sed -n '1,300p' "$SHADOW/app/agents/incident_correlation.py"

echo
echo "===== RESPONSE SCHEMA ====="
sed -n '1,280p' "$SHADOW/app/schemas/security_analysis_response.py"
```

## 2.2　HTTP のテスト

同じエージェント・同じカテゴリ・10分以内のイベントを2件用意して、相関のまとまりを作ります。LLM の決まった応答は `NOTIFY` にし、ブロックなどの実行の操作は使いません。通知の提案はポリシーで許可されますが、人の承認が要る状態になります。

> **実行先：VM 230**

```bash
set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

runuser -u ai-defense -- env \
  PYTHONPATH="$SHADOW" \
  SHADOW="$SHADOW" \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import os
import pathlib
from datetime import datetime, timedelta, timezone
from uuid import uuid4
from unittest.mock import AsyncMock, patch

os.chdir(os.environ["SHADOW"])

from fastapi.testclient import TestClient
from app.main import app
from app.schemas.analysis_proposal import AIAnalysisProposal, RecommendedAction

token_path = pathlib.Path(
    "/var/tmp/ai-defense-manager-shadow/data/test-analyze-token.txt"
)
token = token_path.read_text().strip()
assert token, "isolated test token is empty"

event_id_1 = uuid4()
event_id_2 = uuid4()
request_id = uuid4()
now = datetime.now(timezone.utc)

proposal = AIAnalysisProposal(
    summary="シャドウ環境の統合テスト用通知提案",
    severity="high",
    confidence=0.95,
    evidence_event_ids=[event_id_1, event_id_2],
    recommended_action=RecommendedAction.NOTIFY,
    reasoning="同一エージェントから短時間に発生した認証イベントを確認",
)

async_analyze = AsyncMock(return_value=proposal)

payload = {
    "request_id": str(request_id),
    "requested_language": "ja",
    "events": [
        {
            "event_id": str(event_id_1),
            "source": "internal",
            "observed_at": now.isoformat(),
            "severity": "high",
            "agent_id": "shadow-test-agent",
            "agent_name": "Shadow Test Agent",
            "event_category": "authentication",
            "event_summary": "Shadow integration test event 1",
        },
        {
            "event_id": str(event_id_2),
            "source": "internal",
            "observed_at": (now + timedelta(seconds=30)).isoformat(),
            "severity": "high",
            "agent_id": "shadow-test-agent",
            "agent_name": "Shadow Test Agent",
            "event_category": "authentication",
            "event_summary": "Shadow integration test event 2",
        },
    ],
}

with (
    patch("app.agents.log_analysis.analyze_events", new=async_analyze),
    patch("app.api.analysis.save_analysis") as save_mock,
):
    client = TestClient(app)
    try:
        response = client.post(
            "/api/v1/analysis",
            json=payload,
            headers={"Authorization": f"Bearer {token}"},
        )
    finally:
        client.close()

print("HTTP_STATUS:", response.status_code)
assert response.status_code == 200, response.text

body = response.json()
report = body.get("report")
assert report is not None, "report missing from HTTP response"

print("REPORT_PRESENT: True")
print("REPORT_LANGUAGE:", report["requested_language"])
print("REPORT_SEVERITY:", report["severity"])
print("REPORT_EVENT_COUNT:", report["event_count"])
print("REPORT_EVIDENCE_COUNT:", len(report["evidence_event_ids"]))
print("REPORT_CORRELATED_COUNT:", len(report["correlated_event_ids"]))
print("REPORT_POLICY_ALLOWED:", report["policy_allowed"])
print("REPORT_ACTION_TYPE:", report["policy_action_type"])
print("REPORT_HUMAN_APPROVAL_REQUIRED:", report["requires_human_approval"])
print("REPORT_SUMMARY:", report["summary"])
print("THREAT_ANALYSIS_STUB_CALL_COUNT:", async_analyze.call_count)
print("SAVE_ANALYSIS_CALL_COUNT:", save_mock.call_count)

assert report["requested_language"] == "ja"
assert report["event_count"] == 2
assert len(report["evidence_event_ids"]) == 2
assert len(report["correlated_event_ids"]) == 2
assert report["policy_allowed"] is True
assert report["policy_action_type"] == "notify"
assert report["requires_human_approval"] is True
assert async_analyze.call_count == 1
assert save_mock.call_count == 1

print("REAL_ORCHESTRATOR_HTTP_REPORT_TEST: PASS")
print("DATABASE_PERSISTENCE_SUPPRESSED: PASS")
print("EXTERNAL_AI_AND_WAZUH_CALLS: SUPPRESSED")
PY
```

| 確かめた項目 | 結果 |
|---|---|
| HTTP の応答 | 200 |
| 日本語のレポート | OK |
| イベント2件・証拠のイベントの ID | 一致 |
| インシデントの相関 | 2件とも成功 |
| 防御のポリシー | 許可（`notify`） |
| 人の承認の要求 | True |
| LLM の分析の置き換えの呼び出し | 1回 |
| DB への保存・Ollama と Wazuh への通信 | 止めた |

通知の操作は提案されただけで、実行されていません。

> **注意：** このテストの出力の `REPORT_SUMMARY` では、テストの入力の日本語「シャドウ環境の統合テスト用通知提案」の末尾が「知提案」のように見えました。第4章で調べます。

## 2.3　テストのあとの DB

> **実行先：VM 230**

```bash
set -e

SHADOW_DB=/var/tmp/ai-defense-manager-shadow/data/ai-defense-shadow.db
PROD_DB=/opt/ai-defense-manager/data/ai-defense.db

echo "===== SHADOW DATABASE ====="
runuser -u ai-defense -- \
  /opt/ai-defense-manager/venv/bin/python - "$SHADOW_DB" <<'PY'
import sqlite3
import sys

db = sys.argv[1]
con = sqlite3.connect(f"file:{db}?mode=ro", uri=True)

print("INTEGRITY:", con.execute("PRAGMA integrity_check").fetchone()[0])
print("FOREIGN_KEY_VIOLATIONS:",
      len(con.execute("PRAGMA foreign_key_check").fetchall()))

for table in (
    "analysis_runs",
    "analysis_evidence",
    "api_tokens",
    "audit_logs",
):
    count = con.execute(f'SELECT COUNT(*) FROM "{table}"').fetchone()[0]
    print(f"ROWS_{table}:", count)

con.close()
PY

echo
echo "===== PRODUCTION DATABASE (READ ONLY) ====="
runuser -u ai-defense -- \
  /opt/ai-defense-manager/venv/bin/python - "$PROD_DB" <<'PY'
import sqlite3
import sys

con = sqlite3.connect(f"file:{sys.argv[1]}?mode=ro", uri=True)
print("INTEGRITY:", con.execute("PRAGMA integrity_check").fetchone()[0])
print("FOREIGN_KEY_VIOLATIONS:",
      len(con.execute("PRAGMA foreign_key_check").fetchall()))
print("ANALYSIS_RUNS:",
      con.execute("SELECT COUNT(*) FROM analysis_runs").fetchone()[0])
con.close()
PY

echo
echo "===== PRODUCTION HEALTH ====="
curl -sS --max-time 3 http://127.0.0.1:8000/health
echo

echo
echo "===== SHADOW HEALTH ====="
curl -sS --max-time 3 http://127.0.0.1:8001/health
echo
```

シャドウの DB は `integrity_check` が `ok`、外部キーの違反は0、分析の履歴は4件のままで、HTTP のテストで履歴は増えていません。本番の DB も `ok` で、本番とシャドウの API はどちらも正常に動いていました。

# 第3章　本番とシャドウの差分の監査

> **実行先：VM 230**

```bash
set -e

PROD=/opt/ai-defense-manager
SHADOW=/var/tmp/ai-defense-manager-shadow

echo "===== PYTHON FILE LIST DIFFERENCE ====="
diff -u \
  <(cd "$PROD" && find app -type f -name '*.py' | sort) \
  <(cd "$SHADOW" && find app -type f -name '*.py' | sort) || true

echo
echo "===== CONTENT DIFFERENCE SUMMARY ====="
python3 - "$PROD" "$SHADOW" <<'PY'
import hashlib
import pathlib
import sys

prod = pathlib.Path(sys.argv[1]) / "app"
shadow = pathlib.Path(sys.argv[2]) / "app"

pfiles = {p.relative_to(prod) for p in prod.rglob("*.py") if p.is_file()}
sfiles = {p.relative_to(shadow) for p in shadow.rglob("*.py") if p.is_file()}

print("PRODUCTION_PYTHON_FILES:", len(pfiles))
print("SHADOW_PYTHON_FILES:", len(sfiles))
print("PRODUCTION_ONLY:", len(pfiles - sfiles))
print("SHADOW_ONLY:", len(sfiles - pfiles))

changed = []
for rel in sorted(pfiles & sfiles):
    a = hashlib.sha256((prod / rel).read_bytes()).hexdigest()
    b = hashlib.sha256((shadow / rel).read_bytes()).hexdigest()
    if a != b:
        changed.append(str(rel))

print("CONTENT_DIFFERENCES:", len(changed))
for name in changed:
    print("DIFFERENT:", name)
PY

echo
echo "===== FIFTH AGENT FILES ====="
stat -c '%n | %s bytes | %y' \
  "$PROD/app/agents/security_report.py" \
  "$PROD/app/schemas/security_report.py" \
  "$SHADOW/app/agents/security_report.py" \
  "$SHADOW/app/schemas/security_report.py"

echo
echo "===== KEY INTEGRATION FILES ====="
for f in \
  app/agents/security_analysis_orchestrator.py \
  app/schemas/security_analysis_response.py \
  app/api/analysis.py \
  app/api/wazuh.py
do
  echo "--- $f"
  sha256sum "$PROD/$f" "$SHADOW/$f"
done
```

| 項目 | 結果 |
|---|---|
| Python のファイルの数 | 本番39、シャドウ39 |
| 片方にだけあるファイル | 0 |
| 内容が違うファイル | 1（`app/services/analysis_history.py`） |
| 5番目のエージェントの2つのファイル | 同じ |
| オーケストレーター・API・レスポンスのスキーマ | SHA-256 が一致 |

> **実行先：VM 230**

```bash
set -e

echo "===== ANALYSIS HISTORY SOURCE DIFF ====="
diff -u \
  /opt/ai-defense-manager/app/services/analysis_history.py \
  /var/tmp/ai-defense-manager-shadow/app/services/analysis_history.py || true

echo
echo "===== DATABASE PATH REFERENCES ====="
grep -n -E 'DB_PATH|ai-defense\.db|shadow' \
  /opt/ai-defense-manager/app/services/analysis_history.py \
  /var/tmp/ai-defense-manager-shadow/app/services/analysis_history.py

echo
echo "===== PRODUCTION SOURCE HASH ====="
sha256sum /opt/ai-defense-manager/app/services/analysis_history.py

echo
echo "===== SHADOW SOURCE HASH ====="
sha256sum /var/tmp/ai-defense-manager-shadow/app/services/analysis_history.py
```

違いは `analysis_history.py` の `DB_PATH` の1行だけで、シャドウの DB を分けるための変更（第96部）でした。アプリケーションの処理の変更ではありません。

> **実行先：VM 230**

```bash
set -e

PROD=/opt/ai-defense-manager
SHADOW=/var/tmp/ai-defense-manager-shadow

echo "===== DEPENDENCY LOCK ====="
if cmp -s "$PROD/requirements.lock" "$SHADOW/requirements.lock"; then
  echo "REQUIREMENTS_LOCK: IDENTICAL"
else
  echo "REQUIREMENTS_LOCK: DIFFERENT"
  diff -u "$PROD/requirements.lock" "$SHADOW/requirements.lock" || true
fi

echo
echo "===== ROOT DEPENDENCY / CONFIG FILES ====="
for f in requirements.txt requirements.lock pyproject.toml setup.cfg pytest.ini alembic.ini; do
  if [ -f "$PROD/$f" ]; then
    printf '%s: ' "$f"
    sha256sum "$PROD/$f" | awk '{print $1}'
  fi
done

echo
echo "===== NON-PYTHON APP FILE DIFFERENCES ====="
diff -u \
  <(cd "$PROD" && find app -type f ! -name '*.py' ! -path '*/__pycache__/*' | sort) \
  <(cd "$SHADOW" && find app -type f ! -name '*.py' ! -path '*/__pycache__/*' | sort) || true

echo
echo "===== NON-PYTHON APP CONTENT CHECK ====="
python3 - "$PROD/app" "$SHADOW/app" <<'PY'
import hashlib
import pathlib
import sys

prod = pathlib.Path(sys.argv[1])
shadow = pathlib.Path(sys.argv[2])

def files(root):
    return {
        p.relative_to(root)
        for p in root.rglob("*")
        if p.is_file()
        and p.suffix != ".py"
        and "__pycache__" not in p.parts
    }

a, b = files(prod), files(shadow)
print("PRODUCTION_FILES:", len(a))
print("SHADOW_FILES:", len(b))
print("PRODUCTION_ONLY:", len(a - b))
print("SHADOW_ONLY:", len(b - a))

changed = []
for rel in sorted(a & b):
    h1 = hashlib.sha256((prod / rel).read_bytes()).hexdigest()
    h2 = hashlib.sha256((shadow / rel).read_bytes()).hexdigest()
    if h1 != h2:
        changed.append(str(rel))

print("CONTENT_DIFFERENCES:", len(changed))
for name in changed:
    print("DIFFERENT:", name)
PY
```

`requirements.lock` の SHA-256 は一致し、`app/` の中の Python 以外のファイルも数・内容とも一致しました。5番目のエージェントのソースと依存のパッケージについて、シャドウの環境にだけある意図しない変更はありません。

# 第4章　日本語の文字の欠けを調べる

## 4.1　サニタイザー

> **実行先：VM 230**

```bash
set -e

cd /opt/ai-defense-manager

echo "===== SANITIZER DEFINITION ====="
grep -R -n -B 5 -A 45 \
  --include='*.py' \
  'def sanitize_analysis_text' \
  app

echo
echo "===== SANITIZER REFERENCES ====="
grep -R -n \
  --include='*.py' \
  'sanitize_analysis_text' \
  app tests || true

echo
echo "===== REPORT AGENT CLEANING LOGIC ====="
grep -n -B 8 -A 35 \
  -E 'def _clean|sanitize_analysis_text|summary|reasoning' \
  app/agents/security_report.py
```

SecurityReportAgent は文字列を自分では加工せず、`sanitize_analysis_text()` に渡しています。実際の取り除きの処理は、その中の `_sanitize_text()` です。

> **実行先：VM 230**

```bash
set -e

cd /opt/ai-defense-manager

echo "===== EVENT SANITIZER IMPLEMENTATION ====="
sed -n '1,95p' app/services/event_sanitizer.py

echo
echo "===== SANITIZER TESTS ====="
grep -R -n -B 3 -A 8 \
  --include='test_*.py' \
  -E 'sanitize_analysis_text|sanitize_event_summary|event_sanitizer' \
  tests || true

echo
echo "===== JAPANESE TEXT SANITIZATION ====="
PYTHONPATH=/opt/ai-defense-manager \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
from app.services.event_sanitizer import sanitize_analysis_text

samples = [
    "シャドウ環境の統合テスト用通知提案",
    "通知",
    "通",
    "知",
    "シャドウ環境の統合テスト用知提案",
]

for value in samples:
    result = sanitize_analysis_text(value, 2000)
    print("INPUT :", repr(value))
    print("OUTPUT:", repr(result))
    print("UNCHANGED:", value == result)
    print()
PY
```

画面の表示では入力も出力も「知提案」で、`UNCHANGED: True` でした。Python の文字列は変更できないので、サニタイザーが元の文字列を書き換えたわけではありません。端末への入力や表示で欠けていないか、Unicode のコードポイントで確かめます。

> **実行先：VM 230**

```bash
set -e

cd /opt/ai-defense-manager

echo "===== SANITIZER SOURCE ====="
sed -n '1,90p' app/services/event_sanitizer.py

echo
echo "===== UNICODE FIDELITY TEST ====="
PYTHONPATH=/opt/ai-defense-manager \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
from app.services.event_sanitizer import sanitize_analysis_text

samples = [
    "\u901a\u77e5",
    "\u30b7\u30e3\u30c9\u30a6\u74b0\u5883\u306e\u7d71\u5408\u30c6\u30b9\u30c8\u7528\u901a\u77e5\u63d0\u6848",
]

for original in samples:
    result = sanitize_analysis_text(original, 2000)

    print("INPUT_REPR:", ascii(original))
    print("OUTPUT_REPR:", ascii(result))
    print("INPUT_CODEPOINTS:", [f"U+{ord(c):04X}" for c in original])
    print("OUTPUT_CODEPOINTS:", [f"U+{ord(c):04X}" for c in result])
    print("UNCHANGED:", original == result)
    print()
PY
```

| 確かめた項目 | 結果 |
|---|---|
| 「通知」の入力 | U+901A U+77E5 |
| 「通知」の出力 | U+901A U+77E5 |
| 長い日本語の文の入力と出力 | 完全に一致 |

サニタイザーは制御文字・認証情報・API のキー・メールアドレス・IP アドレスなどを処理しますが、日本語の文字を選んで消すルールはありません。

## 4.2　レポートを作る前とあと

> **実行先：VM 230**

```bash
set -e

cd /opt/ai-defense-manager

PYTHONPATH=/opt/ai-defense-manager \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
from app.agents.security_report import SecurityReportAgent
from app.services.event_sanitizer import sanitize_analysis_text

expected = "\u30b7\u30e3\u30c9\u30a6\u74b0\u5883\u306e\u7d71\u5408\u30c6\u30b9\u30c8\u7528\u901a\u77e5\u63d0\u6848"

print("EXPECTED:", ascii(expected))
print("SANITIZER:", ascii(sanitize_analysis_text(expected, 2000)))
print("AGENT_CLEAN:", ascii(SecurityReportAgent._clean(expected, 2000)))
print("SANITIZER_MATCH:", expected == sanitize_analysis_text(expected, 2000))
print("AGENT_CLEAN_MATCH:", expected == SecurityReportAgent._clean(expected, 2000))
PY
```

Unicode の入力・`sanitize_analysis_text()`・`SecurityReportAgent._clean()` の3つの段階で、「通知提案」のコードポイントは完全に一致しました。レポートを作る処理には、文字が欠ける原因は見つかりませんでした。

## 4.3　過去の HTTP のテストの入力

> **実行先：VM 230**

```bash
set -e

FIXTURE=/var/tmp/ai-defense-manager-shadow/data/security_analysis_test_fixtures.py

echo "===== HTTP TEST FIXTURE STRING REFERENCES ====="
grep -n -B 5 -A 8 -E \
  '統合テスト|通知提案|REPORT_SUMMARY|summary|SecurityAnalysisOrchestrator' \
  "$FIXTURE" || true

echo
echo "===== REPORT SUMMARY TEST REFERENCES ====="
grep -R -n -B 4 -A 6 \
  --include='test_*.py' \
  -E '統合テスト用通知提案|REPORT_SUMMARY|SecurityReportAgent' \
  /opt/ai-defense-manager/tests || true
```

過去の HTTP のテストの入力は `proposal.summary` が `Test analysis`、`report.summary` が `HTTP integration security report` で、日本語の「通知提案」は実際には確かめていませんでした。第2章の「シャドウ環境の統合テスト用通知提案」は、別の実行のコードで設定した文字列です。HTTP のレスポンスまで含めた日本語の文字列の確認は、記録の範囲では終わっていません。

# おわりに

第98部で、本物のオーケストレーターを通した HTTP のテストと、本番とシャドウの差分の監査を行いました。

| 項目 | 結果 |
|---|---|
| 本物のオーケストレーターの HTTP のテスト | 200、相関・ポリシー・レポートが正常、人の承認が要る |
| DB | シャドウの履歴は増えていない、本番・シャドウとも `ok` |
| 差分 | `analysis_history.py` の `DB_PATH` の1行だけ |
| 依存のパッケージ | `requirements.lock` が一致 |
| 日本語の文字 | サニタイザーとレポートの処理では欠けない。HTTP の境界まで含めた確認はまだ |
| 本番への反映 | まだ（PID 724 は古いコードのまま） |

次の第99部では、レポートの言語まで含めて確かめ直し、シャドウの環境で実際の LLM を通します。
