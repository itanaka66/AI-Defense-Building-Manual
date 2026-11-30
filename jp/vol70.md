---
title: "AI自律型サイバー防御システム 構築マニュアル 第4巻"
subtitle: "第70部　AI防御のエージェントを作り始める"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第4巻の第70部です。第69部までで、Wazuh の防御の土台と、AI Defense Manager（VM 230）の入力・出力・認証・ログの守りを整えました。ここからは、その上に **AI 防御のエージェント**を作ります。

この部では、最初の2つのエージェントを作ります。

| エージェント | 役割 |
|---|---|
| `LogAnalysisAgent` | ログの分析。既存の AI の分析（`analyze_events()`）に任せる、読むだけの薄い層 |
| `ThreatAnalysisAgent` | 脅威の分析と証拠の検証。ログの分析の結果について、証拠のイベントの ID の重なり・欠け・入力との食い違いを独立に確かめる |

決めた原則は次のとおりです。

1. エージェントは読み取りと分析だけを行い、防御の操作を実行しない
2. `TEMPORARY_BLOCK_IP` を提案できても、実際の遮断はしない。防御の操作は既存の `ActionProposal` の制約（承認が要る、`PENDING` で始まる）に従う
3. 既存の API・DB・設定・サービスは変えない。テストは模した分析を使い、Ollama への通信や DB へのアクセスをしない
4. 既存のファイルを上書きしない

## 第4巻について

本書から「第4巻」です。第3巻（第45部〜第69部）で、LLM による分析の入力・出力・認証・ログの守りと、Wazuh のローカルのルールの修復までを整えました。第4巻では、その上に AI 防御のエージェントを作ります。エージェントは読み取りと分析だけを行い、防御の操作は実行しません。さらに、防御の操作の承認と実行の管理、依存するサービスの見張りと障害・回復のメールの通知、DB の日次のバックアップを作り、5番目のエージェント（セキュリティのレポート）を本番から切り離したシャドウの環境で確かめます。シャドウの環境では続けて、実際の LLM を通した分析、模擬の実行アダプターと実行の検証の記録、トークンに持たせた主体の ID による API の認可、実行の API とドライランのサービス・API を作り、本番に入れる前の点検を行い、トランザクションの扱いや通知のワーカーを直し、本番だけにあったテストをシャドウに移します。

| 部 | 内容 |
|---|---|
| 第70部 | AI防御のエージェントを作り始める |
| 第71部 | 相関・統括・防御の判断のエージェント |
| 第72部 | 防御の判断を統括に組み込み API につなぐ |
| 第73部 | 拒否した操作の試験と送信元の IP の受け渡し |
| 第74部 | 止まっていた Wazuh Manager を起動し直す |
| 第75部 | 実際のイベントを AI の分析に通す |
| 第76部 | 操作の提案を承認・拒否する仕組み |
| 第77部 | 承認の API を隔離して確かめ、承認の理由を残す |
| 第78部 | 承認の結合テストと実行のゲートウェイ |
| 第79部 | 実行のゲートウェイを本番の DB につなぎ、守りを強くする |
| 第80部 | 実行のキャンセル・時間切れ・復旧 |
| 第81部 | 復旧の API と recovery の権限 |
| 第82部 | トークンの発行・失効の監査と CLI のテスト |
| 第83部 | 実行の時間切れを定期的に見張る |
| 第84部 | DB の移行の点検と FSS の検証の失敗 |
| 第85部 | 全体のテストと準備の確認（/ready） |
| 第86部 | Ollama と Relay の見張り |
| 第87部 | 見張りの履歴と障害・回復の判定 |
| 第88部 | 通知の Outbox |
| 第89部 | メールの中継のサーバーを整える |
| 第90部 | メールを送る部品と通知のワーカー |
| 第91部 | 障害の検知と Outbox を本番でつなぐ |
| 第92部 | 通知のワーカーを本番で動かす |
| 第93部 | DB の日次のバックアップ |
| 第94部 | 5番目のエージェント SecurityReportAgent |
| 第95部 | 動いている API とディスクのコードの食い違い |
| 第96部 | シャドウの環境を作る |
| 第97部 | シャドウの環境でレポートを HTTP で確かめる |
| 第98部 | 本物のオーケストレーターの HTTP のテストと差分の監査 |
| 第99部 | シャドウの環境で実際の LLM を通す |
| 第100部 | 模擬の実行アダプターで実行の流れを確かめる |
| 第101部 | 実行の検証の記録（表とサービス） |
| 第102部 | verify のスコープと検証の API |
| 第103部 | 入力の検査を強め、認証を共通にする |
| 第104部 | トークンに主体の ID を持たせる |
| 第105部 | 検証の API を主体の ID で動かす |
| 第106部 | 実行の記録に実行者の主体の ID を持たせる |
| 第107部 | 取り消し・DB のラッパー・検証で実行者の主体を確かめる |
| 第108部 | 復旧と承認の API を主体の ID で動かす |
| 第109部 | 分析を頼んだ主体を履歴に残す |
| 第110部 | 本番の確認とトークン管理のテスト |
| 第111部 | 検証の表に DB の制約を足す |
| 第112部 | 実行の API |
| 第113部 | ドライランのサービス |
| 第114部 | ドライランの API |
| 第115部 | 行動の種類の型を確かめる |
| 第116部 | 本番に入れる前の点検（実行と検証） |
| 第117部 | トークンと認証の点検 |
| 第118部 | 正しくない主体の ID を 401 にする |
| 第119部 | トークンと認証のテストを増やす |
| 第120部 | 互換とサービスのユーザーでのテスト |
| 第121部 | スキーマの移行のトランザクション（実行と検証） |
| 第122部 | DB の初期化を1つのトランザクションにする |
| 第123部 | 実行ゲートウェイの処理を SAVEPOINT で守る |
| 第124部 | 検証の記録と通知の Outbox |
| 第125部 | 通知のワーカーの時間とリース |
| 第126部 | 本番のテストを戻し、通知の取得を確かめる |
| 第127部 | 本番だけにあるテストを移す（依存のサービスと分析の履歴） |
| 第128部 | 本番だけにあるテストを移す（トークン・API・エージェント） |
| 第129部 | 認証の変わった API のテストを移す |

第1巻〜第3巻と同じ環境（Proxmox・VM 220 security-core・VM 230 ai-defense-manager・VM 101 ollama-gpu・LXC 109 PostgreSQL など）を前提にしています。

## スクリプトのダウンロード

本書で使用したスクリプトは下記からダウンロードできます。

https://github.com/itanaka66/AI-Defense-Building-Manual/releases

## 巻と部の構成

本マニュアルは、構築の記録の量が多いため、次の4つの巻に分けています。部の番号は巻をまたいで通し番号です。

