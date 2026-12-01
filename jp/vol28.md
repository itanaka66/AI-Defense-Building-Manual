---
title: "AI自律型サイバー防御システム 構築マニュアル 第2巻"
subtitle: "第28部　Collectorの点検と停止の原因"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第2巻の第28部です。Wazuh のアラート（`alerts.json`）を PostgreSQL（LXC 109）に送る Collector（`/usr/local/lib/wazuh-collector/collector.py`、第1巻 第3部〜第9部）について、次のことを行います。

1. コードを読み、PostgreSQL に何を保存しているかを点検する（読み取りだけ）
2. 点検の途中で、Collector が**再起動を繰り返して止まっている**ことがわかったので、原因を調べる

原因は2つありました。第1巻 第9部で起きたことと同じです。

| # | 原因 |
|---|---|
| 1 | ログの切り替え（日ごとのローテーション）で新しくできた `alerts.json` に、Collector の読み取りのACLが付いていなかった |
| 2 | Collector が、前に読んでいたファイル（保存した inode）を探す途中で、前に作った試験用の隠しディレクトリ（`.acl-inheritance-test.bkv8vd`）に入れずに止まった |

本書では1つ目を直し、2つ目の原因を突き止めるところまでを扱います。復旧は第29部、再発の防止は第30部で行います。

## 第2巻について

本書から「第2巻」です。第1巻（第1部〜第27部）で、Wazuh を中心とした防御基盤、AI Defense Manager・中継API（Relay）による AI の分析、Wazuh Indexer の監査ログの保存までを作りました。第2巻では、止まっていた Collector を読み残しなく動かし直して再発を防ぎ、ログの切り替えへの対策と欠けたイベントの復旧、Prometheus による監視とアラートのルールの試験を行います。さらに、イベントを保存している PostgreSQL を点検し、バックアップ（論理・LXC・ZFS のスナップショット）とその保存先（TrueNAS）を用意して、復元できることを確かめます。

| 部 | 内容 |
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

第1巻の手順と同じ環境（Proxmox・VM 220 security-core・LXC 109 PostgreSQL など）を前提にしています。一般的な PC で構築する場合の読み替えは、第1巻 第1部の「一般的なPCで構築する場合」を見てください。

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
- 実行先は **security-core VM 220（root）** です。
- コードを表示するプログラムは、パスワード・トークン・接続文字列などを含む行を `[SENSITIVE LINE OMITTED]` に置き換えて表示します。

# 第1章　保存する内容の点検

## 1.1　関数の構成

```bash
python3 - <<'PY'
import re
p = "/usr/local/lib/wazuh-collector/collector.py"
patterns = re.compile(
    r'^\s*(async\s+)?def\s+|^\s*class\s+|INSERT_SQL|'
    r'extract_event|process_line|full_log|audit_request_body|'
    r'field_names|UniqueViolation|SAVEPOINT|ROLLBACK TO'
)
with open(p, encoding="utf-8") as f:
    for n, line in enumerate(f, 1):
        if patterns.search(line):
            if re.search(r'password|passwd|secret|token|dsn|api_key', line, re.I):
                print(f"{n}: [SENSITIVE LINE OMITTED]")
            else:
                print(f"{n}: {line.rstrip()[:180]}")
PY
```

`extract_event()` でイベントの項目を取り出し、`process_line()` から `INSERT_SQL` で保存する作りです。

## 1.2　取り出す項目とINSERT

```bash
python3 - <<'PY'
p = "/usr/local/lib/wazuh-collector/collector.py"
ranges = [(41, 80), (191, 248), (504, 525)]
with open(p, encoding="utf-8") as f:
    lines = f.readlines()
for start, end in ranges:
    print(f"\n===== collector.py:{start}-{end} =====")
    for n in range(start, min(end, len(lines)) + 1):
        line = lines[n-1]
        if any(x in line.lower() for x in ("password", "passwd", "secret", "token", "dsn", "api_key")):
            print(f"{n}: [SENSITIVE LINE OMITTED]")
        else:
            print(f"{n}: {line.rstrip()}")
PY
```

- INSERT する列は13に決まっている
- `full_log`・`audit_request_body`・イベントの `data` の全体は保存しない（`data` からは `srcip` と `srcport` だけを取る）
- `UniqueViolation` は SQLSTATE `23505`（同じ `event_id`）のときだけ「重複」として扱う
- DB への書き込みはトランザクションの中で行う

## 1.3　文字列の整え方

