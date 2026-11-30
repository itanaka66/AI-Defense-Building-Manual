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

⟦C0⟧

`auditlog6` や `auditlog6-YYYY.MM.dd` のような、監査ログのためのインデックスはありませんでした。

## 1.2　監査の設定

⟦C1⟧

`HTTP_STATUS: 200` でしたが、設定は `config` の内側にあるため、このプログラムでは値が表示されませんでした。`config` の中を見ます。

⟦C2⟧

監査は有効で、`log_request_body`（リクエストの本文の記録）が `true` でした。

## 1.3　すべてのインデックス

⟦C3⟧

全25個のインデックスの中に、監査ログのものと判断できるインデックスはありませんでした。

⟦C4⟧

Indexer のログにも、監査の初期化やエラーの記録はありませんでした。

## 1.4　監査の設定のすべての項目

⟦C5⟧

| 項目 | 値 |
|---|---|
| 監査の全体 | 有効 |
| REST・Transport の監査 | 有効 |
| 記録しないカテゴリー | `AUTHENTICATED`・`GRANTED_PRIVILEGES` |
| `compliance.read_metadata_only`・`write_metadata_only` | `true` |

項目の中に、出力先（Sink）を決めるものはありませんでした。

# 第2章　Securityプラグインのコードを読む

## 2.1　プラグインのファイル

⟦C6⟧

プラグインは JAR（ZIP 形式）なので、`grep` では中を探せません。

⟦C7⟧

Security プラグインは `opensearch-security-2.19.6.0.jar` でした。`unzip` は入っていないので、パッケージは足さずに、Python の標準のライブラリで JAR の中の一覧を見ます。

⟦C8⟧

監査ログの出力先として、次の実装がありました。

| クラス | 出力先 |
|---|---|
| `InternalOpenSearchSink` | Indexer の中のインデックス |
| `InternalOpenSearchDataStreamSink` | Indexer の中の Data Stream |
| `ExternalOpenSearchSink` | 外部の OpenSearch |
| `Log4JSink` | ログファイル |
| `KafkaSink`・`WebhookSink` | Kafka・Webhook |
| `DebugSink`・`NoopSink` | デバッグ用・何もしない |

⟦C9⟧

標準の監査設定（`static_audit.yml`）の中身は `_readonly: []` だけで、出力先はわかりませんでした。

## 2.2　設定ファイルに出力先の指定があるか

⟦C10⟧

見つかったのは設定例のファイル（`opensearch.yml.example`）だけでした。

## 2.3　javap

OS に `javap` は入っていませんが、Indexer に付いている JDK にあります。

⟦C11⟧

## 2.4　出力先を選ぶ処理（SinkProvider）

⟦C12⟧

- `plugins.security.audit.type` が出力先を選ぶ
- `internal_opensearch` なら `InternalOpenSearchSink`、`internal_opensearch_data_stream` なら Data Stream に出力する

⟦C13⟧

出力先に関するログは0件でした。実際に読み込まれる設定ファイルを確かめます（値は表示しません）。

⟦C14⟧

設定ファイルは `/etc/wazuh-indexer/opensearch.yml` で、`plugins.security.audit.*` の指定はありませんでした。

## 2.5　設定の既定の値

設定の登録の部分を見ます。

⟦C15⟧

⟦C16⟧

`plugins.security.audit.type` は `Setting.simpleString()` で登録されていて、**既定の値が渡されていません**。設定ファイルに書かなければ、`internal_opensearch` などが自動で選ばれることはありません。

⟦C17⟧

- 出力先の種類が指定されていないと、`createSink()` は `null` を返す
- `DebugSink` は、主の出力先の代わりではなく、保存に失敗したときの予備（fallback）として作られる
- 主の出力先が作れなければ、エラーを記録して初期化を終える

# 第3章　ほかの経路で設定されていないか

## 3.1　Data Stream

⟦C18⟧

`/_data_stream` は `HTTP 200` で、Data Stream は0件でした（`_cat/data_streams` は `400` でしたが、前者で空とわかります）。

## 3.2　起動の引数と環境変数

⟦C19⟧

環境変数は、名前だけを表示します（値は隠します）。

⟦C20⟧

どちらにも、監査の出力先の指定はありませんでした。

## 3.3　クラスターの設定

永続の設定・一時の設定・既定の値のすべてから、`plugins.security.audit` を含むものを探します。

⟦C21⟧

どれにも指定はありませんでした。

## 3.4　出力先が null のとき

⟦C22⟧

`createSink()` は、はじめに出力先を `null` にし、種類が `null` ならそのまま戻ります。もう1つの指定の方法（`plugins.security.audit.endpoints`）も確かめます。

⟦C23⟧

0件でした。

⟦C24⟧

`SinkProvider` の初期化は次のとおりです。

1. 予備（fallback）が指定されていなければ `DebugSink` を作る
2. 主の出力先（default）は `plugins.security.audit.type` から作る
3. 主の出力先が作れなければ、エラーを記録して初期化を終える

⟦C25⟧

監査に関するログは0件でした。

# 第4章　イベントが配られる経路

## 4.1　監査のクラス

OS に `jar` は入っていないので、Indexer の JDK の `jar` を使います。

⟦C26⟧

監査のイベントを受け取るのは `AuditLogImpl`、出力先に配るのは `AuditMessageRouter` です。

⟦C27⟧

⟦C28⟧

バイトコードを読み解くと、保存の処理は次の形です（Java で書き直したもの）。

⟦C29⟧

## 4.2　ルーター

⟦C30⟧

- 主の出力先が `null` なら、ルーターは無効（`isEnabled()` が false）
- 無効のときにイベントが来ると、`#route(AuditMessage) called but message router is disabled` というエラーを出して終わる

⟦C31⟧

`setConfig()` は次の形でした。

⟦C32⟧

つまり、監査の API で `enabled: true` でも、主の出力先がなければ `messageRouterEnabled` が false になり、監査は実際には働きません。

## 4.3　起動のときのメッセージ

⟦C33⟧

⟦C34⟧

journal にもログファイルにも、該当するメッセージはありませんでした。

# 第5章　動いているJVMを見る

## 5.1　起動の時刻

⟦C35⟧

構築時の Indexer は PID 1238 で、2026年11月20日 06:56:11 に起動していました（調べた期間に起動が含まれます）。

## 5.2　jcmd

`jcmd` は動いている JVM に接続して情報を取る道具です。ここでは読み取りのコマンドだけを使います。PID は自分の環境のものに置き換えてください。

⟦C36⟧

⟦C37⟧

構築時は OpenJDK 21.0.11 でした。読み込まれている監査のクラスを確かめます。

⟦C38⟧

`AuditLogImpl`・`AuditMessageRouter`・`SinkProvider`・`DebugSink`・`InternalOpenSearchSink`・`ExternalOpenSearchSink` などは読み込まれていました。ただし、クラスが読み込まれていることと、出力先が実際に選ばれて動いていることは別です。

## 5.3　JVM と起動の設定

クラスの継承の関係を見ます。

⟦C39⟧

`AuditLogImpl` は `AbstractAuditLog` を継承した通常の形で、クラスの読み込みの失敗が原因ではありません。

動いている JVM のシステムプロパティに、監査の出力先が渡されていないかを確かめます。

⟦C40⟧

表示されたのは `opensearch.path.conf=/etc/wazuh-indexer` と `opensearch.path.home=/usr/share/wazuh-indexer` だけで、監査の指定はありませんでした。ヒープ全体を調べる `GC.class_histogram` は負荷が高い（Impact: High）ため使いません。

systemd の起動の設定を確かめます。

⟦C41⟧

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