| 巻 | 部 | 主な内容 |
|---|---|---|
| 第1巻 | 第1部〜第27部 | 防御基盤（Wazuh・Collector・PostgreSQL・監視）、AI Defense Manager、Wazuh の検索用ユーザー、中継API（Relay）、AI 分析とその保護、点検、Wazuh Indexer の監査ログの有効化と検証 |
| 第2巻 | 第28部〜第44部 | Collector の点検・復旧・再発防止、ログの切り替えへの対策と欠けたイベントの復旧、Prometheus による監視とルールの試験、PostgreSQL の点検、バックアップ（論理・LXC・ZFS のスナップショット）と復元の試験、TrueNAS の保存先、再起動のあとの障害の対策 |
| 第3巻 | 第45部〜第69部 | LLM 分析の入力・出力の安全（許可リスト・伏せ字・承認の方針）、Relay との連携、API のトークンによる認証、エラーとログの点検、ログの改ざんの検知（FSS）、Wazuh のローカルのルールの修復 |
| 第4巻 | 第70部〜 | AI 防御のエージェント（ログの分析・脅威の分析・イベントの相関・分析の統括・防御の判断・レポート）、承認と実行の管理、Wazuh Manager の復旧、見張りと障害・回復のメールの通知、DB の日次のバックアップ、シャドウの環境での検証（実際の LLM・模擬の実行・実行の検証・主体の ID による認可・実行の API・ドライラン・本番に入れる前の点検・テストの強化） |

**第1巻**

| 部 | 題名 |
|---|---|
| 第1部 | 防御基盤の構築とWazuhによる監視 |
| 第2部 | PostgreSQLログの安全な監視と相関検知 |
| 第3部 | アラート保存Collectorの構築 |
| 第4部 | Collectorの監査と強化版の開発 |
| 第5部 | 強化版Collectorの本番反映 |
| 第6部 | データ整合性の検証と運用監査 |
| 第7部 | Collectorの耐障害性の仕上げ |
| 第8部 | 統合監視基盤の構築 |
| 第9部 | Collectorの停止からの復旧と運用の点検 |
| 第10部 | AI Defense Managerの準備 |
| 第11部 | AI Defense Managerの土台づくり |
| 第12部 | AI分析サービスとWazuh連携の調査 |
| 第13部 | Wazuh Indexerの読み取り専用ユーザー |
| 第14部 | アラート中継API（Relay）の構築 |
| 第15部 | Relayの接続情報をVM 230へ安全に渡す |
| 第16部 | WazuhアラートをAI分析につなぐ |
| 第17部 | AI Defense Managerのサービス化と起動順序 |
| 第18部 | 分析履歴をSQLiteに残す |
| 第19部 | LLMに渡す情報を最小にする |
| 第20部 | 信頼度の修正と保存データの保護 |
| 第21部 | VM 230のSSHを公開鍵認証に切り替える |
| 第22部 | Relayと接続情報の点検 |
| 第23部 | Indexerの権限と監査ログの調査 |
| 第24部 | 監査ログが保存されない原因を突き止める |
| 第25部 | 監査ログの保存先を設定する |
| 第26部 | 監査ログでリクエストの本文を記録しない |
| 第27部 | 監査ログが保存されていることを確かめる |

**第2巻**

| 部 | 題名 |
|---|---|
| 第28部 | Collectorの点検と停止の原因 |
| 第29部 | 読み残しを出さずにCollectorを動かし直す |
| 第30部 | Collectorが同じ理由で止まらないようにする |
| 第31部 | ログの切り替えでCollectorが読めなくなる原因と対策 |
| 第32部 | 実際の切り替えの確認と欠けたイベントの復旧 |
| 第33部 | Collectorの状態をPrometheusで監視する |
| 第34部 | Wazuh本体の状態をPrometheusで監視する |
| 第35部 | アラートのルールの試験と本番での確認 |
| 第36部 | PostgreSQLの点検 |
| 第37部 | PostgreSQLのバックアップと復元の試験 |
| 第38部 | TrueNASをバックアップの保存先にする |
| 第39部 | 保存先の登録と定期バックアップの準備 |
| 第40部 | PostgreSQLの論理バックアップを完成させる |
| 第41部 | LXC 109のバックアップと隔離した復元の試験 |
| 第42部 | バックアップの保護とTrueNASのスナップショット |
| 第43部 | 再起動のあとのバックアップ障害と復旧 |
| 第44部 | 復元したデータベースを本番と比べる |

**第3巻**

| 部 | 題名 |
|---|---|
| 第45部 | LLM分析の準備とWazuhの設定ファイルの修復 |
| 第46部 | アラートを分類しLLMに渡す項目を決める |
| 第47部 | AI Defense Managerの既存の実装を調べる |
| 第48部 | Wazuhのイベントの変換を7項目に絞る |
| 第49部 | Relayが返す項目を7つに絞る |
| 第50部 | 新しいコードの反映とVM 230の固定のアドレス |
| 第51部 | VM 230からRelayへのTLSと認証を確かめる |
| 第52部 | 実際のアラートを取りRelayの502を直す |
| 第53部 | 分析から保存までの流れを点検する |
| 第54部 | LLMの出力の伏せ字と承認の方針 |
| 第55部 | 統合の点検と大量の要求への備え |
| 第56部 | APIの認証の点検と設計 |
| 第57部 | APIのトークンによる認証を作る |
| 第58部 | トークンの処理とCLIを強くする |
| 第59部 | APIの認証を本番に入れる |
| 第60部 | エラーの応答とログから情報が漏れないようにする |
| 第61部 | ログの秘密の点検とjournalの容量の上限 |
| 第62部 | ログの改ざんに備えるFSSの鍵を作る |
| 第63部 | FSSの検証の鍵をProxmoxのホストに移す |
| 第64部 | FSSの封印を動かして確かめる |
| 第65部 | 別のホストでFSSを確かめる（VM 240） |
| 第66部 | FSSの検証を15分ごとに自動で行う |
| 第67部 | Wazuhのローカルのルールの壊れを見つける |
| 第68部 | 直したルールを隔離した環境で確かめる |
| 第69部 | 直したルールを本番に入れる |

**第4巻**

