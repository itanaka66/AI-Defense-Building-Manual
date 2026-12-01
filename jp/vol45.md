---
title: "AI自律型サイバー防御システム 構築マニュアル 第3巻"
subtitle: "第45部　LLM分析の準備とWazuhの設定ファイルの修復"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第3巻の第45部です。第2巻（第28部〜第44部）で、イベントを保存する PostgreSQL のバックアップと復元を仕上げました。第3巻では、LLM（大規模言語モデル）を使った脅威の分析に進みます。

LLM に防御の操作の権限を直接与えることはしません。LLM は判断の材料と提案を作るだけで、実際の操作とは切り離します。その前提として、LLM に渡すデータの信頼性を確かめます。第45部では次のことを行います。

1. 既存の環境（Wazuh・PostgreSQL・Ollama・AI Defense Manager）の配置と状態を、読み取りだけで確かめる
2. Wazuh Manager の設定ファイル `/var/ossec/etc/ossec.conf` が XML として壊れていることを見つけ、原因を調べる
3. 設定ファイルを控えてから修復し、Wazuh の検査のコマンドで確かめる（Wazuh は再起動しない）

## 第3巻について

本書から「第3巻」です。第2巻（第28部〜第44部）で、Collector の安定と監視、PostgreSQL のバックアップと復元までを整えました。第3巻では、AI Defense Manager（VM 230）を中心に、LLM による分析を安全に動かすための仕組みを作ります。LLM に渡す入力を許可リストで絞り、LLM の出力を伏せ字にして承認の判断をサーバーの側に置き、API にトークンによる認証を入れます。さらに、エラーの応答とログを点検し、ログの改ざんを見つける仕組み（FSS）を作って別のホストで確かめ、Wazuh のローカルのルールを直します。

| 部 | 内容 |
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

第1巻・第2巻と同じ環境（Proxmox・VM 220 security-core・VM 230 ai-defense-manager・VM 101 ollama-gpu・LXC 109 PostgreSQL など）を前提にしています。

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
  - **pve**：Proxmox のホスト（root）
  - **VM 220**：security-core（root）。Proxmox の画面の VM 220 の Console から root でログインします

# 第1章　いまの環境を確かめる

ここでは新しい VM やコンテナを作らず、設定の変更・再起動もしません。

## 1.1　コンテナと VM の配置

> **実行先：pve**

```bash
echo "===== PVE CONTAINERS (ID < 400) ====="
pct list | awk 'NR == 1 || $1 < 400'

echo
echo "===== CONTAINER IDENTITIES AND NETWORK CONFIG ====="
for CT in $(pct list | awk 'NR > 1 && $1 < 400 {print $1}'); do
    echo
    echo "--- CT${CT} ---"
    pct config "$CT" | grep -E '^(hostname|net[0-9]+|unprivileged|onboot):'
done

echo
echo "===== VIRTUAL MACHINES ====="
qm list

echo
echo "===== OLLAMA VM101 STATUS ====="
qm status 101

echo
echo "===== CT109 STATUS ====="
pct status 109

echo
echo "===== CT310 STATUS ====="
pct status 310
```

| 役割 | 場所 |
|---|---|
| Wazuh | VM 220 `security-core` |
| AI Defense Manager | VM 230 `ai-defense-manager` |
| LLM の推論（Ollama） | VM 101 `ollama-gpu`（動いている） |
| PostgreSQL | CT 109（本番）・CT 310（隔離した復元の検証用） |
| ベクトル検索 | CT 134 `qdrant` |
| 監視 | CT 103 Prometheus・CT 105 Grafana |

## 1.2　各ノードの状態

> **実行先：pve**

