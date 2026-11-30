---
title: "AI自律型サイバー防御システム 構築マニュアル 第4巻"
subtitle: "第85部　全体のテストと準備の確認（/ready）"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第4巻の第85部です。ここまでで、AI Defense Manager に、分析・承認・実行のゲートウェイ・復旧・Wazuh との連携・実行の時間切れの見張りを作りました。ここでは次のことを行います。

1. 今の実装とテストを見直し、正しい Python の環境で全テストを実行する
2. 本番の運用に足りない、見張り・障害の検知・通知を洗い出す
3. プロセスが生きていること（`/health`）とは別に、DB が使える準備ができていることを返す `/ready` を足す

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）

# 第1章　今の実装とテスト

## 1.1　実装を見直す

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== SOURCE CHANGE STATUS ====="
git status --short 2>/dev/null || echo "Git status unavailable"

echo
echo "===== ANALYSIS HISTORY / POLICY IMPLEMENTATION ====="
rg -n -C 2 \
  'def save_analysis|policy_decision|ActionProposal|NO_ACTION|not_required|rejected' \
  app tests 2>/dev/null | head -65

echo
echo "===== RELEVANT SOURCE FILES ====="
find app tests -maxdepth 4 -type f \
  \( -iname '*analysis*' -o -iname '*wazuh*' -o -iname '*policy*' -o -iname '*schema*' \) \
  -printf '%p\n' 2>/dev/null | head -45

echo
echo "===== INSPECTION COMPLETE ====="
```

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== ANALYSIS HISTORY: REMAINDER ====="
sed -n '130,340p' app/services/analysis_history.py

echo
echo "===== SECURITY ANALYSIS RESPONSE ====="
sed -n '1,260p' app/schemas/security_analysis_response.py

echo
echo "===== API TEST COVERAGE ====="
sed -n '1,280p' tests/test_security_analysis_api.py

echo
echo "===== HISTORY POLICY TEST REMAINDER ====="
sed -n '130,320p' tests/test_analysis_history_policy.py

echo
echo "===== RESPONSE / HISTORY REFERENCES ====="
rg -n 'SecurityAnalysisResponse|from_result|correlation|policy_decision|save_analysis' \
  app tests | head -100

echo
echo "===== INSPECTION COMPLETE ====="
```

分析の API と Wazuh の API はどちらも、提案（`proposal`）・相関（`correlation`）・サーバーの側の防御の判断（`policy_decision`）のレスポンスを返し、履歴は防御の判断にもとづいて `pending`・`rejected`・`not_required` で保存されていました（第72部）。

## 1.2　正しい Python でテストする

Ubuntu では `python` という名前のコマンドが無く、システムの Python 3.12.3 には `pydantic` が入っていません。サービスと同じ仮想環境（`/opt/ai-defense-manager/venv`）でテストします。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== PROJECT PYTHON ENVIRONMENTS ====="
for p in \
  /opt/ai-defense-manager/.venv/bin/python \
  /opt/ai-defense-manager/venv/bin/python \
  /opt/venv/bin/python
do
  if [ -x "$p" ]; then
    echo "FOUND: $p"
    "$p" --version
    "$p" -c 'import pydantic; print("pydantic:", pydantic.__version__)' 2>&1
  fi
done

echo
echo "===== SERVICE EXECUTABLE ====="
systemctl show ai-defense-manager.service \
  --property=ExecStart --no-pager

echo
echo "===== PROJECT ROOT ====="
ls -ld .venv venv pyproject.toml requirements.txt 2>/dev/null
```

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== POLICY / HISTORY / ORCHESTRATOR TESTS ====="
./venv/bin/python -m unittest -v \
  tests.test_analysis_history_policy \
  tests.test_security_analysis_orchestrator

echo
echo "===== TEST RUN COMPLETE ====="
```

防御の判断・履歴の保存・統括のエージェントのテスト12件が合格しました。AI の推奨だけでは実行できる操作にならず、サーバーの側の防御の判断と人間の承認が要ることを確かめました。

## 1.3　全体の構成と全テスト

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== APPLICATION MODULES ====="
find app -maxdepth 3 -type f -name '*.py' \
  | sort | head -100

echo
echo "===== TEST MODULES ====="
find tests -maxdepth 2 -type f -name 'test_*.py' \
  | sort | head -100