| 部 | 題名 |
|---|---|
| 第70部 | AI防御のエージェントを作り始める |
| 第71部 | 相関・統括・防御の判断のエージェント |
| 第72部 | 防御の判断を統括に組み込み API につなぐ |
| 第73部 | 拒否した操作の試験と送信元の IP の受け渡し |
| 第74部 | 止まっていた Wazuh Manager を起動し直す |
| 第75部 | 実際のイベントを AI の分析に通す |
| 第76部 | 操作の提案を承認・拒否する仕組み |
| 第77部 | 承認の API を隔離して確かめ、承認の理由を残す |
| 第78部 | 承認の結合テストと実行のゲートウェイ |
| 第79部 | 実行のゲートウェイを本番の DB につなぎ、守りを強くする |
| 第80部 | 実行のキャンセル・時間切れ・復旧 |
| 第81部 | 復旧の API と recovery の権限 |
| 第82部 | トークンの発行・失効の監査と CLI のテスト |
| 第83部 | 実行の時間切れを定期的に見張る |
| 第84部 | DB の移行の点検と FSS の検証の失敗 |
| 第85部 | 全体のテストと準備の確認（/ready） |
| 第86部 | Ollama と Relay の見張り |
| 第87部 | 見張りの履歴と障害・回復の判定 |
| 第88部 | 通知の Outbox |
| 第89部 | メールの中継のサーバーを整える |
| 第90部 | メールを送る部品と通知のワーカー |
| 第91部 | 障害の検知と Outbox を本番でつなぐ |
| 第92部 | 通知のワーカーを本番で動かす |
| 第93部 | DB の日次のバックアップ |
| 第94部 | 5番目のエージェント SecurityReportAgent |
| 第95部 | 動いている API とディスクのコードの食い違い |
| 第96部 | シャドウの環境を作る |
| 第97部 | シャドウの環境でレポートを HTTP で確かめる |
| 第98部 | 本物のオーケストレーターの HTTP のテストと差分の監査 |
| 第99部 | シャドウの環境で実際の LLM を通す |
| 第100部 | 模擬の実行アダプターで実行の流れを確かめる |
| 第101部 | 実行の検証の記録（表とサービス） |
| 第102部 | verify のスコープと検証の API |
| 第103部 | 入力の検査を強め、認証を共通にする |
| 第104部 | トークンに主体の ID を持たせる |
| 第105部 | 検証の API を主体の ID で動かす |
| 第106部 | 実行の記録に実行者の主体の ID を持たせる |
| 第107部 | 取り消し・DB のラッパー・検証で実行者の主体を確かめる |
| 第108部 | 復旧と承認の API を主体の ID で動かす |
| 第109部 | 分析を頼んだ主体を履歴に残す |
| 第110部 | 本番の確認とトークン管理のテスト |
| 第111部 | 検証の表に DB の制約を足す |
| 第112部 | 実行の API |
| 第113部 | ドライランのサービス |
| 第114部 | ドライランの API |
| 第115部 | 行動の種類の型を確かめる |
| 第116部 | 本番に入れる前の点検（実行と検証） |
| 第117部 | トークンと認証の点検 |
| 第118部 | 正しくない主体の ID を 401 にする |
| 第119部 | トークンと認証のテストを増やす |
| 第120部 | 互換とサービスのユーザーでのテスト |
| 第121部 | スキーマの移行のトランザクション（実行と検証） |
| 第122部 | DB の初期化を1つのトランザクションにする |
| 第123部 | 実行ゲートウェイの処理を SAVEPOINT で守る |
| 第124部 | 検証の記録と通知の Outbox |
| 第125部 | 通知のワーカーの時間とリース |
| 第126部 | 本番のテストを戻し、通知の取得を確かめる |
| 第127部 | 本番だけにあるテストを移す（依存のサービスと分析の履歴） |
| 第128部 | 本番だけにあるテストを移す（トークン・API・エージェント） |
| 第129部 | 認証の変わった API のテストを移す |

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root。`aidefense` でログインしたときは `sudo -i` で root になる）

# 第1章　既存の作りを調べる

## 1.1　サービスとアプリケーション

> **実行先：VM 230**

```bash
set -uo pipefail

echo "===== VM230: AI DEFENSE AGENT BUILD PREFLIGHT ====="

echo
echo "--- 1. Host and account ---"
hostname
id

echo
echo "--- 2. Existing service state ---"
systemctl status ai-defense-manager.service --no-pager -l | head -35

echo
echo "--- 3. Service configuration metadata ---"
systemctl show ai-defense-manager.service \
  -p ActiveState \
  -p SubState \
  -p MainPID \
  -p NRestarts \
  -p User \
  -p WorkingDirectory \
  -p FragmentPath

echo
echo "--- 4. Running application process ---"
PID="$(systemctl show ai-defense-manager.service -p MainPID --value)"
if [ "${PID:-0}" -gt 0 ] 2>/dev/null; then
  ps -p "$PID" -o pid=,user=,stat=,etime=,comm=
  printf 'PROCESS_CWD='
  readlink "/proc/$PID/cwd" || true
else
  echo "MAINPID_NOT_AVAILABLE"
fi

echo
echo "--- 5. Existing application directory candidates ---"
for d in /opt/ai-defense-manager /opt/ai-defense /home/aidefense/ai-defense-manager; do
  if [ -d "$d" ]; then
    ls -ld "$d"
    find "$d" -maxdepth 2 -type d \
      \( -name agents -o -name api -o -name core -o -name policies -o -name schemas -o -name services \) \
      -print 2>/dev/null
  fi
done

echo
echo "READ_ONLY_PREFLIGHT=YES"
echo "SERVICE_RESTARTED=NO"
echo "FILES_MODIFIED=NO"
```

API は `127.0.0.1:8000` で動き（Main PID `2340`、NRestarts 0）、作業のディレクトリは `/opt/ai-defense-manager` でした。

> **実行先：VM 230**

```bash
sudo -i

ROOT=/opt/ai-defense-manager

echo "===== VM230: ROOT-LEVEL APPLICATION SOURCE INVENTORY ====="

echo
echo "--- 1. Application directories ---"
find "$ROOT/app" "$ROOT/tests" -maxdepth 4 -type d -print | sort

echo
echo "--- 2. Python source files ---"
find "$ROOT/app" "$ROOT/tests" -maxdepth 5 -type f \
  \( -name '*.py' -o -name 'pyproject.toml' \) \
  -printf '%p\n' | sort

echo
echo "--- 3. Application source file metadata ---"
find "$ROOT/app" -maxdepth 4 -type f -name '*.py' \
  -printf '%M %u:%g %s bytes %p\n' | sort

echo
echo "--- 4. Test file metadata ---"
find "$ROOT/tests" -maxdepth 4 -type f \
  -printf '%M %u:%g %s bytes %p\n' | sort

echo
echo "--- 5. Dependency lock metadata ---"
stat -c '%A %U:%G %s bytes %n' "$ROOT/requirements.lock"

echo
echo "SOURCE_CONTENT_READ=NO"
echo "CONFIG_AND_DATABASE_READ=NO"
echo "FILES_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
```

`/opt/ai-defense-manager/app` と `tests` は root の持ち物で、`aidefense` からは読めません（アプリケーションのコードを守る作り）。この守りは変えません。

## 1.2　ソースの一覧と AI の分析の作り

> **実行先：VM 230**

```bash
echo "===== VM230: PYTHON SOURCE FILE LIST ====="

find /opt/ai-defense-manager/app \
     /opt/ai-defense-manager/tests \
     -type f -name '*.py' -print | sort

echo
echo "FILES_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
```

```bash
set -uo pipefail

ROOT=/opt/ai-defense-manager

echo "===== VM230: AI ANALYSIS ARCHITECTURE DISCOVERY ====="

echo
echo "--- 1. Existing package directories ---"
find "$ROOT/app" -maxdepth 3 -type d -print | sort

echo
echo "--- 2. API route and function declarations ---"
grep -nE '^[[:space:]]*@|^[[:space:]]*(async )?def |^[[:space:]]*class ' \
  "$ROOT/app/api/analysis.py" \
  "$ROOT/app/api/wazuh.py" \
  "$ROOT/app/main.py" || true

echo
echo "--- 3. Service function and class declarations ---"
grep -nE '^[[:space:]]*(async )?def |^[[:space:]]*class ' \
  "$ROOT/app/services/ai_analysis.py" \
  "$ROOT/app/services/event_sanitizer.py" \
  "$ROOT/app/services/wazuh_relay.py" \
  "$ROOT/app/services/analysis_history.py" || true

echo
echo "--- 4. Schema declarations ---"
grep -nE '^[[:space:]]*class ' \
  "$ROOT/app/schemas/"*.py || true

echo
echo "--- 5. Test file inventory ---"
find "$ROOT/tests" -maxdepth 5 -type f -printf '%P\n' | sort

echo
echo "SOURCE_CONTENT_DUMP=NO"
echo "SECRETS_READ=NO"
echo "FILES_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
```