```bash
python3 - <<'PY'
p = "/usr/local/lib/wazuh-collector/collector.py"
ranges = [(126, 190)]
with open(p, encoding="utf-8") as f:
    lines = f.readlines()
for start, end in ranges:
    print(f"===== collector.py:{start}-{end} =====")
    for n in range(start, min(end, len(lines)) + 1):
        print(f"{n}: {lines[n-1].rstrip()}")
PY
```

`safe_text()` は、制御文字・見えない書式の文字を取り除き、前後の空白を取り、長さを制限します。MITRE の情報は `id`・`tactic`・`technique` の3つだけです。ただし、これは形を整える処理で、パスワードやユーザー名を意味で見つけて取り除く処理ではありません（`rule.description`・`agent.name` などはそのまま保存されます。不足情報メモ 28-A）。

## 1.4　読み続ける処理

```bash
python3 - <<'PY'
p = "/usr/local/lib/wazuh-collector/collector.py"
with open(p, encoding="utf-8") as f:
    lines = f.readlines()
for n in range(526, min(590, len(lines)) + 1):
    line = lines[n-1]
    if any(x in line.lower() for x in ("password", "passwd", "secret", "token", "dsn", "api_key")):
        print(f"{n}: [SENSITIVE LINE OMITTED]")
    else:
        print(f"{n}: {line.rstrip()}")
PY
```

```bash
python3 - <<'PY'
p = "/usr/local/lib/wazuh-collector/collector.py"
ranges = [(249, 296), (458, 503), (579, 680)]
with open(p, encoding="utf-8") as f:
    lines = f.readlines()
for start, end in ranges:
    print(f"\n===== collector.py:{start}-{end} =====")
    for n in range(start, min(end, len(lines)) + 1):
        print(f"{n}: {lines[n-1].rstrip()}")
PY
```

- PostgreSQL につながらないときは、その行の頭に戻り、5秒後にやり直す
- 処理に失敗したときも行の頭に戻り、接続を閉じてつなぎ直す
- 接続のエラーのログには、例外の種類の名前だけを書く（接続の情報を出さない）

```bash
python3 - <<'PY'
p = "/usr/local/lib/wazuh-collector/collector.py"
with open(p, encoding="utf-8") as f:
    lines = f.readlines()
for n in range(675, min(760, len(lines)) + 1):
    line = lines[n-1]
    if any(x in line.lower() for x in ("password", "passwd", "secret", "token", "dsn", "api_key")):
        print(f"{n}: [SENSITIVE LINE OMITTED]")
    else:
        print(f"{n}: {line.rstrip()}")
PY
```

- 読み取り位置（状態ファイル）は、一時ファイルに書いて `fsync` してから `os.replace` で置き換える（権限 `0600`）
- 長すぎる行は、中身をログに出さずに読み飛ばす
- ファイルが切り替わったら、新しい inode のファイルの先頭から読む
- 終わるときは、ファイルと DB の接続を閉じる

## 1.5　状態ファイルの検証

```bash
python3 - <<'PY'
p = "/usr/local/lib/wazuh-collector/collector.py"
with open(p, encoding="utf-8") as f:
    lines = f.readlines()
for n in range(297, 328):
    print(f"{n}: {lines[n-1].rstrip()}")
PY
```

`load_state()` は、中身が辞書でない・`inode` や `offset` が整数の範囲にないときは、先頭から読み直すのではなく `RuntimeError` で止まります。状態ファイルがないときだけ、初めての起動として扱います。

```bash
python3 - <<'PY'
p = "/usr/local/lib/wazuh-collector/collector.py"
with open(p, encoding="utf-8") as f:
    lines = f.readlines()
for n in range(81, 116):
    print(f"{n}: {lines[n-1].rstrip()}")
PY
```

`safe_integer()` は `bool`（Python では `int` の仲間）を整数として受け付けず、文字列は ASCII の数字だけ・20桁までに限ります。`parse_timestamp()` はタイムゾーンのない日時を受け付けません。

## 1.6　ファイルの開き方

```bash
python3 - <<'PY'
p = "/usr/local/lib/wazuh-collector/collector.py"
ranges = [(328, 457)]
with open(p, encoding="utf-8") as f:
    lines = f.readlines()
for start, end in ranges:
    print(f"===== collector.py:{start}-{end} =====")
    for n in range(start, min(end, len(lines)) + 1):
        line = lines[n-1]
        if any(x in line.lower() for x in ("password", "passwd", "secret", "token", "dsn", "api_key")):
            print(f"{n}: [SENSITIVE LINE OMITTED]")
        else:
            print(f"{n}: {line.rstrip()}")
PY
```