echo
echo "===== API ROUTES ====="
grep -RnhE '^[[:space:]]*@.*\.(get|post|put|patch|delete)' \
  app/api --include='*.py' 2>/dev/null | head -60

echo
echo "===== CLI / BACKGROUND SERVICES ====="
find app -maxdepth 3 -type f -name '*.py' \
  | grep -E '/(cli|services)/' | sort | head -80

echo
echo "===== INVENTORY COMPLETE ====="
```

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== FULL TEST SUITE ====="
./venv/bin/python -m unittest discover -s tests -p 'test_*.py' 2>&1 \
  | tail -35

echo
echo "===== TEST RUN COMPLETE ====="
```

全207件が合格しました。`StarletteDeprecationWarning` は警告で、失敗ではありません。

# 第2章　運用に足りないもの

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== APPLICATION ROUTER REGISTRATION ====="
grep -nE 'include_router|FastAPI\(|lifespan|middleware' app/main.py

echo
echo "===== API ENDPOINTS ====="
grep -RnhE '@router\.(get|post|put|patch|delete)\(' app/api \
  --include='*.py' | sort

echo
echo "===== MONITORING / NOTIFICATION IMPLEMENTATION ====="
grep -RilE 'prometheus|metrics|health|readiness|alert|notification|webhook|heartbeat' \
  app tests --include='*.py' | head -25

echo
echo "===== SYSTEMD UNITS ====="
systemctl list-unit-files --no-legend --no-pager \
  | grep -E 'ai-defense|uvicorn' | head -25

echo
echo "===== PROJECT TOP LEVEL ====="
find . -maxdepth 1 -mindepth 1 -type d -printf '%f\n' | sort
```

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== MAIN APPLICATION ====="
sed -n '1,180p' app/main.py

echo
echo "===== CONFIGURATION ====="
sed -n '1,200p' app/core/config.py

echo
echo "===== API AUTHENTICATION ====="
sed -n '1,180p' app/core/api_auth.py

echo
echo "===== ROUTE PATHS ====="
grep -RnE '@router\.(get|post|put|patch|delete)' app/api \
  --include='*.py' -A4 | head -100

echo
echo "===== HEALTH / READINESS REFERENCES ====="
grep -RniE 'health|readiness|liveness|startup|dependency check' \
  app tests --include='*.py' | head -60
```

| 項目 | 今の状態 |
|---|---|
| API のルーター | 分析・Wazuh・承認・復旧の4つ |
| systemd | 本体・実行の時間切れの見張り・FSS の検証 |
| 外部のサービスの見張り・通知・ハートビート | 無い |
| `/health` | 決まった `status: ok` と版を返すだけ。DB が使えなくても正常と答えるおそれがある |

既存の `/health` は変えずに、生きていること（liveness）と、使える準備ができていること（readiness）を分けます。

# 第3章　/ready を足す

## 3.1　DB の作り

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== DATABASE PATHS / CONNECTION FUNCTIONS ====="
grep -RnE 'DB_PATH|DATABASE_PATH|sqlite3\.connect|def _connect|def initialize_database|def initialize_api_token_store' \
  app/services app/core --include='*.py' | head -70

echo
echo "===== DATABASE CONFIGURATION REFERENCES ====="
grep -RnE 'analysis\.db|api.token|data/|sqlite' \
  app/services app/core --include='*.py' | head -70

echo
echo "===== HEALTH TEST REFERENCES ====="
grep -RnE '(/health|health\()|status.*ok|readiness|liveness' \
  tests --include='*.py' | head -70

echo
echo "===== SERVICE USER AND RESTRICTIONS ====="
systemctl show ai-defense-manager.service \
  --property=User --property=Group --property=ProtectSystem \
  --property=ReadWritePaths --property=ReadOnlyPaths --no-pager
```

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== ANALYSIS HISTORY CONNECTION ====="
sed -n '1,135p' app/services/analysis_history.py

echo
echo "===== API TOKEN CONNECTION ====="
sed -n '1,75p' app/services/api_tokens.py

echo
echo "===== DATABASE TABLE DEFINITIONS ====="
grep -nE 'CREATE TABLE|CREATE INDEX|CREATE UNIQUE INDEX' \
  app/services/analysis_history.py app/services/execution_gateway.py \
  app/services/api_tokens.py | head -70

echo
echo "===== EXISTING MAIN TEST STRUCTURE ====="
ls tests/test_*main* tests/test_*health* 2>/dev/null || true
```