| 既存のもの | 役割 |
|---|---|
| `app/services/ai_analysis.py` | AI の分析のエンジン |
| `app/services/wazuh_relay.py` | Wazuh のイベントの取得 |
| `app/services/event_sanitizer.py` | イベントの伏せ字 |
| `app/services/analysis_history.py` | 分析の履歴の保存 |
| `app/agents`・`app/policies` | ディレクトリだけで、Python のファイルは無い |

## 1.3　入出力の型と検証

> **実行先：VM 230**

```bash
python3 - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager/app")

targets = [
    "api/analysis.py",
    "api/wazuh.py",
    "services/ai_analysis.py",
    "services/wazuh_relay.py",
    "services/event_sanitizer.py",
    "services/analysis_history.py",
    "schemas/analysis.py",
    "schemas/security_event.py",
    "schemas/analysis_proposal.py",
]

print("===== VM230: EXISTING AI INTERFACE CONTRACTS =====")

for relative in targets:
    path = root / relative
    print(f"\n--- {relative} ---")

    try:
        tree = ast.parse(path.read_text(encoding="utf-8"))
    except Exception as exc:
        print(f"AST_READ_ERROR={type(exc).__name__}")
        continue

    for node in tree.body:
        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            args = [arg.arg for arg in node.args.args]
            print(f"FUNCTION {node.name}({', '.join(args)})")

        elif isinstance(node, ast.ClassDef):
            print(f"CLASS {node.name}")
            for child in node.body:
                if isinstance(child, ast.AnnAssign) and isinstance(child.target, ast.Name):
                    print(f"  FIELD {child.target.id}")
                elif isinstance(child, (ast.FunctionDef, ast.AsyncFunctionDef)):
                    print(f"  METHOD {child.name}")

print("\n--- Agent and policy files ---")
for directory in ("agents", "policies"):
    path = root / directory
    print(f"[{directory}]")
    if path.exists():
        for item in sorted(path.rglob("*")):
            if item.is_file() and "__pycache__" not in item.parts:
                print(item.relative_to(root))

print("\nREAD_ONLY_AST_INSPECTION=YES")
print("FILES_MODIFIED=NO")
print("SERVICE_RESTARTED=NO")
PY
```

```bash
python3 - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager/app/schemas")
targets = [
    "analysis.py",
    "security_event.py",
    "analysis_proposal.py",
    "action.py",
    "wazuh.py",
]

print("===== VM230: SCHEMA TYPES AND VALIDATION CONTRACTS =====")

for filename in targets:
    path = root / filename
    print(f"\n--- {filename} ---")

    try:
        tree = ast.parse(path.read_text(encoding="utf-8"))
    except Exception as exc:
        print(f"PARSE_ERROR={type(exc).__name__}")
        continue

    for node in tree.body:
        if isinstance(node, ast.ClassDef):
            print(f"\nCLASS {node.name}")

            for child in node.body:
                if isinstance(child, ast.AnnAssign):
                    name = child.target.id if isinstance(child.target, ast.Name) else "?"
                    annotation = ast.unparse(child.annotation)
                    default = "required" if child.value is None else "has_default"
                    print(f"  FIELD {name}: {annotation} [{default}]")

                elif isinstance(child, (ast.FunctionDef, ast.AsyncFunctionDef)):
                    args = [arg.arg for arg in child.args.args]
                    print(f"  METHOD {child.name}({', '.join(args)})")

                elif isinstance(child, ast.Assign):
                    names = [
                        target.id for target in child.targets
                        if isinstance(target, ast.Name)
                    ]
                    if names:
                        print(f"  CLASS_CONSTANT {', '.join(names)}")

print("\nSCHEMA_CONTENT_SECRETS=NOT_REQUESTED")
print("DATABASE_CONTENT_READ=NO")
print("FILES_MODIFIED=NO")
print("SERVICE_RESTARTED=NO")
PY
```

最初のエージェントは、既存の `AIAnalysisRequest` と `AIAnalysisProposal` を入出力に使えます。`AIAnalysisProposal` には `confidence`・`evidence_event_ids`・`requires_human_approval` などがあります。

> **実行先：VM 230**

```bash
python3 - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager/app/schemas")
targets = {
    "security_event.py": {"require_timezone", "validate_ip_address"},
    "analysis_proposal.py": {"validate_action_constraints"},
    "action.py": {"validate_action"},
}

print("===== VM230: SECURITY VALIDATOR IMPLEMENTATION =====")

for filename, wanted in targets.items():
    path = root / filename
    source = path.read_text(encoding="utf-8")
    lines = source.splitlines()
    tree = ast.parse(source)

    print(f"\n--- {filename} ---")
    for node in ast.walk(tree):
        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)) and node.name in wanted:
            start = node.lineno
            end = node.end_lineno
            print(f"\n[{node.name}: lines {start}-{end}]")
            for number in range(start, end + 1):
                print(f"{number:4}: {lines[number - 1]}")

print("\nVALIDATOR_CODE_ONLY=YES")
print("DATABASE_CONTENT_READ=NO")
print("FILES_MODIFIED=NO")
print("SERVICE_RESTARTED=NO")
PY
```

- IP の遮断の提案には、別々の証拠のイベントが2件以上要る
- 遮断の対象はグローバルの IP だけ
- `target_ip` と `ttl_seconds` が必須
- 人の承認が必須
- 実行の提案は `PENDING` で始まる

## 1.4　モデルへの問い合わせの流れ

> **実行先：VM 230**