```bash
echo "===== VM CONFIGURATION: SECURITY CORE ====="
qm config 220 | grep -E '^(name|memory|cores|net[0-9]+|agent|onboot):'

echo
echo "===== VM CONFIGURATION: AI DEFENSE MANAGER ====="
qm config 230 | grep -E '^(name|memory|cores|net[0-9]+|agent|onboot):'

echo
echo "===== VM CONFIGURATION: OLLAMA ====="
qm config 101 | grep -E '^(name|memory|cores|net[0-9]+|agent|onboot):'

echo
echo "===== QEMU GUEST AGENT AVAILABILITY ====="
for VM in 220 230 101; do
    echo "--- VM${VM} ---"
    qm guest cmd "$VM" ping 2>&1
done

echo
echo "===== CT109 POSTGRESQL HEALTH ====="
pct exec 109 -- bash -c '
systemctl is-active postgresql
pg_isready -h 127.0.0.1
ss -lntp | grep ":5432 "
'

echo
echo "===== CT134 QDRANT HEALTH ====="
pct exec 134 -- bash -c '
systemctl is-active qdrant 2>/dev/null || true
ss -lntp | grep -E ":6333|:6334" || true
'

echo
echo "===== CT129 OPEN WEBUI PROCESS ====="
pct exec 129 -- bash -c '
systemctl --no-pager --type=service --state=running 2>/dev/null |
grep -Ei "open.?webui|docker|podman" || true
'
```

PostgreSQL・Qdrant・Open WebUI は動いていて、そのまま使えます。VM 220・230・101 は、この時点では QEMU Guest Agent から応答を得られませんでした（VM が止まっているという意味ではありません）。

## 1.3　Wazuh の状態

VM 220 のアドレスは `192.168.0.220` です。Guest Agent を通して、Wazuh のサービスと待ち受けのポートを確かめます。

> **実行先：pve**

```bash
echo "===== VM220 NETWORK INTERFACES ====="
qm guest cmd 220 network-get-interfaces

echo
echo "===== VM220 WAZUH SERVICE STATUS ====="
qm guest exec 220 -- bash -lc '
for SVC in wazuh-manager wazuh-indexer wazuh-dashboard; do
    printf "%-20s " "$SVC"
    systemctl is-active "$SVC" 2>/dev/null || true
done
'

echo
echo "===== VM220 WAZUH LISTENING PORTS ====="
qm guest exec 220 -- bash -lc '
ss -lntup 2>/dev/null |
grep -E ":(1514|1515|55000|9200|9300|443|55001)([[:space:]]|$)" || true
'

echo
echo "===== VM220 WAZUH VERSION ====="
qm guest exec 220 -- bash -lc '
if command -v /var/ossec/bin/wazuh-control >/dev/null 2>&1; then
    /var/ossec/bin/wazuh-control info 2>/dev/null | head -30
else
    echo "wazuh-control not found"
fi
'
```

Wazuh Manager 4.14.10・Indexer・Dashboard の3つのサービスはすべて `active` で、エージェントの通信のポート 1514/1515 と API のポート 55000 が待ち受けていました。Indexer の 9200/9300 は localhost だけです。

## 1.4　Wazuh から PostgreSQL への経路

設定ファイルの秘密の情報やアラートの本文は表示せず、サービスの名前とプロセスがあるかだけを調べます。

> **実行先：pve**

```bash
echo "===== CT109: WAZUH / COLLECTOR SERVICES ====="
pct exec 109 -- bash -c '
systemctl list-units --type=service --state=running --no-pager |
grep -Ei "wazuh|collector|security|alert|agent" || true
'

echo
echo "===== CT109: RELATED PROCESSES (NAMES ONLY) ====="
pct exec 109 -- bash -c '
ps -eo comm= |
sort -u |
grep -Ei "wazuh|collector|python|postgres" || true
'

echo
echo "===== CT109: LISTENING PORTS ====="
pct exec 109 -- bash -c '
ss -lntp |
grep -E ":5432([[:space:]]|$)" || true
'

echo
echo "===== VM220: WAZUH INTEGRATION CONFIGURATION (SAFE SUMMARY) ====="
qm guest exec 220 -- bash -lc '
python3 - <<'"'"'PY'"'"'
import xml.etree.ElementTree as ET
p="/var/ossec/etc/ossec.conf"
try:
    root=ET.parse(p).getroot()
    for tag in ("alerts","logging","integration","remote","auth"):
        for e in root.findall(tag):
            if tag == "integration":
                print("integration:",
                      "name="+str(e.findtext("name")),
                      "group="+str(e.findtext("group")),
                      "alert_format="+str(e.findtext("alert_format")))
            elif tag == "alerts":
                print("alerts:",
                      {x.tag:x.text for x in e if x.tag in
                       ("log_alert_level","email_alert_level","use_geoip","jsonout","alerts_log")})
            elif tag == "logging":
                print("logging:",
                      {x.tag:x.text for x in e if x.tag in
                       ("log_format","log_level","jsonout_output")})
            else:
                print(tag+": configured")
except Exception as ex:
    print("CONFIG_READ_ERROR:",type(ex).__name__)
PY
'
```