分析の履歴・承認・API トークン・実行の記録は、すべて1つの SQLite の DB（`ai-defense.db`）にあります。準備の確認では、既存の `_connect()` や `initialize_database()` を呼びません（通常の接続の設定や初期化が動くため）。見張り専用の読み取りだけの接続（SQLite の `mode=ro`）を分けます。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== EXECUTION TABLE SCHEMA ====="
sed -n '1,115p' app/services/execution_gateway.py

echo
echo "===== PRODUCTION DATABASE FILE ====="
if [ -f /opt/ai-defense-manager/data/ai-defense.db ]; then
  stat -c 'exists=%F owner=%U group=%G mode=%a size=%s bytes' \
    /opt/ai-defense-manager/data/ai-defense.db
else
  echo "DATABASE FILE NOT FOUND"
fi

echo
echo "===== SQLITE READ-ONLY TABLE INVENTORY ====="
./venv/bin/python - <<'PY'
import sqlite3
from pathlib import Path

p = Path("/opt/ai-defense-manager/data/ai-defense.db")
if not p.is_file():
    print("DATABASE_NOT_FOUND")
else:
    try:
        conn = sqlite3.connect(f"file:{p}?mode=ro", uri=True, timeout=3)
        rows = conn.execute(
            "SELECT name FROM sqlite_master WHERE type='table' ORDER BY name"
        ).fetchall()
        print("\n".join(row[0] for row in rows))
        conn.close()
    except sqlite3.Error as exc:
        print(f"READ_ONLY_CHECK_FAILED: {type(exc).__name__}")
PY
```

本番の DB に、必要な7つのテーブルがすべてあり、読み取りだけの接続も成功しました。

## 3.2　作って試す

| 項目 | 内容 |
|---|---|
| `/health` | 変えない（プロセスが生きているか） |
| `/ready` | 新しく作る。`mode=ro` で DB を開き、必須のテーブルがあれば `200`、DB が無い・テーブルが欠けていれば `503` |
| 認証 | 変えない |

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

# 1. 読み取り専用DB診断モジュール
cat > app/services/readiness.py <<'PY'
import sqlite3
from pathlib import Path

from app.services.analysis_history import DB_PATH


REQUIRED_TABLES = frozenset({
    "analysis_runs",
    "analysis_evidence",
    "action_proposals",
    "action_approvals",
    "audit_logs",
    "api_tokens",
    "execution_records",
})


def check_database_readiness(db_path: Path = DB_PATH) -> bool:
    """Check required tables through a strictly read-only SQLite connection."""
    try:
        uri = f"{db_path.resolve().as_uri()}?mode=ro"
        conn = sqlite3.connect(uri, uri=True, timeout=2.0)
        try:
            conn.execute("PRAGMA query_only = ON")
            tables = {
                row[0]
                for row in conn.execute(
                    "SELECT name FROM sqlite_master WHERE type='table'"
                ).fetchall()
            }
            if not REQUIRED_TABLES.issubset(tables):
                return False
            conn.execute("SELECT 1").fetchone()
            return True
        finally:
            conn.close()
    except (sqlite3.Error, OSError, ValueError):
        return False
PY

# 2. /ready endpoint registration
./venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/main.py")
source = path.read_text()

if "from fastapi import FastAPI, Request, HTTPException" not in source:
    source = source.replace(
        "from fastapi import FastAPI, Request",
        "from fastapi import FastAPI, Request, HTTPException",
        1,
    )

if "from app.services.readiness import check_database_readiness" not in source:
    source = source.replace(
        "from app.services.api_tokens import initialize_api_token_store",
        "from app.services.api_tokens import initialize_api_token_store\n"
        "from app.services.readiness import check_database_readiness",
        1,
    )

route = '''

@app.get("/ready")
async def readiness():
    if not check_database_readiness():
        raise HTTPException(
            status_code=503,
            detail="Service dependencies are not ready",
        )
    return {
        "status": "ready",
        "service": "ai-defense-manager",
        "version": settings.app_version,
    }
'''

if '@app.get("/ready")' not in source:
    if '@app.get("/health")' not in source:
        raise SystemExit("Health route anchor not found; no route added")
    source = source.rstrip() + route + "\n"

path.write_text(source)
PY

# 3. Readiness tests using temporary databases only
cat > tests/test_readiness.py <<'PY'
import sqlite3
import tempfile
import unittest
from pathlib import Path

from app.services.readiness import (
    REQUIRED_TABLES,
    check_database_readiness,
)


class TestDatabaseReadiness(unittest.TestCase):
    def test_missing_database_is_not_ready(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "missing.db"
            self.assertFalse(check_database_readiness(path))
            self.assertFalse(path.exists())

    def test_missing_required_table_is_not_ready(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "partial.db"
            with sqlite3.connect(path) as conn:
                conn.execute("CREATE TABLE analysis_runs (id INTEGER)")
            self.assertFalse(check_database_readiness(path))

    def test_all_required_tables_are_ready(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "ready.db"
            with sqlite3.connect(path) as conn:
                for table in REQUIRED_TABLES:
                    conn.execute(f'CREATE TABLE "{table}" (id INTEGER)')
            self.assertTrue(check_database_readiness(path))


if __name__ == "__main__":
    unittest.main()
PY

# 4. Focused tests
echo "===== READINESS TESTS ====="
./venv/bin/python -m unittest -v tests.test_readiness
```