- 保存した inode と今のファイルを比べ、切り替わっていれば前の inode のファイルを探して続きを読む
- 前のファイルが見つからない・保存した位置がファイルより大きいときは、**黙って読み飛ばさずに止まる**
- ディレクトリを探すとき、シンボリックリンクはたどらない。圧縮したファイルは探さない

`safe_open_current_alert_file()` という名前ですが、中身は次の2行だけでした（コードの一部）。

```text
handle = ALERT_FILE.open("rb")
actual_stat = os.fstat(handle.fileno())
```

`O_NOFOLLOW`（シンボリックリンクを開かない）や通常のファイルかどうかの確認はありません。権限を確かめます。

```bash
python3 - <<'PY'
import os
import stat
from pathlib import Path

p = Path("/var/ossec/logs/alerts")
for path in (Path("/var/ossec"), Path("/var/ossec/logs"), p, p / "alerts.json"):
    try:
        s = path.lstat()
        print(
            f"{path}: "
            f"type={'symlink' if stat.S_ISLNK(s.st_mode) else 'regular' if stat.S_ISREG(s.st_mode) else 'directory' if stat.S_ISDIR(s.st_mode) else 'other'} "
            f"owner={s.st_uid}:{s.st_gid} "
            f"mode={stat.S_IMODE(s.st_mode):04o}"
        )
    except OSError as e:
        print(f"{path}: {type(e).__name__}")
PY
```

| 対象 | 持ち主 | 権限 |
|---|---|---|
| `/var/ossec` | root:110 | 0750 |
| `/var/ossec/logs` | 110:110 | 0770 |
| `/var/ossec/logs/alerts` | 110:110 | 0750 |
| `alerts.json` | 110:110 | 0640 |

`/var/ossec/logs` はグループ110が書き込めます。すぐに変える必要はないと判断しました（不足情報メモ 28-B）。

# 第2章　Collectorが止まっていた

## 2.1　サービスの状態

```bash
id
```

今のシェルは root です。Collector のサービスの状態を見ます。

```bash
systemctl list-units --type=service --all --no-legend | grep -i collector
```

`wazuh-collector.service` は `activating (auto-restart)`（再起動を繰り返している）でした。

```bash
systemctl show wazuh-collector.service \
  -p User -p Group -p DynamicUser -p MainPID \
  -p ExecMainCode -p ExecMainStatus \
  -p NRestarts -p Result
```

| 項目 | 値 |
|---|---|
| `User`・`Group` | `wazuh-collector` |
| `MainPID` | 0（プロセスがない） |
| `Result` | `exit-code` |
| `ExecMainStatus` | 1 |
| `NRestarts` | 350 |

## 2.2　1つ目の原因

```bash
journalctl -u wazuh-collector.service -n 50 --no-pager -o short-iso
```

起動のときに `alerts.json` を開けずに終わっていました。

```text
PermissionError: [Errno 13] Permission denied
/var/ossec/logs/alerts/alerts.json
```

```bash
printf '%s\n' '===== collector account ====='
id wazuh-collector
getent passwd wazuh-collector
getent group wazuh-collector
printf '%s\n' '===== directory permissions ====='
namei -l /var/ossec/logs/alerts/alerts.json
printf '%s\n' '===== ACL ====='
getfacl -p /var/ossec/logs /var/ossec/logs/alerts /var/ossec/logs/alerts/alerts.json
```

| 対象 | Collector の権限 |
|---|---|
| `/var/ossec/logs` | ACL で `--x`（通れる） |
| `/var/ossec/logs/alerts` | ACL で `r-x`（通れる） |
| `alerts.json` | **読み取りの権限がない** |

`alerts` ディレクトリには既定の ACL がありますが、ローテーションで新しくできた `alerts.json` には反映されていませんでした（第1巻 第9部 1.3 と同じです）。

```bash
runuser -u wazuh-collector -- test -r /var/ossec/logs/alerts/alerts.json
echo "READ_TEST_EXIT_CODE=$?"
```

`READ_TEST_EXIT_CODE=1` で、読めないことを確かめました。

## 2.3　読み取りのACLを足す

Collector のユーザーに**読み取りだけ**を足します。書き込みや削除の権限は足しません。

```bash
setfacl -m u:wazuh-collector:r-- /var/ossec/logs/alerts/alerts.json
```

```bash
runuser -u wazuh-collector -- test -r /var/ossec/logs/alerts/alerts.json
echo "READ_TEST_EXIT_CODE=$?"
getfacl -p /var/ossec/logs/alerts/alerts.json
```

