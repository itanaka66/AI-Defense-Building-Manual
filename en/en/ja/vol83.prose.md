---
title: "AI自律型サイバー防御システム 構築マニュアル 第4巻"
subtitle: "第83部　実行の時間切れを定期的に見張る"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第4巻の第83部です。第80部で、時間切れの実行を見つける関数（`expire_stale_executions_from_database()`）を作りました。ここでは、これを systemd のタイマーで定期的に動かします。

| 項目 | 設定 |
|---|---|
| 確保（`claimed`）の時間切れ | 300秒で `timed_out` |
| 実行中（`executing`）の時間切れ | 600秒で `recovery_required` |
| 見張る間隔 | 60秒（起動のあと最初は2分） |
| 実行するユーザー | `ai-defense` |
| 方式 | 独立した systemd の oneshot のサービスとタイマー |

既存の `ai-defense-manager.service` は変えず、再起動もしません。外部への防御の操作や、復旧の自動の確定はしません。

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）

# 第1章　実行のゲートウェイを見直す

## 1.1　キャンセル・復旧・時間切れの作り

> **実行先：VM 230**

⟦C0⟧

> **実行先：VM 230**

⟦C1⟧

実行中のキャンセルの要求を停止の完了と取り違えず `cancel_requested` にとどめること、実行中・キャンセルの要求中の時間切れを `recovery_required` にすること、`recovery_required` を自動で確定しないことは、作りとして整っていました。一方、**時間切れを見つける関数を定期的に呼ぶ仕組みはありません**でした。

## 1.2　復旧の API の担当者

> **実行先：VM 230**

⟦C2⟧

復旧の API は、`require_scope("recovery")` が先に認証と権限を確かめ、同じ Authorization のヘッダーからトークンの ID を担当者として取り出していました。要求の本文から担当者を受け取らない作りで、問題ありませんでした。

# 第2章　見張りの方式を決める

## 2.1　今の systemd とタイマー

> **実行先：VM 230**

⟦C3⟧

> **実行先：VM 230**

⟦C4⟧

すでに `ai-defense-fss-verify.timer`（第66部）があり、独立した systemd のタイマーで見張る方式は、この VM の運用と合っています。

## 2.2　サービスのユーザーで DB を使えるか

> **実行先：VM 230**

⟦C5⟧

DB のディレクトリは `ai-defense:ai-defense`、DB のファイルは `0600` で、`ai-defense` のユーザーから読み書きできます。systemd は 255 で、oneshot とタイマーを使えます。

# 第3章　見張りの CLI を作る

## 3.1　既存の CLI とテストの作り

> **実行先：VM 230**

⟦C6⟧

> **実行先：VM 230**

⟦C7⟧

既存の CLI は `argparse` と `unittest` を使っていて、本番の DB 用の `expire_stale_executions_from_database()` もすでにあります。時間切れの関数は `timed_out` と `recovery_required` の実行の ID の一覧を返すので、CLI は ID や DB の中身を表示せず、移った件数だけを出します。テストでは DB の関数を模したものにし、本番の DB につながる道そのものを断ちます。

## 3.2　作って試す

新しい `app/cli/execution_timeout_monitor.py` と `tests/test_execution_timeout_monitor.py` の2つだけを作ります。

> **実行先：VM 230**

⟦C8⟧

1件が失敗しました。戻り値を確かめる順が逆で、`result["recovery_required"]` を先に読むため、キーが無いときに想定した `TypeError` ではなく `KeyError` になっていました。戻り値が辞書であることと必須のキーを先に確かめるように直します。

> **実行先：VM 230**

⟦C9⟧

見張りの CLI のテスト5件がすべて合格しました（入力の確かめ、300秒・600秒の設定、件数だけを出すこと、エラーのときに情報を出さないこと）。

> **実行先：VM 230**

⟦C10⟧

全207件が合格しました。

# 第4章　タイマーで動かす

## 4.1　サービスとタイマーを作る

`ai-defense-execution-timeout.service`（oneshot）と `ai-defense-execution-timeout.timer` の2つを作り、静的に確かめます。この段階では、タイマーを有効にせず、`daemon-reload` もしません。

> **実行先：VM 230**

⟦C11⟧

2つのファイルの作成と静的な確認は合格し、タイマーは `disabled`・`inactive` のままです。

## 4.2　サービスのユーザーで確かめる

> **実行先：VM 230**

⟦C12⟧

| 項目 | 結果 |
|---|---|
| `ai-defense` で CLI の import | 成功 |
| 時間切れの設定 | 300秒・600秒 |
| DB の読み取り・DB のディレクトリの書き込み | 可 |
| systemd のセキュリティの評価 | Exposure 4.3（OK） |

## 4.3　タイマーを有効にする

タイマーを有効にすると、見張りの CLI が本番の DB を定期的に確かめ、期限を過ぎた実行があれば状態を移して監査ログを残します。起動のときに最初の見張りがすぐ動くことがあります。

> **実行先：VM 230**

⟦C13⟧

> **実行先：VM 230**

⟦C14⟧

> **実行先：VM 230**

⟦C15⟧

| 確認した項目 | 結果 |
|---|---|
| タイマー | `active`・`enabled`、60秒ごと |
| 見張りのサービス | `Result=success`、終了コード `0` |
| 最初の見張りの結果 | `timed_out` 0件、`recovery_required` 0件 |
| API のサービス | `active (running)`、PID 62629、再起動0回 |

# おわりに

第83部で、実行の時間切れを60秒ごとに自動で見張るようにしました。

| 項目 | 結果 |
|---|---|
| 見張りの CLI | `app/cli/execution_timeout_monitor.py`（件数だけを出す） |
| systemd | `ai-defense-execution-timeout.service`・`.timer`（`ai-defense` で60秒ごと） |
| テスト | 全207件 合格 |
| 最初の見張り | 移った実行は0件 |

次の第84部では、DB の移行の作りとバックアップを点検する中で見つかった、FSS の検証の失敗を調べます。