準備の確認の3件（DB が無い・必須のテーブルが欠けている・そろっている）が合格しました。一時的な DB だけで確かめています。

## 3.3　全テストと HTTP の確認

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== FULL TEST SUITE ====="
./venv/bin/python -m unittest discover -s tests -p 'test_*.py' 2>&1 \
  | tail -30

echo
echo "===== HEALTH / READINESS HTTP TEST ====="
./venv/bin/python - <<'PY'
from fastapi.testclient import TestClient
from app.main import app

with TestClient(app) as client:
    for path in ("/health", "/ready"):
        response = client.get(path)
        print(f"{path}: HTTP {response.status_code}")
        print(response.json())
PY

echo
echo "===== VALIDATION COMPLETE ====="
```

全210件が合格し、`/health` は `200`（`status: ok`）、`/ready` は `200`（`status: ready`）を返しました。

> **注意：** この確認で使った `TestClient` は、アプリケーションの lifespan を動かすので、`initialize_database()` と `initialize_api_token_store()` が**本番の DB に対して**実行されました。`TestClient` をコンテキストマネージャーとして使うと lifespan が動きます（第72部）。

## 3.4　本番の DB を確かめる

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

./venv/bin/python - <<'PY'
import sqlite3
from pathlib import Path

path = Path("/opt/ai-defense-manager/data/ai-defense.db")
conn = sqlite3.connect(
    f"{path.resolve().as_uri()}?mode=ro",
    uri=True,
    timeout=3,
)
conn.execute("PRAGMA query_only = ON")

tables = [
    row[0] for row in conn.execute(
        "SELECT name FROM sqlite_master "
        "WHERE type='table' AND name NOT LIKE 'sqlite_%' ORDER BY name"
    )
]

print("===== READ-ONLY DATABASE STATUS =====")
for table in tables:
    count = conn.execute(f'SELECT COUNT(*) FROM "{table}"').fetchone()[0]
    print(f"{table}: {count} rows")

print(f"TOTAL_TABLES: {len(tables)}")
conn.close()
PY
```

| テーブル | 件数 |
|---|---:|
| `analysis_runs` | 4 |
| `analysis_evidence` | 28 |
| `action_proposals` | 4 |
| `action_approvals` | 4 |
| `audit_logs` | 4 |
| `api_tokens` | 2 |
| `execution_records` | 0 |

7つのテーブルがすべてあり、件数にも異常はありませんでした。

# おわりに

第85部で、全体のテストを見直し、`/ready` を足しました。

| 項目 | 結果 |
|---|---|
| 全テスト | 210件 合格 |
| `/health` | 生きているか（変えていない） |
| `/ready` | DB を読み取りだけで確かめる（`200`・`503`） |
| 本番の DB | 7つのテーブルがそろっている |
| 本番のサービス | 再起動していない（`/ready` はまだ動いているプロセスに入っていない） |

次の第86部では、Ollama と Wazuh の Relay を見張る仕組みを作ります。