```bash
python3 - <<'PY'
import ast
from pathlib import Path

base = Path("/opt/ai-defense-manager/app")

targets = [
    "services/ai_analysis.py",
    "services/wazuh_relay.py",
    "services/event_sanitizer.py",
    "core/config.py",
    "api/analysis.py",
    "api/wazuh.py",
]

print("===== VM230: AI ENGINE DEPENDENCY MAP =====")

for relative in targets:
    path = base / relative
    tree = ast.parse(path.read_text(encoding="utf-8"))

    print(f"\n--- {relative} ---")

    for node in tree.body:
        if isinstance(node, ast.Import):
            names = [alias.name for alias in node.names]
            print("IMPORT:", ", ".join(names))

        elif isinstance(node, ast.ImportFrom):
            names = [alias.name for alias in node.names]
            print(f"FROM {node.module}: {', '.join(names)}")

        elif isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            calls = set()
            for child in ast.walk(node):
                if isinstance(child, ast.Call):
                    func = child.func
                    if isinstance(func, ast.Name):
                        calls.add(func.id)
                    elif isinstance(func, ast.Attribute):
                        calls.add(func.attr)

            print(f"FUNCTION {node.name}")
            if calls:
                print("  CALLS:", ", ".join(sorted(calls)))

        elif isinstance(node, ast.ClassDef):
            print(f"CLASS {node.name}")
            for child in node.body:
                if isinstance(child, ast.AnnAssign) and isinstance(child.target, ast.Name):
                    print(f"  CONFIG_FIELD: {child.target.id}")
                elif isinstance(child, (ast.FunctionDef, ast.AsyncFunctionDef)):
                    print(f"  METHOD: {child.name}")

print("\nDEPENDENCY_NAMES_ONLY=YES")
print("CONFIG_VALUES_DISPLAYED=NO")
print("SECRETS_READ=NO")
print("DATABASE_CONTENT_READ=NO")
print("FILES_MODIFIED=NO")
print("SERVICE_RESTARTED=NO")
PY
```

```bash
python3 - <<'PY'
import ast
from pathlib import Path

base = Path("/opt/ai-defense-manager/app")
targets = [
    ("services/ai_analysis.py", "_analyze_events_unlimited"),
    ("services/ai_analysis.py", "analyze_events"),
    ("api/analysis.py", "create_analysis"),
    ("api/wazuh.py", "analyze_wazuh_events"),
]

def dotted(node):
    if isinstance(node, ast.Name):
        return node.id
    if isinstance(node, ast.Attribute):
        return dotted(node.value) + "." + node.attr
    return type(node).__name__

print("===== VM230: MODEL REQUEST AND RESPONSE FLOW =====")

for relative, function_name in targets:
    path = base / relative
    tree = ast.parse(path.read_text(encoding="utf-8"))
    fn = next(
        (n for n in ast.walk(tree)
         if isinstance(n, (ast.FunctionDef, ast.AsyncFunctionDef))
         and n.name == function_name),
        None
    )

    print(f"\n--- {relative}:{function_name} ---")
    if fn is None:
        print("FUNCTION_NOT_FOUND")
        continue

    for node in ast.walk(fn):
        if isinstance(node, ast.Call):
            keywords = [kw.arg for kw in node.keywords if kw.arg]
            print(f"CALL {dotted(node.func)}"
                  + (f" | keyword_args={','.join(keywords)}" if keywords else ""))

        elif isinstance(node, ast.Dict):
            keys = []
            for key in node.keys:
                if isinstance(key, ast.Constant) and isinstance(key.value, str):
                    keys.append(key.value)
                else:
                    keys.append("<dynamic>")
            if keys:
                print("DICT_KEYS:", ", ".join(keys))

        elif isinstance(node, ast.Attribute):
            if isinstance(node.value, ast.Name) and node.value.id == "settings":
                print("SETTING_REFERENCE:", node.attr)

        elif isinstance(node, ast.Compare):
            print("COMPARISON_OPERATOR:", ", ".join(type(op).__name__ for op in node.ops))

print("\nPROMPT_TEXT_DISPLAYED=NO")
print("URL_OR_SETTING_VALUES_DISPLAYED=NO")
print("SECRETS_READ=NO")
print("DATABASE_CONTENT_READ=NO")
print("FILES_MODIFIED=NO")
print("SERVICE_RESTARTED=NO")
PY
```

Ollama への問い合わせ（`httpx.AsyncClient`）・JSON の答えの解析・`AIAnalysisProposal` による検証は、すでに `ai_analysis.py` が行っています。最初のエージェントはモデルの呼び出しを重ねて作らず、既存の `analyze_events()` を使います。

## 1.5　テストの環境

> **実行先：VM 230**

```bash
echo "===== VM230: AGENT IMPLEMENTATION TEST ENVIRONMENT ====="

ROOT=/opt/ai-defense-manager

echo
echo "--- 1. Python runtime ---"
"$ROOT/venv/bin/python" --version

echo
echo "--- 2. Test framework availability ---"
"$ROOT/venv/bin/python" - <<'PY'
from importlib.util import find_spec

for name in ("pytest", "pytest_asyncio", "httpx", "pydantic", "fastapi"):
    print(f"{name}: {'AVAILABLE' if find_spec(name) else 'NOT_INSTALLED'}")
PY

echo
echo "--- 3. Locked dependency names and versions ---"
sed -E 's/([A-Za-z0-9_.-]+)==([^ ;]+).*/\1==\2/; t; d' \
  "$ROOT/requirements.lock"

echo
echo "--- 4. Agent and policy directory metadata ---"
stat -c '%n | owner=%U:%G | mode=%a' \
  "$ROOT/app/agents" "$ROOT/app/policies" "$ROOT/tests"

echo
echo "FILES_MODIFIED=NO"
echo "DATABASE_CONTENT_READ=NO"
echo "SERVICE_RESTARTED=NO"
```

Python 3.12.3・Pydantic 2.14.4・FastAPI 0.165.0 で、`pytest` は無く、標準の `unittest` を使います。

# 第2章　ログの分析のエージェント

## 2.1　作って試す

`app/agents/log_analysis.py` と `tests/test_log_analysis_agent.py` の2つだけを新しく作ります。ファイルがまだ無いことを確かめてから作ります。

> **実行先：VM 230**

```bash
set -euo pipefail

ROOT=/opt/ai-defense-manager
cd "$ROOT"

AGENT="$ROOT/app/agents/log_analysis.py"
TEST="$ROOT/tests/test_log_analysis_agent.py"

echo "===== VM230: CREATE AND TEST LOG ANALYSIS AGENT ====="

# 既存ファイルを誤って上書きしない
if [ -e "$AGENT" ] || [ -e "$TEST" ]; then
    echo "ABORT: One or both target files already exist."
    exit 1
fi

umask 027

cat > "$AGENT" <<'PY'
"""Read-only log analysis agent.

This agent delegates analysis to the existing AI analysis service.
It does not execute or authorize defensive actions.
"""

from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import AIAnalysisProposal
from app.services.ai_analysis import analyze_events


class LogAnalysisAgent:
    """Analyze security events without performing operational actions."""

    async def analyze(
        self,
        request: AIAnalysisRequest,
    ) -> AIAnalysisProposal:
        """Return an analysis proposal from the existing analysis service."""
        return await analyze_events(request)
PY

cat > "$TEST" <<'PY'
import unittest
from unittest.mock import AsyncMock, patch

from app.agents.log_analysis import LogAnalysisAgent
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import (
    AIAnalysisProposal,
    RecommendedAction,
)
from app.services.ai_analysis import AIAnalysisError


class TestLogAnalysisAgent(unittest.IsolatedAsyncioTestCase):

    async def test_delegates_request_and_returns_proposal(self):
        request = AIAnalysisRequest()
        proposal = AIAnalysisProposal(
            recommended_action=RecommendedAction.NO_ACTION,
        )

        with patch(
            "app.agents.log_analysis.analyze_events",
            new_callable=AsyncMock,
            return_value=proposal,
        ) as mocked:
            result = await LogAnalysisAgent().analyze(request)

        mocked.assert_awaited_once_with(request)
        self.assertIs(result, proposal)

    async def test_propagates_analysis_error(self):
        request = AIAnalysisRequest()
        expected_error = AIAnalysisError("synthetic test failure")

        with patch(
            "app.agents.log_analysis.analyze_events",
            new_callable=AsyncMock,
            side_effect=expected_error,
        ):
            with self.assertRaises(AIAnalysisError) as raised:
                await LogAnalysisAgent().analyze(request)

        self.assertIs(raised.exception, expected_error)


if __name__ == "__main__":
    unittest.main()
PY

chown root:ai-defense "$AGENT"
chmod 0640 "$AGENT"
chown root:root "$TEST"
chmod 0640 "$TEST"

echo
echo "--- 1. Syntax validation ---"
"$ROOT/venv/bin/python" -m py_compile "$AGENT" "$TEST"
echo "PY_COMPILE=PASS"

echo
echo "--- 2. Isolated unit tests ---"
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest \
    discover -s "$ROOT/tests" \
    -p 'test_log_analysis_agent.py' \
    -v

echo
echo "--- 3. Created file metadata ---"
stat -c '%n | owner=%U:%G | mode=%a | size=%s' "$AGENT" "$TEST"

echo
echo "ONLY_APPROVED_FILES_CREATED=YES"
echo "EXISTING_FILES_MODIFIED=NO"
echo "DATABASE_CONTENT_READ=NO"
echo "OLLAMA_REQUEST_SENT=NO"
echo "SERVICE_RESTARTED=NO"
```