CT 109 では `wazuh-agent.service`・`postgresql-wazuh-filter.service`・PostgreSQL（5432）が動いていました。LLM の分析では、Wazuh Manager から LLM に直接渡すのではなく、伏せ字にしたイベントを入力の境目として使う方針にします。

一方、VM 220 の `ossec.conf` の要約の取得は `CONFIG_READ_ERROR: ParseError` になりました。

# 第2章　設定ファイルの壊れた場所を調べる

## 2.1　エラーの位置

> **実行先：pve**

```bash
echo "===== CT109: FILTER SERVICE METADATA ====="
pct exec 109 -- systemctl show postgresql-wazuh-filter.service \
  -p ActiveState \
  -p SubState \
  -p MainPID \
  -p User \
  -p FragmentPath

echo
echo "===== CT109: FILTER PROCESS EXECUTABLE ====="
pct exec 109 -- bash -c '
PID=$(systemctl show postgresql-wazuh-filter.service -p MainPID --value)
if [ -n "$PID" ] && [ "$PID" != "0" ]; then
    printf "PID=%s\n" "$PID"
    readlink "/proc/$PID/exe"
    readlink "/proc/$PID/cwd"
fi
'

echo
echo "===== VM220: OSSEC XML PARSE ERROR LOCATION ====="
qm guest exec 220 -- bash -lc '
python3 - <<'"'"'PY'"'"'
import xml.etree.ElementTree as ET
p="/var/ossec/etc/ossec.conf"
try:
    ET.parse(p)
    print("XML_PARSE=OK")
except ET.ParseError as e:
    print("XML_PARSE=ERROR")
    print("DETAIL=",str(e))
    print("POSITION=",getattr(e,"position",None))
PY
'

echo
echo "===== VM220: OSSEC CONFIG FILE METADATA ====="
qm guest exec 220 -- bash -lc '
stat -c "SIZE=%s bytes MODIFIED=%y OWNER=%U:%G MODE=%a" /var/ossec/etc/ossec.conf
'
```

`/var/ossec/etc/ossec.conf` は、**323行目より後に、XML の文書のルート要素の外の内容がある**ため、標準の XML のパーサーで読めませんでした。Wazuh のサービスが `active` でも、設定が正しいとは言えません。

## 2.2　エラーのまわりの構造

値は表示せず、タグの構造だけを見ます。

> **実行先：pve**

```bash
echo "===== VM220: XML STRUCTURE AROUND PARSE ERROR ====="
qm guest exec 220 -- bash -lc '
python3 - <<'"'"'PY'"'"'
import re
p="/var/ossec/etc/ossec.conf"
with open(p, encoding="utf-8", errors="replace") as f:
    lines=f.readlines()

for n in range(315, min(len(lines), 335)+1):
    s=lines[n-1].strip()
    if not s or s.startswith("<!--"):
        continue
    tags=re.findall(r"<\s*/?\s*[A-Za-z_][\w:.-]*", s)
    if tags:
        print(f"{n}: TAGS={tags}")
    else:
        print(f"{n}: NON_TAG_LINE (content hidden)")
print("TOTAL_LINES=",len(lines))
PY
'

echo
echo "===== CT109: FILTER SERVICE EXECUTION METADATA ====="
pct exec 109 -- systemctl show postgresql-wazuh-filter.service \
  -p ExecStart \
  -p ExecStartPre \
  -p Restart \
  -p RestartUSec

echo
echo "===== CT109: FILTER SERVICE JOURNAL SUMMARY ====="
pct exec 109 -- journalctl -u postgresql-wazuh-filter.service \
  --since "2026-11-23 00:00:00" \
  --no-pager -o short-iso |
tail -30 |
sed -E 's/(password|token|secret|api[_-]?key)[=:][^ ]*/\1=[REDACTED]/Ig'
```