`READ_TEST_EXIT_CODE=0` になり、ACL は `user:wazuh-collector:r--` だけでした。

## 2.4　2つ目の原因

systemd の自動の再起動で動き出したかを見ます。

```bash
systemctl status wazuh-collector.service --no-pager -l
```

```bash
journalctl -u wazuh-collector.service -n 35 --no-pager -o short-iso
```

まだ起動に失敗していました。今度は、前に読んでいたファイル（保存した inode）を探すときに、`/var/ossec/logs/alerts/.acl-inheritance-test.bkv8vd` に入れずに止まっていました。

```bash
stat -c 'TYPE=%F OWNER=%U:%G MODE=%a INODE=%i PATH=%n' /var/ossec/logs/alerts/.acl-inheritance-test.bkv8vd
getfacl -p /var/ossec/logs/alerts/.acl-inheritance-test.bkv8vd
```

| 項目 | 値 |
|---|---|
| 持ち主・権限 | `root:root`、`700` |
| Collector の ACL | `r-x` があるが、ACL のマスクが `---` |
| 実際の権限 | `---`（入れない） |

これは第1巻 第6部で ACL の継承を試したときに作ったディレクトリです（第1巻 第9部で「残ったまま」と記録しています）。

```bash
find /var/ossec/logs/alerts -maxdepth 1 -name '.acl-inheritance-test*' -printf '%M %u:%g %p\n'
```

```bash
find /var/ossec/logs/alerts/.acl-inheritance-test.bkv8vd -maxdepth 2 -printf '%y %M %u:%g %s %p\n'
```

```bash
find /var/ossec/logs/alerts/.acl-inheritance-test.bkv8vd -printf '%y %M %u:%g %s %p\n'
```

中は `2027/Jan/test.json`（0バイト）だけで、すべて `root:root` でした。本物のアラートのログではありません。

## 2.5　探す処理と保存した位置

```bash
sed -n '1,80p;328,365p' /usr/local/lib/wazuh-collector/collector.py
```

`find_inode_file()` は `alerts` の下のディレクトリをすべてたどり、1か所でも入れないと、探すこと全体をやめます（探しきれないまま「見つからない」と答えないための、安全側の作りです）。

保存した位置と、今のファイルを比べます（状態ファイルの全体は表示しません）。

```bash
python3 - <<'PY'
import json, os
from pathlib import Path

state_path = Path("/var/lib/wazuh-collector/state.json")
alert_path = Path("/var/ossec/logs/alerts/alerts.json")

try:
    state = json.loads(state_path.read_text())
    print("STATE_INODE:", state.get("inode"))
    print("STATE_OFFSET:", state.get("offset"))
except Exception as e:
    print("STATE_READ_ERROR:", type(e).__name__)

try:
    st = alert_path.stat()
    print("CURRENT_INODE:", st.st_ino)
    print("CURRENT_SIZE:", st.st_size)
except Exception as e:
    print("CURRENT_FILE_ERROR:", type(e).__name__)
PY
```

| 項目 | 値 |
|---|---|
| 保存した inode | 5409383 |
| 今の `alerts.json` の inode | 5409517 |
| 保存した位置（offset） | 6,433,808 |
| 今のファイルの大きさ | 564,829 バイト |

ローテーションのあとで、Collector は前の inode 5409383 のファイルを探す必要があります。探す処理を単に止めると、前のファイルの読み残しを取りこぼすおそれがあります。

```bash
find /var/ossec/logs/alerts -xdev -type f -inum 5409383 -printf 'FOUND=%p SIZE=%s OWNER=%u:%g MODE=%m\n'
```

inode 5409383 のファイルは見つかりませんでした。

```bash
sed -n '365,430p' /usr/local/lib/wazuh-collector/collector.py
```

前の inode が見つからないときは、`Previous alert file cannot be located; refusing unsafe resume` で止まる作りです。読み残しを黙って飛ばさないための、正しい安全策です。

# おわりに

第28部でわかったことは次のとおりです。

| 項目 | 結果 |
|---|---|
| 保存する内容 | 13列に限っている。`full_log`・`data` の全体は保存しない |
| 文字列の整え方 | 形を整えるだけで、秘密の情報を見つけて除く処理ではない |
| 停止の原因1 | 新しい `alerts.json` に読み取りの ACL がない → **足した** |
| 停止の原因2 | 試験用の隠しディレクトリに入れず、前のファイルを探せない |
| 前のファイル | inode 5409383 は見つからない（Collector は安全のため止まる） |

次の部では、前のファイルがどうなったかを確かめ、読み残しを出さずに Collector を動かし直します。