## 2.2　テストのデータを直す

2.1 のテストは、エージェントの処理の前に、テストのデータの作り方の誤りで失敗しました。エージェントの本体は変えず、テストのファイルだけを3回に分けて直します。

1. `AIAnalysisRequest` の必須の `events` に、正しい `SecurityEvent` を1件入れる

> **実行先：VM 230**

```bash
set -euo pipefail

ROOT=/opt/ai-defense-manager
TEST="$ROOT/tests/test_log_analysis_agent.py"

cat > "$TEST" <<'PY'
import unittest
from unittest.mock import AsyncMock, patch

from app.agents.log_analysis import LogAnalysisAgent
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import (
    AIAnalysisProposal,
    RecommendedAction,
)
from app.schemas.security_event import SecurityEvent
from app.services.ai_analysis import AIAnalysisError


def make_request():
    event = SecurityEvent(
        source="wazuh",
        severity="low",
        event_category="authentication",
        event_summary="Synthetic unit-test event",
    )
    return AIAnalysisRequest(events=[event])


class TestLogAnalysisAgent(unittest.IsolatedAsyncioTestCase):

    async def test_delegates_request_and_returns_proposal(self):
        request = make_request()
        proposal = AIAnalysisProposal(
            recommended_action=RecommendedAction.NO_ACTION,
        )

        with patch(
            "app.agents.log_analysis.analyze_events",
            new_callable=AsyncMock,
            return_value=proposal,
        ) as mocked:
            result = await LogAnalysisAgent().analyze(request)

        mocked.assert_awaited_once_with(request)
        self.assertIs(result, proposal)

    async def test_propagates_analysis_error(self):
        request = make_request()
        expected_error = AIAnalysisError("synthetic test failure")

        with patch(
            "app.agents.log_analysis.analyze_events",
            new_callable=AsyncMock,
            side_effect=expected_error,
        ):
            with self.assertRaises(AIAnalysisError) as raised:
                await LogAnalysisAgent().analyze(request)

        self.assertIs(raised.exception, expected_error)


if __name__ == "__main__":
    unittest.main()
PY

chown root:root "$TEST"
chmod 0640 "$TEST"

echo "===== VM230: LOG ANALYSIS AGENT TEST RETRY ====="

"$ROOT/venv/bin/python" -m py_compile \
    "$ROOT/app/agents/log_analysis.py" "$TEST"

PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest \
    discover -s "$ROOT/tests" \
    -p 'test_log_analysis_agent.py' \
    -v

echo
echo "AGENT_SOURCE_MODIFIED=NO"
echo "TEST_FILE_UPDATED=YES"
echo "DATABASE_CONTENT_READ=NO"
echo "OLLAMA_REQUEST_SENT=NO"
echo "SERVICE_RESTARTED=NO"
```

2. `AIAnalysisProposal` の必須の項目（`summary`・`severity`・`confidence`・`evidence_event_ids`・`reasoning`）を入れる

> **実行先：VM 230**

```bash
set -euo pipefail

ROOT=/opt/ai-defense-manager
TEST="$ROOT/tests/test_log_analysis_agent.py"

if [ "$(id -u)" -ne 0 ]; then
    echo "ERROR: Run this block as root."
    exit 1
fi

python3 - <<'PY'
from pathlib import Path

path = Path("/opt/ai-defense-manager/tests/test_log_analysis_agent.py")
source = path.read_text(encoding="utf-8")

old = '''        proposal = AIAnalysisProposal(
            recommended_action=RecommendedAction.NO_ACTION,
        )'''

new = '''        proposal = AIAnalysisProposal(
            summary="Synthetic test summary",
            severity="low",
            confidence=0.5,
            evidence_event_ids=[],
            recommended_action=RecommendedAction.NO_ACTION,
            reasoning="Synthetic unit-test reasoning",
        )'''

if source.count(old) != 1:
    raise SystemExit("ABORT: Expected test fixture was not found exactly once.")

path.write_text(source.replace(old, new), encoding="utf-8")
PY

chown root:root "$TEST"
chmod 0640 "$TEST"

echo "===== VM230: LOG ANALYSIS AGENT TEST RETRY 2 ====="

"$ROOT/venv/bin/python" -m py_compile \
    "$ROOT/app/agents/log_analysis.py" "$TEST"

PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest \
    discover -s "$ROOT/tests" \
    -p 'test_log_analysis_agent.py' \
    -v

echo
echo "AGENT_SOURCE_MODIFIED=NO"
echo "TEST_FIXTURE_UPDATED=YES"
echo "DATABASE_CONTENT_READ=NO"
echo "OLLAMA_REQUEST_SENT=NO"
echo "SERVICE_RESTARTED=NO"
```

3. `evidence_event_ids` は1件以上が必須なので、テストのイベントの `event_id` を証拠の ID に使う

> **実行先：VM 230**