321行目で最初のルート要素 `</ossec_config>` が閉じたあと、323行目で2つ目の `<ossec_config>` が始まっていました。最後に足した設定のブロックが、元のルート要素の外に置かれた状態です。

## 2.3　いつからこの状態か

> **実行先：pve**

```bash
echo "===== VM220: WAZUH MANAGER PROCESS TIMESTAMPS ====="
qm guest exec 220 -- bash -lc '
systemctl show wazuh-manager \
  -p ActiveState \
  -p SubState \
  -p ActiveEnterTimestamp \
  -p ExecMainStartTimestamp \
  -p MainPID
'

echo
echo "===== VM220: WAZUH MANAGER CONFIG-RELATED JOURNAL ====="
qm guest exec 220 -- bash -lc '
journalctl -u wazuh-manager --since "2026-11-17 00:00:00" \
  --no-pager -o short-iso 2>/dev/null |
grep -Ei "error|invalid|xml|configuration|config.*fail|started|reload" |
tail -60
'

echo
echo "===== VM220: WAZUH CONFIG FILE TIMESTAMP ====="
qm guest exec 220 -- bash -lc '
stat -c "MODIFIED=%y SIZE=%s" /var/ossec/etc/ossec.conf
'

echo
echo "===== VM220: WAZUH MANAGER PID START ====="
qm guest exec 220 -- bash -lc '
PID=$(systemctl show wazuh-manager -p MainPID --value)
if [ -n "$PID" ] && [ "$PID" != "0" ]; then
    ps -p "$PID" -o pid=,lstart=,comm=
fi
'
```

| 項目 | 結果 |
|---|---|
| `ossec.conf` の更新 | 11月17日 |
| Wazuh Manager の起動の記録 | 11月18日〜22日に毎日 |
| 最後の起動 | 11月22日 21:52 UTC（日本時間 11月23日 06:52） |

壊れた XML のままで、少なくとも11月18日からは Wazuh Manager が起動していました。

## 2.4　足したブロックの中身

> **実行先：pve**

```bash
echo "===== VM220: OSSEC CONFIG EXTRA BLOCK TAGS ====="
qm guest exec 220 -- /usr/bin/python3 -c '
import re
p="/var/ossec/etc/ossec.conf"
with open(p, encoding="utf-8") as f:
    lines=f.readlines()
for i,line in enumerate(lines[322:],323):
    tags=re.findall(r"</?([A-Za-z_][A-Za-z0-9_.:-]*)\b",line)
    if tags:
        print(i, tags)
    elif line.strip():
        print(i, "CONTENT_PRESENT")
'
```

```bash
echo "===== VM220: EXTRA LOCALFILE INPUTS (SAFE FIELDS ONLY) ====="
qm guest exec 220 -- /usr/bin/python3 -c '
import re
p="/var/ossec/etc/ossec.conf"
with open(p, encoding="utf-8") as f:
    lines=f.readlines()

for start,end in [(324,327),(329,332),(334,337)]:
    block="".join(lines[start-1:end])
    fmt=re.search(r"<log_format>\s*(.*?)\s*</log_format>",block,re.S)
    loc=re.search(r"<location>\s*(.*?)\s*</location>",block,re.S)
    print("BLOCK_LINES=%d-%d" % (start,end))
    print("LOG_FORMAT=%s" % (fmt.group(1).strip() if fmt else "NOT_FOUND"))
    print("LOCATION=%s" % (loc.group(1).strip() if loc else "NOT_FOUND"))
'
```

323〜339行目には、2つ目の `<ossec_config>` に囲まれて `<localfile>` が3つありました。

| 対象 | 形式 | 用途 |
|---|---|---|
| journald | journald | systemd の journal |
| `/var/ossec/logs/active-responses.log` | syslog | Wazuh の Active Response の記録 |
| `/var/log/dpkg.log` | syslog | Debian のパッケージの操作の記録 |

これらは消さずに、最初の `<ossec_config>` の中にまとめるのが自然です。その前に、元のブロックに同じ設定がないかを確かめます。

## 2.5　コンソールから確かめる

