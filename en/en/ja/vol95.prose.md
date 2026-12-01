---
title: "AI自律型サイバー防御システム 構築マニュアル 第4巻"
subtitle: "第95部　動いている API とディスクのコードの食い違い"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第4巻の第95部です。第94部で SecurityReportAgent を作りましたが、動いている API のサービスは再起動していません。ここでは、動いている API が新しいコードを使っているかを、サービスを再起動せずに調べます。あわせて、本番に入れる前の確認（DB のバックアップ・構文・ルート・依存のパッケージ）を行います。

この部の手順は、バックアップを1つ作るほかは、すべて読み取り専用です。

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root。手順によって、root から `runuser -u ai-defense` で `ai-defense` のユーザーとして実行します）

# 第1章　動いている API を調べる

## 1.1　`/openapi.json` と `/ready`

> **実行先：VM 230**

⟦C0⟧

> **実行先：VM 230**

⟦C1⟧

`/openapi.json` は 404 でした。`app/main.py` で `docs_url=None`・`redoc_url=None`・`openapi_url=None` が指定されていて、OpenAPI を公開しない作りなので、これは正しい動きです。

> **実行先：VM 230**

⟦C2⟧

> **実行先：VM 230**

⟦C3⟧

`/health` は 200 でしたが、ディスクの `app/main.py` に定義のある `/ready`（第85部で作成）が、動いている API では 404 でした。

## 1.2　起動の時刻と更新の時刻

> **実行先：VM 230**

⟦C4⟧

| 対象 | 時刻（UTC） |
|---|---|
| 動いているサービス（PID 724）の起動 | 11月27日 10:49 |
| `app/main.py` の更新 | 11月27日 11:38 |
| 5番目のエージェントの関係のファイルの更新 | 11月27日 21:16 |

ソースのコードは、動いているサービスの起動よりあとに更新されていました。

> **実行先：VM 230**

⟦C5⟧

> **実行先：VM 230**

⟦C6⟧

Python は普通 `.py` のファイルをメモリにマップせずに読むので、プロセスのメモリのマップから読んだソースは分かりません。サービスは systemd が管理する1つの Uvicorn のプロセス（PID 724）で、`--limit-concurrency 8` などの DoS の対策の設定、`Restart=on-failure`、止めるときの猶予90秒が設定されています。

## 1.3　起動のときの DB の処理

再起動したときに DB に何が起きるかを、先に確かめておきます。

> **実行先：VM 230**

⟦C7⟧

> **実行先：VM 230**

⟦C8⟧

`api_tokens` などは `CREATE TABLE IF NOT EXISTS` で、通常の初期化は既存の DB を保ちます。`execution_records` の移行は、`BEGIN IMMEDIATE` のトランザクションでデータを保ちながら作り直す作りです（第79部）。

> **実行先：VM 230**

⟦C9⟧

本番の DB は 192,512 bytes で、`execution_records` があり、必須の状態の制約もすべてそろっていました。

## 1.4　ルートと認証

> **実行先：VM 230**

⟦C10⟧

> **実行先：VM 230**

⟦C11⟧

レポートは `POST /api/v1/analysis`（`analyze` の権限）と `POST /api/v1/wazuh/analyze` のレスポンスに入ります。認証は `Authorization: Bearer ...` で、トークンは平文で保存せず SHA-256 のハッシュで照らし合わせます。

# 第2章　DB のバックアップを新しくする

> **実行先：VM 230**

⟦C12⟧

> **実行先：VM 230**

⟦C13⟧

最新の日次のバックアップは 20:24 UTC、本番の DB の更新は 21:26 UTC でした。バックアップは本番の DB の最新の状態を含んでいません。

> **実行先：VM 230**

⟦C14⟧

> **実行先：VM 230**

⟦C15⟧

DB は `wal`・`integrity_check` は `ok`・`ai-defense:ai-defense`・`600` でした。バックアップの履歴は、第93部の作業のときの失敗2回（20:17:39 の readonly database、20:23:24 の WAL のファイルの持ち主の変更）のあと、20:19:01 と 20:24:30 に成功していました。本番に入れる前に、新しいバックアップを1つ作ります。

> **実行先：VM 230**

⟦C16⟧

バックアップ `ai-defense-20261127T213153Z.db`（196,608 bytes）ができ、`Result=success`・終了の状態 `0` でした。

> **実行先：VM 230**

⟦C17⟧

本番の DB と最新のバックアップは、どちらも `integrity_check` が `ok` で、表の数（10、内部の表を除く）とそれぞれの件数が一致しました。

# 第3章　本番に入れる前の確認

## 3.1　ファイルの権限と import

> **実行先：VM 230**

⟦C18⟧

> **実行先：VM 230**