```bash
set -euo pipefail

ROOT=/opt/ai-defense-manager
TEST="$ROOT/tests/test_log_analysis_agent.py"

if [ "$(id -u)" -ne 0 ]; then
    echo "ERROR: Run as root."
    exit 1
fi

python3 - <<'PY'
from pathlib import Path

path = Path("/opt/ai-defense-manager/tests/test_log_analysis_agent.py")
source = path.read_text(encoding="utf-8")

old = '''        proposal = AIAnalysisProposal(
            summary="Synthetic test summary",
            severity="low",
            confidence=0.5,
            evidence_event_ids=[],
            recommended_action=RecommendedAction.NO_ACTION,
            reasoning="Synthetic unit-test reasoning",
        )'''

new = '''        proposal = AIAnalysisProposal(
            summary="Synthetic test summary",
            severity="low",
            confidence=0.5,
            evidence_event_ids=[request.events[0].event_id],
            recommended_action=RecommendedAction.NO_ACTION,
            reasoning="Synthetic unit-test reasoning",
        )'''

if source.count(old) != 1:
    raise SystemExit("ABORT: Expected fixture not found exactly once.")

path.write_text(source.replace(old, new), encoding="utf-8")
PY

chown root:root "$TEST"
chmod 0640 "$TEST"

echo "===== VM230: LOG ANALYSIS AGENT TEST RETRY 3 ====="

"$ROOT/venv/bin/python" -m py_compile \
  "$ROOT/app/agents/log_analysis.py" "$TEST"

PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest \
  discover -s "$ROOT/tests" \
  -p 'test_log_analysis_agent.py' \
  -v

echo
echo "AGENT_SOURCE_MODIFIED=NO"
echo "TEST_FIXTURE_UPDATED=YES"
echo "DATABASE_CONTENT_READ=NO"
echo "OLLAMA_REQUEST_SENT=NO"
echo "SERVICE_RESTARTED=NO"
```

`test_delegates_request_and_returns_proposal`・`test_propagates_analysis_error` の2件とも `OK` でした。Ollama への実際の要求・DB の参照・サービスの再起動はありません。

## 2.3　中身を確かめる

> **実行先：VM 230**

```bash
set -euo pipefail

ROOT=/opt/ai-defense-manager

echo "===== 1. AGENT SOURCE ====="
sed -n '1,240p' "$ROOT/app/agents/log_analysis.py"

echo
echo "===== 2. AGENT UNIT TEST ====="
sed -n '1,260p' "$ROOT/tests/test_log_analysis_agent.py"

echo
echo "===== 3. AGENT PACKAGE FILES ====="
find "$ROOT/app/agents" -maxdepth 2 -type f \
  ! -path '*/__pycache__/*' -printf '%M %u:%g %p\n' | sort

echo
echo "===== 4. PROJECT CHANGE STATUS ====="
if git -C "$ROOT" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    git -C "$ROOT" status --short
else
    echo "NOT_A_GIT_WORKTREE"
fi

echo
echo "READ_ONLY=YES"
echo "SERVICE_RESTARTED=NO"
echo "DATABASE_CONTENT_READ=NO"
```

`LogAnalysisAgent` は、既存の `analyze_events()` に任せる薄い読み取り専用のエージェントで、防御の操作の実行・承認の機能は持っていません。

# 第3章　脅威の分析のエージェント

## 3.1　設計

> **実行先：VM 230**

```bash
set -euo pipefail

ROOT=/opt/ai-defense-manager

echo "===== 1. ANALYSIS PROPOSAL SCHEMA ====="
sed -n '1,280p' "$ROOT/app/schemas/analysis_proposal.py"

echo
echo "===== 2. SECURITY EVENT SCHEMA ====="
sed -n '1,280p' "$ROOT/app/schemas/security_event.py"

echo
echo "===== 3. ANALYSIS REQUEST SCHEMA ====="
sed -n '1,240p' "$ROOT/app/schemas/analysis.py"

echo
echo "===== 4. OTHER SCHEMA INVENTORY ====="
find "$ROOT/app/schemas" -maxdepth 2 -type f \
  ! -path '*/__pycache__/*' -printf '%f\n' | sort

echo
echo "===== 5. POLICY AND AGENT SOURCE INVENTORY ====="
find "$ROOT/app/policies" "$ROOT/app/agents" -maxdepth 2 -type f \
  ! -path '*/__pycache__/*' -printf '%M %u:%g %p\n' 2>/dev/null | sort

echo
echo "===== 6. EXISTING THREAT-RELATED REFERENCES ====="
grep -RInE 'threat|confidence|evidence_event_ids|severity|risk_score' \
  "$ROOT/app/agents" "$ROOT/app/services" "$ROOT/app/schemas" \
  --include='*.py' 2>/dev/null | head -160 || true

echo
echo "READ_ONLY=YES"
echo "FILES_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "DATABASE_CONTENT_READ=NO"
```

```bash
set -euo pipefail

ROOT=/opt/ai-defense-manager

echo "===== 1. LOG ANALYSIS AGENT REFERENCES ====="
grep -RIn "LogAnalysisAgent" \
  "$ROOT/app" "$ROOT/tests" \
  --include='*.py' 2>/dev/null || true

echo
echo "===== 2. ANALYSIS API ====="
sed -n '1,260p' "$ROOT/app/api/analysis.py"

echo
echo "===== 3. WAZUH API ====="
sed -n '1,280p' "$ROOT/app/api/wazuh.py"

echo
echo "===== 4. API ROUTER REGISTRATION ====="
grep -RInE 'include_router|analysis_router|wazuh_router' \
  "$ROOT/app" --include='*.py' 2>/dev/null || true

echo
echo "===== 5. AGENT IMPORT CONVENTIONS ====="
find "$ROOT/app" -maxdepth 2 -type f -name '*.py' \
  ! -path '*/__pycache__/*' -printf '%p\n' | sort

echo
echo "READ_ONLY=YES"
echo "FILES_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "DATABASE_CONTENT_READ=NO"
```

既存の `AIAnalysisProposal` に重大度・信頼度・証拠のイベントの ID・勧める対応があるので、新しいスキーマは作りません。2つの分析の API は、まだ `analyze_events()` を直接呼んでいて、`LogAnalysisAgent` は API からは使われていません。

`ThreatAnalysisAgent` は、AI の答えを包み直すだけではなく、ログの分析の結果を独立に確かめる役割にします。

- `LogAnalysisAgent` に分析を任せる
- 返された提案について、証拠の ID の重なり・入力のイベントの ID の重なり・入力に無い証拠の ID を確かめる
- 食い違いは専用の例外で拒む

## 3.2　作って試す

> **実行先：VM 230**