この時点で、Guest Agent を通したコマンドの実行（`guest-exec`）がタイムアウトするようになりました。VM 220 は `running` で、Guest Agent の ping も通るので、VM 220 の再起動や Guest Agent の入れ直しはせず、Proxmox の画面の **VM 220 → Console** から root でログインして確かめます。

> **実行先：VM 220**

```bash
echo "===== GUEST AGENT SERVICE ====="
systemctl is-active qemu-guest-agent
systemctl status qemu-guest-agent --no-pager -l | head -25

echo
echo "===== WAZUH MANAGER STATUS ====="
systemctl is-active wazuh-manager
systemctl status wazuh-manager --no-pager -l | head -25

echo
echo "===== OSSEC LOCALFILE DEFINITIONS ====="
python3 - <<'PY'
import xml.etree.ElementTree as ET

p = "/var/ossec/etc/ossec.conf"
s = open(p, encoding="utf-8").read()
s = s.split("</ossec_config>", 1)[0] + "</ossec_config>"

root = ET.fromstring(s)
for i, e in enumerate(root.findall("localfile"), 1):
    print(
        f"LOCALFILE {i}: "
        f"FORMAT={e.findtext('log_format')} "
        f"LOCATION={e.findtext('location')}"
    )
PY
```

Guest Agent（`qemu-guest-agent`）と Wazuh Manager はどちらも動いていました。

> **実行先：VM 220**

```bash
python3 - <<'PY'
import re
import xml.etree.ElementTree as ET

p = "/var/ossec/etc/ossec.conf"
with open(p, encoding="utf-8") as f:
    content = f.read()

blocks = re.findall(
    r"<ossec_config\b[^>]*>.*?</ossec_config\s*>",
    content,
    flags=re.DOTALL
)

print(f"OSSEC_CONFIG_BLOCKS={len(blocks)}")

for block_no, block in enumerate(blocks, 1):
    print(f"\n===== BLOCK {block_no} =====")
    try:
        root = ET.fromstring(block)
    except ET.ParseError as e:
        print(f"PARSE_ERROR={e}")
        continue

    entries = root.findall("localfile")
    print(f"LOCALFILE_COUNT={len(entries)}")

    for i, entry in enumerate(entries, 1):
        fmt = entry.findtext("log_format")
        location = entry.findtext("location")
        child_tags = [child.tag for child in entry]
        print(
            f"LOCALFILE {i}: "
            f"FORMAT={fmt!r} "
            f"LOCATION={location!r} "
            f"CHILD_TAGS={child_tags}"
        )
PY
```

| ブロック | `localfile` の数 | 内容 |
|---|---|---|
| 1つ目（本来のルート要素） | 3 | `command` 1件、`full_command` 2件 |
| 2つ目（323行目より後） | 3 | journald 1件、syslog 2件 |

形式も入力元も違い、重複ではありません。6件すべてを残します。

# 第3章　設定ファイルを修復する

## 3.1　控えてから修復する

次の処理を行います。Wazuh の再起動やサービスの変更はしません。

1. いまの `ossec.conf` を別のファイルに控える
2. 2つ目の `<ossec_config>` の外枠だけを取り除き、中の3件を1つ目のブロックの中に移す
3. XML の構文、設定の件数、SHA256 を確かめる

> **実行先：VM 220**