⟦C19⟧

本番のサービスと同じ `ai-defense` のユーザーで、`SecurityReportAgent`・`SecurityAnalysisOrchestrator`・`SecurityReport` の import と生成ができました。

## 3.2　起動のあとに変わったファイル

> **実行先：VM 230**

⟦C20⟧

> **実行先：VM 230**

⟦C21⟧

PID 724 の起動（11月27日 10:49:21 UTC）のあとに、次のファイルが更新されていました。**5番目のエージェントだけでなく、見張り・通知・`/ready` の変更も、動いているプロセスには入っていません。**

- `app/services/readiness.py`
- `app/services/dependency_monitor.py`
- `app/main.py`
- `app/api/dependencies.py`
- `app/services/dependency_history.py`
- `app/services/notification_outbox.py`
- `app/services/smtp_notification.py`
- `app/core/config.py`
- `app/services/notification_worker.py`
- 5番目のエージェントの関係の4つのファイル

見張り（第86部〜第87部）と通知のワーカー（第92部）は、API のプロセスとは別の CLI として systemd のタイマーから動くので、ディスクの新しいコードで動いています。

## 3.3　構文の確認

> **実行先：VM 230**

⟦C22⟧

> **実行先：VM 230**

⟦C23⟧

`ai-defense` のユーザーで読み、メモリの上でコンパイルして、合わせて15のファイルの構文がすべて正しいことを確かめました（`.pyc` は書きません）。

## 3.4　設定の読み込みとルート

> **実行先：VM 230**

⟦C24⟧

第78部と同じく、FastAPI 0.165.0 では `include_router()` で登録したルーターが `_IncludedRouter` として遅れて処理され、`app.routes` を単純に並べるだけでは見えないので、内部をたどって確かめます。

> **実行先：VM 230**

⟦C25⟧

`POST /api/v1/analysis`・`GET /api/v1/wazuh/events`・`POST /api/v1/wazuh/analyze` の3つが見つかりました。

> **注意：** このスクリプトの `ALL_EXPECTED_FOUND` は `False` と出ます。`route.path` にすでにプレフィックスが含まれているのに、さらにプレフィックスを足して比べているためで、スクリプトの側の誤りです。

## 3.5　認証の入口とレスポンスのモデル

> **実行先：VM 230**

⟦C26⟧

3つとも `401 EXPECTED` で、認証の無いリクエストは分析や Wazuh の取得に進みませんでした。

> **実行先：VM 230**

⟦C27⟧

`RESPONSE_MODEL_HAS_REPORT: True`・`REPORT_MODEL_FIELDS: 18`・`REPORT_AGENT_IMPORT: OK` でした。

## 3.6　レポートを作って JSON にする

本番の DB を使わず、テスト用のイベントと分析の結果をメモリの上だけで作ります。

> **実行先：VM 230**

⟦C28⟧

> **実行先：VM 230**

⟦C29⟧

レポートの作成・JSON への変換・JSON の往復の変換がすべて合格し、イベントの数・証拠の ID・重大度・ポリシーの判定が整っていました。

## 3.7　本番の状態と依存のパッケージ

> **実行先：VM 230**

⟦C30⟧

`/health` は 200、3つの API は未認証で 401、PID 724 と起動の時刻は変わらず、サービスは `active` のままでした。

> **実行先：VM 230**

⟦C31⟧

| パッケージ | 入っている版 | `requirements.lock` |
|---|---:|---|
| FastAPI | 0.165.0 | 一致 |
| Starlette | 1.10.0 | 一致 |
| Pydantic | 2.14.4 | 一致 |
| pydantic-settings | 2.16.3 | 一致 |
| Uvicorn | 0.54.0 | 一致 |
| HTTPX | 0.28.1 | 一致 |

`pip check` は `No broken requirements found.` でした。pip のキャッシュの警告は、`ai-defense` のユーザーがキャッシュのディレクトリに書き込めないためで、結果には関係ありません。

# おわりに

第95部で、動いている API がディスクの新しいコードを使っていないことを確かめ、本番に入れる前の確認を済ませました。

| 項目 | 結果 |
|---|---|
| 動いている API | PID 724（11月27日 10:49 UTC 起動）、`/ready` が 404。起動のあとの変更が入っていない |
| DB | 新しいバックアップを作成、本番と一致 |
| 構文・import・ルート・認証の入口 | すべて正常 |
| レスポンスのモデル | `report` を含む（18項目） |
| 依存のパッケージ | `requirements.lock` と一致、`pip check` は正常 |
| 本番への反映 | まだ（サービスは再起動していない） |

次の第96部では、本番を止めずに新しいコードを確かめるため、隔離した検証の環境（シャドウの環境）を作ります。