```bash
set -euo pipefail

ROOT=/opt/ai-defense-manager
AGENT="$ROOT/app/agents/threat_analysis.py"
TEST="$ROOT/tests/test_threat_analysis_agent.py"

if [ "$(id -u)" -ne 0 ]; then
    echo "ERROR: Run as root."
    exit 1
fi

if [ -e "$AGENT" ] || [ -e "$TEST" ]; then
    echo "ABORT: One or more target files already exist. No files overwritten."
    exit 1
fi

python3 - <<'PY'
from pathlib import Path

agent = Path("/opt/ai-defense-manager/app/agents/threat_analysis.py")
test = Path("/opt/ai-defense-manager/tests/test_threat_analysis_agent.py")

agent_source = '''"""Threat analysis agent with independent evidence validation.

The agent delegates initial analysis to LogAnalysisAgent, then independently
checks that every cited evidence event belongs to the supplied request.
It does not execute or authorize defensive actions.
"""

from app.agents.log_analysis import LogAnalysisAgent
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import AIAnalysisProposal


class ThreatAnalysisError(ValueError):
    """Raised when an analysis proposal fails independent validation."""


class ThreatAnalysisAgent:
    """Validate threat analysis proposals against their source events."""

    def __init__(self, log_agent: LogAnalysisAgent | None = None) -> None:
        self._log_agent = log_agent or LogAnalysisAgent()

    async def analyze(self, request: AIAnalysisRequest) -> AIAnalysisProposal:
        """Analyze events and independently validate the resulting proposal."""
        proposal = await self._log_agent.analyze(request)
        return self.validate(request, proposal)

    @staticmethod
    def validate(
        request: AIAnalysisRequest,
        proposal: AIAnalysisProposal,
    ) -> AIAnalysisProposal:
        """Reject duplicate, missing, or unrelated evidence references."""
        if not request.events:
            raise ThreatAnalysisError("request contains no security events")

        input_ids = [event.event_id for event in request.events]
        if len(input_ids) != len(set(input_ids)):
            raise ThreatAnalysisError("request contains duplicate event IDs")

        evidence_ids = proposal.evidence_event_ids
        if not evidence_ids:
            raise ThreatAnalysisError("proposal contains no evidence event IDs")

        if len(evidence_ids) != len(set(evidence_ids)):
            raise ThreatAnalysisError("proposal contains duplicate evidence event IDs")

        input_id_set = set(input_ids)
        unknown_ids = set(evidence_ids) - input_id_set
        if unknown_ids:
            raise ThreatAnalysisError(
                "proposal references evidence outside the supplied request"
            )

        return proposal
'''

test_source = '''import unittest
from unittest.mock import AsyncMock

from uuid import uuid4

from app.agents.threat_analysis import (
    ThreatAnalysisAgent,
    ThreatAnalysisError,
)
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import (
    AIAnalysisProposal,
    RecommendedAction,
)
from app.schemas.security_event import SecurityEvent


def make_event():
    return SecurityEvent(
        source="wazuh",
        severity="medium",
        event_category="authentication",
        event_summary="Synthetic threat-analysis test event",
    )


def make_request(events=None):
    return AIAnalysisRequest(events=events or [make_event()])


def make_proposal(evidence_ids):
    return AIAnalysisProposal(
        summary="Synthetic threat-analysis proposal",
        severity="medium",
        confidence=0.7,
        evidence_event_ids=evidence_ids,
        recommended_action=RecommendedAction.HUMAN_REVIEW,
        reasoning="Synthetic unit-test reasoning",
    )


class TestThreatAnalysisAgent(unittest.IsolatedAsyncioTestCase):

    async def test_analyze_delegates_and_validates_proposal(self):
        request = make_request()
        proposal = make_proposal([request.events[0].event_id])
        log_agent = type("FakeLogAgent", (), {})()
        log_agent.analyze = AsyncMock(return_value=proposal)

        result = await ThreatAnalysisAgent(log_agent).analyze(request)

        log_agent.analyze.assert_awaited_once_with(request)
        self.assertIs(result, proposal)

    async def test_rejects_duplicate_input_event_ids(self):
        event = make_event()
        request = make_request([event, event])
        proposal = make_proposal([event.event_id])

        with self.assertRaisesRegex(ThreatAnalysisError, "duplicate event IDs"):
            ThreatAnalysisAgent.validate(request, proposal)

    async def test_rejects_duplicate_evidence_ids(self):
        request = make_request()
        event_id = request.events[0].event_id
        proposal = make_proposal([event_id, event_id])

        with self.assertRaisesRegex(
            ThreatAnalysisError, "duplicate evidence event IDs"
        ):
            ThreatAnalysisAgent.validate(request, proposal)

    async def test_rejects_evidence_not_in_request(self):
        request = make_request()
        proposal = make_proposal([uuid4()])

        with self.assertRaisesRegex(
            ThreatAnalysisError, "outside the supplied request"
        ):
            ThreatAnalysisAgent.validate(request, proposal)

    async def test_accepts_valid_evidence(self):
        request = make_request()
        proposal = make_proposal([request.events[0].event_id])

        result = ThreatAnalysisAgent.validate(request, proposal)

        self.assertIs(result, proposal)


if __name__ == "__main__":
    unittest.main()
'''

agent.write_text(agent_source, encoding="utf-8")
test.write_text(test_source, encoding="utf-8")
PY

chown root:ai-defense "$AGENT"
chmod 0640 "$AGENT"
chown root:root "$TEST"
chmod 0640 "$TEST"

echo "===== VM230: THREAT ANALYSIS AGENT TESTS ====="

"$ROOT/venv/bin/python" -m py_compile "$AGENT" "$TEST"

PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest \
  discover -s "$ROOT/tests" \
  -p 'test_threat_analysis_agent.py' \
  -v

echo
echo "===== FILE STATUS ====="
stat -c '%A %U:%G %n' "$AGENT" "$TEST"

echo
echo "NEW_AGENT_FILES_CREATED=2"
echo "EXISTING_FILES_OVERWRITTEN=NO"
echo "API_MODIFIED=NO"
echo "DATABASE_CONTENT_READ=NO"
echo "OLLAMA_REQUEST_SENT=NO"
echo "SERVICE_RESTARTED=NO"
```

| テスト | 結果 |
|---|---|
| 正しい証拠の ID を受け入れる | 合格 |
| ログの分析のエージェントに任せる | 合格 |
| 証拠の ID の重なりを拒む | 合格 |
| 入力のイベントの ID の重なりを拒む | 合格 |
| 入力に無い証拠の ID を拒む | 合格 |

5件すべて合格でした。

## 3.3　全部のテスト

> **実行先：VM 230**

```bash
set -euo pipefail

ROOT=/opt/ai-defense-manager

echo "===== VM230: COMPLETE AGENT UNIT TEST SUITE ====="

PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest \
  discover -s "$ROOT/tests" \
  -p 'test_*.py' \
  -v

echo
echo "===== AGENT FILE INVENTORY ====="
find "$ROOT/app/agents" -maxdepth 1 -type f \
  -printf '%M %u:%g %f\n' | sort

echo
echo "===== TEST FILE INVENTORY ====="
find "$ROOT/tests" -maxdepth 1 -type f \
  -name 'test_*.py' -printf '%M %u:%g %f\n' | sort

echo
echo "FULL_TEST_SUITE=PASSED"
echo "SERVICE_RESTARTED=NO"
echo "DATABASE_CONTENT_READ=NO"
echo "OLLAMA_REQUEST_SENT=NO"
```

2つのエージェントのテスト7件すべてが合格し、互いや既存の機能への影響は、この範囲では見られませんでした。

# おわりに

第70部で、最初の2つの AI 防御のエージェントを作りました。

| エージェント | ファイル | テスト |
|---|---|---|
| `LogAnalysisAgent` | `app/agents/log_analysis.py` | 2件 合格 |
| `ThreatAnalysisAgent` | `app/agents/threat_analysis.py` | 5件 合格 |

どちらも読み取りと分析だけを行い、防御の操作は実行しません。まだ API にはつないでおらず、サービスも再起動していません。次の第71部では、イベントの相関のエージェント、全体をまとめるエージェント、防御の判断の方針のエージェントに進みます。