```bash
echo "===== WAZUH CONFIG BACKUP AND REPAIR ====="

python3 - <<'PY'
import os
import re
import stat
import shutil
import hashlib
import tempfile
import datetime
import xml.etree.ElementTree as ET

path = "/var/ossec/etc/ossec.conf"

with open(path, "rb") as f:
    original = f.read()

text = original.decode("utf-8")

opens = list(re.finditer(r"<ossec_config\s*>", text))
closes = list(re.finditer(r"</ossec_config\s*>", text))

if len(opens) != 2 or len(closes) != 2:
    raise SystemExit(
        f"ABORT: Expected exactly 2 config blocks; "
        f"found opens={len(opens)}, closes={len(closes)}"
    )

if not (
    opens[0].start() < closes[0].start()
    < opens[1].start() < closes[1].start()
):
    raise SystemExit("ABORT: Unexpected config block ordering")

if text[closes[1].end():].strip():
    raise SystemExit("ABORT: Unexpected content after second config block")

# Extract the contents of the second block, excluding its outer tags.
second_content = text[opens[1].end():closes[1].start()]

# Preserve the first block and insert the second block's contents
# immediately before the first block's closing tag.
repaired = (
    text[:closes[0].start()]
    + "\n"
    + second_content.strip("\n")
    + "\n"
    + text[closes[0].start():closes[0].end()]
    + text[closes[1].end():]
)

# Validate the complete XML before touching the original file.
root = ET.fromstring(repaired)

if root.tag != "ossec_config":
    raise SystemExit("ABORT: Unexpected XML root element")

localfiles = root.findall("localfile")
if len(localfiles) != 6:
    raise SystemExit(
        f"ABORT: Expected 6 localfile entries, found {len(localfiles)}"
    )

for i, entry in enumerate(localfiles, 1):
    print(
        f"VALIDATED LOCALFILE {i}: "
        f"FORMAT={entry.findtext('log_format')} "
        f"LOCATION={entry.findtext('location')}"
    )

# Create a timestamped backup before replacing the original.
stamp = datetime.datetime.now().strftime("%Y%m%d-%H%M%S")
backup = f"{path}.pre-repair-{stamp}"

shutil.copy2(path, backup)

before_hash = hashlib.sha256(original).hexdigest()
backup_hash = hashlib.sha256(open(backup, "rb").read()).hexdigest()

if before_hash != backup_hash:
    raise SystemExit("ABORT: Backup SHA256 does not match original")

# Write a temporary file in the same directory, preserving ownership
# and permissions, then atomically replace the original.
directory = os.path.dirname(path)
st = os.stat(path)

fd, temp_path = tempfile.mkstemp(prefix=".ossec.conf.repair.", dir=directory)

try:
    with os.fdopen(fd, "wb") as f:
        f.write(repaired.encode("utf-8"))
        f.flush()
        os.fsync(f.fileno())

    os.chmod(temp_path, stat.S_IMODE(st.st_mode))
    os.chown(temp_path, st.st_uid, st.st_gid)
    os.replace(temp_path, path)

except Exception:
    if os.path.exists(temp_path):
        os.unlink(temp_path)
    raise

# Re-read and verify the installed file.
with open(path, "rb") as f:
    installed = f.read()

installed_root = ET.fromstring(installed.decode("utf-8"))
installed_localfiles = installed_root.findall("localfile")

print()
print("===== REPAIR RESULT =====")
print("XML_PARSE=OK")
print(f"ROOT_ELEMENT={installed_root.tag}")
print(f"OSSEC_CONFIG_BLOCKS={len(re.findall(rb'<ossec_config\\s*>', installed))}")
print(f"LOCALFILE_COUNT={len(installed_localfiles)}")
print(f"BACKUP={backup}")
print(f"BACKUP_SHA256={backup_hash}")
print(f"REPAIRED_SHA256={hashlib.sha256(installed).hexdigest()}")
print(f"FILE_MODE={oct(stat.S_IMODE(os.stat(path).st_mode))}")
print("WAZUH_RESTART=NOT_PERFORMED")
PY

echo
echo "===== WAZUH SERVICE STATE (NO RESTART) ====="
systemctl is-active wazuh-manager
```

XML の構文は正常で、`localfile` は6件、控えのファイルの SHA256 は修復の前のファイルと一致しました。Wazuh Manager は動いたままです。

## 3.2　ルート要素・所有者・権限

> **実行先：VM 220**

```bash
echo "===== XML ROOT TAG VERIFICATION ====="
python3 - <<'PY'
import re
import xml.etree.ElementTree as ET

p = "/var/ossec/etc/ossec.conf"
s = open(p, encoding="utf-8").read()

print("OPEN_TAG_COUNT =", len(re.findall(r"<ossec_config\s*>", s)))
print("CLOSE_TAG_COUNT =", len(re.findall(r"</ossec_config\s*>", s)))

root = ET.parse(p).getroot()
print("XML_ROOT =", root.tag)
print("LOCALFILE_COUNT =", len(root.findall("localfile")))
PY

echo
echo "===== FILE GROUP VERIFICATION ====="
getent group 110

echo
echo "===== WAZUH LOGCOLLECTOR OPTIONS ====="
/var/ossec/bin/wazuh-logcollector -h 2>&1 | head -45
```

| 項目 | 結果 |
|---|---|
| `<ossec_config>` の開始・終了 | 各1個 |
| ルート要素 | `ossec_config` |
| `localfile` | 6件 |
| 所有者・権限 | `root:wazuh`（GID 110）・`660` |
| 控え | あり、修復の前の SHA256 と一致 |

## 3.3　Logcollector の設定の検査

Wazuh の `-t` は設定を検査するだけのオプションで、動いているサービスを再起動しません。

> **実行先：VM 220**

```bash
echo "===== WAZUH LOGCOLLECTOR CONFIG TEST ====="
/var/ossec/bin/wazuh-logcollector -t
RESULT=$?

echo
echo "LOGCOLLECTOR_TEST_EXIT_CODE=$RESULT"

echo
echo "===== WAZUH MANAGER STATE ====="
systemctl is-active wazuh-manager

echo
echo "===== WAZUH LOGCOLLECTOR PROCESS ====="
pgrep -a wazuh-logcollector
```

`wazuh-logcollector -t` は終了コード `0` でした。`pgrep` の警告は、プロセスの名前が15文字を超えるためにふつうの検索で一致しないという意味で、設定のエラーではありません。

## 3.4　動いているプロセスとログ

> **実行先：VM 220**

```bash
echo "===== LOGCOLLECTOR PROCESS ====="
ps -eo pid,ppid,stat,comm,args | grep '[w]azuh-logcollector'

echo
echo "===== RECENT WAZUH MANAGER JOURNAL ====="
journalctl -u wazuh-manager --since "2026-11-23 01:00:00 UTC" --no-pager \
  | grep -Ei 'error|warning|invalid|failed|started|logcollector|configuration' \
  | tail -80

echo
echo "===== WAZUH LOG FILE ERRORS ====="
grep -Ei 'error|invalid|failed|warning' \
  /var/ossec/logs/ossec.log 2>/dev/null | tail -60

echo
echo "===== MANAGER SERVICE STATE ====="
systemctl is-active wazuh-manager
```

```bash
echo "===== WAZUH PROCESS HEALTH ====="
ps -eo pid,stat,%cpu,%mem,comm | grep -E 'wazuh-(analysisd|remoted|logcollector|db|modulesd|syscheckd)'

echo
echo "===== WAZUH INTERNAL QUEUE STATUS ====="
if [ -x /var/ossec/bin/wazuh-control ]; then
    /var/ossec/bin/wazuh-control status
fi

echo
echo "===== WAZUH ALERT FILE METADATA ====="
stat -c 'FILE=%n SIZE=%s OWNER=%U:%G MODE=%a MTIME=%y' \
  /var/ossec/logs/alerts/alerts.json \
  /var/ossec/logs/alerts/alerts.log 2>/dev/null

echo
echo "===== WAZUH MANAGER STATE ====="
systemctl is-active wazuh-manager
```

| 確かめたこと | 結果 |
|---|---|
| Logcollector のプロセス | 動いている |
| 修復のあとのエラー・警告 | 調べた範囲では無し |
| `wazuh-analysisd`・`remoted`・`db`・`modulesd`・`syscheckd`・`api` | 動いている |
| Wazuh Manager | `active` |

`wazuh-clusterd`・`wazuh-maild` などが止まっているのは、Manager が1台だけの構成ではふつうのことです。

# おわりに

第45部で、LLM の分析に進む前に環境を確かめ、Wazuh の設定ファイルの XML の壊れを直しました。

| 項目 | 結果 |
|---|---|
| 環境 | Wazuh（VM 220）、AI Defense Manager（VM 230）、Ollama（VM 101）、PostgreSQL（CT 109）を使う。新しい VM は作らない |
| `ossec.conf` | 2つ目の `<ossec_config>` を1つ目にまとめ、`localfile` 6件を残した。控えあり、`root:wazuh`・`660` |
| Wazuh の検査 | `wazuh-logcollector -t` が `0` |
| Wazuh の再起動 | していない（動いているプロセスには、Wazuh が設定を読み直すまで反映されない） |

次の第46部では、Wazuh のアラートの中身を分類し、LLM に渡してよい項目を決めます。
