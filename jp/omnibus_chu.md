---
title: "AI自律型サイバー防御システム 構築マニュアル 第2巻"
subtitle: "合本　第28部〜第44部"
author: "田中勇"
lang: ja-JP
---

# 第2巻について

本書は「AI自律型サイバー防御システム 構築マニュアル」の第2巻（第28部〜第44部）を1冊にまとめた合本です。止まっていた Collector を読み残しを出さずに動かし直して再発を防ぎ、Wazuh のログの切り替えで止まらないようにして、欠けていたイベントを復旧します。続いて、Collector と Wazuh 本体の状態を Prometheus で見張れるようにしてアラートのルールを試し、イベントを保存している PostgreSQL を点検します。さらに、TrueNAS をバックアップの保存先にして、PostgreSQL の論理バックアップ・LXC 109 のバックアップ・ZFS のスナップショットを自動にし、再起動のあとに見つかった障害を直して、復元したデータベースを本番と比べます。

第1巻と同じ環境（Proxmox・VM 220 security-core・LXC 109 PostgreSQL など）を前提にしています。前提となる構成や手順は第1巻を見てください。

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

# 第28部　Collectorの点検と停止の原因
## はじめに

### 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第2巻の第28部です。Wazuh のアラート（`alerts.json`）を PostgreSQL（LXC 109）に送る Collector（`/usr/local/lib/wazuh-collector/collector.py`、第1巻 第3部〜第9部）について、次のことを行います。

1. コードを読み、PostgreSQL に何を保存しているかを点検する（読み取りだけ）
2. 点検の途中で、Collector が**再起動を繰り返して止まっている**ことがわかったので、原因を調べる

原因は2つありました。第1巻 第9部で起きたことと同じです。

| # | 原因 |
|---|---|
| 1 | ログの切り替え（日ごとのローテーション）で新しくできた `alerts.json` に、Collector の読み取りのACLが付いていなかった |
| 2 | Collector が、前に読んでいたファイル（保存した inode）を探す途中で、前に作った試験用の隠しディレクトリ（`.acl-inheritance-test.bkv8vd`）に入れずに止まった |

本書では1つ目を直し、2つ目の原因を突き止めるところまでを扱います。復旧は第29部、再発の防止は第30部で行います。

### 第2巻について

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


### 巻と部の構成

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

### 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は **security-core VM 220（root）** です。
- コードを表示するプログラムは、パスワード・トークン・接続文字列などを含む行を `[SENSITIVE LINE OMITTED]` に置き換えて表示します。

## 第1章　保存する内容の点検

### 1.1　関数の構成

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

### 1.2　取り出す項目とINSERT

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

### 1.3　文字列の整え方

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

### 1.4　読み続ける処理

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

### 1.5　状態ファイルの検証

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

### 1.6　ファイルの開き方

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

## 第2章　Collectorが止まっていた

### 2.1　サービスの状態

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

### 2.2　1つ目の原因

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

### 2.3　読み取りのACLを足す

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

### 2.4　2つ目の原因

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

### 2.5　探す処理と保存した位置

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

## おわりに

第28部でわかったことは次のとおりです。

| 項目 | 結果 |
|---|---|
| 保存する内容 | 13列に限っている。`full_log`・`data` の全体は保存しない |
| 文字列の整え方 | 形を整えるだけで、秘密の情報を見つけて除く処理ではない |
| 停止の原因1 | 新しい `alerts.json` に読み取りの ACL がない → **足した** |
| 停止の原因2 | 試験用の隠しディレクトリに入れず、前のファイルを探せない |
| 前のファイル | inode 5409383 は見つからない（Collector は安全のため止まる） |

次の部では、前のファイルがどうなったかを確かめ、読み残しを出さずに Collector を動かし直します。

# 第29部　読み残しを出さずにCollectorを動かし直す
## はじめに

### 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第2巻の第29部です。第28部で、Collector は「前に読んでいたファイル（inode 5409383）が見つからない」ため、安全のために起動を止めていることがわかりました。ここでは次のことを行います。

1. 前のファイルがどうなったかを、ログのファイル・圧縮ファイル・チェックサムで確かめる
2. 保存した読み取り位置が、前のファイルの**最後**だったことを確かめる
3. PostgreSQL の重複を防ぐ仕組みを確かめたうえで、読み取り位置を「今の `alerts.json` の先頭」に書き換える
4. Collector を動かし、PostgreSQL に取り込まれたことを確かめる

読み取り位置を勝手に今のファイルの最後に進めると、読み残しが出ます。根拠を1つずつ確かめてから進めます。

### 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 220**：security-core（root）
  - **postgresql**：LXC 109（192.168.0.151）。OS のユーザー `postgres`
- アラートの本文は表示しません。PostgreSQL のパスワードは `.pgpass` から読み、表示しません。
- inode・大きさ・時刻・件数は構築時のものです。自分の環境の値に置き換えてください。

## 第1章　前のファイルを探す

> **実行先：VM 220**

### 1.1　ログのファイル

```bash
find /var/ossec/logs/alerts -maxdepth 3 -type f -printf '%i %s %M %u:%g %p\n' | sort -k6
```

11月17日〜20日の圧縮した JSON のログ（`2026/Nov/ossec-alerts-*.json.gz`）と、21日の今のログが残っていました。inode 5409383 はありません。Collector の探す処理は `.json` で終わるファイルだけを対象にし、`.json.gz` は探しません。

```bash
if command -v lsof >/dev/null 2>&1; then lsof -nP +L1 2>/dev/null | grep -E '5409383|alerts' || true; else echo "lsof_NOT_INSTALLED"; fi
```

消されたあとも開いたままになっているファイルもありませんでした。

```bash
stat -c 'INODE=%i SIZE=%s MTIME=%y PATH=%n' /var/ossec/logs/alerts/2026/Nov/ossec-alerts-*.json*
```

JSON のログは日ごとに切り替わり、17〜20日の分が圧縮され、21日の分が今の `alerts.json` になっています。

### 1.2　20日の分の大きさ

```bash
gzip -l /var/ossec/logs/alerts/2026/Nov/ossec-alerts-*.json.gz
```

20日の分を展開したときの大きさは **6,433,808 バイト**で、保存した読み取り位置と同じでした。

```bash
gzip -t /var/ossec/logs/alerts/2026/Nov/ossec-alerts-20.json.gz
echo "GZIP_TEST_EXIT_CODE=$?"
```

圧縮ファイルは壊れていません（`GZIP_TEST_EXIT_CODE=0`）。展開しながら（ディスクには書かずに）、行の数と形を調べます。

```bash
python3 - <<'PY'
import gzip, json

path = "/var/ossec/logs/alerts/2026/Nov/ossec-alerts-20.json.gz"
total = 0
lines = 0
invalid = 0
last_byte = None

with gzip.open(path, "rb") as f:
    while True:
        chunk = f.readline()
        if not chunk:
            break
        total += len(chunk)
        lines += 1
        last_byte = chunk[-1:]
        try:
            json.loads(chunk)
        except Exception:
            invalid += 1

print("UNCOMPRESSED_BYTES:", total)
print("LINE_COUNT:", lines)
print("INVALID_JSON_LINES:", invalid)
print("ENDS_WITH_NEWLINE:", last_byte == b"\n")
print("SAVED_OFFSET_MATCH:", total == 6433808)
PY
```

| 項目 | 結果 |
|---|---|
| 展開した大きさ | 6,433,808 バイト（保存した位置と一致） |
| 行の数 | 10,293 |
| JSON として読めない行 | 0 |
| 最後の改行 | あり |

### 1.3　時刻とチェックサム

```bash
stat -c 'MTIME=%y CTIME=%z SIZE=%s PATH=%n' /var/lib/wazuh-collector/state.json /var/ossec/logs/alerts/2026/Nov/ossec-alerts-20.json.gz /var/ossec/logs/alerts/2026/Nov/ossec-alerts-20.json.sum
file /var/ossec/logs/alerts/2026/Nov/ossec-alerts-20.json.sum
```

状態ファイルの保存は 11月20日 23:54:26（UTC）、20日の分の圧縮は 11月21日 00:00:10（UTC）でした。保存したときは、20日の分が今のファイルでした。

Wazuh が作ったチェックサムのファイル（37バイト）を見ます。

```bash
cat /var/ossec/logs/alerts/2026/Nov/ossec-alerts-20.json.sum
```

圧縮する前の 20日の分の SHA-256 が記録されていました。

```text
7b07b435669a8c98892f4919295644c21bfdb35522f3747e21366f6ba0aafe79
```

展開しながら SHA-256 を計算し、記録と比べます。値は自分の環境の `.sum` の値に置き換えてください。

```bash
python3 - <<'PY'
import gzip, hashlib

path = "/var/ossec/logs/alerts/2026/Nov/ossec-alerts-20.json.gz"
expected = "7b07b435669a8c98892f4919295644c21bfdb35522f3747e21366f6ba0aafe79"

h = hashlib.sha256()
size = 0

with gzip.open(path, "rb") as f:
    while True:
        chunk = f.read(1024 * 1024)
        if not chunk:
            break
        h.update(chunk)
        size += len(chunk)

actual = h.hexdigest()
print("UNCOMPRESSED_BYTES:", size)
print("ACTUAL_SHA256:", actual)
print("EXPECTED_SHA256:", expected)
print("CHECKSUM_MATCH:", actual == expected)
PY
```

`CHECKSUM_MATCH: True` でした。

### 1.4　今のファイル

```bash
python3 - <<'PY'
import json
from pathlib import Path

p = Path("/var/ossec/logs/alerts/alerts.json")
size = 0
lines = 0
invalid = 0
last_byte = None

with p.open("rb") as f:
    while True:
        line = f.readline()
        if not line:
            break
        size += len(line)
        lines += 1
        last_byte = line[-1:]
        try:
            json.loads(line)
        except Exception:
            invalid += 1

print("CURRENT_INODE:", p.stat().st_ino)
print("CURRENT_BYTES:", size)
print("LINE_COUNT:", lines)
print("INVALID_JSON_LINES:", invalid)
print("ENDS_WITH_NEWLINE:", last_byte == b"\n")
PY
```

21日の分も、読めない行はありませんでした。境目の時刻を比べます。

```bash
python3 - <<'PY'
import gzip, json

archive = "/var/ossec/logs/alerts/2026/Nov/ossec-alerts-20.json.gz"
current = "/var/ossec/logs/alerts/alerts.json"

last = None
with gzip.open(archive, "rb") as f:
    for line in f:
        if line.strip():
            last = json.loads(line)

with open(current, "rb") as f:
    first = json.loads(f.readline())

print("ARCHIVE_LAST_TIMESTAMP:", last.get("timestamp"))
print("CURRENT_FIRST_TIMESTAMP:", first.get("timestamp"))
PY
```

| 項目 | 時刻（UTC） |
|---|---|
| 20日の分の最後のイベント | 11/20 23:54:26.205 |
| 状態ファイルの保存 | 11/20 23:54:26.714 |
| 21日の分の最初のイベント | 11/21 00:09:26.253 |

保存した読み取り位置は、20日の分の最後に当たります。したがって、**今の `alerts.json`（inode 5409517）を先頭（offset 0）から読めばよい**ことになります。ただし、この15分のあいだにアラートがなかったことまでは証明できません。

### 1.5　重複を防ぐ仕組み

21日の分の一部は、Collector がまだ動いていたときに取り込まれている可能性があります。先頭から読み直しても二重に登録されないかを確かめます。

```bash
PGPASSFILE=/etc/wazuh-collector/.pgpass psql "host=postgresql.neomedia.mydns.jp hostaddr=192.168.0.151 port=5432 dbname=security_workbench user=wazuh_collector sslmode=verify-full sslrootcert=/etc/ssl/certs/postgresql-server-ca.pem" -X -A -F '|' -c "SELECT i.relname AS index_name, ix.indisunique AS is_unique, pg_get_indexdef(i.oid) AS index_definition FROM pg_class t JOIN pg_namespace n ON n.oid=t.relnamespace JOIN pg_index ix ON ix.indrelid=t.oid JOIN pg_class i ON i.oid=ix.indexrelid WHERE n.nspname='incident' AND t.relname='alert_events' ORDER BY i.relname;"
```

構築時の結果（要点）は次のとおりで、`event_id` が主キー（一意）でした。

```text
alert_events_pkey
UNIQUE (event_id)
```

Collector の側の処理も確かめます。

```bash
grep -n -A45 -B15 'UniqueViolation\|def process_line' /usr/local/lib/wazuh-collector/collector.py
```

```bash
sed -n '555,610p' /usr/local/lib/wazuh-collector/collector.py
```

```bash
sed -n '600,665p' /usr/local/lib/wazuh-collector/collector.py
```

1. 1件ずつ別のトランザクションで INSERT する
2. `event_id` の重複（SQLSTATE `23505`）なら取り消して次へ進む
3. INSERT の成功・重複のどちらでも、そのあとで読み取り位置を保存する
4. DB や保存に失敗したら、行の頭に戻ってやり直す
5. ファイルが切り替わったら、新しい inode と offset 0 を先に保存してから切り替える

## 第2章　読み取り位置を書き換える

> **実行先：VM 220**

### 2.1　止める

```bash
systemctl stop wazuh-collector.service
```

```bash
systemctl is-active wazuh-collector.service
systemctl show wazuh-collector.service -p MainPID -p NRestarts -p ActiveState -p SubState
```

`inactive`、`MainPID=0` で、状態ファイルを書き換えるプロセスがないことを確かめます。

### 2.2　バックアップ

```bash
backup="/var/lib/wazuh-collector/state.json.pre-recovery-20261121"; test ! -e "$backup" && cp -a /var/lib/wazuh-collector/state.json "$backup" && sha256sum /var/lib/wazuh-collector/state.json "$backup" && cmp -s /var/lib/wazuh-collector/state.json "$backup" && echo "BACKUP_VERIFY=OK"
```

`BACKUP_VERIFY=OK` を確かめます。

### 2.3　書き換え

新しい読み取り位置は次のとおりです。

```text
{"inode": 5409517, "offset": 0}
```

今の状態ファイルが予想どおり（inode 5409383・offset 6433808）で、`alerts.json` の inode が 5409517 のときだけ書き換えます。違えば何もせずに止まります。書き換えは一時ファイルに書いてから置き換え、権限と持ち主は元のままにします。

```bash
python3 - <<'PY'
import json, os, stat, tempfile

state_path = "/var/lib/wazuh-collector/state.json"
backup_path = "/var/lib/wazuh-collector/state.json.pre-recovery-20261121"
alert_path = "/var/ossec/logs/alerts/alerts.json"

with open(state_path, encoding="utf-8") as f:
    old_state = json.load(f)
with open(backup_path, "rb") as f:
    backup_bytes = f.read()

if old_state != {"inode": 5409383, "offset": 6433808}:
    raise SystemExit("ABORT: state.json differs from expected old state")
if os.stat(alert_path).st_ino != 5409517:
    raise SystemExit("ABORT: alerts.json inode changed")
if not backup_bytes:
    raise SystemExit("ABORT: backup is empty")

st = os.stat(state_path)
directory = os.path.dirname(state_path)
fd, temp_path = tempfile.mkstemp(prefix=".state.json.recovery.", dir=directory)

try:
    with os.fdopen(fd, "w", encoding="utf-8") as f:
        json.dump({"inode": 5409517, "offset": 0}, f)
        f.write("\n")
        f.flush()
        os.fsync(f.fileno())

    os.chmod(temp_path, stat.S_IMODE(st.st_mode))
    os.chown(temp_path, st.st_uid, st.st_gid)
    os.replace(temp_path, state_path)

    dir_fd = os.open(directory, os.O_RDONLY | os.O_DIRECTORY)
    try:
        os.fsync(dir_fd)
    finally:
        os.close(dir_fd)
except Exception:
    if os.path.exists(temp_path):
        os.unlink(temp_path)
    raise

with open(state_path, encoding="utf-8") as f:
    result = json.load(f)

print("NEW_STATE:", json.dumps(result, sort_keys=True))
print("STATE_UPDATE:", "OK" if result == {"inode": 5409517, "offset": 0} else "FAILED")
print("BACKUP_PRESERVED:", os.path.exists(backup_path))
PY
```

### 2.4　動かす

```bash
systemctl start wazuh-collector.service
```

```bash
systemctl is-active wazuh-collector.service
systemctl show wazuh-collector.service -p MainPID -p NRestarts -p ActiveState -p SubState
```

構築時は `active`・`running`（PID 13542）でした。`NRestarts=874` は止める前までの回数の合計です。

```bash
journalctl -u wazuh-collector.service -n 60 --no-pager -o short-iso
```

```bash
journalctl -u wazuh-collector.service --since "2026-11-21 10:45:00" --no-pager -o short-iso | tail -n 40
```

動かしたあとのログに、次の2行がありました。

```text
INFO Resuming current alert file
INFO PostgreSQL connection established
```

### 2.5　読み進んでいるか

```bash
python3 - <<'PY'
import json, os

state_path = "/var/lib/wazuh-collector/state.json"
alert_path = "/var/ossec/logs/alerts/alerts.json"

with open(state_path, encoding="utf-8") as f:
    state = json.load(f)

st = os.stat(alert_path)
print("STATE_INODE:", state["inode"])
print("STATE_OFFSET:", state["offset"])
print("CURRENT_INODE:", st.st_ino)
print("CURRENT_SIZE:", st.st_size)
print("INODE_MATCH:", state["inode"] == st.st_ino)
print("OFFSET_WITHIN_FILE:", 0 <= state["offset"] <= st.st_size)
PY
```

読み取り位置（858,191）がファイルの大きさと同じになり、最後まで読んだことがわかりました。

```bash
systemctl is-active wazuh-collector.service
journalctl -u wazuh-collector.service --since "2026-11-21 10:45:00" --no-pager -o cat | grep -E 'ERROR|WARNING|Duplicate alert skipped|PostgreSQL connection|Resuming current alert'
```

動かしたあとに、エラーや警告はありませんでした。

## 第3章　PostgreSQLで確かめる

> **実行先：postgresql**（OS のユーザー `postgres`）

`wazuh_collector` は INSERT だけの権限なので、権限は足さず、PostgreSQL の管理者で読み取りだけの SQL を実行します。

```bash
psql -d security_workbench -X -P pager=off -c "
SELECT
    COUNT(*) AS events_last_30m,
    MIN(event_timestamp) AS first_event,
    MAX(event_timestamp) AS latest_event
FROM incident.alert_events
WHERE event_timestamp >= NOW() - INTERVAL '30 minutes';
"
```

直近30分のイベントは143件でした。取り込んだ時刻の列があるかを確かめます。

```bash
psql -d security_workbench -X -P pager=off -c "
SELECT column_name, data_type
FROM information_schema.columns
WHERE table_schema = 'incident'
  AND table_name = 'alert_events'
ORDER BY ordinal_position;
"
```

`ingested_at` がありました。Collector を動かした時刻（10:45:16 UTC）より後に取り込まれた件数を数えます。時刻は自分の環境のものに置き換えます。

```bash
psql -d security_workbench -X -P pager=off -c "
SELECT
    COUNT(*) AS ingested_after_restart,
    COUNT(DISTINCT event_id) AS unique_event_ids,
    MIN(ingested_at) AS first_ingested_at,
    MAX(ingested_at) AS latest_ingested_at
FROM incident.alert_events
WHERE ingested_at >= TIMESTAMPTZ '2026-11-21 10:45:16+00';
"
```

| 項目 | 結果 |
|---|---|
| 動かしたあとの登録 | 1,318件 |
| 異なる `event_id` | 1,318件（重複なし） |
| 最初の登録 | 10:45:16.110 UTC |
| 最後の登録 | 10:58:41.944 UTC |

```bash
psql -d security_workbench -X -P pager=off -c "
SELECT
    COUNT(*) AS ingested_last_5m,
    MAX(ingested_at) AS latest_ingested_at
FROM incident.alert_events
WHERE ingested_at >= NOW() - INTERVAL '5 minutes';
"
```

直近5分は1件でした。新しいアラートが少ないだけの可能性があるので、読み残しがないかを VM 220 で確かめます。

> **実行先：VM 220**

```bash
python3 - <<'PY'
import json, os

with open("/var/lib/wazuh-collector/state.json", encoding="utf-8") as f:
    state = json.load(f)

st = os.stat("/var/ossec/logs/alerts/alerts.json")
print("STATE_INODE:", state["inode"])
print("STATE_OFFSET:", state["offset"])
print("CURRENT_INODE:", st.st_ino)
print("CURRENT_SIZE:", st.st_size)
print("INODE_MATCH:", state["inode"] == st.st_ino)
print("OFFSET_AT_EOF:", state["offset"] == st.st_size)
print("UNPROCESSED_BYTES:", max(0, st.st_size - state["offset"]) if state["inode"] == st.st_ino else "ROTATION")
PY
```

`UNPROCESSED_BYTES: 0`（読み残しなし）でした。

```bash
systemctl show wazuh-collector.service -p ActiveState -p SubState -p MainPID -p NRestarts
```

## おわりに

第29部で、Collector を読み残しなしに動かし直しました。

| 項目 | 結果 |
|---|---|
| 前のファイル | 20日の分の圧縮ファイル。大きさ・行・チェックサムで確認 |
| 読み取り位置 | inode 5409517・offset 0 に書き換え（バックアップは `state.json.pre-recovery-20261121`） |
| PostgreSQL | 1,318件を登録、重複 0 |
| 読み残し | 0 バイト |

ローテーションの前後でイベントが欠けていないことまでは証明していません。また、試験用の隠しディレクトリは残ったままなので、次にファイルが切り替わったとき、同じ理由で止まるおそれがあります。次の部で、これを防ぎます。

# 第30部　Collectorが同じ理由で止まらないようにする
## はじめに

### 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第2巻の第30部です。第28部・第29部で、Collector は試験用の隠しディレクトリ（`.acl-inheritance-test.bkv8vd`）に入れずに止まっていたことを突き止め、読み取り位置を直して動かし直しました。ただし、このディレクトリは残っているため、次にファイルが切り替わったときにまた止まるおそれがあります。

ここでは、ディレクトリを消したり Collector の権限を広げたりするのではなく、**前のファイルを探すときに、名前が `.` で始まるディレクトリ（隠しディレクトリ）を探さない**ように、Collector のコードを2行だけ直します。

- 本物のアラートの置き場（`2026/Nov` など）は、これまでどおり探す
- ふつうのディレクトリに入れないときのエラーは、これまでどおり止まる（握りつぶさない）
- シンボリックリンクをたどらない作りは変えない

最後に、ログの切り替え（ローテーション）のときの処理と、状態ファイル・重複の扱いをコードで確かめます。

### 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 220**：security-core（root）
  - **postgresql**：LXC 109（192.168.0.151）。OS のユーザー `postgres`

## 第1章　隠しディレクトリの正体

> **実行先：VM 220**

```bash
find /var/ossec/logs/alerts/.acl-inheritance-test.bkv8vd -maxdepth 5 -printf '%y %M %u:%g %s bytes %TY-%Tm-%Td %TH:%TM:%TS %p\n'
```

2026年11月18日に作られ、すべて `root:root`、中は `2027/Jan/test.json`（0バイト）だけでした。第1巻 第6部で ACL の継承を試したときに作ったものです。作ったスクリプトが残っていないかを探します。

```bash
grep -R -n -F --exclude='*.pyc' --exclude='*.log' '.acl-inheritance-test' /root /usr/local /etc 2>/dev/null | head -n 40
```

0件でした。ACL を見ます。

```bash
getfacl -p /var/ossec/logs/alerts /var/ossec/logs/alerts/.acl-inheritance-test.bkv8vd /var/ossec/logs/alerts/.acl-inheritance-test.bkv8vd/2027 /var/ossec/logs/alerts/.acl-inheritance-test.bkv8vd/2027/Jan /var/ossec/logs/alerts/.acl-inheritance-test.bkv8vd/2027/Jan/test.json
```

いちばん上のディレクトリだけ、次の状態でした（要点）。

```text
user:wazuh-collector:r-x
mask::---
effective:---
```

ACL の項目はあるものの、マスクが `---` のため、実際には入れません。

## 第2章　探す処理を直す

### 2.1　今のコード

```bash
sed -n '300,365p' /usr/local/lib/wazuh-collector/collector.py
```

`find_inode_file()` は、次の部分で、隠しディレクトリも含めてすべてのディレクトリを探す対象に入れていました。

```text
if entry.is_dir(follow_symlinks=False):
    pending.append(Path(entry.path))
    continue
```

`alerts` の直下と、本物の置き場の形を確かめます。

```bash
find /var/ossec/logs/alerts -mindepth 1 -maxdepth 1 -type d -printf '%f\n'
```

```bash
find /var/ossec/logs/alerts/2026 -type d -printf '%P\n' | head -50
```

直下のディレクトリは `2026` と `.acl-inheritance-test.bkv8vd` の2つで、本物は `2026/Nov` でした。隠しディレクトリを除いても、本物は探せます。

```bash
stat -c '%A %U:%G %s bytes %y %n' /usr/local/lib/wazuh-collector/collector.py && python3 -m py_compile /usr/local/lib/wazuh-collector/collector.py
```

```bash
sed -n '365,455p' /usr/local/lib/wazuh-collector/collector.py
```

`open_initial_file()` は、前のファイルが見つからなければ起動を止めます。この安全策は変えません。変えるのは次の形です。

```text
if entry.is_dir(follow_symlinks=False):
    if entry.name.startswith("."):
        continue
    pending.append(Path(entry.path))
    continue
```

### 2.2　バックアップ

動いている Collector には触れずに、ファイルのバックアップを取ります。

```bash
cp -a /usr/local/lib/wazuh-collector/collector.py /usr/local/lib/wazuh-collector/collector.py.pre-hidden-dir-fix-20261121 && sha256sum /usr/local/lib/wazuh-collector/collector.py /usr/local/lib/wazuh-collector/collector.py.pre-hidden-dir-fix-20261121
```

2つの SHA-256 が同じであることを確かめます。

### 2.3　直す

直す場所がちょうど1か所あるときだけ書き換えます。

```bash
python3 - <<'PY'
from pathlib import Path

path = Path("/usr/local/lib/wazuh-collector/collector.py")
source = path.read_text()

old = '''                if entry.is_dir(follow_symlinks=False):
                    pending.append(Path(entry.path))
                    continue
'''

new = '''                if entry.is_dir(follow_symlinks=False):
                    if entry.name.startswith("."):
                        continue
                    pending.append(Path(entry.path))
                    continue
'''

count = source.count(old)
if count != 1:
    raise SystemExit(f"安全確認失敗: 対象コードが {count} 件。変更していません")

path.write_text(source.replace(old, new, 1))
print("修正完了: 隠しディレクトリを探索対象から除外")
PY
```

```bash
python3 -m py_compile /usr/local/lib/wazuh-collector/collector.py && diff -u /usr/local/lib/wazuh-collector/collector.py.pre-hidden-dir-fix-20261121 /usr/local/lib/wazuh-collector/collector.py
```

差分は `if entry.name.startswith("."):` と `continue` の2行だけでした。

### 2.4　Collectorのユーザーで試す

`find_inode_file()` だけを取り出し、Collector のユーザーで、存在しない inode を探させます。隠しディレクトリに入れなくても、`None`（見つからない）を返して正常に終われば成功です。DB には接続しません。

```bash
runuser -u wazuh-collector -- python3 - <<'PY'
import ast
import os
from pathlib import Path

source_path = "/usr/local/lib/wazuh-collector/collector.py"
source = Path(source_path).read_text()
tree = ast.parse(source)

function = next(
    node for node in tree.body
    if isinstance(node, ast.FunctionDef)
    and node.name == "find_inode_file"
)

namespace = {
    "os": os,
    "Path": Path,
    "ALERT_DIR": Path("/var/ossec/logs/alerts"),
}

exec(compile(ast.Module(body=[function], type_ignores=[]), source_path, "exec"), namespace)

result = namespace["find_inode_file"](9223372036854775807)

print("RESULT:", result)
print("TEST: PASS" if result is None else "TEST: UNEXPECTED MATCH")
PY
```

`TEST: PASS` でした。

## 第3章　反映する

### 3.1　再起動

```bash
systemctl show wazuh-collector.service -p MainPID -p NRestarts -p ActiveState -p SubState
```

今のプロセス（PID 13542）は直す前のコードで動いています。再起動して読み込ませます。再起動のあいだは少しだけ収集が止まりますが、状態ファイルの位置から続けます。

```bash
systemctl restart wazuh-collector.service
```

```bash
systemctl show wazuh-collector.service -p MainPID -p NRestarts -p ActiveState -p SubState
```

構築時は PID 14203、`NRestarts=0`、`active`・`running` でした。

```bash
journalctl -u wazuh-collector.service -n 30 --no-pager
```

```bash
journalctl -u wazuh-collector.service --since "2026-11-21 11:09:00" --no-pager
```

`Resuming current alert file` があり、隠しディレクトリの `PermissionError` は出ていませんでした。

### 3.2　PostgreSQLの接続のログがない

```bash
systemctl status wazuh-collector.service --no-pager -l
```

```bash
sed -n '500,570p' /usr/local/lib/wazuh-collector/collector.py
```

Collector は、**読んでいない行が来たときに初めて** PostgreSQL につなぎます。最後まで読み終えていて、新しいアラートが来ていなければ、接続のログは出ません。

```bash
python3 - <<'PY'
import json, os
state_path = "/var/lib/wazuh-collector/state.json"
alert_path = "/var/ossec/logs/alerts/alerts.json"

with open(state_path) as f:
    state = json.load(f)

st = os.stat(alert_path)

print("STATE_INODE:", state["inode"])
print("STATE_OFFSET:", state["offset"])
print("CURRENT_INODE:", st.st_ino)
print("CURRENT_SIZE:", st.st_size)
print("INODE_MATCH:", state["inode"] == st.st_ino)
print("OFFSET_AT_EOF:", state["offset"] == st.st_size)
print("UNPROCESSED_BYTES:", max(0, st.st_size - state["offset"]) if state["inode"] == st.st_ino else "inode mismatch")
PY
```

```bash
stat -c 'ALERT_FILE_SIZE=%s MODIFIED=%y INODE=%i' /var/ossec/logs/alerts/alerts.json && journalctl -u wazuh-collector.service --since "2026-11-21 11:09:11 UTC" --no-pager
```

読み残しは0で、`alerts.json` は再起動の前から更新されていませんでした。

### 3.3　接続の確認

Collector のユーザーで、Collector と同じ接続の設定（`DB_CONFIG`）を使い、`SELECT 1` だけを実行します。接続の情報は表示しません。

```bash
runuser -u wazuh-collector -- python3 - <<'PY'
import importlib.util
from pathlib import Path

path = Path("/usr/local/lib/wazuh-collector/collector.py")
spec = importlib.util.spec_from_file_location("collector_check", path)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

try:
    with module.psycopg.connect(**module.DB_CONFIG) as connection:
        with connection.cursor() as cursor:
            cursor.execute("SELECT 1")
            result = cursor.fetchone()[0]
    print("POSTGRESQL_READ_ONLY_TEST:", "PASS" if result == 1 else "FAIL")
except Exception as error:
    print("POSTGRESQL_READ_ONLY_TEST: FAIL")
    print("ERROR_TYPE:", type(error).__name__)
PY
```

`POSTGRESQL_READ_ONLY_TEST: PASS` でした。しばらくして、新しいアラートが来たあとのログを見ます。

```bash
journalctl -u wazuh-collector.service --since "2026-11-21 11:09:11 UTC" --no-pager | grep -E 'ERROR|WARNING|PostgreSQL connection established|Alert processing failed|Duplicate alert skipped'
```

```text
Nov 21 11:12:08
INFO PostgreSQL connection established
```

> **実行先：postgresql**（OS のユーザー `postgres`。すでに `postgres` で入っているので `sudo` は使いません）

```bash
psql -d security_workbench -c "SELECT COUNT(*) AS recent_events, COUNT(DISTINCT event_id) AS distinct_events, MAX(ingested_at) AS latest_ingested_at FROM incident.alert_events WHERE ingested_at >= TIMESTAMPTZ '2026-11-21 11:09:11+00';"
```

再起動のあとに3件（異なる `event_id` も3件）が保存されていました。

## 第4章　ローテーションの処理の確認

> **実行先：VM 220**

```bash
sed -n '550,735p' /usr/local/lib/wazuh-collector/collector.py
```

| 状況 | Collector の動き |
|---|---|
| ふつうの行 | PostgreSQL に保存してから位置を保存する |
| PostgreSQL につながらない・保存に失敗 | 行の頭に戻ってやり直す |
| ファイルの最後が途中の行 | 切り替わるのを待つ |
| 途中の行のまま切り替わった | その行を捨てて、新しい inode に切り替える |
| 最後まで読んで切り替わった | 新しい inode に切り替える |
| 位置の保存に失敗 | 新しいファイルに切り替えずにやり直す |

```bash
grep -n -A75 -B10 '^def save_state\|^def load_state\|^def read_alert_line' /usr/local/lib/wazuh-collector/collector.py
```

`save_state()` は、同じディレクトリの一時ファイルに `0600` で書き、`flush()` と `fsync()` をしてから `os.replace()` で置き換え、ディレクトリも `fsync()` します。処理の順番は次のとおりです。

```text
PostgreSQL INSERT
       ↓
トランザクション確定
       ↓
save_state(inode, offset)
```

```bash
grep -n -A45 -B15 'INSERT_SQL\|event_id' /usr/local/lib/wazuh-collector/collector.py | head -120
```

`event_id` は Wazuh のアラートの `alert["id"]` で、重複（SQLSTATE `23505`）だけを「すでにある」として扱います。INSERT を確定してから位置を進めるので、保存と位置の保存のあいだで止まって同じ行を読み直しても、二重には登録されません。

## おわりに

第30部で、Collector が隠しディレクトリで止まらないようにしました。

| 項目 | 結果 |
|---|---|
| 直したところ | `find_inode_file()` で、名前が `.` で始まるディレクトリを探さない（2行） |
| バックアップ | `collector.py.pre-hidden-dir-fix-20261121` |
| 試験 | Collector のユーザーで `TEST: PASS` |
| 反映 | 再起動して `NRestarts=0`、PostgreSQL への保存も確認 |
| 隠しディレクトリ | 消していない（残っていても Collector は止まらない） |

このあと、Wazuh のログの切り替え（ローテーション）の方式を確かめます。その続きは第31部で扱います。

# 第31部　ログの切り替えでCollectorが読めなくなる原因と対策
## はじめに

### 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第2巻の第31部です。第2巻の第30部の最後で、Collector の読み取りの処理を確かめたあと、Wazuh のアラートのログがどう切り替わるか（ローテーション）を調べ始めました。ここではその続きとして、次のことを行います。

1. Wazuh のアラートのログが、いつ・どのように切り替わるかを読み取りだけで調べる
2. 11月21日の切り替えのあと、Collector が新しいファイルを開けず `PermissionError` を出し続けていた原因を突き止める
3. 日付ごとのディレクトリ（`2026`、`2026/Nov`）に **Default ACL**（新しく作られるファイル・ディレクトリに引き継がれる ACL）を足す
4. 一時ファイルで、ACL が引き継がれることを試し、実際の切り替えの前の状態を記録する

わかった原因は次のとおりです。

- アラートのファイルは `alerts/2026/Nov/ossec-alerts-21.json` のように日付ごとに作られ、`alerts.json` はそのファイルへのハードリンク（同じ inode）になっている
- `/var/ossec/logs/alerts` には Default ACL があるが、その下の `2026` と `2026/Nov` には Default ACL がなかった
- そのため、日付が変わって新しいファイルが作られると、Collector のユーザー（`wazuh-collector`）に読み取りの権限が付かなかった

### 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 220**：security-core（root）
  - **postgresql**：LXC 109（192.168.0.151）。OS のユーザー `postgres`
- 時刻は、とくに断りがなければ UTC です（日本時間はその9時間後）。

## 第1章　ログの切り替えの方式を調べる

### 1.1　logrotate の設定

> **実行先：VM 220**

OS の logrotate に、Wazuh のアラートのログの設定があるかを探します。

```bash
grep -R -n -E 'alerts\.json|/var/ossec/logs/alerts|copytruncate|rotate|compress' /etc/logrotate.conf /etc/logrotate.d /var/ossec/etc 2>/dev/null | head -160
```

`/etc/logrotate.d` に `alerts.json` を対象にした設定はなく、`copytruncate`（ファイルを切り詰める方式）の設定もありませんでした。アラートのログは、OS の logrotate ではなく Wazuh 自身が切り替えています。

### 1.2　アラートのファイルの一覧

```bash
find /var/ossec/logs/alerts -maxdepth 2 -type f -printf '%i %s %TY-%Tm-%Td %TH:%TM:%TS %p\n' | sort -k3,4
```

`alerts` の直下には `alerts.log`（inode 5409380）と `alerts.json`（inode 5409517）だけがありました。サブディレクトリまで含めて見ます。

```bash
find /var/ossec/logs/alerts -type f -printf '%i %s %TY-%Tm-%Td %TH:%TM:%TS %p\n' | sort -k3,4
```

次のことがわかりました。

- 17日〜20日のログは `2026/Nov/ossec-alerts-17.json.gz` のように圧縮されている（`.sum` も付く）
- `alerts.json` と `2026/Nov/ossec-alerts-21.json` は同じ inode（5409517）で、ハードリンクになっている

切り替わった古いログは、ふつうの `.json` としては残りません。

### 1.3　古い inode が見つからないときの Collector の動き

```bash
sed -n '350,460p' /usr/local/lib/wazuh-collector/collector.py
```

`open_initial_file()` は、保存してある inode が今のファイルと違うとき、圧縮されていない `.json` から古い inode を探し、見つかればその位置から読み直します。見つからなければ例外を出して止まり、**今のファイルの最後へ黙って飛ばすことはしません**。データを飛ばさない安全側の作りです。

### 1.4　Wazuh の切り替えの設定

```bash
sed -n '270,300p' /var/ossec/etc/internal_options.conf
```

| 設定 | 値 | 意味 |
|---|---|---|
| `monitord.day_wait` | 10 | 切り替え・圧縮・署名の前に10秒待つ |
| `monitord.compress` | 1 | 圧縮する |
| `monitord.sign` | 1 | 署名する |
| `monitord.rotate_log` | 1 | ふつうのログと JSON のログを毎日切り替える |

ログに残っている切り替えの記録を見ます。

```bash
grep -Ei 'rotat|compress|alerts\.json|alerts.*json' /var/ossec/logs/ossec.log | tail -80
```

```text
2026/11/21 00:00:10 wazuh-monitord: INFO: Starting new log after rotation.
```

11月21日の 00:00:10 に切り替わっていました。

## 第2章　切り替えのあとに読めなくなった原因

### 2.1　切り替えの前後の Collector のログ

```bash
journalctl -u wazuh-collector.service --since "2026-11-20 23:55:00" --until "2026-11-21 00:15:00" --no-pager -o short-iso
```

00:14:24 から 00:14:59 まで、毎秒次のエラーが出ていました。

```text
ERROR Failed to open current alert file: PermissionError
```

切り替えで新しく作られたファイルを、Collector が開けなかったということです。

### 2.2　ACL を確かめる

```bash
getfacl -p /var/ossec/logs/alerts /var/ossec/logs/alerts/alerts.json /var/ossec/logs/alerts/2026/Nov/ossec-alerts-21.json
```

`/var/ossec/logs/alerts` には Default ACL（`default:user:wazuh-collector:r-x` など）があり、今のファイル（`alerts.json` と `ossec-alerts-21.json`）には `user:wazuh-collector:r--` が付いていました（第29部で付けたものです）。ただし、日付ごとのファイルが作られるのは `2026/Nov` の中です。

```bash
getfacl -p /var/ossec/logs/alerts/2026 /var/ossec/logs/alerts/2026/Nov
```

`2026` と `2026/Nov` には、ふつうの ACL（`user:wazuh-collector:r-x`）はありましたが、**Default ACL がありませんでした**。このため、`2026/Nov` の中に新しく作られるファイルには、Collector の読み取りの権限が引き継がれません。

### 2.3　ファイルを作っているプロセス

```bash
ps -eo pid,ppid,user,group,comm,args | grep -E '[w]azuh-monitord|[w]azuh-analysisd'
```

`wazuh-analysisd`（PID 1701）と `wazuh-monitord`（PID 1873）は、どちらも `wazuh` のユーザーで動いていました。どちらがファイルを開いているかを見ます。

```bash
for p in 1701 1873; do echo "===== PID $p ====="; ls -l /proc/$p/fd 2>/dev/null | grep -E 'alerts(\.json|/)|ossec-alerts'; done
```

`wazuh-analysisd` が `ossec-alerts-21.json` と `ossec-alerts-21.log` を書き込み用に開いていました。JSON のアラートのファイルを作っているのは `wazuh-analysisd` です。そのプロセスの umask を見ます。

```bash
grep -E '^(Umask|Uid|Gid):' /proc/1701/status
```

```text
Umask:  0027
Uid:    110     110     110     110
Gid:    110     110     110     110
```

```bash
stat -c '%n | mode=%a (%A) | owner=%U:%G | inode=%i' /var/ossec/logs/alerts/2026/Nov/ossec-alerts-21.json /var/ossec/logs/alerts/alerts.json
```

ファイルは `0640`（`-rw-r-----`）、所有者は `wazuh:wazuh` でした。umask だけでは `wazuh-collector` に読み取りの権限は付きません。

## 第3章　Default ACL を足す

`2026` と `2026/Nov` に、次の Default ACL を足します。ふつうの ACL は変えず、新しく作られるものへの引き継ぎだけを足します。Wazuh の再起動も要りません。

| 対象 | 引き継ぐ権限 |
|---|---|
| 所有者 | `rwx` |
| `wazuh-collector` | `r-x`（読み取りと通過だけ。書き込みはなし） |
| グループ | `r-x` |
| その他 | なし |

ファイルは `0640` で作られるため、マスクによって `wazuh-collector` の実際の権限は `r--` になります。

> **実行先：VM 220**

```bash
setfacl -m d:u::rwx,d:u:wazuh-collector:r-x,d:g::r-x,d:m::r-x,d:o::--- /var/ossec/logs/alerts/2026 /var/ossec/logs/alerts/2026/Nov
```

何も表示されずに終わります。確かめます。

```bash
getfacl -p /var/ossec/logs/alerts/2026 /var/ossec/logs/alerts/2026/Nov
```

2つのディレクトリとも、ふつうの ACL はそのままで、次の Default ACL が付きました。

```text
default:user::rwx
default:user:wazuh-collector:r-x
default:group::r-x
default:mask::r-x
default:other::---
```

Collector が動いていて、今のファイルを読めることを確かめます。

```bash
systemctl is-active wazuh-collector.service; runuser -u wazuh-collector -- test -r /var/ossec/logs/alerts/alerts.json; echo "ALERT_READABLE=$?"
```

`active` と `ALERT_READABLE=0` が表示されました。

## 第4章　切り替えの前の状態を記録する

### 4.1　時刻とファイル

```bash
echo '===== SYSTEM TIME ====='; date --iso-8601=seconds; timedatectl show -p Timezone -p NTPSynchronized; echo '===== ALERT FILES ====='; stat -c '%n | inode=%i | size=%s | mtime=%y | mode=%a' /var/ossec/logs/alerts/alerts.json /var/ossec/logs/alerts/2026/Nov/ossec-alerts-21.json; echo '===== ROTATION SETTINGS ====='; grep -E '^monitord\.(day_wait|compress|rotate_log|size_rotate|daily_rotations|keep_log_days)=' /var/ossec/etc/internal_options.conf
```

時刻は UTC で NTP と同期しており、`alerts.json` と日付のファイルは同じ inode（5409517）、883,525 バイトでした。

### 4.2　Collector の読み取り位置

状態ファイルのうち、inode と位置（offset）だけを表示し、今のファイルと比べます。

```bash
python3 - <<'PY'
import json, os
state_path = "/var/lib/wazuh-collector/state.json"
alert_path = "/var/ossec/logs/alerts/alerts.json"
with open(state_path) as f:
    state = json.load(f)
st = os.stat(alert_path)
print("STATE_INODE:", state.get("inode"))
print("STATE_OFFSET:", state.get("offset"))
print("CURRENT_INODE:", st.st_ino)
print("CURRENT_SIZE:", st.st_size)
print("INODE_MATCH:", state.get("inode") == st.st_ino)
print("OFFSET_AT_EOF:", state.get("offset") == st.st_size)
print("UNPROCESSED_BYTES:", max(0, st.st_size - state.get("offset", 0)) if state.get("inode") == st.st_ino else "inode mismatch")
PY
```

```text
STATE_INODE: 5409517
STATE_OFFSET: 883525
CURRENT_INODE: 5409517
CURRENT_SIZE: 883525
INODE_MATCH: True
OFFSET_AT_EOF: True
UNPROCESSED_BYTES: 0
```

Collector はファイルの最後まで読み終えていました。

### 4.3　サービスと保存の状態

```bash
journalctl -u wazuh-collector.service --since "2026-11-21 12:45:00 UTC" --no-pager | grep -Ei 'starting|connected|insert|duplicate|error|exception|rotation|warning' | tail -60
```

該当するログはありませんでした（新しいアラートを保存するだけではログを出さない作りのため、異常ではありません）。

```bash
systemctl show wazuh-collector.service -p ActiveState -p SubState -p MainPID -p NRestarts -p ExecMainStatus
```

`ActiveState=active`、`SubState=running`、`NRestarts=0`、`ExecMainStatus=0` でした。

> **実行先：postgresql**（OS のユーザー `postgres`。すでに `postgres` で入っているので `sudo` は使いません）

```bash
psql -d security_workbench -c "SELECT COUNT(*) AS events_last_15m, COUNT(DISTINCT event_id) AS distinct_event_ids, MAX(ingested_at) AS latest_ingested_at FROM incident.alert_events WHERE ingested_at >= NOW() - INTERVAL '15 minutes';"
```

直近15分に4件（異なる `event_id` も4件）が保存されていました。

## 第5章　ACL が引き継がれることを試す

### 5.1　新しいファイル

本物のログのファイルと同じ `0640` の一時ファイルを `wazuh` のユーザーで作り、Collector のユーザーで読めるかを試します。試したら消します。

> **注意**：このあとのコマンドは、`exit` や `set -e` を使わない形にしています。シェルを終わらせるコマンドを使うと、コンソールが閉じてしまうことがあります。また、`mktemp` は `0600` でファイルを作るため、そのままではマスクが `---` になって読めません。必ず `chmod 640` をしてから試します。

> **実行先：VM 220**

```bash
f=$(runuser -u wazuh -- mktemp /var/ossec/logs/alerts/2026/Nov/.acl-inherit-test.XXXXXX)
echo "TEST_FILE=$f"
chmod 640 "$f"
echo "===== ACL ====="
getfacl -p "$f"
echo "===== READ TEST ====="
runuser -u wazuh-collector -- test -r "$f"
echo "COLLECTOR_READ_TEST_EXIT=$?"
rm -f "$f"
echo "TEST_FILE_REMOVED"
```

```text
user:wazuh-collector:r-x        #effective:r--
group::r-x                      #effective:r--
mask::r--
other::---

===== READ TEST =====
COLLECTOR_READ_TEST_EXIT=0
TEST_FILE_REMOVED
```

ACL が引き継がれ、実際の権限は `r--` で、Collector のユーザーで読めました。

### 5.2　新しい月のディレクトリ

12月になると `2026/Dec` が作られます。`2026` の中に一時ディレクトリを作り、その中のファイルまで引き継がれるかを試します。

```bash
d=$(runuser -u wazuh -- mktemp -d /var/ossec/logs/alerts/2026/.acl-month-test.XXXXXX)
echo "TEST_DIR=$d"
chmod 750 "$d"
echo "===== NEW DIRECTORY ACL ====="
getfacl -p "$d"
runuser -u wazuh -- sh -c 'umask 0027; : > "$1/test.json"' sh "$d"
echo "===== NEW FILE ACL ====="
getfacl -p "$d/test.json"
runuser -u wazuh-collector -- test -r "$d/test.json"
echo "COLLECTOR_READ_TEST_EXIT=$?"
rm -f "$d/test.json"
rmdir "$d"
echo "TEST_DIRECTORY_REMOVED"
```

`COLLECTOR_READ_TEST_EXIT=0` と `TEST_DIRECTORY_REMOVED` が表示されました。新しい月のディレクトリの中のファイルも、Collector のユーザーで読めます。

## 第6章　切り替えを待つ前の確認

### 6.1　Wazuh の記録とプロセス

```bash
grep -E 'wazuh-monitord:|wazuh-analysisd:' /var/ossec/logs/ossec.log | grep -Ei 'rotation|rotate|compress|archive|new log|error|warn' | tail -40
```

切り替えの記録は 11月21日 00:00:10 の1件だけでした。

```bash
for p in 1701 1873; do
  echo "===== PID $p ====="
  ps -p "$p" -o pid,user,group,comm
  ls -l "/proc/$p/fd" 2>/dev/null | grep -E 'alerts.*json|ossec-alerts.*json'
done
```

JSON のファイルを開いているのは、引き続き `wazuh-analysisd`（PID 1701）だけでした。今のファイルの ACL を、切り替えのあとと比べるために記録します。

```bash
getfacl -p /var/ossec/logs/alerts/2026/Nov/ossec-alerts-21.json
```

```text
user::rw-
user:wazuh-collector:r--
group::r--
mask::r--
other::---
```

### 6.2　Wazuh のバージョンと設定

```bash
echo "===== WAZUH VERSION ====="
 /var/ossec/bin/wazuh-analysisd -V 2>&1 | head -20
echo "===== PROCESS DETAILS ====="
ps -p 1701 -o pid,ppid,user,group,lstart,args
echo "===== EXECUTABLE ====="
readlink -f /proc/1701/exe
```

Wazuh は v4.14.10 で、`wazuh-analysisd` は 2026年11月21日 09:17:10 に起動していました。

```bash
grep -n -A8 -B4 -E 'jsonout_output|alerts_log|log_alert_level' /var/ossec/etc/ossec.conf
```

| 設定 | 値 |
|---|---|
| `jsonout_output` | `yes`（JSON のアラートを出す） |
| `alerts_log` | `yes` |
| `logall`・`logall_json` | `no`（すべてのイベントを保存することはしない） |
| `log_alert_level` | 3（レベル3以上を記録） |

```bash
getfacl -p /var/ossec/logs/alerts
```

`alerts` にも Default ACL があります。これで `alerts` → `2026` → `Nov` のすべてに Default ACL がそろい、将来の年・月のディレクトリにも引き継がれます。

### 6.3　切り替えの直前の基準

```bash
python3 - <<'PY'
import json, os
p = "/var/ossec/logs/alerts/alerts.json"
s = "/var/lib/wazuh-collector/state.json"
st = os.stat(p)
with open(s) as f:
    state = json.load(f)
print("CURRENT_INODE:", st.st_ino)
print("CURRENT_SIZE:", st.st_size)
print("STATE_INODE:", state.get("inode"))
print("STATE_OFFSET:", state.get("offset"))
print("INODE_MATCH:", state.get("inode") == st.st_ino)
print("OFFSET_AT_EOF:", state.get("offset") == st.st_size)
print("UNPROCESSED_BYTES:", st.st_size - state.get("offset", 0) if state.get("inode") == st.st_ino else "inode mismatch")
PY
```

inode 5409517、サイズと位置はどちらも 9,471,550 バイトで、読み残しは 0 でした。

```bash
find /var/ossec/logs/alerts/2026/Nov -maxdepth 1 -type f -printf '%TY-%Tm-%Td %TH:%TM:%TS | inode=%i | size=%s | %f\n' | sort
```

`ossec-alerts-22.json` はまだ作られていませんでした。これまでの切り替えはいずれも 00:00:10 前後のため、次は 11月22日 00:00:10（日本時間 09:00:10）ごろと見込みます。切り替えのあと（日本時間 09:05 以降）に、次のコマンドで確かめます。

```bash
echo "===== DAILY JSON FILES ====="
find /var/ossec/logs/alerts/2026/Nov -maxdepth 1 -type f -name 'ossec-alerts-*.json*' -printf '%TY-%Tm-%Td %TH:%TM:%TS | inode=%i | size=%s | %f\n' | sort
echo "===== CURRENT ALERT FILE ====="
stat -c '%n | inode=%i | size=%s | mode=%a' /var/ossec/logs/alerts/alerts.json
```

手で切り替えを起こしたり、Wazuh を再起動したりはせず、ふだんの切り替えを待ちます。

## おわりに

第31部で、ログの切り替えのあとに Collector が新しいファイルを読めなくなる原因を突き止め、対策しました。

| 項目 | 結果 |
|---|---|
| 切り替えの方式 | Wazuh（`wazuh-monitord`）が毎日 00:00:10 ごろに切り替え、古いログは `.json.gz` に圧縮 |
| `alerts.json` | 日付ごとのファイル（`2026/Nov/ossec-alerts-DD.json`）へのハードリンク |
| 止まった原因 | `2026`・`2026/Nov` に Default ACL がなく、新しいファイルに Collector の読み取りの権限が付かなかった |
| 対策 | `2026`・`2026/Nov` に Default ACL を足した（Collector は `r-x`、書き込みなし） |
| 試験 | 新しいファイル・新しい月のディレクトリとも、Collector のユーザーで読めた |
| 切り替えの前 | 読み残し 0、`NRestarts=0`、PostgreSQL への保存も続いている |

次の第32部では、実際の切り替えのあとに Collector が新しいファイルを読めたことを確かめ、過去に保存されなかったイベントを復旧します。

# 第32部　実際の切り替えの確認と欠けたイベントの復旧
## はじめに

### 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第2巻の第32部です。第31部で、日付ごとのディレクトリに Default ACL を足し、ログが切り替わっても Collector が新しいファイルを読めるようにしました。ここでは次のことを行います。

1. 11月22日の実際の切り替えのあと、新しいファイルに ACL が引き継がれ、Collector が読み続けていることを確かめる
2. 圧縮済みのアーカイブ（`.json.gz`）と PostgreSQL の件数を日ごとに照らし合わせ、保存されなかったイベントを探す
3. 見つかった 1,898 件を、Collector と同じ検査・同じ INSERT 文で、ロールバックする試し（ドライラン）をしてから復旧する

欠けていた原因は、11月18日 11:00:48 に Collector を初めて起動したとき、`alerts.json` の**最後から**読み始めたことでした（初回の起動は最後から読む作りです）。それより前の 17日分 520 件と 18日分 1,378 件が、PostgreSQL に入っていませんでした。

### 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 220**：security-core（root）
  - **postgresql**：LXC 109（192.168.0.151）
- 時刻は、とくに断りがなければ UTC です（日本時間はその9時間後）。

## 第1章　実際の切り替えを確かめる

### 1.1　新しいファイル

日本時間 09:05 以降に、第31部の最後のコマンドを実行します。

> **実行先：VM 220**

```bash
echo "===== DAILY JSON FILES ====="
find /var/ossec/logs/alerts/2026/Nov -maxdepth 1 -type f -name 'ossec-alerts-*.json*' -printf '%TY-%Tm-%Td %TH:%TM:%TS | inode=%i | size=%s | %f\n' | sort
echo "===== CURRENT ALERT FILE ====="
stat -c '%n | inode=%i | size=%s | mode=%a' /var/ossec/logs/alerts/alerts.json
```

- `ossec-alerts-21.json.gz` が 00:00:11 に作られていた
- 新しい `ossec-alerts-22.json`（inode 5409424）ができ、`alerts.json` も同じ inode を指していた
- 新しいファイルのモードは `640`

### 1.2　ACL と読み取り

```bash
echo "===== NEW FILE ACL ====="
getfacl -p /var/ossec/logs/alerts/2026/Nov/ossec-alerts-22.json
echo "===== COLLECTOR READ TEST ====="
runuser -u wazuh-collector -- test -r /var/ossec/logs/alerts/2026/Nov/ossec-alerts-22.json
echo "COLLECTOR_READ_TEST_EXIT=$?"
echo "===== CURRENT ALERT LINK ====="
stat -c '%n | inode=%i | size=%s | mode=%a' /var/ossec/logs/alerts/alerts.json
```

新しいファイルに `user:wazuh-collector:r-x`（実際の権限は `r--`）が引き継がれ、`COLLECTOR_READ_TEST_EXIT=0` でした。

### 1.3　Collector の読み取り位置

状態ファイルのうち、inode と位置だけを表示します。

```bash
echo "===== COLLECTOR SERVICE ====="
systemctl show wazuh-collector.service -p MainPID -p NRestarts -p ActiveState -p SubState

echo "===== COLLECTOR STATE ====="
python3 -c 'import json; p="/var/lib/wazuh-collector/state.json"; s=json.load(open(p)); print("STATE_INODE:",s.get("inode")); print("STATE_OFFSET:",s.get("offset"))'

echo "===== CURRENT FILE ====="
stat -c 'CURRENT_INODE=%i CURRENT_SIZE=%s' /var/ossec/logs/alerts/alerts.json
```

```text
NRestarts=0
ActiveState=active
SubState=running
===== COLLECTOR STATE =====
STATE_INODE: 5409424
STATE_OFFSET: 335703
===== CURRENT FILE =====
CURRENT_INODE=5409424 CURRENT_SIZE=335703
```

Collector は再起動せずに新しい inode へ切り替わり、ファイルの最後まで読んでいました。

### 1.4　PostgreSQL への保存

> **実行先：postgresql**（OS のユーザー `postgres`）

```bash
psql -d security_workbench -c "
SELECT
    COUNT(*) AS events_after_rotation,
    COUNT(DISTINCT event_id) AS distinct_event_ids,
    MIN(ingested_at) AS first_ingested_at,
    MAX(ingested_at) AS latest_ingested_at
FROM incident.alert_events
WHERE ingested_at >= TIMESTAMPTZ '2026-11-22 00:08:18+00';
"
```

新しいファイルができてから 88 件（異なる `event_id` も 88 件）が保存されていました。**11月22日の切り替えは、正しく処理されました。**

## 第2章　切り替えのときの途中の行

### 2.1　途中の行の扱い

> **実行先：VM 220**

```bash
echo "===== ROTATION AND INCOMPLETE-LINE HANDLING ====="
grep -n -A100 -B25 -E 'def read_alert_line|Incomplete alert line discarded at rotation|read_alert_line\(' /usr/local/lib/wazuh-collector/collector.py
```

行の途中（改行が来ていない状態）でファイルが切り替わると、Collector はその行を捨てて警告を出し、新しいファイルの先頭へ移ります。ただし、Wazuh が1行をまとめて書き込んでいれば、ふつうはこの処理には入りません。

```bash
echo "===== COLLECTOR READ SETTINGS ====="
grep -n -E '^(MAX_ALERT_LINE_BYTES|READ_CHUNK_BYTES|POLL_INTERVAL|ALERT_FILE|STATE_FILE)[[:space:]]*=' /usr/local/lib/wazuh-collector/collector.py
echo "===== WRITE / ROTATION SETTINGS ====="
grep -n -E 'analysisd\.min_rotate_interval|monitord\.(day_wait|size_rotate|rotate_log|compress|keep_log_days)' /var/ossec/etc/internal_options.conf
```

Collector は1秒ごとに読み、1行は最大 1MiB です。Wazuh は切り替えの前に10秒待ちます（`day_wait=10`）。

### 2.2　アーカイブに途中の行があるか

圧縮済みのアーカイブの全行を、JSON として読めるか・最後に改行があるかで調べます。

```bash
python3 - <<'PY'
import gzip
import json
from pathlib import Path

base = Path("/var/ossec/logs/alerts/2026/Nov")

for path in sorted(base.glob("ossec-alerts-*.json.gz")):
    lines = 0
    invalid = 0
    unterminated = False

    with gzip.open(path, "rb") as f:
        for line in f:
            lines += 1
            if not line.endswith(b"\n"):
                unterminated = True
            try:
                json.loads(line)
            except (json.JSONDecodeError, UnicodeDecodeError):
                invalid += 1

    print(
        f"{path.name}: lines={lines}, "
        f"invalid_json={invalid}, "
        f"unterminated_last_line={unterminated}"
    )
PY
```

5ファイル・47,137 行のすべてが JSON として読め、改行のない最後の行もありませんでした。アーカイブに途中の行は残っていません。

## 第3章　保存されなかったイベントを探す

### 3.1　アーカイブの日時の範囲

```bash
python3 - <<'PY'
import gzip
import json
from pathlib import Path

base = Path("/var/ossec/logs/alerts/2026/Nov")

for path in sorted(base.glob("ossec-alerts-*.json.gz")):
    count = 0
    first = None
    last = None
    missing_timestamp = 0

    with gzip.open(path, "rt", encoding="utf-8") as f:
        for line in f:
            try:
                obj = json.loads(line)
            except json.JSONDecodeError:
                continue

            ts = obj.get("timestamp")
            if not isinstance(ts, str):
                missing_timestamp += 1
                continue

            count += 1
            if first is None:
                first = ts
            last = ts

    print(
        f"{path.name}: events={count}, "
        f"first={first}, last={last}, "
        f"missing_timestamp={missing_timestamp}"
    )
PY
```

| ファイル | 件数 | 最初 | 最後 |
|---|---:|---|---|
| `ossec-alerts-17.json.gz` | 520 | 11-17 20:14:42 | 11-17 23:54:53 |
| `ossec-alerts-18.json.gz` | 2,144 | 11-18 00:00:31 | 11-18 23:53:10 |
| `ossec-alerts-21.json.gz` | 25,141 | 11-21 00:09:26 | 11-22 00:00:00 |

（19日・20日分も同じように表示されます。）

### 3.2　PostgreSQL の日ごとの件数

> **実行先：postgresql**（`psql` で入り、データベース `security_workbench` に切り替えます）

```sql
\c security_workbench
```

> **注意**：`psql` を引数なしで起動すると、データベース `postgres` につながります。そのままでは `incident.alert_events` が見つかりません。

```sql
SELECT
    (event_timestamp AT TIME ZONE 'UTC')::date AS utc_date,
    COUNT(*) AS db_events,
    COUNT(DISTINCT event_id) AS distinct_event_ids,
    MIN(event_timestamp) AS first_event,
    MAX(event_timestamp) AS last_event
FROM incident.alert_events
WHERE event_timestamp >= TIMESTAMPTZ '2026-11-17 00:00:00+00'
  AND event_timestamp <  TIMESTAMPTZ '2026-11-23 00:00:00+00'
GROUP BY 1
ORDER BY 1;
```

19日・20日・21日は、アーカイブとほぼ同じ件数でした。ところが、**18日はアーカイブの 2,144 件に対して PostgreSQL は 766 件**で、最初のイベントは 11:00:59 でした。17日分は1件もありませんでした。

```sql
SELECT
    COUNT(*) AS db_events_before_1100_utc,
    MIN(event_timestamp) AS first_event,
    MAX(event_timestamp) AS last_event,
    MIN(ingested_at) AS first_ingested_at,
    MAX(ingested_at) AS last_ingested_at
FROM incident.alert_events
WHERE event_timestamp >= TIMESTAMPTZ '2026-11-18 00:00:00+00'
  AND event_timestamp <  TIMESTAMPTZ '2026-11-18 11:00:00+00';
```

18日 11:00 より前のイベントは、PostgreSQL に 0 件でした。

### 3.3　原因

> **実行先：VM 220**

```bash
journalctl -u wazuh-collector.service \
  --since "2026-11-18 00:00:00 UTC" \
  --until "2026-11-18 12:00:00 UTC" \
  --no-pager -o short-iso |
grep -Ei 'starting|established|failed|error|warning|rotation|resume|stopped|exit|restart|permission|alert'
```

```text
2026-11-18 11:00:48,467 INFO Initial start at current end of alerts.json
2026-11-18 11:00:48,491 INFO PostgreSQL connection established
```

Collector は 11月18日 11:00:48 に初めて起動し、`alerts.json` の**最後から**読み始めていました。それより前のイベントは読まれていません。ACL や切り替えの問題とは別の、初回の起動の作りによるものです。18日分を、起動の前と後に分けて数えます。

```bash
python3 - <<'PY'
import gzip
import json
from pathlib import Path
from datetime import datetime, timezone

path = Path("/var/ossec/logs/alerts/2026/Nov/ossec-alerts-18.json.gz")
cutoff = datetime(2026, 11, 18, 11, 0, 48, tzinfo=timezone.utc)

before = 0
after = 0
invalid = 0

with gzip.open(path, "rt", encoding="utf-8") as f:
    for line in f:
        try:
            obj = json.loads(line)
            ts = datetime.fromisoformat(obj["timestamp"].replace("Z", "+00:00"))
            if ts < cutoff:
                before += 1
            else:
                after += 1
        except (ValueError, KeyError, TypeError, json.JSONDecodeError):
            invalid += 1

print("BEFORE_COLLECTOR_START:", before)
print("AT_OR_AFTER_COLLECTOR_START:", after)
print("INVALID_RECORDS:", invalid)
print("ARCHIVE_TOTAL:", before + after + invalid)
PY
```

```text
BEFORE_COLLECTOR_START: 1378
AT_OR_AFTER_COLLECTOR_START: 766
INVALID_RECORDS: 0
ARCHIVE_TOTAL: 2144
```

起動の後の 766 件は PostgreSQL の件数と一致しました。17日分の 520 件もすべて起動の前のものです。保存されていないのは、**17日の 520 件と 18日の 1,378 件、あわせて 1,898 件**と見込まれます。

## 第4章　復旧の準備

### 4.1　Collector の検査と INSERT 文を使えるか

復旧には、Collector と同じ検査（項目のホワイトリストと入力の検査）と、同じ INSERT 文を使います。

```bash
echo "===== EVENT EXTRACTION AND VALIDATION ====="
grep -n -A105 -B10 '^def extract_event' /usr/local/lib/wazuh-collector/collector.py
echo "===== INSERT AND DUPLICATE HANDLING ====="
grep -n -A28 -B5 '^INSERT_SQL\|^def process_line' /usr/local/lib/wazuh-collector/collector.py
```

- `extract_event()` が、項目のホワイトリストと入力の検査をする
- `INSERT_SQL` は Collector がふだん使うものと同じ
- `event_id` が主キーなので、すでにあるイベントは重複（SQLSTATE `23505`）としてわかる
- Collector のロール（`wazuh_collector`）は INSERT だけでよく、SELECT・UPDATE・DELETE の権限は要らない

### 4.2　アーカイブの中の ID

```bash
python3 - <<'PY'
import gzip
import json
from pathlib import Path
from collections import Counter

base = Path("/var/ossec/logs/alerts/2026/Nov")
files = [
    base / "ossec-alerts-17.json.gz",
    base / "ossec-alerts-18.json.gz",
]

ids = Counter()
invalid = 0
total = 0

for path in files:
    file_count = 0
    with gzip.open(path, "rt", encoding="utf-8") as f:
        for line in f:
            total += 1
            file_count += 1
            try:
                obj = json.loads(line)
                event_id = obj.get("id")
                if isinstance(event_id, str) and event_id:
                    ids[event_id] += 1
                else:
                    invalid += 1
            except (json.JSONDecodeError, UnicodeDecodeError):
                invalid += 1

    print(f"{path.name}: records={file_count}")

duplicates = sum(count - 1 for count in ids.values() if count > 1)

print("TOTAL_RECORDS:", total)
print("VALID_EVENT_IDS:", sum(ids.values()))
print("UNIQUE_EVENT_IDS:", len(ids))
print("DUPLICATE_ID_OCCURRENCES:", duplicates)
print("INVALID_OR_MISSING_IDS:", invalid)
PY
```

2ファイルで 2,664 件、ID はすべて有効で重複もありませんでした。

### 4.3　ロールバックする試し（ドライラン）

本物の PostgreSQL に INSERT してみますが、外側のトランザクションを**必ずロールバック**します。Collector の接続の設定（`DB_CONFIG`）と関数を、`collector.py` から読み込んで使います。接続の設定やパスワードは表示しません。

```bash
python3 - <<'PY'
import gzip
import json
import importlib.util
from pathlib import Path
import psycopg

spec = importlib.util.spec_from_file_location(
    "wazuh_collector",
    "/usr/local/lib/wazuh-collector/collector.py"
)
collector = importlib.util.module_from_spec(spec)
spec.loader.exec_module(collector)

files = [
    Path("/var/ossec/logs/alerts/2026/Nov/ossec-alerts-17.json.gz"),
    Path("/var/ossec/logs/alerts/2026/Nov/ossec-alerts-18.json.gz"),
]

class DryRunComplete(Exception):
    pass

connection = psycopg.connect(**collector.DB_CONFIG)
inserted = 0
duplicates = 0
rejected = 0
records = 0

try:
    try:
        with connection.transaction():
            for path in files:
                with gzip.open(path, "rt", encoding="utf-8") as source:
                    for line in source:
                        records += 1
                        try:
                            alert = json.loads(line)
                        except (json.JSONDecodeError, UnicodeDecodeError):
                            rejected += 1
                            continue

                        event = collector.extract_event(alert)
                        if event is None:
                            rejected += 1
                            continue

                        try:
                            with connection.transaction():
                                connection.execute(
                                    collector.INSERT_SQL,
                                    event
                                )
                            inserted += 1
                        except psycopg.errors.UniqueViolation as error:
                            if error.sqlstate != "23505":
                                raise
                            duplicates += 1

            raise DryRunComplete()
    except DryRunComplete:
        pass

    print("DB_ROLE:", connection.info.user)
    print("ARCHIVE_RECORDS:", records)
    print("WOULD_INSERT:", inserted)
    print("ALREADY_EXISTS:", duplicates)
    print("REJECTED:", rejected)
    print("TRANSACTION: ROLLED BACK")
finally:
    connection.close()
PY
```

```text
DB_ROLE: wazuh_collector
ARCHIVE_RECORDS: 2664
WOULD_INSERT: 1898
ALREADY_EXISTS: 766
REJECTED: 0
TRANSACTION: ROLLED BACK
```

新しく入るのは 1,898 件、すでにあるのは 766 件で、見込みどおりでした。ロールバックしたので、PostgreSQL は変わっていません。

## 第5章　1,898 件を復旧する

PostgreSQL に書き込むため、実行する前に承認を取りました。次の条件で行います。

- ふだんの Collector は止めない
- 対象は `ossec-alerts-17.json.gz` と `ossec-alerts-18.json.gz` だけ
- ロールは `wazuh_collector` でなければ中止する
- 全体を1つのトランザクションにし、件数がドライランと違えばすべてロールバックする

> **実行先：VM 220**

```bash
python3 - <<'PY'
import gzip
import json
import importlib.util
from pathlib import Path
import psycopg

spec = importlib.util.spec_from_file_location(
    "wazuh_collector",
    "/usr/local/lib/wazuh-collector/collector.py"
)
collector = importlib.util.module_from_spec(spec)
spec.loader.exec_module(collector)

files = [
    Path("/var/ossec/logs/alerts/2026/Nov/ossec-alerts-17.json.gz"),
    Path("/var/ossec/logs/alerts/2026/Nov/ossec-alerts-18.json.gz"),
]

expected = {
    "records": 2664,
    "inserted": 1898,
    "duplicates": 766,
    "rejected": 0,
}

connection = psycopg.connect(**collector.DB_CONFIG)
counts = {
    "records": 0,
    "inserted": 0,
    "duplicates": 0,
    "rejected": 0,
}
seen_ids = set()

try:
    if connection.info.user != "wazuh_collector":
        raise RuntimeError("Unexpected database role; refusing recovery")

    with connection.transaction():
        for path in files:
            if not path.is_file():
                raise FileNotFoundError(path)

            with gzip.open(path, "rt", encoding="utf-8") as source:
                for line in source:
                    counts["records"] += 1
                    alert = json.loads(line)
                    event = collector.extract_event(alert)

                    if event is None:
                        counts["rejected"] += 1
                        continue

                    event_id = event["event_id"]
                    if event_id in seen_ids:
                        raise RuntimeError("Duplicate archive event ID")
                    seen_ids.add(event_id)

                    try:
                        with connection.transaction():
                            connection.execute(
                                collector.INSERT_SQL,
                                event
                            )
                        counts["inserted"] += 1
                    except psycopg.errors.UniqueViolation as error:
                        if error.sqlstate != "23505":
                            raise
                        counts["duplicates"] += 1

        if counts != expected:
            raise RuntimeError(
                f"Count mismatch; transaction will roll back: {counts}"
            )

    print("RECOVERY_STATUS: COMMITTED")
    print("DB_ROLE:", connection.info.user)
    for key, value in counts.items():
        print(f"{key.upper()}:", value)

except Exception as error:
    print("RECOVERY_STATUS: FAILED; TRANSACTION ROLLED BACK")
    print("ERROR_TYPE:", type(error).__name__)
    print("COUNTS_AT_FAILURE:", counts)

finally:
    connection.close()
PY
```

```text
RECOVERY_STATUS: COMMITTED
DB_ROLE: wazuh_collector
RECORDS: 2664
INSERTED: 1898
DUPLICATES: 766
REJECTED: 0
```

## 第6章　復旧のあとの確認

### 6.1　PostgreSQL の件数

`wazuh_collector` は INSERT しかできないため、確かめるのは PostgreSQL のサーバーで行います。

> **実行先：postgresql**（root）

```bash
sudo -u postgres psql -d security_workbench -c "
SELECT
    (event_timestamp AT TIME ZONE 'UTC')::date AS event_date,
    COUNT(*) AS total_records,
    COUNT(DISTINCT event_id) AS unique_event_ids,
    COUNT(*) - COUNT(DISTINCT event_id) AS duplicate_ids,
    MIN(event_timestamp AT TIME ZONE 'UTC') AS first_event_utc,
    MAX(event_timestamp AT TIME ZONE 'UTC') AS last_event_utc
FROM incident.alert_events
WHERE event_timestamp >= TIMESTAMPTZ '2026-11-17 00:00:00+00'
  AND event_timestamp <  TIMESTAMPTZ '2026-11-19 00:00:00+00'
GROUP BY (event_timestamp AT TIME ZONE 'UTC')::date
ORDER BY event_date;
"
```

| 日付 | 件数 | 異なる ID | 重複 |
|---|---:|---:|---:|
| 2026-11-17 | 520 | 520 | 0 |
| 2026-11-18 | 2,144 | 2,144 | 0 |

アーカイブの 2,664 件すべてが保存され、重複もありません。

### 6.2　ふだんの Collector

> **実行先：VM 220**

1.3 と同じコマンドで、サービスと読み取り位置を確かめます。

```bash
echo "===== COLLECTOR SERVICE ====="
systemctl show wazuh-collector.service -p MainPID -p NRestarts -p ActiveState -p SubState

echo "===== COLLECTOR STATE ====="
python3 -c 'import json; p="/var/lib/wazuh-collector/state.json"; s=json.load(open(p)); print("STATE_INODE:",s.get("inode")); print("STATE_OFFSET:",s.get("offset"))'

echo "===== CURRENT FILE ====="
stat -c 'CURRENT_INODE=%i CURRENT_SIZE=%s' /var/ossec/logs/alerts/alerts.json
```

サービスは `running` で、inode は 5409424、位置とファイルの大きさはどちらも 4,627,640 バイトで一致し、読み残しはありませんでした。Collector のログには、11月22日 00:00:00 に `Switched to new alerts.json inode` が記録されていました。

> **実行先：postgresql**（root）

```bash
sudo -u postgres psql -d security_workbench -c "
SELECT
    COUNT(*) AS records_last_30_minutes,
    COUNT(DISTINCT event_id) AS unique_event_ids,
    MAX(ingested_at) AS latest_ingested_at,
    MAX(event_timestamp) AS latest_event_timestamp
FROM incident.alert_events
WHERE ingested_at >= NOW() - INTERVAL '30 minutes';
"
```

直近30分に 5,753 件（異なる ID も 5,753 件）が保存されていました。ふだんの取り込みも続いています。

## おわりに

第32部で、実際の切り替えを確かめ、保存されていなかったイベントを復旧しました。

| 項目 | 結果 |
|---|---|
| 11月22日の切り替え | 新しいファイルに ACL が引き継がれ、Collector は再起動せずに追従。88 件を保存 |
| アーカイブ | 5ファイル・47,137 行、壊れた行・途中の行なし |
| 欠けていた原因 | 初回の起動（11月18日 11:00:48）で、`alerts.json` の最後から読み始めた |
| 復旧 | 17日 520 件・18日 1,378 件、計 1,898 件を、ドライランのあと1つのトランザクションで保存 |
| 復旧のあと | 17日・18日の 2,664 件がすべて保存、重複 0。ふだんの取り込みも続いている |

次の第33部では、Collector の状態を Prometheus で見張れるようにします。

# 第33部　Collectorの状態をPrometheusで監視する
## はじめに

### 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第2巻の第33部です。第32部までで、Collector がログの切り替えで止まらないようにし、欠けていたイベントも復旧しました。ここでは、Collector が止まったり読み遅れたりしたときに気づけるよう、**Collector の状態を Prometheus で見張る仕組み**を作ります。

新しい監視の仕組みは入れず、すでにあるものを使います。

- VM 220 で動いている **Node Exporter**（`192.168.0.220:9100`）の **Textfile Collector**（決まったディレクトリに置いた `.prom` ファイルの数値を公開する機能）
- LXC 103（`lxc-prometheus`）の **Prometheus 3.12.0**。すでに `security-core` という job 名で VM 220 の Node Exporter を集めている

作るものは次のとおりです。

1. Collector の状態から数値だけを取り出して `.prom` ファイルに書くスクリプト（root で動かす）
2. それを15秒ごとに動かす systemd のサービスとタイマー
3. Prometheus のアラートのルール（9個）

Collector の状態ファイル（`state.json`）は `wazuh-collector` だけが読み書きできる作り（ディレクトリ `0700`、ファイル `0600`）です。この制限は変えず、Node Exporter（`prometheus` のユーザー）には数値だけを書いたファイルを読ませます。

### 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 220**：security-core（root）
  - **pve**：Proxmox のホスト（root）。LXC 103（`lxc-prometheus`、192.168.0.197）の中のコマンドは `pct exec 103 -- bash -lc '…'` で実行します

## 第1章　いまある監視の仕組みを調べる

### 1.1　サービスとタイマー

> **実行先：VM 220**

```bash
echo "===== MONITORING SERVICES ====="
systemctl list-units --type=service --all --no-pager | grep -Ei 'wazuh|prometheus|victoria|grafana|node.exporter|zabbix|monitor' || true

echo "===== SYSTEMD TIMERS ====="
systemctl list-timers --all --no-pager

echo "===== COLLECTOR SERVICE CONFIG ====="
systemctl show wazuh-collector.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts \
  -p Restart -p RestartUSec -p StartLimitBurst -p StartLimitIntervalUSec
```

| 項目 | 状態 |
|---|---|
| Collector | `active` / `running`、再起動 0 回 |
| 自動の再起動 | `Restart=always`、10秒に5回まで |
| Node Exporter | 動いている |
| AI Defense Relay | 動いている |

### 1.2　待ち受けのポート

```bash
echo "===== NODE EXPORTER ====="
systemctl status prometheus-node-exporter.service --no-pager -l

echo "===== AI DEFENSE RELAY ====="
systemctl status ai-defense-relay.service --no-pager -l

echo "===== LISTENING PORTS ====="
ss -lntp | grep -E ':(9100|9200|5601|8000|9090|9187)\b' || true
```

Node Exporter は `192.168.0.220:9100`、Relay は `192.168.0.220:8765`、Wazuh Indexer は `127.0.0.1:9200` で待ち受けていました。

### 1.3　Relay の `/health`

Relay の `/health` で Collector の状態も見られるかを確かめます。

```bash
echo "===== RELAY ROUTES AND HEALTH FUNCTIONS ====="
grep -nE '(^@app|@.*route|def health|def metrics|health|metrics|prometheus|8765)' \
  /opt/ai-defense-relay/relay.py
```

```bash
sed -n '1,150p' /opt/ai-defense-relay/relay.py
```

`/health` は、次の決まった答えを返すだけでした。

```json
{"status": "ok"}
```

Relay 自身が答えていることしかわからず、Collector や PostgreSQL の状態はわかりません。Relay は変えず、Node Exporter を使うことにします。

### 1.4　Node Exporter の設定

```bash
echo "===== NODE EXPORTER UNIT ====="
systemctl cat prometheus-node-exporter.service

echo "===== NODE EXPORTER COMMAND LINE ====="
tr '\0' ' ' < /proc/806/cmdline
echo

echo "===== TEXTFILE COLLECTOR DIRECTORIES ====="
find /etc/prometheus /var/lib/prometheus \
  -maxdepth 3 -type d -iname '*textfile*' -print 2>/dev/null
```

（`806` は、1.2 で表示された Node Exporter の PID です。）

```bash
echo "===== EXPORTER DEFAULT CONFIG ====="
cat /etc/default/prometheus-node-exporter

echo "===== PROMETHEUS DIRECTORIES ====="
ls -ld /etc/prometheus /var/lib/prometheus 2>&1

echo "===== EXPORTER USER ====="
id prometheus

echo "===== COLLECTOR STATE PERMISSIONS ====="
stat -c '%A %U:%G %n' \
  /var/lib/wazuh-collector \
  /var/lib/wazuh-collector/state.json
```

Node Exporter は `prometheus` のユーザーで動いています。Collector の状態ファイルは `drwx------ wazuh-collector:wazuh-collector`（ディレクトリ）・`-rw------- wazuh-collector:wazuh-collector`（ファイル）で、Node Exporter からは直接読めません。

```bash
echo "===== NODE EXPORTER VERSION ====="
/usr/bin/prometheus-node-exporter --version

echo "===== TEXTFILE COLLECTOR OPTION ====="
/usr/bin/prometheus-node-exporter --help 2>&1 | grep -A3 -B2 textfile

echo "===== PROMETHEUS DATA DIRECTORY ====="
find /var/lib/prometheus -maxdepth 3 -printf '%M %u:%g %p\n'
```

Node Exporter は 1.7.0 で、Textfile Collector はもともと有効でした。読み込むディレクトリは `/var/lib/prometheus/node-exporter` で、`apt.prom`・`nvme.prom`・`smartmon.prom` がすでに置かれていました。Node Exporter を再起動しなくても、ここにファイルを置けば数値を足せます。

### 1.5　権限を確かめる

```bash
echo "===== TEXTFILE DIRECTORY PERMISSIONS ====="
namei -l /var/lib/prometheus/node-exporter

echo "===== EXISTING METRIC FILES ====="
ls -l /var/lib/prometheus/node-exporter/

echo "===== NODE EXPORTER TEXTFILE METRICS ====="
curl -fsS http://192.168.0.220:9100/metrics \
  | grep -E '^(node_textfile_|node_scrape_collector_success)' \
  | head -40

echo "===== COLLECTOR STATE FILE METADATA ====="
stat -c 'mtime=%y size=%s mode=%a owner=%U:%G' \
  /var/lib/wazuh-collector/state.json
```

```bash
echo "===== PROMETHEUS READ ACCESS ====="
runuser -u prometheus -- test -r /var/lib/prometheus/node-exporter/apt.prom
echo "EXISTING_METRIC_READ_EXIT=$?"

echo "===== PROMETHEUS DIRECTORY ACCESS ====="
runuser -u prometheus -- test -x /var/lib/prometheus/node-exporter
echo "DIRECTORY_TRAVERSE_EXIT=$?"

echo "===== METRIC DIRECTORY WRITE ACCESS ====="
runuser -u prometheus -- test -w /var/lib/prometheus/node-exporter
echo "DIRECTORY_WRITE_EXIT=$?"
```

結果は `0`（読める）・`0`（通れる）・`1`（書けない）でした。Node Exporter に書き込みの権限を与えずに、root が書いたファイルを読ませられます。

### 1.6　Collector のユニットと状態ファイルの形

状態ファイルの値は表示せず、形だけを確かめます。

```bash
echo "===== COLLECTOR UNIT ====="
systemctl cat wazuh-collector.service

echo "===== STATE JSON STRUCTURE ====="
python3 -c '
import json
p="/var/lib/wazuh-collector/state.json"
with open(p) as f:
    d=json.load(f)
print("keys:", sorted(d.keys()))
print("inode_type:", type(d.get("inode")).__name__)
print("offset_type:", type(d.get("offset")).__name__)
print("inode_positive:", isinstance(d.get("inode"), int) and d["inode"] > 0)
print("offset_nonnegative:", isinstance(d.get("offset"), int) and d["offset"] >= 0)
'
```

```text
keys: ['inode', 'offset']
inode_type: int
offset_type: int
inode_positive: True
offset_nonnegative: True
```

## 第2章　数値を書き出すスクリプト

### 2.1　出す数値

| メトリクス | 内容 |
|---|---|
| `wazuh_collector_service_up` | Collector が動いているか（1/0） |
| `wazuh_collector_restarts_total` | systemd による再起動の回数 |
| `wazuh_collector_state_valid` | 状態ファイルが正しい形か（1/0） |
| `wazuh_collector_inode_match` | 状態ファイルの inode が今の `alerts.json` と同じか（1/0） |
| `wazuh_collector_unread_bytes` | 読み残しのバイト数（わからないときは -1） |
| `wazuh_collector_state_mtime_seconds` | 状態ファイルの更新時刻 |

アラートの中身、IP アドレス、接続の情報は出しません。一時ファイルに書いてから置き換え（`os.replace`）、途中で失敗したら古い `.prom` も消して、正常の値が残らないようにします。

### 2.2　スクリプトを作る

構築時は、実行の前に承認を取りました。

> **実行先：VM 220**

```bash
cat > /usr/local/sbin/wazuh-collector-metrics.py <<'PY'
#!/usr/bin/python3
import json
import os
import subprocess
import tempfile
import time
from pathlib import Path

STATE = Path("/var/lib/wazuh-collector/state.json")
ALERTS = Path("/var/ossec/logs/alerts/alerts.json")
OUTPUT_DIR = Path("/var/lib/prometheus/node-exporter")
OUTPUT = OUTPUT_DIR / "wazuh_collector.prom"

def systemd_status():
    result = subprocess.run(
        [
            "/usr/bin/systemctl", "show", "wazuh-collector.service",
            "-p", "ActiveState", "-p", "SubState", "-p", "NRestarts",
        ],
        capture_output=True, text=True, timeout=5, check=True
    )
    values = {}
    for line in result.stdout.splitlines():
        if "=" in line:
            key, value = line.split("=", 1)
            values[key] = value

    active = int(
        values.get("ActiveState") == "active"
        and values.get("SubState") == "running"
    )
    restarts = int(values["NRestarts"])
    return active, restarts

def build_metrics():
    service_up, restarts = systemd_status()

    state_valid = 0
    inode_match = 0
    unread_bytes = -1
    state_mtime = 0

    try:
        with STATE.open("r", encoding="utf-8") as handle:
            state = json.load(handle)

        if (
            isinstance(state, dict)
            and set(state) == {"inode", "offset"}
            and isinstance(state["inode"], int)
            and not isinstance(state["inode"], bool)
            and state["inode"] > 0
            and isinstance(state["offset"], int)
            and not isinstance(state["offset"], bool)
            and state["offset"] >= 0
        ):
            state_valid = 1
            state_mtime = STATE.stat().st_mtime
            alert_stat = ALERTS.stat()

            if state["inode"] == alert_stat.st_ino:
                inode_match = 1
                if state["offset"] <= alert_stat.st_size:
                    unread_bytes = alert_stat.st_size - state["offset"]
                else:
                    state_valid = 0
                    inode_match = 0
                    unread_bytes = -1
    except (OSError, ValueError, TypeError, KeyError):
        pass

    lines = [
        "# HELP wazuh_collector_service_up Collector service running state.",
        "# TYPE wazuh_collector_service_up gauge",
        f"wazuh_collector_service_up {service_up}",
        "# HELP wazuh_collector_restarts_total systemd collector restart count.",
        "# TYPE wazuh_collector_restarts_total gauge",
        f"wazuh_collector_restarts_total {restarts}",
        "# HELP wazuh_collector_state_valid Collector state file validity.",
        "# TYPE wazuh_collector_state_valid gauge",
        f"wazuh_collector_state_valid {state_valid}",
        "# HELP wazuh_collector_inode_match State inode matches current alert file.",
        "# TYPE wazuh_collector_inode_match gauge",
        f"wazuh_collector_inode_match {inode_match}",
        "# HELP wazuh_collector_unread_bytes Unread bytes; -1 means unavailable.",
        "# TYPE wazuh_collector_unread_bytes gauge",
        f"wazuh_collector_unread_bytes {unread_bytes}",
        "# HELP wazuh_collector_state_mtime_seconds State file modification time.",
        "# TYPE wazuh_collector_state_mtime_seconds gauge",
        f"wazuh_collector_state_mtime_seconds {state_mtime}",
    ]
    return "\n".join(lines) + "\n"

def main():
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    content = build_metrics()
    fd, temporary = tempfile.mkstemp(
        prefix=".wazuh_collector.", suffix=".tmp", dir=OUTPUT_DIR
    )
    try:
        os.fchmod(fd, 0o644)
        with os.fdopen(fd, "w", encoding="utf-8") as handle:
            handle.write(content)
            handle.flush()
            os.fsync(handle.fileno())
        os.replace(temporary, OUTPUT)
        directory_fd = os.open(OUTPUT_DIR, os.O_RDONLY | os.O_DIRECTORY)
        try:
            os.fsync(directory_fd)
        finally:
            os.close(directory_fd)
    except Exception:
        try:
            os.unlink(temporary)
        except FileNotFoundError:
            pass
        try:
            OUTPUT.unlink()
        except FileNotFoundError:
            pass
        raise

if __name__ == "__main__":
    main()
PY
chmod 0755 /usr/local/sbin/wazuh-collector-metrics.py
python3 -m py_compile /usr/local/sbin/wazuh-collector-metrics.py
echo "SCRIPT_SYNTAX_EXIT=$?"
stat -c '%A %U:%G %n' /usr/local/sbin/wazuh-collector-metrics.py
```

`SCRIPT_SYNTAX_EXIT=0`、`-rwxr-xr-x root:root` でした。

### 2.3　一度だけ動かす

```bash
python3 /usr/local/sbin/wazuh-collector-metrics.py
echo "SCRIPT_EXIT=$?"
echo "===== METRICS FILE ====="
stat -c '%A %U:%G size=%s %n' /var/lib/prometheus/node-exporter/wazuh_collector.prom
cat /var/lib/prometheus/node-exporter/wazuh_collector.prom
echo "===== PROMETHEUS READ ACCESS ====="
runuser -u prometheus -- test -r /var/lib/prometheus/node-exporter/wazuh_collector.prom
echo "PROMETHEUS_READ_EXIT=$?"
```

`wazuh_collector_service_up 1`、`restarts_total 0`、`state_valid 1`、`inode_match 1`、`unread_bytes 0` が書かれ、`prometheus` のユーザーで読めました（`PROMETHEUS_READ_EXIT=0`）。

## 第3章　15秒ごとに動かす

### 3.1　サービス

root で動かしますが、読めるところと書けるところを絞ります（状態ファイルとアラートのディレクトリは読み取りだけ、書けるのは `.prom` のディレクトリだけ）。

```bash
cat > /etc/systemd/system/wazuh-collector-metrics.service <<'EOF'
[Unit]
Description=Export Wazuh Collector metrics for Node Exporter
After=network-online.target

[Service]
Type=oneshot
User=root
Group=root
UMask=0022
ExecStart=/usr/bin/python3 /usr/local/sbin/wazuh-collector-metrics.py

NoNewPrivileges=true
PrivateTmp=true
PrivateDevices=true
ProtectSystem=strict
ProtectHome=true
ProtectKernelTunables=true
ProtectKernelModules=true
ProtectControlGroups=true
ProtectHostname=true
ProtectClock=true
RestrictSUIDSGID=true
LockPersonality=true
MemoryDenyWriteExecute=true
RestrictAddressFamilies=AF_UNIX

ReadOnlyPaths=/var/lib/wazuh-collector
ReadOnlyPaths=/var/ossec/logs/alerts
ReadWritePaths=/var/lib/prometheus/node-exporter

[Install]
WantedBy=multi-user.target
EOF

systemd-analyze verify /etc/systemd/system/wazuh-collector-metrics.service
echo "VERIFY_EXIT=$?"
```

### 3.2　タイマー

```bash
cat > /etc/systemd/system/wazuh-collector-metrics.timer <<'EOF'
[Unit]
Description=Periodic Wazuh Collector metrics update

[Timer]
OnBootSec=30s
OnUnitActiveSec=15s
AccuracySec=1s
Unit=wazuh-collector-metrics.service

[Install]
WantedBy=timers.target
EOF

systemd-analyze verify /etc/systemd/system/wazuh-collector-metrics.timer
echo "VERIFY_EXIT=$?"
```

どちらも `VERIFY_EXIT=0` でした。

### 3.3　有効にする

```bash
systemctl daemon-reload
systemctl enable --now wazuh-collector-metrics.timer
echo "ENABLE_EXIT=$?"
echo "===== TIMER STATUS ====="
systemctl status wazuh-collector-metrics.timer --no-pager -l
echo "===== NEXT ACTIVATION ====="
systemctl list-timers wazuh-collector-metrics.timer --no-pager
```

```bash
echo "===== METRICS SERVICE ====="
systemctl status wazuh-collector-metrics.service --no-pager -l
echo "===== TIMER PROPERTIES ====="
systemctl show wazuh-collector-metrics.timer \
  -p ActiveState -p SubState -p LastTriggerUSec \
  -p NextElapseUSecRealtime -p NextElapseUSecMonotonic
echo "===== RECENT JOURNAL ====="
journalctl -u wazuh-collector-metrics.service -n 20 --no-pager
```

サービスは `status=0/SUCCESS` で終わり、タイマーは `active (waiting)` でした。

> **メモ**：`systemctl list-timers` の次の実行時刻が `-` と出ることがあります。`OnUnitActiveSec` は前回の実行からの時間で決まる（単調時計の）ため、`NextElapseUSecRealtime` は空になり、`NextElapseUSecMonotonic` のほうに入ります。異常ではありません。

### 3.4　Node Exporter から見えるか

```bash
echo "===== TIMER SCHEDULE ====="
systemctl list-timers --all wazuh-collector-metrics.timer --no-pager
echo "===== NODE EXPORTER METRICS ====="
curl -fsS http://192.168.0.220:9100/metrics \
  | grep -E '^wazuh_collector_|^node_scrape_collector_success\{collector="textfile"\}'
echo "===== METRICS FILE TIME ====="
stat -c '%y %A %U:%G %n' /var/lib/prometheus/node-exporter/wazuh_collector.prom
```

Node Exporter の `/metrics` に `wazuh_collector_` の数値が出て、`node_scrape_collector_success{collector="textfile"}` は 1 でした。`.prom` ファイルも15秒ごとに書き換わっていました。

## 第4章　Prometheus に取り込む

### 4.1　Prometheus の場所

Prometheus は Proxmox の LXC 103 で動いています。Proxmox のホスト（`root@pve`）で Prometheus のコマンドを直接実行しても、設定ファイルや `promtool` は見つかりません。LXC の一覧で確かめます。

> **実行先：pve**

```bash
pct list
```

LXC 103 が `lxc-prometheus` でした。

### 4.2　収集の設定

```bash
pct exec 103 -- bash -lc '
echo "===== PROMETHEUS SERVICE ====="
systemctl is-active prometheus
echo "===== PROMETHEUS CONFIG ====="
grep -n -B 8 -A 12 "192.168.0.220:9100" /etc/prometheus/prometheus.yml
echo "===== CONFIG VALIDATION ====="
promtool check config /etc/prometheus/prometheus.yml
'
```

Prometheus は動いていて、`192.168.0.220:9100` はすでに job `security-core` として登録されていました。設定の検査も `SUCCESS` です。Prometheus の設定は変えなくても、新しい数値は取り込まれます。

```bash
pct exec 103 -- bash -lc '
for metric in \
  wazuh_collector_service_up \
  wazuh_collector_restarts_total \
  wazuh_collector_state_valid \
  wazuh_collector_inode_match \
  wazuh_collector_unread_bytes
do
  echo "===== $metric ====="
  curl -fsS --get http://127.0.0.1:9090/api/v1/query \
    --data-urlencode "query=$metric"
  echo
done
'
```

5つとも `job="security-core"`・`instance="192.168.0.220:9100"` のラベルで取り込まれていました。

### 4.3　いまのアラートの設定

```bash
pct exec 103 -- bash -lc '
echo "===== RULE FILE CONFIGURATION ====="
grep -n -A 8 -B 3 "rule_files:" /etc/prometheus/prometheus.yml
echo "===== EXISTING RULE FILES ====="
find /etc/prometheus -maxdepth 3 -type f \
  \( -name "*.yml" -o -name "*.yaml" \) -printf "%p\n"
echo "===== ALERTMANAGER SERVICE ====="
systemctl is-active prometheus-alertmanager 2>/dev/null || true
echo "===== ALERTMANAGER TARGET CONFIG ====="
grep -n -A 8 -B 3 "alertmanagers:" /etc/prometheus/prometheus.yml
'
```

`rule_files` はコメントのまま（ルールなし）で、Alertmanager も動いていませんでした。ルールを足せば、Prometheus の画面でアラートを見られます（メールなどへの通知は、Alertmanager を設定するまでは届きません。今回は通知の設定はしません）。

## 第5章　アラートのルール

### 5.1　作る前の確認

構築時は、ルールを足す前に承認を取りました。

```bash
pct exec 103 -- bash -lc '
echo "===== PROMETHEUS VERSION ====="
prometheus --version
echo "===== GLOBAL CONFIG ====="
sed -n "1,24p" /etc/prometheus/prometheus.yml
echo "===== RULE DIRECTORY ====="
ls -ld /etc/prometheus /etc/prometheus/rules 2>&1
echo "===== TARGET TEXTFILE METRICS ====="
curl -fsS http://192.168.0.220:9100/metrics \
  | grep -E "^node_textfile_mtime_seconds|^wazuh_collector_"
echo "===== RULE FILE COLLISION ====="
ls -l /etc/prometheus/rules/wazuh-collector-alerts.yml 2>&1
'
```

Prometheus は 3.12.0、評価の間隔は15秒でした。`/etc/prometheus/rules` はまだなく、同じ名前のファイルもありません。

### 5.2　ルールのファイル

| アラート | 条件 |
|---|---|
| `WazuhCollectorDown` | Collector が1分以上止まっている |
| `WazuhCollectorStateInvalid` | 状態ファイルが正しくない状態が1分以上 |
| `WazuhCollectorInodeMismatch` | inode が合わない状態が1分以上 |
| `WazuhCollectorBacklog` | 読み残しが 1MiB を超えた状態が2分以上 |
| `WazuhCollectorRestarted` | 5分のあいだに再起動の回数が増えた |
| `WazuhCollectorMetricsStale` | `.prom` が60秒以上書き換わっていない |
| `WazuhCollectorMetricsMissing` | Collector の数値が1分以上届かない |
| `SecurityCoreNodeExporterDown` | Node Exporter から1分以上集められない |
| `SecurityCoreTargetMissing` | 収集先 `security-core` そのものが1分以上ない |

> **実行先：pve**

```bash
pct exec 103 -- bash -lc '
install -d -o root -g root -m 0755 /etc/prometheus/rules

cat > /etc/prometheus/rules/wazuh-collector-alerts.yml <<'"'"'EOF'"'"'
groups:
  - name: wazuh-collector
    interval: 15s
    rules:
      - alert: WazuhCollectorDown
        expr: wazuh_collector_service_up{job="security-core"} == 0
        for: 1m
        labels:
          severity: critical
          component: wazuh-collector
        annotations:
          summary: "Wazuh Collector is not running"
          description: "The Wazuh Collector service has been down for at least 1 minute."

      - alert: WazuhCollectorStateInvalid
        expr: wazuh_collector_state_valid{job="security-core"} == 0
        for: 1m
        labels:
          severity: critical
          component: wazuh-collector
        annotations:
          summary: "Wazuh Collector state is invalid"
          description: "The Collector state file or its position validation has failed."

      - alert: WazuhCollectorInodeMismatch
        expr: wazuh_collector_inode_match{job="security-core"} == 0
        for: 1m
        labels:
          severity: warning
          component: wazuh-collector
        annotations:
          summary: "Wazuh alert file inode mismatch"
          description: "The Collector state inode does not match the current alerts.json inode."

      - alert: WazuhCollectorBacklog
        expr: wazuh_collector_unread_bytes{job="security-core"} > 1048576
        for: 2m
        labels:
          severity: warning
          component: wazuh-collector
        annotations:
          summary: "Wazuh Collector backlog is growing"
          description: "Unread alert data exceeds 1 MiB for at least 2 minutes."

      - alert: WazuhCollectorRestarted
        expr: increase(wazuh_collector_restarts_total{job="security-core"}[5m]) > 0
        for: 0m
        labels:
          severity: warning
          component: wazuh-collector
        annotations:
          summary: "Wazuh Collector restarted"
          description: "The systemd restart counter increased during the last 5 minutes."

      - alert: WazuhCollectorMetricsStale
        expr: time() - node_textfile_mtime_seconds{job="security-core",file="/var/lib/prometheus/node-exporter/wazuh_collector.prom"} > 60
        for: 0m
        labels:
          severity: critical
          component: wazuh-collector
        annotations:
          summary: "Wazuh Collector metrics file is stale"
          description: "The Collector metrics textfile has not been updated for more than 60 seconds."

      - alert: WazuhCollectorMetricsMissing
        expr: absent(wazuh_collector_service_up{job="security-core"})
        for: 1m
        labels:
          severity: critical
          component: wazuh-collector
        annotations:
          summary: "Wazuh Collector metrics are missing"
          description: "Prometheus has not received the Collector service metric for at least 1 minute."

      - alert: SecurityCoreNodeExporterDown
        expr: up{job="security-core"} == 0
        for: 1m
        labels:
          severity: critical
          component: node-exporter
        annotations:
          summary: "Security-core Node Exporter is unreachable"
          description: "Prometheus cannot scrape security-core Node Exporter."

      - alert: SecurityCoreTargetMissing
        expr: absent(up{job="security-core"})
        for: 1m
        labels:
          severity: critical
          component: node-exporter
        annotations:
          summary: "Security-core scrape target is missing"
          description: "The security-core scrape target is absent from Prometheus."
EOF

echo "===== FILE PERMISSIONS ====="
stat -c "%A %U:%G %n" /etc/prometheus/rules/wazuh-collector-alerts.yml
echo "===== RULE FILE ====="
cat /etc/prometheus/rules/wazuh-collector-alerts.yml
'
```

ファイルは `root:root`・`0644` で作られました。

### 5.3　ルールの検査

> **注意**：`pct exec 103 -- promtool …` のように直接実行すると、`promtool` が PATH から見つからず `Failed to exec "promtool"`（終了コード 127）になります。`bash -lc` を通して実行します。

```bash
pct exec 103 -- bash -lc '
echo "===== PROMTOOL PATH ====="
command -v promtool
echo "===== RULE VALIDATION ====="
promtool check rules /etc/prometheus/rules/wazuh-collector-alerts.yml
echo "RULE_CHECK_EXIT=$?"
'
```

`SUCCESS: 9 rules found`、`RULE_CHECK_EXIT=0` でした。

### 5.4　Prometheus の設定に登録する

設定ファイルをバックアップしてから、コメントになっている `rule_files` の部分だけを置き換えます。置き換える場所がちょうど1か所でなければ、何もしません。

```bash
pct exec 103 -- bash -lc '
cp -a /etc/prometheus/prometheus.yml \
  /etc/prometheus/prometheus.yml.pre-wazuh-rules-20261122

python3 - <<'"'"'PY'"'"'
from pathlib import Path

path = Path("/etc/prometheus/prometheus.yml")
content = path.read_text()

old = """rule_files:
  # - "first_rules.yml"
  # - "second_rules.yml"
"""
new = """rule_files:
  - "/etc/prometheus/rules/*.yml"
"""

if content.count(old) != 1:
    print("CONFIG_EDIT_ABORTED: expected rule_files block not found exactly once")
else:
    path.write_text(content.replace(old, new, 1))
    print("CONFIG_EDIT: SUCCESS")
PY

echo "===== CONFIG VALIDATION ====="
promtool check config /etc/prometheus/prometheus.yml
echo "CONFIG_CHECK_EXIT=$?"
echo "===== RULE VALIDATION ====="
promtool check rules /etc/prometheus/rules/wazuh-collector-alerts.yml
echo "RULE_CHECK_EXIT=$?"
echo "===== RULE FILE REGISTRATION ====="
grep -n -A 3 "^rule_files:" /etc/prometheus/prometheus.yml
'
```

`CONFIG_EDIT: SUCCESS` で、設定とルールの検査はどちらも `SUCCESS` でした。`rule_files:` の下は `- "/etc/prometheus/rules/*.yml"` になりました。

### 5.5　再起動せずに読み込ませる

```bash
pct exec 103 -- bash -lc '
echo "===== RELOAD CAPABILITY ====="
systemctl show prometheus -p CanReload -p ExecReload -p ActiveState -p MainPID
echo "===== SERVICE UNIT ====="
systemctl cat prometheus
'
```

`CanReload=yes` で、`ExecReload=/bin/kill -HUP $MAINPID`（SIGHUP を送る）でした。

```bash
pct exec 103 -- bash -lc '
systemctl reload prometheus
echo "RELOAD_EXIT=$?"
echo "===== SERVICE STATUS ====="
systemctl is-active prometheus
echo "===== PROMETHEUS PID ====="
systemctl show prometheus -p MainPID
echo "===== RECENT LOG ====="
journalctl -u prometheus -n 15 --no-pager
'
```

Prometheus は `active` のままで、PID も `98` のまま変わらず、ログに `Completed loading of configuration file` が出ました。

### 5.6　ルールが登録されたか

```bash
pct exec 103 -- bash -lc '
echo "===== LOADED RULES ====="
curl -fsS http://127.0.0.1:9090/api/v1/rules |
python3 -c "
import json,sys
d=json.load(sys.stdin)
groups=d.get(\"data\",{}).get(\"groups\",[])
rules=[r for g in groups for r in g.get(\"rules\",[]) if r.get(\"name\", \"\").startswith((\"WazuhCollector\", \"SecurityCore\"))]
print(\"RULE_COUNT:\",len(rules))
for r in rules:
    print(r.get(\"name\"), \"|\", r.get(\"health\"), \"|\", r.get(\"state\"))
"

echo "===== ACTIVE ALERTS ====="
curl -fsS http://127.0.0.1:9090/api/v1/alerts |
python3 -c "
import json,sys
d=json.load(sys.stdin)
alerts=d.get(\"data\",{}).get(\"alerts\",[])
selected=[a for a in alerts if a.get(\"labels\",{}).get(\"component\") in (\"wazuh-collector\", \"node-exporter\")]
print(\"ACTIVE_ALERT_COUNT:\",len(selected))
for a in selected:
    print(a.get(\"labels\",{}).get(\"alertname\"), \"|\", a.get(\"state\"), \"|\", a.get(\"labels\",{}).get(\"severity\"))
"
'
```

`RULE_COUNT: 9` で、9個とも `health` が `ok`・`state` が `inactive`（いまは異常なし）、`ACTIVE_ALERT_COUNT: 0` でした。

## おわりに

第33部で、Collector の状態を Prometheus で見張れるようにしました。

| 項目 | 結果 |
|---|---|
| 数値を書き出すスクリプト | `/usr/local/sbin/wazuh-collector-metrics.py`（root、`0755`） |
| 出力 | `/var/lib/prometheus/node-exporter/wazuh_collector.prom`（`0644`、6つの数値） |
| 定期実行 | `wazuh-collector-metrics.service`（oneshot）と `.timer`（15秒ごと） |
| 権限 | 状態ファイルの制限はそのまま。Node Exporter は読むだけ |
| Prometheus | LXC 103。job `security-core` で取り込み。設定のバックアップ `prometheus.yml.pre-wazuh-rules-20261122` |
| アラートのルール | `/etc/prometheus/rules/wazuh-collector-alerts.yml`（9個、すべて `ok`・`inactive`） |
| 通知 | Alertmanager は未設定（今回は設定しない） |

次の第34部では、Wazuh 本体（Manager・Indexer・Dashboard・API）の状態も、同じしくみで見張れるようにします。

# 第34部　Wazuh本体の状態をPrometheusで監視する
## はじめに

### 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第2巻の第34部です。第33部で Collector の状態を Prometheus で見張れるようにしました。ここでは同じしくみ（Node Exporter の Textfile Collector と、LXC 103 の Prometheus）で、**Wazuh 本体**を見張れるようにします。

| 見張るもの | 調べ方 |
|---|---|
| Wazuh Manager | 欠かせない9つのデーモンが動いているか |
| Wazuh Indexer | `https://127.0.0.1:9200/` が答えるか（401 も正常） |
| Wazuh Dashboard | `https://127.0.0.1:443/` が答えるか（302 も正常） |
| Wazuh API | `https://127.0.0.1:55000/` が答えるか（401 も正常） |

認証の情報はスクリプトに入れず、答えの HTTP のステータスだけを見ます。401（認証が要る）や 302（転送）も、サービスが答えている証拠として正常に数えます。

途中で、Manager の状態を `wazuh-control status` で調べる作りにしたところ、タイマーで動かすとロックの待ちで10秒を超えて失敗しました。Wazuh の PID ファイルを直接見る作りに直して解決します。

最後に、Wazuh 本体用のアラートのルールを7つ足し、Collector 用の9つとあわせて16のルールにします。

### 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 220**：security-core（root）
  - **pve**：Proxmox のホスト（root）。LXC 103 の中のコマンドは `pct exec 103 -- bash -lc '…'` で実行します

## 第1章　いまの状態を調べる

ここまでの監視の構成は次のとおりです。

```text
Wazuh Manager
    │
    ▼
Wazuh Collector
    │
    ├── PostgreSQLへアラート保存
    │
    └── メトリクス生成（15秒間隔）
             │
             ▼
       Node Exporter
             │
             ▼
       Prometheus
             │
             ▼
       9個の監視ルール
```

### 1.1　サービスとディスク

> **実行先：VM 220**

```bash
echo "===== WAZUH RELATED SERVICES ====="
systemctl list-units --type=service --all --no-pager | grep -Ei 'wazuh|opensearch|indexer|filebeat|dashboard'

echo "===== INSTALLED WAZUH PACKAGES ====="
dpkg-query -W -f='${Package} ${Status} ${Version}\n' 2>/dev/null | grep -Ei 'wazuh|opensearch|filebeat'

echo "===== FILESYSTEM USAGE ====="
df -hT

echo "===== MEMORY ====="
free -h
```

Wazuh Manager・Indexer・Dashboard・Filebeat・Collector はどれも動いていました。ルートのファイルシステムの使用率は 12%、使えるメモリは約 12GiB です。

### 1.2　Manager の中のデーモンとポート

```bash
echo "===== WAZUH MANAGER INTERNAL STATUS ====="
/var/ossec/bin/wazuh-control status

echo "===== SERVICE DETAILS ====="
for s in wazuh-manager wazuh-indexer wazuh-dashboard filebeat; do
  echo "--- $s ---"
  systemctl show "$s" \
    -p ActiveState -p SubState -p MainPID -p ExecMainStatus
done

echo "===== LISTENING PORTS ====="
ss -lntp | grep -E ':(443|55000|5601|9200|9300|1514|1515|514|55000)\b'
```

`wazuh-analysisd`・`wazuh-remoted`（1514）・`wazuh-authd`（1515）などは動いていて、API（55000）・Indexer（9200・9300）・Dashboard（443）も待ち受けていました。`wazuh-clusterd`・`wazuh-maild`・`wazuh-agentlessd` などは止まっていますが、これらは使う機能によって動かないもので、異常ではありません。

### 1.3　HTTP の答え

```bash
echo "===== WAZUH INDEXER HTTP ====="
curl -k -sS -o /dev/null -w 'HTTP_STATUS=%{http_code}\n' \
  --connect-timeout 3 https://127.0.0.1:9200/

echo "===== WAZUH DASHBOARD HTTPS ====="
curl -k -sS -o /dev/null -w 'HTTP_STATUS=%{http_code}\n' \
  --connect-timeout 3 https://127.0.0.1:443/

echo "===== WAZUH API HTTP ====="
curl -sS -o /dev/null -w 'HTTP_STATUS=%{http_code}\n' \
  --connect-timeout 3 http://127.0.0.1:55000/
```

Indexer は 401、Dashboard は 302 でした。API は `http://` だったため答えがなく（`000`）、API は HTTPS で待ち受けているので、HTTPS で確かめ直します。

```bash
echo "===== WAZUH API HTTPS ====="
curl -k -sS -o /dev/null \
  -w 'HTTP_STATUS=%{http_code}\n' \
  --connect-timeout 3 https://127.0.0.1:55000/
```

`HTTP_STATUS=401` でした。3つとも答えています。

### 1.4　いまある監視の道具

```bash
echo "===== AVAILABLE MONITORING TOOLS ====="
for cmd in curl python3 systemctl ss; do
  command -v "$cmd"
done

echo "===== NODE EXPORTER SERVICE ====="
systemctl show prometheus-node-exporter \
  -p ActiveState -p SubState -p MainPID

echo "===== NODE EXPORTER TEXTFILE DIRECTORY ====="
ls -ld /var/lib/prometheus/node-exporter

echo "===== EXISTING TEXTFILE METRICS ====="
find /var/lib/prometheus/node-exporter \
  -maxdepth 1 -type f -name '*.prom' \
  -printf '%f\n' | sort
```

`.prom` は `apt.prom`・`nvme.prom`・`smartmon.prom`・`wazuh_collector.prom` の4つでした。

```bash
echo "===== EXISTING METRICS SCRIPT ====="
sed -n '1,240p' /usr/local/sbin/wazuh-collector-metrics.py

echo "===== NODE EXPORTER STARTUP ====="
systemctl show prometheus-node-exporter -p ExecStart

echo "===== NODE EXPORTER UNIT ====="
systemctl cat prometheus-node-exporter
```

新しいスクリプトも、第33部のスクリプトと同じく root で動かし、数値だけを一時ファイルに書いてから置き換える作りにします。

```bash
echo "===== NODE EXPORTER ARGUMENTS ====="
grep -vE '^[[:space:]]*(#|$)' /etc/default/prometheus-node-exporter

echo "===== TEXTFILE COLLECTOR CONFIGURATION ====="
grep -oE -- '--collector.textfile[^ ]*' \
  /etc/default/prometheus-node-exporter

echo "===== WAZUH MANAGER CONTROL STATUS EXIT ====="
/var/ossec/bin/wazuh-control status >/dev/null 2>&1
echo "WAZUH_CONTROL_EXIT=$?"
```

`wazuh-control status` の終了コードは `1` でした。止まっている任意のデーモンも含めて判定するためで、Manager 全体の異常ではありません。監視では、欠かせないデーモンだけを1つずつ見ます。

```bash
echo "===== NODE EXPORTER PROCESS ARGUMENTS ====="
ps -ww -p 806 -o pid=,user=,args=

echo "===== TEXTFILE COLLECTOR METRICS ====="
curl -fsS http://192.168.0.220:9100/metrics \
  | grep -E '^node_scrape_collector_success\{collector="textfile"\}|^node_textfile_mtime_seconds'

echo "===== NODE EXPORTER VERSION ====="
/usr/bin/prometheus-node-exporter --version
```

`node_scrape_collector_success{collector="textfile"}` は 1 で、4つのファイルとも読まれていました。Node Exporter の起動の引数を変える必要はありません。ディスクやメモリは Node Exporter の標準の数値をそのまま使います。

## 第2章　Wazuh 本体の数値を書き出すスクリプト

構築時は、作る前に承認を取りました。

### 2.1　スクリプトを作る

> **実行先：VM 220**

```bash
cat > /usr/local/sbin/wazuh-platform-metrics.py <<'PY'
#!/usr/bin/python3
import os
import re
import subprocess
import tempfile
from pathlib import Path

OUTPUT_DIR = Path("/var/lib/prometheus/node-exporter")
OUTPUT = OUTPUT_DIR / "wazuh_platform.prom"

REQUIRED_DAEMONS = [
    "wazuh-analysisd",
    "wazuh-remoted",
    "wazuh-syscheckd",
    "wazuh-logcollector",
    "wazuh-modulesd",
    "wazuh-db",
    "wazuh-execd",
    "wazuh-monitord",
    "wazuh-authd",
]

ENDPOINTS = {
    "indexer": {
        "url": "https://127.0.0.1:9200/",
        "expected": {200, 401, 403},
    },
    "dashboard": {
        "url": "https://127.0.0.1:443/",
        "expected": {200, 301, 302, 303, 307, 308},
    },
    "api": {
        "url": "https://127.0.0.1:55000/",
        "expected": {200, 401, 403},
    },
}

def manager_status():
    result = subprocess.run(
        ["/var/ossec/bin/wazuh-control", "status"],
        capture_output=True,
        text=True,
        timeout=10,
        check=False,
    )

    statuses = {}
    for line in result.stdout.splitlines():
        match = re.fullmatch(
            r"(wazuh-[A-Za-z0-9_-]+) is (running|not running)\.\.\.",
            line.strip(),
        )
        if match:
            statuses[match.group(1)] = int(match.group(2) == "running")

    daemon_values = {
        daemon: statuses.get(daemon, 0)
        for daemon in REQUIRED_DAEMONS
    }
    manager_up = int(all(daemon_values.values()))
    return manager_up, daemon_values

def endpoint_status(name, config):
    result = subprocess.run(
        [
            "/usr/bin/curl",
            "--silent",
            "--show-error",
            "--output", "/dev/null",
            "--write-out", "%{http_code}",
            "--insecure",
            "--connect-timeout", "3",
            "--max-time", "5",
            config["url"],
        ],
        capture_output=True,
        text=True,
        timeout=7,
        check=False,
    )

    raw = result.stdout.strip()
    try:
        code = int(raw)
    except (ValueError, TypeError):
        code = 0

    up = int(result.returncode == 0 and code in config["expected"])
    return up, code

def build_metrics():
    manager_up, daemon_values = manager_status()

    lines = [
        "# HELP wazuh_manager_up All required Wazuh Manager daemons are running.",
        "# TYPE wazuh_manager_up gauge",
        f"wazuh_manager_up {manager_up}",
        "# HELP wazuh_manager_daemon_up Required Wazuh Manager daemon state.",
        "# TYPE wazuh_manager_daemon_up gauge",
    ]

    for daemon, value in daemon_values.items():
        lines.append(
            f'wazuh_manager_daemon_up{{daemon="{daemon}"}} {value}'
        )

    for name, config in ENDPOINTS.items():
        up, code = endpoint_status(name, config)
        lines.extend([
            f"# HELP wazuh_{name}_up Endpoint returned an expected HTTP status.",
            f"# TYPE wazuh_{name}_up gauge",
            f"wazuh_{name}_up {up}",
            f"# HELP wazuh_{name}_http_status HTTP status code; zero means no response.",
            f"# TYPE wazuh_{name}_http_status gauge",
            f"wazuh_{name}_http_status {code}",
        ])

    return "\n".join(lines) + "\n"

def main():
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    content = build_metrics()
    fd, temporary = tempfile.mkstemp(
        prefix=".wazuh_platform.", suffix=".tmp", dir=OUTPUT_DIR
    )
    try:
        os.fchmod(fd, 0o644)
        with os.fdopen(fd, "w", encoding="utf-8") as handle:
            handle.write(content)
            handle.flush()
            os.fsync(handle.fileno())
        os.replace(temporary, OUTPUT)
        directory_fd = os.open(OUTPUT_DIR, os.O_RDONLY | os.O_DIRECTORY)
        try:
            os.fsync(directory_fd)
        finally:
            os.close(directory_fd)
    except Exception:
        try:
            os.unlink(temporary)
        except FileNotFoundError:
            pass
        try:
            OUTPUT.unlink()
        except FileNotFoundError:
            pass
        raise

if __name__ == "__main__":
    main()
PY

chmod 0755 /usr/local/sbin/wazuh-platform-metrics.py

echo "===== PYTHON SYNTAX CHECK ====="
python3 -m py_compile /usr/local/sbin/wazuh-platform-metrics.py
echo "SYNTAX_EXIT=$?"

echo "===== SCRIPT PERMISSIONS ====="
stat -c '%A %U:%G %n' /usr/local/sbin/wazuh-platform-metrics.py
```

`SYNTAX_EXIT=0`、`-rwxr-xr-x root:root` でした。長い内容を貼り付けると端末の表示が崩れることがあるため、ファイルの中身を行番号つきで確かめます。

```bash
nl -ba /usr/local/sbin/wazuh-platform-metrics.py
```

150行で、意図どおりの内容でした。

### 2.2　一度だけ動かす

```bash
echo "===== RUN PLATFORM METRICS ====="
/usr/bin/python3 /usr/local/sbin/wazuh-platform-metrics.py
echo "SCRIPT_EXIT=$?"

echo "===== GENERATED METRICS ====="
cat /var/lib/prometheus/node-exporter/wazuh_platform.prom

echo "===== FILE PERMISSIONS ====="
stat -c '%A %U:%G %s bytes %n' \
  /var/lib/prometheus/node-exporter/wazuh_platform.prom
```

`wazuh_manager_up 1`、9つのデーモンがすべて 1、`wazuh_indexer_up 1`（401）、`wazuh_dashboard_up 1`（302）、`wazuh_api_up 1`（401）でした。ファイルは `-rw-r--r-- root:root`、1,446 バイトです。

### 2.3　サービスとタイマー

```bash
cat > /etc/systemd/system/wazuh-platform-metrics.service <<'UNIT'
[Unit]
Description=Export Wazuh Platform health metrics for Node Exporter

[Service]
Type=oneshot
User=root
Group=root
UMask=0022
ExecStart=/usr/bin/python3 /usr/local/sbin/wazuh-platform-metrics.py
TimeoutStartSec=30

NoNewPrivileges=true
PrivateTmp=true
PrivateDevices=true
ProtectSystem=strict
ProtectHome=true
ProtectKernelTunables=true
ProtectKernelModules=true
ProtectControlGroups=true
ProtectHostname=true
ProtectClock=true
RestrictSUIDSGID=true
LockPersonality=true
MemoryDenyWriteExecute=true
RestrictAddressFamilies=AF_UNIX AF_INET AF_INET6

ReadOnlyPaths=/var/ossec
ReadWritePaths=/var/lib/prometheus/node-exporter
UNIT

cat > /etc/systemd/system/wazuh-platform-metrics.timer <<'UNIT'
[Unit]
Description=Periodic Wazuh Platform metrics update

[Timer]
OnBootSec=45s
OnUnitActiveSec=15s
AccuracySec=1s
Unit=wazuh-platform-metrics.service

[Install]
WantedBy=timers.target
UNIT

echo "===== SYSTEMD UNIT VALIDATION ====="
systemd-analyze verify \
  /etc/systemd/system/wazuh-platform-metrics.service \
  /etc/systemd/system/wazuh-platform-metrics.timer
echo "VERIFY_EXIT=$?"

echo "===== CREATED FILES ====="
stat -c '%A %U:%G %n' \
  /etc/systemd/system/wazuh-platform-metrics.service \
  /etc/systemd/system/wazuh-platform-metrics.timer
```

`VERIFY_EXIT=0` でした。こちらも貼り付けの表示が崩れたため、中身を確かめます。

```bash
echo "===== SERVICE UNIT ====="
cat /etc/systemd/system/wazuh-platform-metrics.service

echo "===== TIMER UNIT ====="
cat /etc/systemd/system/wazuh-platform-metrics.timer

echo "===== TIMER UNIT VALIDATION ====="
systemd-analyze verify /etc/systemd/system/wazuh-platform-metrics.timer
echo "TIMER_VERIFY_EXIT=$?"
```

2つとも正しく書かれ、`TIMER_VERIFY_EXIT=0` でした。タイマーを有効にします。

```bash
systemctl daemon-reload
systemctl enable --now wazuh-platform-metrics.timer

echo "===== TIMER STATE ====="
systemctl is-active wazuh-platform-metrics.timer
systemctl is-enabled wazuh-platform-metrics.timer

echo "===== TIMER SCHEDULE ====="
systemctl list-timers wazuh-platform-metrics.timer --no-pager
```

`active`・`enabled` になりました。

## 第3章　タイマーで動かすと失敗した

### 3.1　失敗を見つける

```bash
echo "===== TIMER DETAILS ====="
systemctl show wazuh-platform-metrics.timer \
  -p ActiveState -p SubState -p LastTriggerUSec \
  -p NextElapseUSecRealtime -p Result

echo "===== SERVICE RESULT ====="
systemctl show wazuh-platform-metrics.service \
  -p ActiveState -p SubState -p Result -p ExecMainStatus

echo "===== RECENT SERVICE LOG ====="
journalctl -u wazuh-platform-metrics.service -n 15 --no-pager

echo "===== METRICS FILE UPDATE ====="
stat -c '%y %s bytes %n' \
  /var/lib/prometheus/node-exporter/wazuh_platform.prom
```

サービスは失敗していて、ログには次のエラーがありました。`.prom` ファイルも書き換わっていません。

```text
subprocess.TimeoutExpired:
wazuh-control status timed out after 10 seconds
```

```bash
echo "===== PLATFORM METRICS PROCESSES ====="
ps -eo pid,ppid,stat,etime,args | grep -E '[w]azuh-platform-metrics|[w]azuh-control|[w]azuh-control status'

echo "===== WAZUH MANAGER SERVICE ====="
systemctl show wazuh-manager.service \
  -p ActiveState -p SubState -p MainPID -p Result

echo "===== MANAGER PROCESS SUMMARY ====="
ps -eo stat,comm | grep -E 'wazuh|PID' | head -40
```

Wazuh Manager は `active` / `running` で、9つのデーモンも動いていました。止まっているのは `/bin/sh /var/ossec/bin/wazuh-control status` で、答えを待ったままになっていました。

### 3.2　監視のサービスだけを止める

調べているあいだ、監視のタイマーとサービスだけを止めます。Wazuh Manager や Collector は止めません。

```bash
systemctl stop wazuh-platform-metrics.timer

echo "===== TIMER STATE ====="
systemctl is-active wazuh-platform-metrics.timer

echo "===== METRICS SERVICE STATE ====="
systemctl show wazuh-platform-metrics.service \
  -p ActiveState -p SubState -p Result -p ExecMainStatus

echo "===== REMAINING PROCESSES ====="
ps -eo pid,ppid,stat,etime,args | grep -E '[w]azuh-platform-metrics|[w]azuh-control'
```

タイマーは止まりましたが、すでに動いていたサービス（`activating`）と `wazuh-control status` が残っていました。

```bash
systemctl stop wazuh-platform-metrics.service

echo "===== METRICS SERVICE ====="
systemctl show wazuh-platform-metrics.service \
  -p ActiveState -p SubState -p Result -p ExecMainStatus

echo "===== REMAINING PROCESSES ====="
ps -eo pid,ppid,stat,etime,args | grep -E '[w]azuh-platform-metrics|[w]azuh-control'
```

サービスは `failed` になり、残っているプロセスはなくなりました。

### 3.3　原因を調べる

```bash
echo "===== STATUS IMPLEMENTATION ====="
grep -n -A100 -B20 'status)' /var/ossec/bin/wazuh-control | head -140

echo "===== STATUS RELATED FUNCTIONS ====="
grep -n -E 'status|is_running|pid|timeout|sleep' \
  /var/ossec/bin/wazuh-control | head -100

echo "===== MANAGER PROCESS DETAILS ====="
ps -eo pid,ppid,stat,wchan:24,etime,comm | grep -E 'wazuh|PID'
```

`status` は、最初にロックを取ってから全デーモンを調べる作りでした。

```bash
echo "===== LOCK IMPLEMENTATION ====="
sed -n '35,110p' /var/ossec/bin/wazuh-control

echo "===== STATUS FUNCTION ====="
sed -n '180,235p' /var/ossec/bin/wazuh-control

echo "===== LOCK FILE STATE ====="
ls -la /var/ossec/var/run/wazuh-control* \
  /var/ossec/var/run/*.lock 2>/dev/null
```

ロックを取るのに**最大60秒待つ**作りで、スクリプトの10秒の制限を超えていました。監視から `wazuh-control` を呼ぶ必要はありません。Wazuh 自身がデーモンの状態を調べる方法（PID ファイル）を確かめます。

```bash
echo "===== WAZUH PID FILES ====="
find /var/ossec/var/run -maxdepth 1 -type f \
  -name 'wazuh-*.pid' -printf '%f\n' | sort

echo "===== PSTATUS IMPLEMENTATION ====="
sed -n '460,498p' /var/ossec/bin/wazuh-control

echo "===== START SCRIPT LOCK DIRECTORY ====="
ls -ld /var/ossec/var/start-script-lock 2>&1
```

9つのデーモンすべてに `wazuh-<名前>-<PID>.pid` のファイルがあり、PID はプロセスの一覧と同じでした。`pstatus()` は、PID ファイルを読んで `kill -0` で生きているかを見るだけの処理です。

## 第4章　PID ファイルを見る作りに直す

### 4.1　関数を置き換える

`manager_status()` だけを、PID ファイルと `os.kill(pid, 0)` で調べる作りに置き換えます。HTTP を見る処理と書き出しの処理はそのままです。

先に、次のコマンドでスクリプトのバックアップを取ります。

`cp -a /usr/local/sbin/wazuh-platform-metrics.py /usr/local/sbin/wazuh-platform-metrics.py.pre-pid-check-20261122`

置き換えは、正規表現を使わず、関数の始まりと次の関数の始まりの位置で行います。

> **実行先：VM 220**

```bash
python3 - <<'PY'
from pathlib import Path

path = Path("/usr/local/sbin/wazuh-platform-metrics.py")
source = path.read_text()

start = source.index("def manager_status():")
end = source.index("def endpoint_status(", start)

replacement = '''def manager_status():
    statuses = {}

    for daemon in REQUIRED_DAEMONS:
        running = False
        pid_files = sorted(
            Path("/var/ossec/var/run").glob(f"{daemon}-*.pid")
        )

        for pid_file in pid_files:
            try:
                pid = int(pid_file.read_text().strip())
                if pid > 1:
                    os.kill(pid, 0)
                    running = True
                    break
            except (ValueError, OSError):
                continue

        statuses[daemon] = int(running)

    manager_up = int(all(statuses.values()))
    return manager_up, statuses

'''

path.write_text(source[:start] + replacement + source[end:])
print("REPLACEMENT=SUCCESS")
PY

echo "===== SYNTAX CHECK ====="
python3 -m py_compile /usr/local/sbin/wazuh-platform-metrics.py
echo "SYNTAX_EXIT=$?"

echo "===== UPDATED FUNCTION ====="
sed -n '35,75p' /usr/local/sbin/wazuh-platform-metrics.py
```

`REPLACEMENT=SUCCESS`、`SYNTAX_EXIT=0` でした。

### 4.2　直したスクリプトを試す

タイマーは止めたままにします。

```bash
echo "===== RUN UPDATED METRICS SCRIPT ====="
/usr/bin/python3 /usr/local/sbin/wazuh-platform-metrics.py
echo "SCRIPT_EXIT=$?"

echo "===== MANAGER METRICS ====="
grep -E '^wazuh_manager_' \
  /var/lib/prometheus/node-exporter/wazuh_platform.prom

echo "===== ENDPOINT METRICS ====="
grep -E '^wazuh_(indexer|dashboard|api)_' \
  /var/lib/prometheus/node-exporter/wazuh_platform.prom

echo "===== FILE UPDATE ====="
stat -c '%y %s bytes %n' \
  /var/lib/prometheus/node-exporter/wazuh_platform.prom
```

`SCRIPT_EXIT=0` で、`wazuh_manager_up 1`、9つのデーモンがすべて 1、3つの HTTP もすべて `up 1` でした。

systemd の制限のもとでも動くかを試します。

```bash
systemctl reset-failed wazuh-platform-metrics.service

echo "===== RUN SYSTEMD SERVICE ====="
systemctl start wazuh-platform-metrics.service
echo "START_EXIT=$?"

echo "===== SERVICE RESULT ====="
systemctl show wazuh-platform-metrics.service \
  -p ActiveState -p SubState -p Result -p ExecMainStatus

echo "===== SERVICE LOG ====="
journalctl -u wazuh-platform-metrics.service -n 15 --no-pager

echo "===== METRICS FILE ====="
stat -c '%y %s bytes %n' \
  /var/lib/prometheus/node-exporter/wazuh_platform.prom
```

`START_EXIT=0`、`Result=success`、`ExecMainStatus=0` でした（oneshot なので、終わると `inactive` / `dead` になるのが正常です）。

### 4.3　タイマーを戻す

```bash
systemctl enable --now wazuh-platform-metrics.timer

echo "===== TIMER STATE ====="
systemctl is-active wazuh-platform-metrics.timer
systemctl is-enabled wazuh-platform-metrics.timer

echo "===== TIMER SCHEDULE ====="
systemctl list-timers --all wazuh-platform-metrics.timer --no-pager
```

少し時間をおいて、続けて動いているかを確かめます。

```bash
echo "===== TIMER DETAILS ====="
systemctl show wazuh-platform-metrics.timer \
  -p ActiveState -p SubState -p LastTriggerUSec \
  -p NextElapseUSecRealtime -p Result

echo "===== SERVICE RESULT ====="
systemctl show wazuh-platform-metrics.service \
  -p ActiveState -p SubState -p Result -p ExecMainStatus

echo "===== RECENT LOG ====="
journalctl -u wazuh-platform-metrics.service -n 12 --no-pager

echo "===== METRICS FILE ====="
stat -c '%y %s bytes %n' \
  /var/lib/prometheus/node-exporter/wazuh_platform.prom
```

タイマーは `active` / `waiting`、サービスは `success` で、`.prom` ファイルも15秒ごとに書き換わっていました。

### 4.4　Node Exporter から見えるか

> **注意**：Node Exporter は `127.0.0.1` ではなく `192.168.0.220:9100` で待ち受けています。`http://127.0.0.1:9100/metrics` ではつながりません。

```bash
echo "===== NODE EXPORTER PLATFORM METRICS ====="
curl -fsS http://192.168.0.220:9100/metrics \
  | grep -E '^wazuh_(manager|indexer|dashboard|api)_'
```

`wazuh_manager_up`・9つの `wazuh_manager_daemon_up`・`wazuh_indexer_up`・`wazuh_dashboard_up`・`wazuh_api_up` などが表示されました。

## 第5章　Prometheus に取り込む

### 5.1　取り込まれたか

> **実行先：pve**（`root@pve:~#` で実行します。VM 220 では `pct` は使えません）

```bash
pct exec 103 -- bash -lc '
echo "===== PROMETHEUS TARGET ====="
curl -fsS "http://127.0.0.1:9090/api/v1/query?query=up%7Bjob%3D%22security-core%22%7D"

echo
echo "===== WAZUH MANAGER ====="
curl -fsS "http://127.0.0.1:9090/api/v1/query?query=wazuh_manager_up"

echo
echo "===== WAZUH INDEXER ====="
curl -fsS "http://127.0.0.1:9090/api/v1/query?query=wazuh_indexer_up"

echo
echo "===== WAZUH DASHBOARD ====="
curl -fsS "http://127.0.0.1:9090/api/v1/query?query=wazuh_dashboard_up"

echo
echo "===== WAZUH API ====="
curl -fsS "http://127.0.0.1:9090/api/v1/query?query=wazuh_api_up"
echo
'
```

すべて `status=success` で値は `1`、`job="security-core"`・`instance="192.168.0.220:9100"` で取り込まれていました。Prometheus の設定は変えていません。

```bash
pct exec 103 -- bash -lc '
echo "===== WAZUH MANAGER DAEMON METRICS ====="
curl -fsS -G "http://127.0.0.1:9090/api/v1/query" \
  --data-urlencode "query=wazuh_manager_daemon_up"

echo
echo "===== DAEMON METRIC COUNT ====="
curl -fsS -G "http://127.0.0.1:9090/api/v1/query" \
  --data-urlencode "query=count(wazuh_manager_daemon_up)"
echo
'
```

`wazuh_manager_daemon_up` は9本あり、すべて 1、`count(wazuh_manager_daemon_up)` は `9` でした。

## 第6章　Wazuh 本体用のアラートのルール

構築時は、ルールを足す前に承認を取りました。

### 6.1　いまのルール

```bash
pct exec 103 -- bash -lc '
echo "===== EXISTING WAZUH COLLECTOR RULES ====="
cat /etc/prometheus/rules/wazuh-collector-alerts.yml

echo
echo "===== REGISTERED RULE FILES ====="
grep -n -A5 -B2 "rule_files:" /etc/prometheus/prometheus.yml
'
```

Collector 用のルール（第33部）の名前の付け方とラベルに合わせ、別のファイル `/etc/prometheus/rules/wazuh-platform-alerts.yml` に足します。`rule_files` は `/etc/prometheus/rules/*.yml` なので、Prometheus の設定は変えなくても読み込まれます。

### 6.2　ルールのファイル

| ルール | 条件 | 重要度 |
|---|---|---|
| `WazuhManagerDown` | Manager が止まった状態が1分 | critical |
| `WazuhManagerDaemonDown` | 欠かせないデーモンが止まった状態が1分 | critical |
| `WazuhIndexerDown` | Indexer が答えない状態が1分 | critical |
| `WazuhDashboardDown` | Dashboard が答えない状態が1分 | warning |
| `WazuhAPIDown` | API が答えない状態が1分 | critical |
| `WazuhPlatformMetricsMissing` | 数値が届かない状態が1分 | critical |
| `WazuhPlatformMetricsStale` | `.prom` が60秒以上書き換わらない | critical |

同じ名前のファイルがあれば、上書きせずに止まります。

```bash
pct exec 103 -- bash -lc '
FILE=/etc/prometheus/rules/wazuh-platform-alerts.yml

if [ -e "$FILE" ]; then
    echo "ERROR: File already exists; refusing to overwrite."
    stat "$FILE"
else
    cat > "$FILE" <<'"'"'YAML'"'"'
groups:
  - name: wazuh-platform
    interval: 15s
    rules:
      - alert: WazuhManagerDown
        expr: wazuh_manager_up{job="security-core"} == 0
        for: 1m
        labels:
          severity: critical
          component: wazuh-manager
        annotations:
          summary: "Wazuh Manager is not running"
          description: "Wazuh Manager has been unavailable for at least 1 minute."

      - alert: WazuhManagerDaemonDown
        expr: wazuh_manager_daemon_up{job="security-core"} == 0
        for: 1m
        labels:
          severity: critical
          component: wazuh-manager
        annotations:
          summary: "A required Wazuh Manager daemon is down"
          description: "A required Wazuh Manager daemon has been down for at least 1 minute. Check the daemon label."

      - alert: WazuhIndexerDown
        expr: wazuh_indexer_up{job="security-core"} == 0
        for: 1m
        labels:
          severity: critical
          component: wazuh-indexer
        annotations:
          summary: "Wazuh Indexer is unreachable"
          description: "Wazuh Indexer health endpoint has failed for at least 1 minute."

      - alert: WazuhDashboardDown
        expr: wazuh_dashboard_up{job="security-core"} == 0
        for: 1m
        labels:
          severity: warning
          component: wazuh-dashboard
        annotations:
          summary: "Wazuh Dashboard is unreachable"
          description: "Wazuh Dashboard endpoint has failed for at least 1 minute."

      - alert: WazuhAPIDown
        expr: wazuh_api_up{job="security-core"} == 0
        for: 1m
        labels:
          severity: critical
          component: wazuh-api
        annotations:
          summary: "Wazuh API is unreachable"
          description: "Wazuh API endpoint has failed for at least 1 minute."

      - alert: WazuhPlatformMetricsMissing
        expr: absent(wazuh_manager_up{job="security-core"}) or absent(wazuh_indexer_up{job="security-core"}) or absent(wazuh_dashboard_up{job="security-core"}) or absent(wazuh_api_up{job="security-core"})
        for: 1m
        labels:
          severity: critical
          component: wazuh-platform
        annotations:
          summary: "Wazuh Platform metrics are missing"
          description: "One or more Wazuh Platform health metrics have been absent from Prometheus for at least 1 minute."

      - alert: WazuhPlatformMetricsStale
        expr: time() - node_textfile_mtime_seconds{job="security-core",file="/var/lib/prometheus/node-exporter/wazuh_platform.prom"} > 60
        for: 0m
        labels:
          severity: critical
          component: wazuh-platform
        annotations:
          summary: "Wazuh Platform metrics file is stale"
          description: "The Wazuh Platform metrics textfile has not been updated for more than 60 seconds."
YAML
    echo "FILE_CREATED=$?"
    chmod 0644 "$FILE"
    echo "===== FILE DETAILS ====="
    stat -c "%A %U:%G %s bytes %n" "$FILE"
fi
'
```

`-rw-r--r-- root:root 2823 bytes` で作られました。

### 6.3　検査して読み込ませる

```bash
pct exec 103 -- bash -lc '
echo "===== PLATFORM RULE VALIDATION ====="
promtool check rules /etc/prometheus/rules/wazuh-platform-alerts.yml
echo "PLATFORM_RULE_EXIT=$?"

echo
echo "===== FULL PROMETHEUS CONFIG VALIDATION ====="
promtool check config /etc/prometheus/prometheus.yml
echo "CONFIG_EXIT=$?"
'
```

Wazuh 本体のルールは `SUCCESS: 7 rules found`、設定全体の検査でも Collector のルール（9）と2つのファイルが読めて、終了コードはすべて 0 でした。

```bash
pct exec 103 -- bash -lc '
echo "===== PROMETHEUS RELOAD ====="
systemctl reload prometheus
echo "RELOAD_EXIT=$?"

echo
echo "===== SERVICE STATUS ====="
systemctl is-active prometheus

echo
echo "===== MAIN PID ====="
systemctl show prometheus -p MainPID

echo
echo "===== RECENT LOG ====="
journalctl -u prometheus -n 15 --no-pager
'
```

`RELOAD_EXIT=0`、Prometheus は `active` で、PID は `98` のまま変わらず、`Completed loading of configuration file` が出ました。

### 6.4　16のルールを確かめる

```bash
pct exec 103 -- bash -lc '
echo "===== WAZUH ALERT RULES ====="
curl -fsS "http://127.0.0.1:9090/api/v1/rules" \
  | python3 -c "
import json,sys
data=json.load(sys.stdin)
groups=data.get(\"data\",{}).get(\"groups\",[])
for group in groups:
    if group.get(\"name\", \"\").startswith(\"wazuh-\"):
        rules=group.get(\"rules\",[])
        print(\"GROUP:\", group[\"name\"])
        for rule in rules:
            print(
                rule.get(\"name\"),
                \"health=\" + str(rule.get(\"health\")),
                \"state=\" + str(rule.get(\"state\"))
            )
        print(\"COUNT:\", len(rules))
"

echo
echo "===== ACTIVE ALERT COUNT ====="
curl -fsS "http://127.0.0.1:9090/api/v1/alerts" \
  | python3 -c "
import json,sys
data=json.load(sys.stdin)
alerts=data.get(\"data\",{}).get(\"alerts\",[])
print(\"ACTIVE_ALERT_COUNT:\",len(alerts))
"
'
```

| グループ | ルールの数 | 状態 |
|---|---:|---|
| `wazuh-collector` | 9 | すべて `health=ok`・`state=inactive` |
| `wazuh-platform` | 7 | すべて `health=ok`・`state=inactive` |

`ACTIVE_ALERT_COUNT: 0` でした。`inactive` は、いまはどのルールの条件にも当たっていないということです。

## おわりに

第34部で、Wazuh 本体の状態も Prometheus で見張れるようにしました。

| 項目 | 結果 |
|---|---|
| スクリプト | `/usr/local/sbin/wazuh-platform-metrics.py`（root、`0755`）。バックアップ `wazuh-platform-metrics.py.pre-pid-check-20261122` |
| Manager の調べ方 | `wazuh-control status` ではなく、PID ファイルと `kill -0`（Wazuh のロックに触れない） |
| 出力 | `/var/lib/prometheus/node-exporter/wazuh_platform.prom` |
| 定期実行 | `wazuh-platform-metrics.service`（oneshot）と `.timer`（15秒ごと） |
| Prometheus | 設定は変えずに取り込み。ルールのファイル `/etc/prometheus/rules/wazuh-platform-alerts.yml`（7つ） |
| ルールの合計 | Collector 9 ＋ Wazuh 本体 7 ＝ 16、すべて `ok`・`inactive`、発報 0 |
| 通知 | Alertmanager は未設定 |

次の第35部では、本番のサービスを止めずに、試験用のデータでルールが正しく発報するかを試し、本番の値も確かめます。

# 第35部　アラートのルールの試験と本番での確認
## はじめに

### 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第2巻の第35部です。第33部・第34部で、Collector 用の9つと Wazuh 本体用の7つ、あわせて16のアラートのルールを Prometheus に入れました。ただし、いまは異常がないので、ルールが本当に発報するかはまだわかりません。

ここでは、**本番のサービスを止めずに**ルールを試します。Prometheus の `promtool test rules` は、試験用の時系列のデータをファイルに書いておき、そのデータでルールを評価して、決めておいた結果と比べる道具です。

1. Wazuh 本体用の7つのルールについて、正常のときに発報しないこと、異常のときに発報することを試す
2. 本番の Prometheus で、実際の値と16のルールの状態を確かめる

### 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **pve**：Proxmox のホスト（root）。LXC 103（`lxc-prometheus`）の中のコマンドは `pct exec 103 -- …` で実行します

## 第1章　ルールの試験の準備

### 1.1　promtool の機能

> **実行先：pve**

```bash
pct exec 103 -- bash -lc '
echo "===== PROMETHEUS VERSION ====="
promtool --version

echo
echo "===== RULE TEST HELP ====="
promtool test rules --help
'
```

promtool は 3.12.0 で、`test rules` が使えます。

### 1.2　試験のファイル

7つのルールを、次の4つの場面で試します。

| 場面 | 入れるデータ | 決めておく結果 |
|---|---|---|
| `normal-no-alerts` | すべて 1、`.prom` も新しい | 7つとも発報しない |
| `service-down-alerts` | Manager・デーモン・Indexer・Dashboard・API がすべて 0 | 5つのルールが発報する |
| `metrics-missing-alert` | API の数値だけがない | `WazuhPlatformMetricsMissing` が発報する |
| `metrics-stale-alert` | `.prom` の更新時刻が古い | `WazuhPlatformMetricsStale` が発報する |

試験のファイルは `/tmp` に置き、本番のルールのファイルは変えません。

```bash
pct exec 103 -- bash -lc '
cat > /tmp/wazuh-platform-alerts.test.yml <<'"'"'YAML'"'"'
rule_files:
  - /etc/prometheus/rules/wazuh-platform-alerts.yml

evaluation_interval: 15s

tests:
  - name: normal-no-alerts
    interval: 15s
    input_series:
      - series: wazuh_manager_up{job="security-core"}
        values: "1+0x8"
      - series: wazuh_manager_daemon_up{job="security-core",daemon="wazuh-analysisd"}
        values: "1+0x8"
      - series: wazuh_indexer_up{job="security-core"}
        values: "1+0x8"
      - series: wazuh_dashboard_up{job="security-core"}
        values: "1+0x8"
      - series: wazuh_api_up{job="security-core"}
        values: "1+0x8"
      - series: node_textfile_mtime_seconds{job="security-core",file="/var/lib/prometheus/node-exporter/wazuh_platform.prom"}
        values: "120+0x8"
    alert_rule_test:
      - eval_time: 2m
        alertname: WazuhManagerDown
        exp_alerts: []
      - eval_time: 2m
        alertname: WazuhManagerDaemonDown
        exp_alerts: []
      - eval_time: 2m
        alertname: WazuhIndexerDown
        exp_alerts: []
      - eval_time: 2m
        alertname: WazuhDashboardDown
        exp_alerts: []
      - eval_time: 2m
        alertname: WazuhAPIDown
        exp_alerts: []
      - eval_time: 2m
        alertname: WazuhPlatformMetricsMissing
        exp_alerts: []
      - eval_time: 2m
        alertname: WazuhPlatformMetricsStale
        exp_alerts: []

  - name: service-down-alerts
    interval: 15s
    input_series:
      - series: wazuh_manager_up{job="security-core"}
        values: "0+0x8"
      - series: wazuh_manager_daemon_up{job="security-core",daemon="wazuh-analysisd"}
        values: "0+0x8"
      - series: wazuh_indexer_up{job="security-core"}
        values: "0+0x8"
      - series: wazuh_dashboard_up{job="security-core"}
        values: "0+0x8"
      - series: wazuh_api_up{job="security-core"}
        values: "0+0x8"
    alert_rule_test:
      - eval_time: 1m
        alertname: WazuhManagerDown
        exp_alerts:
          - exp_labels:
              job: security-core
              severity: critical
              component: wazuh-manager
      - eval_time: 1m
        alertname: WazuhManagerDaemonDown
        exp_alerts:
          - exp_labels:
              job: security-core
              daemon: wazuh-analysisd
              severity: critical
              component: wazuh-manager
      - eval_time: 1m
        alertname: WazuhIndexerDown
        exp_alerts:
          - exp_labels:
              job: security-core
              severity: critical
              component: wazuh-indexer
      - eval_time: 1m
        alertname: WazuhDashboardDown
        exp_alerts:
          - exp_labels:
              job: security-core
              severity: warning
              component: wazuh-dashboard
      - eval_time: 1m
        alertname: WazuhAPIDown
        exp_alerts:
          - exp_labels:
              job: security-core
              severity: critical
              component: wazuh-api

  - name: metrics-missing-alert
    interval: 15s
    input_series:
      - series: wazuh_manager_up{job="security-core"}
        values: "1+0x8"
      - series: wazuh_indexer_up{job="security-core"}
        values: "1+0x8"
      - series: wazuh_dashboard_up{job="security-core"}
        values: "1+0x8"
    alert_rule_test:
      - eval_time: 1m
        alertname: WazuhPlatformMetricsMissing
        exp_alerts:
          - exp_labels:
              job: security-core
              severity: critical
              component: wazuh-platform

  - name: metrics-stale-alert
    interval: 15s
    input_series:
      - series: node_textfile_mtime_seconds{job="security-core",file="/var/lib/prometheus/node-exporter/wazuh_platform.prom"}
        values: "0+0x8"
    alert_rule_test:
      - eval_time: 2m
        alertname: WazuhPlatformMetricsStale
        exp_alerts:
          - exp_labels:
              job: security-core
              file: /var/lib/prometheus/node-exporter/wazuh_platform.prom
              severity: critical
              component: wazuh-platform
YAML

echo "===== TEST FILE SYNTAX CHECK ====="
python3 -c "import yaml; yaml.safe_load(open(\"/tmp/wazuh-platform-alerts.test.yml\")); print(\"YAML_SYNTAX=OK\")"
echo "===== TEST FILE DETAILS ====="
stat -c "%A %U:%G %s bytes %n" /tmp/wazuh-platform-alerts.test.yml
'
```

ファイルは `-rw-r--r-- root:root 4001 bytes` で作られました。最後の Python での YAML の確かめは、LXC 103 に `python3-yaml` が入っていないため `ModuleNotFoundError: No module named 'yaml'` になりますが、問題ありません。YAML の読み込みは、次の `promtool test rules` が行います（パッケージは足しません）。

## 第2章　ルールを試す

### 2.1　1回目

```bash
pct exec 103 -- bash -lc '
echo "===== PROMETHEUS RULE UNIT TEST ====="
promtool test rules /tmp/wazuh-platform-alerts.test.yml
echo "PROMTOOL_TEST_EXIT=$?"
'
```

`FAILED`（`PROMTOOL_TEST_EXIT=1`）でした。中身を見ると、**7つの異常のルールはどれも期待どおりに発報していて**、正常の場面の「発報しない」も合っていました。合わなかったのは、試験のファイルで `exp_annotations`（`summary`・`description`）を書いていなかったためです。promtool は、実際のアラートに付く注釈まで比べます。

### 2.2　期待する注釈を足す

まず、試験のファイルの該当の部分を読みます。

```bash
pct exec 103 -- bash -lc '
echo "===== TEST FILE: ALERT EXPECTATIONS ====="
grep -n -A12 -B2 "alertname:\|exp_alerts:" /tmp/wazuh-platform-alerts.test.yml
'
```

異常の場面の期待値は `exp_labels` の下にあります。それと同じ高さに `exp_annotations` を足します。正常の場面の `exp_alerts: []` はそのままです。注釈の文は、本番のルール（第34部）と同じものにします。

```bash
pct exec 103 -- bash -lc '
python3 - <<'"'"'PY'"'"'
from pathlib import Path

p = Path("/tmp/wazuh-platform-alerts.test.yml")
lines = p.read_text().splitlines()

annotations = {
    "WazuhManagerDown": (
        "Wazuh Manager is not running",
        "Wazuh Manager has been unavailable for at least 1 minute."
    ),
    "WazuhManagerDaemonDown": (
        "A required Wazuh Manager daemon is down",
        "A required Wazuh Manager daemon has been down for at least 1 minute. Check the daemon label."
    ),
    "WazuhIndexerDown": (
        "Wazuh Indexer is unreachable",
        "Wazuh Indexer health endpoint has failed for at least 1 minute."
    ),
    "WazuhDashboardDown": (
        "Wazuh Dashboard is unreachable",
        "Wazuh Dashboard endpoint has failed for at least 1 minute."
    ),
    "WazuhAPIDown": (
        "Wazuh API is unreachable",
        "Wazuh API endpoint has failed for at least 1 minute."
    ),
    "WazuhPlatformMetricsMissing": (
        "Wazuh Platform metrics are missing",
        "One or more Wazuh Platform health metrics have been absent from Prometheus for at least 1 minute."
    ),
    "WazuhPlatformMetricsStale": (
        "Wazuh Platform metrics file is stale",
        "The Wazuh Platform metrics textfile has not been updated for more than 60 seconds."
    ),
}

out = []
current = None
added = set()

for line in lines:
    out.append(line)
    stripped = line.strip()

    if stripped.startswith("alertname: "):
        current = stripped.split(": ", 1)[1]

    if current in annotations and stripped.startswith("component: "):
        summary, description = annotations[current]
        out.extend([
            "            exp_annotations:",
            "              summary: " + summary,
            "              description: " + description
        ])
        added.add(current)
        current = None

missing = set(annotations) - added
if missing:
    raise RuntimeError("Could not update: " + ", ".join(sorted(missing)))

p.write_text("\n".join(out) + "\n")
print("ANNOTATIONS_ADDED:", len(added))
PY

echo "===== ANNOTATION COUNT ====="
grep -c "exp_annotations:" /tmp/wazuh-platform-alerts.test.yml
echo "===== UPDATED EXPECTATIONS ====="
grep -n -A8 "alertname: WazuhManagerDown" /tmp/wazuh-platform-alerts.test.yml
'
```

`ANNOTATIONS_ADDED: 7`、`exp_annotations:` の数も `7` でした。

### 2.3　2回目

1回目と同じコマンドで試します。

```bash
pct exec 103 -- bash -lc '
echo "===== PROMETHEUS RULE UNIT TEST ====="
promtool test rules /tmp/wazuh-platform-alerts.test.yml
echo "PROMTOOL_TEST_EXIT=$?"
'
```

```text
===== PROMETHEUS RULE UNIT TEST =====
  SUCCESS

PROMTOOL_TEST_EXIT=0
```

| 試したこと | 結果 |
|---|---|
| 正常のときに発報しない（7つ） | 合格 |
| Manager の停止 | 合格 |
| Manager のデーモンの停止 | 合格 |
| Indexer の停止 | 合格 |
| Dashboard の停止 | 合格 |
| API の停止 | 合格 |
| 数値が届かない | 合格 |
| `.prom` が古い | 合格 |

これは試験用のデータによる試験で、本番のサービスや数値は変えていません。

## 第3章　本番の値を確かめる

### 3.1　Wazuh 本体と16のルール

本番の Prometheus に、いま集めている値を問い合わせます（読み取りだけ）。

> **注意**：Python の中の文字列に `'` を使うと、`pct exec 103 -- python3 -c '…'` の外側の `'` とぶつかって、途中から bash のコマンドとして実行されてしまいます（`syntax error near unexpected token` が並びます）。次のコマンドは、Python の中で `'` を使わない形にしています。入力が `>` の続きの状態で止まったら、`Ctrl+C` で抜けてから実行します。

```bash
pct exec 103 -- python3 -c '
import json, urllib.request, urllib.parse

base = "http://127.0.0.1:9090"

def get(path, params=None):
    url = base + path
    if params:
        url += "?" + urllib.parse.urlencode(params)
    with urllib.request.urlopen(url, timeout=5) as r:
        return json.load(r)["data"]

def query(expr):
    return get("/api/v1/query", {"query": expr})["result"]

print("===== SECURITY-CORE SCRAPE =====")
for x in query("up{job=\"security-core\"}"):
    print(x["metric"].get("instance"), "UP=", x["value"][1])

print("===== WAZUH PLATFORM HEALTH =====")
for metric in ["wazuh_manager_up", "wazuh_indexer_up", "wazuh_dashboard_up", "wazuh_api_up"]:
    for x in query(metric + "{job=\"security-core\"}"):
        print(metric, "=", x["value"][1])

print("===== MANAGER DAEMONS =====")
daemons = query("wazuh_manager_daemon_up{job=\"security-core\"}")
print("DAEMON_COUNT:", len(daemons))
for x in sorted(daemons, key=lambda x: x["metric"].get("daemon", "")):
    print(x["metric"].get("daemon"), "=", x["value"][1])

print("===== PLATFORM METRICS AGE =====")
expr = "time() - node_textfile_mtime_seconds{job=\"security-core\",file=\"/var/lib/prometheus/node-exporter/wazuh_platform.prom\"}"
for x in query(expr):
    print("AGE_SECONDS:", x["value"][1])

print("===== LOADED ALERT RULES =====")
rules = get("/api/v1/rules", {"type": "alert"})
total = 0
for group in rules["groups"]:
    total += len(group["rules"])
    print("GROUP:", group["name"], "RULES:", len(group["rules"]))
    for rule in group["rules"]:
        print(rule["name"], "health=", rule.get("health"), "state=", rule.get("state"))
print("TOTAL_ALERT_RULES:", total)

print("===== ACTIVE ALERTS =====")
alerts = get("/api/v1/alerts")["alerts"]
active = [a for a in alerts if a.get("state") == "firing"]
print("FIRING_ALERT_COUNT:", len(active))
for alert in active:
    print(alert.get("labels", {}).get("alertname"), alert.get("labels", {}))
'
```

| 項目 | 実際の値 |
|---|---|
| Node Exporter（`192.168.0.220:9100`） | `UP= 1` |
| Wazuh Manager・Indexer・Dashboard・API | すべて `1` |
| Manager のデーモン | 9つすべて `1` |
| `wazuh_platform.prom` の古さ | 約16.3秒 |
| アラートのルール | 16（すべて `health=ok`・`state=inactive`） |
| 発報中のアラート | 0 |

### 3.2　Collector の値

```bash
pct exec 103 -- python3 -c '
import json, urllib.request, urllib.parse

base = "http://127.0.0.1:9090"
metrics = [
    "wazuh_collector_service_up",
    "wazuh_collector_restarts_total",
    "wazuh_collector_state_valid",
    "wazuh_collector_inode_match",
    "wazuh_collector_unread_bytes",
    "wazuh_collector_state_mtime_seconds",
]

for metric in metrics:
    params = urllib.parse.urlencode({"query": metric + "{job=\"security-core\"}"})
    url = base + "/api/v1/query?" + params
    with urllib.request.urlopen(url, timeout=5) as r:
        result = json.load(r)["data"]["result"]
    print("===== " + metric + " =====")
    if not result:
        print("MISSING")
    for item in result:
        print("value=", item["value"][1])
'
```

| メトリクス | 実際の値 |
|---|---:|
| `wazuh_collector_service_up` | 1 |
| `wazuh_collector_restarts_total` | 0 |
| `wazuh_collector_state_valid` | 1 |
| `wazuh_collector_inode_match` | 1 |
| `wazuh_collector_unread_bytes` | 0 |
| `wazuh_collector_state_mtime_seconds` | 取れている |

## おわりに

第35部で、アラートのルールを試し、本番の値を確かめました。

| 項目 | 結果 |
|---|---|
| 試験のファイル | `/tmp/wazuh-platform-alerts.test.yml`（本番のルールは変えていない） |
| ルールの試験 | `promtool test rules` で `SUCCESS`（正常の7項目・異常の7項目） |
| 1回目の失敗の理由 | 試験のファイルに期待する注釈（`exp_annotations`）がなかった |
| 本番の値 | Wazuh 本体・9つのデーモン・Collector とも正常 |
| ルール | 16すべて `ok`・`inactive`、発報 0 |
| 通知 | Alertmanager は未設定（意図して保留） |

これで、Wazuh・Collector・Prometheus のルールまでの監視の基盤ができました。次の第36部では、イベントを保存している PostgreSQL を、読み取りだけで点検します。

# 第36部　PostgreSQLの点検
## はじめに

### 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第2巻の第36部です。第35部までで、Wazuh・Collector・Prometheus のルールまでの監視の基盤ができました。ここでは、Collector がイベントを保存している **PostgreSQL**（LXC 109、192.168.0.151、データベース `security_workbench`、テーブル `incident.alert_events`）を、**読み取りだけで**点検します。

| 点検すること | 結果 |
|---|---|
| つながるか | 正常 |
| Collector のロール（`wazuh_collector`）の権限 | INSERT だけ。管理者の権限なし |
| テーブルの形（主キー・インデックス・制約） | 正常 |
| データの中身（重複・形の誤り） | 55,811 件、異常 0 |
| 取り込みの遅れ | 直近30分は平均 0.86 秒 |
| 容量・VACUUM・接続の数 | 正常 |
| WAL・チェックポイント | 正常。WAL のアーカイブは未設定 |
| バックアップ | **PostgreSQL のバックアップが見当たらない** |

最後の項目が、次の第37部で扱う課題になります。

### 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 220**：security-core（root）
  - **postgresql**：LXC 109（192.168.0.151、root）。SQL は `sudo -u postgres psql …` で実行します

## 第1章　接続と Collector の設定

### 1.1　つながるか

> **実行先：VM 220**

```bash
echo "===== POSTGRESQL CONNECTIVITY ====="
pg_isready -h 192.168.0.151 -p 5432 -t 5
echo "PG_ISREADY_EXIT=$?"
```

```text
192.168.0.151:5432 - accepting connections
PG_ISREADY_EXIT=0
```

### 1.2　Collector がつなぐ先

Collector の `DB_CONFIG` から、接続先の項目だけを取り出します。`DB_CONFIG` には環境変数などを参照する値もあるため、ファイルを Python の構文として読み、決まった項目（`host`・`hostaddr`・`port`・`dbname`・`database`・`user`）の値だけを表示します。パスワードなどは表示しません。

```bash
python3 - <<'PY'
import ast
from pathlib import Path

p = Path("/usr/local/lib/wazuh-collector/collector.py")
tree = ast.parse(p.read_text())

safe_keys = {"host", "hostaddr", "port", "dbname", "database", "user"}

for node in tree.body:
    if not isinstance(node, ast.Assign):
        continue
    if not any(isinstance(t, ast.Name) and t.id == "DB_CONFIG" for t in node.targets):
        continue

    if not isinstance(node.value, ast.Dict):
        print("DB_CONFIG is not a literal dictionary")
        break

    print("===== SAFE DB CONFIGURATION =====")
    for key_node, value_node in zip(node.value.keys, node.value.values):
        if not isinstance(key_node, ast.Constant):
            continue
        key = key_node.value
        if key not in safe_keys:
            continue

        if isinstance(value_node, ast.Constant):
            value = value_node.value
        elif isinstance(value_node, ast.Name):
            value = "<dynamic reference: " + value_node.id + ">"
        else:
            value = "<dynamic expression>"

        print(f"{key} = {value}")
    break
else:
    print("DB_CONFIG assignment not found")
PY
```

```text
===== SAFE DB CONFIGURATION =====
host = postgresql.neomedia.mydns.jp
hostaddr = 192.168.0.151
port = 5432
dbname = security_workbench
user = wazuh_collector
```

## 第2章　テーブルと権限

### 2.1　テーブルの形

> **実行先：postgresql**

```bash
sudo -u postgres psql -X -d security_workbench -P pager=off -c '\d+ incident.alert_events'
```

| 項目 | 結果 |
|---|---|
| 主キー | `event_id`（同じイベントを二重に入れられない） |
| インデックス | 5つ |
| CHECK 制約 | 3つ（`rule_level` は 0〜16、`srcport` は 0〜65535、`mitre` は JSON のオブジェクト） |
| 生のログの列 | なし（`full_log` などは持たず、決まった項目だけを保存する作り） |

### 2.2　Collector のロールの権限

```bash
sudo -u postgres psql -X -d security_workbench -P pager=off -c "
SELECT
    current_user AS inspected_by,
    has_schema_privilege('wazuh_collector', 'incident', 'USAGE') AS schema_usage,
    has_table_privilege('wazuh_collector', 'incident.alert_events', 'INSERT') AS can_insert,
    has_table_privilege('wazuh_collector', 'incident.alert_events', 'SELECT') AS can_select,
    has_table_privilege('wazuh_collector', 'incident.alert_events', 'UPDATE') AS can_update,
    has_table_privilege('wazuh_collector', 'incident.alert_events', 'DELETE') AS can_delete;
"
```

```text
 inspected_by | schema_usage | can_insert | can_select | can_update | can_delete
--------------+--------------+------------+------------+------------+------------
 postgres     | t            | t          | f          | f          | f
```

Collector はイベントを書き込めますが、すでにあるデータを読む・変える・消すことはできません。Collector が乗っ取られても、保存済みのイベントを書き換えられにくくする大事な守りです。

```bash
sudo -u postgres psql -X -d security_workbench -P pager=off -c "
SELECT
    rolname,
    rolsuper AS is_superuser,
    rolinherit AS inherits_roles,
    rolcreaterole AS can_create_roles,
    rolcreatedb AS can_create_databases,
    rolcanlogin AS can_login,
    rolreplication AS can_replicate,
    rolbypassrls AS bypasses_row_security
FROM pg_roles
WHERE rolname = 'wazuh_collector';
"
```

`can_login` だけが `t` で、スーパーユーザー・ロールの継承・ロールや DB を作る権限・複製・RLS を超える権限は、すべて `f` でした。この権限は変えません。

## 第3章　データの中身

### 3.1　形の誤りと重複

個々のイベント（IP アドレスやエージェントの名前など）は表示せず、集計の値だけを見ます。

```bash
sudo -u postgres psql -X -d security_workbench -P pager=off -c "
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT event_id) AS unique_event_ids,
    COUNT(*) FILTER (WHERE rule_level < 0 OR rule_level > 16) AS invalid_rule_levels,
    COUNT(*) FILTER (WHERE srcport < 0 OR srcport > 65535) AS invalid_source_ports,
    COUNT(*) FILTER (WHERE jsonb_typeof(mitre) <> 'object') AS invalid_mitre_objects,
    COUNT(*) FILTER (WHERE cardinality(rule_groups) = 0) AS empty_rule_groups,
    COUNT(*) FILTER (WHERE event_timestamp > now() + interval '5 minutes') AS future_events,
    COUNT(*) FILTER (WHERE ingested_at < event_timestamp) AS negative_ingestion_lag,
    ROUND(
        EXTRACT(EPOCH FROM (now() - MAX(ingested_at)))::numeric,
        2
    ) AS latest_ingestion_age_seconds,
    ROUND(
        AVG(EXTRACT(EPOCH FROM (ingested_at - event_timestamp)))::numeric,
        3
    ) AS avg_ingestion_lag_seconds
FROM incident.alert_events;
"
```

| 項目 | 結果 |
|---|---:|
| 件数 | 55,811 |
| 異なる `event_id` | 55,811 |
| ルールのレベル・送信元のポート・MITRE の形の誤り | 0 |
| ルールのグループが空 | 0 |
| 未来の日時・取り込みが先になっている | 0 |
| 最後の取り込みからの時間 | 137.03 秒 |
| 取り込みの遅れの平均 | 19,468.776 秒 |

平均の遅れが約5時間半と大きく出ていますが、第32部で過去のアーカイブをあとから入れた分が平均を押し上げていると考えられます。期間ごとに分けて見ます。

### 3.2　期間ごとの取り込みの遅れ

> **メモ**：PostgreSQL では、同じ SELECT の中で付けた別名（`ingestion_period`）を、`ORDER BY` の中の `CASE` から参照できません（`column "ingestion_period" does not exist` になります）。次のコマンドは、先に CTE（`WITH`）で期間を決めてから集計しています。

```bash
sudo -u postgres psql -X -d security_workbench -P pager=off -c "
WITH classified AS (
    SELECT
        CASE
            WHEN ingested_at >= now() - interval '30 minutes' THEN 'last_30m'
            WHEN ingested_at >= now() - interval '24 hours' THEN 'last_24h'
            ELSE 'older'
        END AS ingestion_period,
        EXTRACT(EPOCH FROM (ingested_at - event_timestamp)) AS lag_seconds
    FROM incident.alert_events
)
SELECT
    ingestion_period,
    COUNT(*) AS records,
    ROUND(AVG(lag_seconds)::numeric, 2) AS avg_lag_seconds,
    ROUND(percentile_cont(0.50) WITHIN GROUP (ORDER BY lag_seconds)::numeric, 2) AS median_lag_seconds,
    ROUND(percentile_cont(0.95) WITHIN GROUP (ORDER BY lag_seconds)::numeric, 2) AS p95_lag_seconds,
    ROUND(MAX(lag_seconds)::numeric, 2) AS max_lag_seconds
FROM classified
GROUP BY ingestion_period
ORDER BY CASE ingestion_period
    WHEN 'last_30m' THEN 1
    WHEN 'last_24h' THEN 2
    ELSE 3
END;
"
```

| 期間 | 件数 | 平均 | 中央値 | 95% |
|---|---:|---:|---:|---:|
| 直近30分 | 15 | 0.86 秒 | 0.91 秒 | 0.99 秒 |
| 直近24時間（30分を除く） | 35,705 | 18,587.53 秒 | 1.07 秒 | 322,119.38 秒 |
| それより前 | 20,098 | 21,042.09 秒 | 11,725.46 秒 | 61,876.70 秒 |

直近30分は1秒もかからずに取り込まれていて、いまの取り込みは正常です。24時間の中央値も約1秒で、平均が大きいのは、あとから入れた古いイベントがあるためです。

## 第4章　容量と接続

### 4.1　テーブルの大きさと VACUUM

```bash
sudo -u postgres psql -X -d security_workbench -P pager=off -c "
SELECT
    schemaname,
    relname AS table_name,
    pg_size_pretty(pg_relation_size(relid)) AS table_size,
    pg_size_pretty(pg_indexes_size(relid)) AS indexes_size,
    pg_size_pretty(pg_total_relation_size(relid)) AS total_size,
    n_live_tup AS estimated_live_rows,
    n_dead_tup AS estimated_dead_rows,
    last_vacuum,
    last_autovacuum,
    last_analyze,
    last_autoanalyze
FROM pg_stat_user_tables
WHERE schemaname = 'incident'
  AND relname = 'alert_events';
"
```

テーブルは 12MB、インデックスは 6008kB、あわせて 18MB でした。生きている行は約 55,826、不要な行は 766（約1.4%）で、自動の VACUUM と ANALYZE も動いていました。手で VACUUM をする必要はありません。

### 4.2　接続の数

```bash
sudo -u postgres psql -X -d security_workbench -P pager=off -c "
SELECT
    current_setting('max_connections') AS max_connections,
    COUNT(*) AS total_connections,
    COUNT(*) FILTER (WHERE state = 'active') AS active_connections,
    COUNT(*) FILTER (WHERE state = 'idle') AS idle_connections,
    COUNT(*) FILTER (WHERE state = 'idle in transaction') AS idle_in_transaction,
    COUNT(*) FILTER (WHERE usename = 'wazuh_collector') AS collector_connections
FROM pg_stat_activity;
"
```

上限 100 に対して 14 の接続で、`idle in transaction`（トランザクションを開いたまま止まっている接続）は 0、Collector の接続は 1 でした。

### 4.3　データベースの大きさ

```bash
sudo -u postgres psql -X -d security_workbench -P pager=off -c "
SELECT
    datname AS database_name,
    pg_size_pretty(pg_database_size(datname)) AS database_size,
    pg_database_size(datname) AS database_size_bytes
FROM pg_database
WHERE datname = 'security_workbench';
"
```

`security_workbench` 全体で 26MB でした。

## 第5章　WAL とチェックポイント

### 5.1　レプリケーションのスロット

使われていないスロットがあると、WAL が消されずにたまり続けます。

```bash
sudo -u postgres psql -X -d security_workbench -P pager=off -c "
SELECT
    slot_name,
    slot_type,
    active,
    restart_lsn,
    CASE
        WHEN restart_lsn IS NOT NULL
        THEN pg_size_pretty(
            pg_wal_lsn_diff(pg_current_wal_lsn(), restart_lsn)::bigint
        )
        ELSE NULL
    END AS retained_wal
FROM pg_replication_slots;

SELECT
    COUNT(*) AS replication_slot_count
FROM pg_replication_slots;
"
```

スロットは 0 でした。

### 5.2　WAL とチェックポイントの設定

```bash
sudo -u postgres psql -X -d security_workbench -P pager=off -c "
SELECT
    name,
    setting,
    unit,
    source
FROM pg_settings
WHERE name IN (
    'wal_level',
    'wal_keep_size',
    'max_wal_size',
    'min_wal_size',
    'checkpoint_timeout',
    'checkpoint_completion_target',
    'archive_mode',
    'archive_timeout',
    'full_page_writes',
    'synchronous_commit'
)
ORDER BY name;
"
```

| 設定 | 値 |
|---|---|
| `wal_level` | `replica` |
| `max_wal_size` / `min_wal_size` | 1GB / 80MB |
| `checkpoint_timeout` | 300 秒 |
| `checkpoint_completion_target` | 0.9 |
| `full_page_writes` | `on` |
| `synchronous_commit` | `on` |
| `archive_mode` | `off` |
| `wal_keep_size` | 0 |

障害のときの整合性とコミットの確かさに関わる `full_page_writes` と `synchronous_commit` は、どちらも `on` です。一方、`archive_mode` が `off` のため、WAL のアーカイブを使って好きな時点に戻す復旧（PITR）はできません。

### 5.3　チェックポイントの実績

> **メモ**：PostgreSQL 17 の `pg_stat_checkpointer` には `num_done` の列がありません（`column "num_done" does not exist` になります）。先に列の名前を確かめます。

```bash
sudo -u postgres psql -X -d security_workbench -P pager=off -c "
SELECT
    column_name,
    data_type
FROM information_schema.columns
WHERE table_schema = 'pg_catalog'
  AND table_name = 'pg_stat_checkpointer'
ORDER BY ordinal_position;
"
```

`num_timed`・`num_requested`・`restartpoints_timed`・`restartpoints_req`・`restartpoints_done`・`write_time`・`sync_time`・`buffers_written`・`stats_reset` がありました。

```bash
sudo -u postgres psql -X -d security_workbench -P pager=off -c "
SELECT
    stats_reset,
    num_timed AS scheduled_checkpoints,
    num_requested AS requested_checkpoints,
    restartpoints_timed,
    restartpoints_req,
    restartpoints_done,
    ROUND(write_time::numeric, 2) AS write_time_ms,
    ROUND(sync_time::numeric, 2) AS sync_time_ms,
    buffers_written,
    pg_size_pretty(
        (buffers_written * current_setting('block_size')::bigint)
    ) AS checkpoint_write_volume
FROM pg_stat_checkpointer;
"
```

統計を取り始めた 2026-11-17 から、決まった時刻のチェックポイントが 1,349 回、求められたチェックポイントは 4 回だけでした。書き込みは約 241MB、同期の時間は合計約28秒で、チェックポイントは安定しています。

### 5.4　WAL のファイル

```bash
sudo -u postgres psql -X -d security_workbench -P pager=off -c "
SELECT
    pg_size_pretty(COALESCE(SUM(size), 0)::bigint) AS wal_directory_size,
    COUNT(*) AS wal_file_count,
    pg_size_pretty(
        COALESCE(MAX(size), 0)::bigint
    ) AS largest_file
FROM pg_ls_waldir();
"
```

WAL は 32MB（16MB のファイルが2つ）で、上限の 1GB に対して小さく、たまってもいません。

## 第6章　バックアップを探す

### 6.1　アーカイブとデータの場所

```bash
sudo -u postgres psql -X -d security_workbench -P pager=off -c "
SELECT
    name,
    setting,
    unit,
    source
FROM pg_settings
WHERE name IN (
    'data_directory',
    'archive_mode',
    'archive_command',
    'archive_timeout',
    'wal_level'
)
ORDER BY name;
"
```

データは `/var/lib/postgresql/17/main`（PostgreSQL 17）にあり、`archive_mode` は `off`、`archive_command` は `(disabled)` でした。

### 6.2　バックアップのサービスとファイル

```bash
echo "===== BACKUP RELATED SYSTEMD UNITS ====="
systemctl list-timers --all --no-pager | grep -Ei 'backup|postgres|pgbackrest|barman|borg|restic|rclone|snapshot'
echo "===== BACKUP RELATED SERVICES ====="
systemctl list-units --type=service --all --no-pager | grep -Ei 'backup|postgres|pgbackrest|barman|borg|restic|rclone'
echo "===== COMMON BACKUP DIRECTORIES ====="
for d in /var/backups /backup /backups /srv/backup /mnt/backup; do
    if [ -d "$d" ]; then
        stat -c '%A %U:%G %n' "$d"
    fi
done
```

見つかったのは `dpkg-db-backup.timer`（Debian のパッケージの管理の DB のバックアップで、PostgreSQL のバックアップではありません）と、PostgreSQL 本体のサービスだけでした。pgBackRest・Barman・Borg・Restic などもありません。ファイルの名前・時刻・大きさだけを見ます（中身は読みません）。

```bash
echo "===== /var/backups FILE INVENTORY ====="
find /var/backups -maxdepth 3 -type f \
  -printf '%TY-%Tm-%Td %TH:%TM | %s bytes | %p\n' \
  2>/dev/null | sort -r

echo "===== BACKUP-RELATED CRON FILE NAMES ====="
find /etc/cron.d /etc/cron.daily /etc/cron.hourly /etc/cron.weekly \
  -maxdepth 1 -type f \
  \( -iname '*backup*' -o -iname '*postgres*' -o -iname '*pg*' \) \
  -printf '%p\n' 2>/dev/null
```

`/var/backups` にあるのは `alternatives.tar.0` や `dpkg.*` などパッケージの管理のファイルだけで、PostgreSQL のバックアップのファイルも、cron のジョブもありませんでした。

| 項目 | 結果 |
|---|---|
| PostgreSQL のバックアップのファイル | なし |
| PostgreSQL 用の cron | なし |
| PostgreSQL 用の systemd のタイマー | なし |
| WAL のアーカイブ | 無効 |

**調べた範囲では、PostgreSQL のデータを戻すためのバックアップがありません。** データベースが壊れると、Wazuh から集めたイベントや分析の記録を失うおそれがあります。

## おわりに

第36部で、PostgreSQL を読み取りだけで点検しました。

| 項目 | 結果 |
|---|---|
| Collector の権限 | INSERT だけ（SELECT・UPDATE・DELETE なし、管理者の権限なし） |
| データ | 55,811 件、重複・形の誤り 0 |
| 取り込みの遅れ | 直近30分は平均 0.86 秒 |
| 容量 | テーブル 18MB、DB 26MB、不要な行 1.4% |
| 接続 | 100 のうち 14、`idle in transaction` 0 |
| WAL・チェックポイント | 正常（WAL 32MB、スロット 0） |
| 課題 | WAL のアーカイブなし、PostgreSQL のバックアップなし |

次の第37部では、PostgreSQL が動いている LXC 109 を Proxmox でバックアップし、別の番号の LXC に戻して、本当に復元できるかを試します。

# 第37部　PostgreSQLのバックアップと復元の試験
## はじめに

### 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第2巻の第37部です。第36部の点検で、PostgreSQL のバックアップがないことがわかりました。ここでは、PostgreSQL が動いている **LXC 109** を Proxmox の `vzdump` でバックアップし、**別の番号の LXC（110）に戻して**、PostgreSQL が起動し、データを読めることを試します。本番の LXC 109 には手を加えません。

1. Proxmox の側のバックアップの設定と、保存できる場所を調べる
2. LXC 109 を `snapshot` の方式でバックアップする
3. アーカイブが壊れていないこと、Proxmox がバックアップとして認めることを確かめる
4. LXC 110 に戻し、ネットワークを切ったまま起動して、PostgreSQL とデータを確かめる
5. 試験の LXC 110 を消す

### 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **pve**：Proxmox のホスト（root）

## 第1章　Proxmox の側を調べる

### 1.1　実行する場所を確かめる

ここからのコマンドは Proxmox のホストで実行します。PostgreSQL のサーバー（`root@postgresql`）で実行すると、`pvesm: command not found` などになります。まずホスト名を確かめます。

> **実行先：pve**

```bash
hostname
```

`pve` と表示されることを確かめてから進めます。

### 1.2　バックアップのジョブとストレージ

```bash
echo "===== POSTGRESQL VM CONFIG ====="
qm config 151 2>/dev/null

echo "===== PROXMOX BACKUP JOBS ====="
pvesh get /cluster/backup --output-format yaml 2>/dev/null

echo "===== STORAGE CONTENT TYPES ====="
pvesm status
```

バックアップのジョブは `--- []`（0件）でした。`qm config 151` は何も表示しませんでした（151 は IP アドレスの末尾で、VM の番号ではないためです）。

> **メモ**：`pvesm status` では、毎回 `no such logical volume windows_d/windows_d` という LVM のエラーが出ます。今回の作業とは別の問題で、ここでは直しません。

```bash
qm list
```

VM は 100（TrueNAS）・101（ollama-gpu）・102・104・126・220（security-core）・230（ai-defense-manager）で、PostgreSQL のサーバーは VM ではありません。PostgreSQL は **LXC 109** で動いています。

### 1.3　LXC 109 の設定

```bash
echo "===== POSTGRESQL LXC 109 CONFIG ====="
pct config 109
```

| 項目 | 値 |
|---|---|
| ディスク | `local-lvm:vm-109-disk-0`、50G |
| 種類 | 非特権の LXC（`unprivileged: 1`） |
| 追加のマウント | なし |
| IP アドレス | 192.168.0.151/24 |
| 自動の起動 | `onboot: 1` |

### 1.4　バックアップを置ける場所

```bash
cat /etc/pve/storage.cfg
```

`backup` を置けるストレージは `local`（`/var/lib/vz`）だけでした。`local-lvm`・`RAID_A`・`RAID_B` などは、VM や LXC のディスク用です。

```bash
echo "===== LOCAL STORAGE FILESYSTEM ====="
df -hT /var/lib/vz

echo "===== LOCAL STORAGE MOUNT ====="
findmnt -T /var/lib/vz

echo "===== EXISTING BACKUP DIRECTORY ====="
ls -lah /var/lib/vz/dump/ 2>/dev/null
```

`local` の実体は Proxmox のルートのファイルシステム（`/dev/mapper/pve-root`、94G のうち空き 68G）で、`/var/lib/vz/dump/` は空でした。

```bash
echo "===== LXC 109 ROOTFS USAGE ====="
pct exec 109 -- df -hT /

echo "===== POSTGRESQL DATA DIRECTORY ====="
pct exec 109 -- du -sh /var/lib/postgresql/17/main

echo "===== POSTGRESQL BACKUP-RELATED FILES ====="
pct exec 109 -- du -sh /var/backups /var/lib/postgresql
```

LXC 109 は 49G のうち 1.7G を使い、PostgreSQL のデータは 473M でした。`local` に置く容量は足ります。ただし、`local` は Proxmox のルートと同じ場所なので、そのディスクが壊れたときの備えにはなりません（第38部で別の保存先を用意します）。

## 第2章　バックアップの方式

### 2.1　vzdump の説明

> **メモ**：`vzdump --help` は `Unknown option: help` になります。説明は `man vzdump` で読みます。

```bash
man vzdump
```

```bash
echo "===== VZDUMP MANUAL LOCATION ====="
man -w vzdump

echo "===== VZDUMP COMMAND LOCATION ====="
command -v vzdump

echo "===== VZDUMP VERSION ====="
pveversion
```

説明のファイルは `/usr/share/man/man1/vzdump.1.gz`、Proxmox VE は `pve-manager/8.4.20` でした。主な選択肢を抜き出します。

```bash
zcat /usr/share/man/man1/vzdump.1.gz \
  | grep -n -E 'mode|storage|dumpdir|remove|prune|compress|bwlimit'
```

| 選択肢 | 意味 |
|---|---|
| `--mode snapshot` | ストレージのスナップショットから作る。LXC はスナップショットを作るあいだ少し止まる（完全に止まらないわけではない） |
| `--mode suspend` / `stop` | 一時停止 / 停止して作る |
| `--compress zstd` | zstd で圧縮する |
| `--storage` | 保存先 |

LXC の `snapshot` は、ディスクがスナップショットのできるストレージにあることが条件です。

### 2.2　local-lvm がスナップショットできるか

```bash
pvesm status --storage local-lvm
```

`local-lvm`（LVM-thin）は `active` で、約833GB のうち約514GB（61.66%）を使っていました。LVM-thin はスナップショットができます。

```bash
echo "===== LVM THIN POOL STATUS ====="
lvs -a -o vg_name,lv_name,lv_attr,lv_size,data_percent,metadata_percent

echo "===== PHYSICAL VOLUME STATUS ====="
pvs
```

`pve/data` のデータの使用率は 61.66%、メタデータは 2.18% で、余裕があります。なお、`local` と `local-lvm` はどちらも同じ NVMe（`/dev/nvme0n1p3`）の上にあります。

## 第3章　LXC 109 をバックアップする

構築時は、実行する前に承認を取りました。保存先は `local`、方式は `snapshot`、圧縮は `zstd`、古いバックアップは消しません（`--remove 0`）。スナップショットを作るあいだ、LXC 109 は少し止まります。

> **実行先：pve**

```bash
vzdump 109 --storage local --mode snapshot --compress zstd --remove 0
```

```text
INFO: Starting Backup of VM 109 (lxc)
INFO: backup mode: snapshot
INFO: cleanup temporary 'vzdump' snapshot
  Logical volume "snap_vm-109-disk-0_vzdump" successfully removed.
INFO: Finished Backup of VM 109 (00:00:17)
INFO: Backup job finished successfully
```

17秒で終わり、`/var/lib/vz/dump/vzdump-lxc-109-2026_11_22-13_25_49.tar.zst`（約472MB）ができました。

> **メモ**：LVM-thin から、「thin pool があふれないようにする自動の拡張が有効でない」「thin volume の割り当ての合計が実際の容量を超えている」という2つの警告が出ます。バックアップの失敗ではありませんが、容量の管理の課題です（第38部で調べます）。

## 第4章　バックアップを確かめる

### 4.1　アーカイブが壊れていないか

```bash
BACKUP="/var/lib/vz/dump/vzdump-lxc-109-2026_11_22-13_25_49.tar.zst"

echo "===== BACKUP FILE ====="
stat -c 'File: %n%nSize: %s bytes%nModified: %y' "$BACKUP"

echo "===== ZSTD INTEGRITY TEST ====="
zstd -t "$BACKUP"
echo "ZSTD_TEST_EXIT=$?"

echo "===== TAR ARCHIVE LIST TEST ====="
tar --zstd -tf "$BACKUP" > /tmp/lxc109-backup-filelist.txt
echo "TAR_LIST_EXIT=$?"
echo "ARCHIVE_ENTRY_COUNT=$(wc -l < /tmp/lxc109-backup-filelist.txt)"
head -n 15 /tmp/lxc109-backup-filelist.txt
```

| 項目 | 結果 |
|---|---:|
| 大きさ | 495,442,661 バイト |
| zstd の検査 | 成功（0） |
| tar の一覧 | 成功（0） |
| 中のファイルの数 | 37,918 |

### 4.2　PostgreSQL のデータが入っているか

```bash
echo "===== PROXMOX BACKUP METADATA ====="
pvesm extractconfig /var/lib/vz/dump/vzdump-lxc-109-2026_11_22-13_25_49.tar.zst

echo "===== POSTGRESQL BACKUP CONTENTS ====="
tar --zstd -tf /var/lib/vz/dump/vzdump-lxc-109-2026_11_22-13_25_49.tar.zst \
  | grep -E '^(\./)?var/lib/postgresql/|^(\./)?etc/postgresql/' \
  | head -n 30
```

`./var/lib/postgresql/17/main/base/…` と `./etc/postgresql/…` が入っていました。最初の `pvesm extractconfig` は `unable to parse volume ID` になります。このコマンドは、ファイルのパスではなく Proxmox のボリューム ID（`local:backup/ファイル名`）を受け取るためです。

### 4.3　Proxmox がバックアップとして認めるか

```bash
echo "===== LOCAL BACKUP VOLUME ====="
pvesm list local --content backup

echo "===== BACKUP CONFIG VIA VOLUME ID ====="
pvesm extractconfig local:backup/vzdump-lxc-109-2026_11_22-13_25_49.tar.zst
```

ボリューム ID で LXC 109 の設定（ホスト名 `postgresql`、2コア、4GB、50GB、192.168.0.151、非特権）を読み出せました。一覧には、このバックアップを含めて3つのバックアップがありました。どれも消さずに残します。

## 第5章　LXC 110 に戻して試す

構築時は、新しい LXC を作って容量を使うため、実行する前に承認を取りました。

### 5.1　番号と容量

```bash
echo "===== TEST CTID 110 ====="
if [ -e /etc/pve/lxc/110.conf ] || [ -e /etc/pve/qemu-server/110.conf ]; then
  echo "CTID_110=IN_USE"
else
  echo "CTID_110=FREE"
fi

echo "===== LOCAL-LVM CAPACITY ====="
pvesm status --storage local-lvm

echo "===== LOCAL BACKUP STORAGE CAPACITY ====="
df -hT /var/lib/vz

echo "===== SOURCE BACKUP ====="
stat -c '%n | %s bytes' /var/lib/vz/dump/vzdump-lxc-109-2026_11_22-13_25_49.tar.zst
```

`CTID_110=FREE` で、`local-lvm` には約319GiB の空きがありました。

### 5.2　戻す

バックアップには本番と同じ IP アドレス（192.168.0.151）が入っています。重ならないよう、MAC アドレスを新しく作り（`--unique 1`）、ネットワークのリンクを切り（`link_down=1`）、IP は付けず、戻したあとすぐには起動しません（`--start 0`）。

```bash
pct help restore
```

```bash
pct restore 110 local:backup/vzdump-lxc-109-2026_11_22-13_25_49.tar.zst \
  --storage local-lvm \
  --unique 1 \
  --net0 name=eth0,bridge=vmbr0,link_down=1,ip=manual,ip6=manual \
  --start 0
```

約1.7GiB を読み込み、LXC 110 ができました。

### 5.3　ネットワークの設定を確かめる

```bash
echo "===== RESTORED CT STATUS ====="
pct status 110

echo "===== RESTORED CT CONFIG ====="
pct config 110

echo "===== PRODUCTION CT STATUS ====="
pct status 109
```

LXC 110 は止まっていて、MAC アドレスは新しくなっていました。ところが、**`net0` の IP がバックアップの中の値（192.168.0.151 と本番と同じ IPv6）に戻っていて、`onboot: 1` でした。** 戻すときに付けた `--net0` が、バックアップの中の設定と合わさったときに上書きされたためです。**LXC 110 はまだ起動しません。** LXC 110 だけを直します（本番の LXC 109 には触りません）。

> **注意**：次の `hwaddr` は、構築時に `pct config 110` に表示された新しい MAC アドレスです。実際に実行するときは、自分の環境で表示された値にしてください。

```bash
pct set 110 \
  --net0 name=eth0,bridge=vmbr0,hwaddr=BC:24:11:91:B7:76,link_down=1,ip=manual,ip6=manual \
  --onboot 0
```

```bash
echo "===== TEST CT 110 CONFIG ====="
pct config 110 | grep -E '^(hostname|net0|onboot|rootfs|memory|cores):'

echo "===== TEST CT 110 STATUS ====="
pct status 110

echo "===== PRODUCTION CT 109 STATUS ====="
pct status 109
```

```text
net0: name=eth0,bridge=vmbr0,hwaddr=BC:24:11:91:B7:76,ip=manual,ip6=manual,link_down=1,type=veth
onboot: 0
===== TEST CT 110 STATUS =====
status: stopped
===== PRODUCTION CT 109 STATUS =====
status: running
```

### 5.4　起動して PostgreSQL を確かめる

```bash
pct start 110
echo "===== TEST CT STATUS ====="
pct status 110
```

`status: running` になりました。ネットワークは切ってあるので、本番の LXC 109 と IP アドレスはぶつかりません。

```bash
echo "===== POSTGRESQL SERVICE STATUS ====="
pct exec 110 -- systemctl is-active postgresql@17-main

echo "===== POSTGRESQL CLUSTER STATUS ====="
pct exec 110 -- pg_lsclusters

echo "===== POSTGRESQL PROCESS ====="
pct exec 110 -- pgrep -a postgres
```

`postgresql@17-main` は `active`、クラスター `17/main`（ポート 5432）は `online` で、checkpointer・walwriter・autovacuum などのプロセスも動いていました。**バックアップから戻したデータで、PostgreSQL 17 が起動しました。**

### 5.5　データを読む

```bash
pct exec 110 -- runuser -u postgres -- psql -X -d postgres -c "
SELECT datname, pg_size_pretty(pg_database_size(datname)) AS size
FROM pg_database
WHERE datallowconn
ORDER BY datname;
"

pct exec 110 -- runuser -u postgres -- psql -X -d security_workbench -c "
SELECT
  COUNT(*) AS total_records,
  COUNT(DISTINCT event_id) AS unique_event_ids,
  MIN(event_timestamp) AS oldest_event,
  MAX(event_timestamp) AS newest_event
FROM incident.alert_events;
"
```

LXC 110 の `security_workbench`（26MB）の `incident.alert_events` は 55,867 件（異なる ID も 55,867 件）、最も古いイベントは 2026-11-17 20:14:42、最も新しいのは 2026-11-22 04:21:28 でした。本番の LXC 109 と比べます（読み取りだけ）。

```bash
pct exec 109 -- runuser -u postgres -- psql -X -d security_workbench -c "
SELECT
  COUNT(*) AS total_records,
  COUNT(DISTINCT event_id) AS unique_event_ids,
  MIN(event_timestamp) AS oldest_event,
  MAX(event_timestamp) AS newest_event,
  pg_size_pretty(pg_database_size('security_workbench')) AS database_size
FROM incident.alert_events;
"
```

| 項目 | 戻した LXC 110 | 本番の LXC 109 |
|---|---:|---:|
| 件数 | 55,867 | 55,869 |
| 異なる ID | 55,867 | 55,869 |
| DB の大きさ | 26MB | 26MB |
| 最も古いイベント | 同じ | 同じ |
| 最も新しいイベント | 04:21:28 | 04:52:28 |

違いは2件で、バックアップを取ったあとに本番に入ったイベントの分です。**バックアップから実際に復元できることを確かめられました。**

## 第6章　試験の LXC を消す

### 6.1　止める

```bash
pct shutdown 110 --timeout 60
echo "===== TEST CT STATUS ====="
pct status 110
echo "===== PRODUCTION CT STATUS ====="
pct status 109
```

LXC 110 は `stopped`、本番の LXC 109 は `running` でした。

### 6.2　消す

LXC 110 は試験が済んだので、50GB の割り当てを返すために消します（構築時は、消すか残すかを確かめ、消すことにしました）。消すのは LXC 110 だけで、バックアップの3つは消しません。

```bash
pct help destroy
```

LXC 110 は止まっているので、`--force`・`--purge`・`--destroy-unreferenced-disks` は付けずに消します。

```bash
pct destroy 110
```

```text
  Logical volume "vm-110-disk-0" successfully removed.
```

```bash
echo "===== TEST CT 110 ====="
pct status 110

echo "===== PRODUCTION CT 109 ====="
pct status 109

echo "===== BACKUP FILES ====="
pvesm list local --content backup
```

LXC 110 は `Configuration file 'nodes/pve/lxc/110.conf' does not exist`（消えた）、LXC 109 は `running`、バックアップは3つとも残っていました。

## おわりに

第37部で、LXC 109 をバックアップし、復元できることを試しました。

| 項目 | 結果 |
|---|---|
| バックアップ | `vzdump-lxc-109-2026_11_22-13_25_49.tar.zst`（`local`、snapshot、zstd、17秒、約472MB） |
| アーカイブの検査 | zstd・tar とも成功、37,918 ファイル |
| Proxmox の認識 | ボリューム ID で設定を読み出せた |
| 復元の試験 | LXC 110 に戻し、ネットワークを切って起動。PostgreSQL 17 が起動し、55,867 件を読めた |
| 本番との差 | 2件（バックアップのあとに入った分） |
| あと片付け | LXC 110 を消した。バックアップ3つは残した |

残っている課題は次の3つです。

1. バックアップが本番と同じ NVMe の上にあり、ディスクが壊れたときの備えになっていない
2. 定期のバックアップと世代の管理がない
3. LVM-thin の自動の拡張の保護がない

次の第38部では、LVM-thin の容量を調べ、TrueNAS をバックアップの保存先にする準備をします。

# 第38部　TrueNASをバックアップの保存先にする
## はじめに

### 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第2巻の第38部です。第37部で、LXC 109（PostgreSQL）のバックアップと復元を試しましたが、バックアップの置き場所（`local`）は本番と同じ NVMe の上でした。ここでは次のことを行います。

1. LVM-thin（`pve/data`）の容量と自動の拡張の設定を、読み取りだけで調べる
2. **TrueNAS**（VM 100、192.168.0.254）の NFS の共有 `/mnt/backup` を、Proxmox から使えるようにする
3. 書き込めなかった原因（NFS の root の割り当て）を調べ、書き込めることを確かめる

TrueNAS は、Proxmox の `RAID_A` と `RAID_B` から約2TB の仮想ディスクを1台ずつ受け取り、ミラーにしています。中は空で、バックアップに使ってよいことにしました。TrueNAS の画面や Shell には入らず、Proxmox のホストから確かめます（TrueNAS の設定を変える操作だけは、TrueNAS の側で行いました）。

### 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **pve**：Proxmox のホスト（root）

## 第1章　LVM-thin の容量

### 1.1　thin pool と自動の拡張

> **実行先：pve**

```bash
echo "===== LVM THIN POOL ====="
lvs -a -o vg_name,lv_name,lv_attr,lv_size,data_percent,metadata_percent,seg_monitor

echo "===== PHYSICAL VOLUME ====="
pvs -o pv_name,vg_name,pv_size,pv_free

echo "===== THIN POOL AUTOEXTEND SETTINGS ====="
grep -nE 'thin_pool_autoextend_threshold|thin_pool_autoextend_percent|monitoring' /etc/lvm/lvm.conf
```

本番の LXC 109 がある `pve/data` は、データ 61.66%・メタデータ 2.18% で、VG `pve` の空きは 16GiB でした。`lvm.conf` の `thin_pool_autoextend_threshold` と `thin_pool_autoextend_percent` はコメントのままです。

```bash
echo "===== LVM MONITOR SERVICE ====="
systemctl is-active lvm2-monitor
systemctl status lvm2-monitor --no-pager -l

echo "===== DMEVENTD PROCESS ====="
pgrep -a dmeventd

echo "===== EFFECTIVE AUTOEXTEND SETTINGS ====="
lvmconfig --type current activation/thin_pool_autoextend_threshold
lvmconfig --type current activation/thin_pool_autoextend_percent
lvmconfig --type current activation/monitoring

echo "===== PVE DATA POOL ====="
lvs -o vg_name,lv_name,lv_size,data_percent,metadata_percent,seg_monitor pve/data
vgs -o vg_name,vg_size,vg_free pve
```

`lvm2-monitor` と `dmeventd` は動いていて、`pve/data` は見張られています（`monitored`）。ただし、自動の拡張の値は設定されていません（`Configuration node … not found`）。見張られていることと、自動で広げることは別です。

### 1.2　広げる余地

```bash
echo "===== PVE PHYSICAL DISK ====="
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS,MODEL

echo "===== PVE PV DETAILS ====="
pvdisplay /dev/nvme0n1p3

echo "===== NVME PARTITION TABLE ====="
parted /dev/nvme0n1 unit GiB print free
```

Proxmox のディスクは NVMe（FIKWOT FN950 1TB）で、パーティション3はディスクの最後まで使っています。同じ NVMe の中に空いた場所はなく、VG の空きは 16GiB だけです。自動の拡張を有効にしても、物理的な容量の不足は解決しないため、**自動の拡張の設定は変えずに保留します**。

```bash
echo "===== PVE DATA THIN POOL DETAILS ====="
lvs -o vg_name,lv_name,lv_size,data_percent,metadata_percent,chunksize,discards pve/data

echo "===== PVE STORAGE CONFIGURATION ====="
cat /etc/pve/storage.cfg

echo "===== PVE DATA POOL FREE SPACE ====="
vgs pve
```

`pve/data` は 794.30GiB で、使っているのは約 489.6GiB、残りは約 304.7GiB です。いますぐ容量が足りなくなる状態ではありません。

### 1.3　バックアップの置き場所とジョブ

```bash
echo "===== ROOT FILESYSTEM ====="
df -hT /

echo "===== BACKUP DIRECTORY ====="
df -hT /var/lib/vz
du -sh /var/lib/vz/dump

echo "===== PROXMOX STORAGE STATUS ====="
pvesm status
```

ルート（`local`）は 94GiB のうち 24GiB を使い、空きは 66GiB、`/var/lib/vz/dump` は 1.4GiB（バックアップ3つ）でした。`pvesm status` は、次のエラーを出して終了コード5になりますが、`local` と `local-lvm` は `active` です（このエラーは別の問題として扱います）。

```text
command '/sbin/vgscan --ignorelockingfailure --mknodes' failed: exit code 5
no such logical volume windows_d/windows_d
```

```bash
echo "===== VZDUMP CONFIGURATION ====="
cat /etc/vzdump.conf

echo "===== SCHEDULED BACKUP JOBS ====="
pvesh get /cluster/backup --output-format json-pretty
```

`/etc/vzdump.conf` はすべてコメントで、定期のバックアップのジョブは `[]`（0件）でした。

## 第2章　TrueNAS に NFS でつなぐ

### 2.1　TrueNAS の VM

```bash
echo "===== TRUENAS VM CONFIGURATION ====="
qm config 100
```

| TrueNAS の中 | Proxmox の側 | 大きさ |
|---|---|---:|
| SCSI1 | `RAID_A` | 2,018G |
| SCSI2 | `RAID_B` | 2,018G |

> **注意**：TrueNAS は、同じ Proxmox のホストの上の VM です。Proxmox の NVMe が壊れたときの備えにはなりますが、ホストごと壊れたときの備え（別の筐体へのバックアップ）にはなりません。

### 2.2　つながるか

TrueNAS の IP アドレスは 192.168.0.254 です。

```bash
echo "===== TRUENAS CONNECTIVITY ====="
ping -c 4 -W 2 192.168.0.254
```

4つとも返ってきました（約0.3〜0.7ms）。

### 2.3　共有の方式

TrueNAS には AFP・iSCSI・NFS・WebDAV・SMB の共有がありますが、Proxmox のバックアップの保存先には **NFS** を使います。

| 方式 | 向き・不向き |
|---|---|
| NFS | Linux どうしのファイルの共有に向き、Proxmox の保存先にそのまま使える |
| SMB | 使えるが、Windows との共有向け |
| iSCSI | ブロックのデバイスとしてつなぐ方式で、ファイルのバックアップには複雑 |
| WebDAV | Web 向けで、Proxmox の保存先には向かない |
| AFP | Apple の古い方式で、新しく選ぶ理由がない |

```bash
showmount -e 192.168.0.254
```

```text
Export list for 192.168.0.254:
/mnt/backup (everyone)
```

`/mnt/backup` が共有されていました。`(everyone)` は共有の範囲で、書き込めるかどうかまではわかりません。

### 2.4　NFS のクライアントとサーバー

```bash
echo "===== NFS CLIENT UTILITIES ====="
command -v mount.nfs
command -v nfsstat

echo "===== EXISTING NFS MOUNTS ====="
findmnt -t nfs,nfs4
```

`mount.nfs` と `nfsstat` があり、NFS のマウントはまだありませんでした。

```bash
echo "===== NFS SERVER RPC SERVICES ====="
rpcinfo -p 192.168.0.254
```

TrueNAS は NFSv3（TCP 2049、mountd は TCP 708）で答えていました。NFSv3 を使います。

### 2.5　マウントの場所

```bash
echo "===== TEMPORARY MOUNT POINT ====="
findmnt /mnt
ls -ld /mnt

echo "===== PROXMOX MOUNT DIRECTORY ====="
ls -ld /mnt/pve
```

```bash
echo "===== EXISTING PROXMOX MOUNTS ====="
findmnt -R /mnt/pve

echo "===== EXISTING MOUNT DIRECTORIES ====="
ls -la /mnt/pve
```

`/mnt/pve` の下にマウントはなく、`/mnt/pve/backup` というディレクトリがすでにありました。中を確かめます。

```bash
echo "===== EXISTING BACKUP MOUNTPOINT CONTENTS ====="
ls -la /mnt/pve/backup
du -sh /mnt/pve/backup
```

空でした。ここを NFS のマウントの場所に使います。

## 第3章　読み取り専用でマウントする

### 3.1　1回目

まず、読み取り専用（`ro`）でマウントして、中を確かめます。

```bash
mount -t nfs \
  -o ro,vers=3,proto=tcp \
  192.168.0.254:/mnt/backup \
  /mnt/pve/backup

echo "===== MOUNT RESULT ====="
findmnt /mnt/pve/backup

echo "===== EXPORTED BACKUP CONTENTS ====="
ls -lah /mnt/pve/backup
```

次のエラーでマウントできませんでした。

```text
mount.nfs: Cannot allocate memory
```

### 3.2　原因を探す

```bash
echo "===== NFS KERNEL MESSAGES ====="
dmesg -T | grep -iE 'nfs|rpc|memory|alloc' | tail -60

echo "===== MEMORY STATUS ====="
free -h

echo "===== NFS CLIENT STATUS ====="
nfsstat -c
```

メモリは約 96GiB 空いていて（使えるのは約 119GiB）、カーネルに NFS のエラーもありませんでした。ほかにも、NFS のカーネルのモジュール（`nfs`・`nfsv3`・`sunrpc`・`lockd`）、`rpc_pipefs`（`/run/rpc_pipefs` にマウント済み）、パッケージ（`nfs-common` 2.6.2）、スラブのメモリ、メモリの圧迫や OOM の記録も調べましたが、どれも正常でした。

```bash
echo "===== ROUTE TO TRUENAS ====="
ip route get 192.168.0.254

echo "===== NFS TCP PORT ====="
nc -vz -w 3 192.168.0.254 2049

echo "===== MOUNTD TCP PORT ====="
nc -vz -w 3 192.168.0.254 708
```

TrueNAS へは `vmbr0`（送信元 192.168.0.240）を通り、2049 と 708 はどちらも `open` でした。TrueNAS は動いているため、再起動はしません。

### 3.3　もう一度試す

構築時は、もう一度試す前に承認を取りました。詳しい表示（`-v`）を付けて試すと、`mount(2): Cannot allocate memory` で同じように失敗しました。そこで、`strace` でシステムコールを記録しながら試します（記録は `/tmp` に置きます）。

```bash
strace -f -s 256 -o /tmp/nfs-mount-trace.log \
  mount -v -t nfs \
  -o ro,vers=3,proto=tcp,timeo=10,retrans=1 \
  192.168.0.254:/mnt/backup \
  /mnt/pve/backup

echo "===== MOUNT RESULT ====="
findmnt /mnt/pve/backup

echo "===== FAILED SYSTEM CALLS ====="
grep -E 'mount\(|ENOMEM|EFAULT|EINVAL|ENODEV|EPERM' /tmp/nfs-mount-trace.log | tail -40
```

今回は**マウントに成功しました**。

```text
mount("192.168.0.254:/mnt/backup", "/mnt/pve/backup",
      "nfs", MS_RDONLY, "...") = 0
```

```text
/mnt/pve/backup 192.168.0.254:/mnt/backup nfs ro,...
```

前の2回の `Cannot allocate memory` は、このときは起きませんでした。なぜ前は失敗したのかは、わかっていません。

```bash
echo "===== NFS MOUNT STATUS ====="
findmnt -no SOURCE,FSTYPE,OPTIONS /mnt/pve/backup

echo "===== NFS DIRECTORY CONTENTS ====="
ls -lah /mnt/pve/backup

echo "===== NFS FILESYSTEM CAPACITY ====="
df -hT /mnt/pve/backup
```

NFSv3・TCP でマウントされ、大きさは 1.9T、使っているのは 128K で、中は空でした。

## 第4章　書き込めるか

### 4.1　読み書きできるようにマウントし直す

構築時は、一時的な書き込みの試験をする前に承認を取りました。Proxmox の側のマウントだけを変え、TrueNAS の設定は変えません。

```bash
echo "===== REMOUNT NFS AS READ-WRITE ====="
mount -o remount,rw /mnt/pve/backup
echo "REMOUNT_EXIT=$?"

echo "===== CURRENT MOUNT OPTIONS ====="
findmnt -no SOURCE,FSTYPE,OPTIONS /mnt/pve/backup
```

`REMOUNT_EXIT=0` で、`rw` になりました。

### 4.2　1回目の書き込みの試験

試験のファイルを1つ作り、読み返してから消します。

```bash
TEST_FILE="/mnt/pve/backup/.pve-nfs-write-test-20261122"

echo "===== NFS WRITE TEST ====="
if [ -e "$TEST_FILE" ]; then
  echo "TEST_ABORTED: test file already exists"
else
  printf 'Proxmox NFS write test\n' > "$TEST_FILE"
  echo "WRITE_EXIT=$?"

  echo "===== READ BACK TEST ====="
  printf 'Proxmox NFS write test\n' | cmp -s - "$TEST_FILE"
  echo "VERIFY_EXIT=$?"

  echo "===== DELETE TEST FILE ====="
  rm -f -- "$TEST_FILE"
  echo "DELETE_EXIT=$?"

  echo "===== FINAL CHECK ====="
  if [ ! -e "$TEST_FILE" ]; then
    echo "TEST_FILE_REMOVED"
  else
    echo "WARNING: TEST_FILE_REMAINS"
  fi
fi
```

`Permission denied`（`WRITE_EXIT=1`）で、書き込めませんでした（ファイルはできていません）。

### 4.3　共有のディレクトリの持ち主

```bash
echo "===== NFS SHARE DIRECTORY PERMISSIONS ====="
stat -c 'PATH=%n OWNER=%U GROUP=%G MODE=%a (%A) UID=%u GID=%g' /mnt/pve/backup

echo "===== NUMERIC OWNERSHIP ====="
ls -ldn /mnt/pve/backup

echo "===== NFS EXPORT ====="
showmount -e 192.168.0.254
```

共有のディレクトリは `root:root`（UID 0・GID 0）、`755`（持ち主だけが書ける）でした。Proxmox の root からのアクセスが、TrueNAS の側で別のユーザーに置き換えられている（NFS の root の割り当て）と考えられます。

## 第5章　TrueNAS の設定を Proxmox から読む

構築時は、TrueNAS の NFS の権限を調べて直すことの承認を取りました。TrueNAS の画面や Shell には入らず、Proxmox のホストから TrueNAS の API で読みます。

### 5.1　管理の入り口

```bash
echo "===== TRUENAS MANAGEMENT PORT CHECK ====="
for port in 22 80 443; do
  nc -z -w 2 192.168.0.254 "$port"
  echo "PORT_${port}_EXIT=$?"
done

echo "===== TRUENAS API RESPONSE ====="
curl -k -sS --connect-timeout 3 -o /dev/null \
  -w 'HTTPS_API_HTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/system/version
```

SSH（22）はつながらず、HTTP（80）と HTTPS（443）はつながりました。API は `401`（認証が要る）を返しました。

### 5.2　API の認証

TrueNAS の管理者のユーザー名とパスワードを、Proxmox の端末で入力します。パスワードは画面に出さず（`read -s`）、チャットなどにも貼りません。使い終わったら変数を消します。

```bash
read -r -p "TrueNAS管理者ユーザー名: " TN_USER
read -r -s -p "TrueNAS管理者パスワード: " TN_PASS
echo

echo "===== TRUENAS API AUTHENTICATION ====="
HTTP_CODE=$(
  curl -k -sS --connect-timeout 5 \
    -u "$TN_USER:$TN_PASS" \
    -o /tmp/truenas-api-auth-check.json \
    -w '%{http_code}' \
    https://192.168.0.254/api/v2.0/system/version
)
echo "HTTP_STATUS=$HTTP_CODE"

if [ "$HTTP_CODE" = "200" ]; then
  echo "===== TRUENAS VERSION ====="
  jq . /tmp/truenas-api-auth-check.json
else
  echo "API authentication was not successful."
fi

rm -f /tmp/truenas-api-auth-check.json
unset TN_USER TN_PASS
```

`HTTP_STATUS=200` で、TrueNAS は `TrueNAS-12.0-U8.1`（TrueNAS CORE 12）でした。

### 5.3　API の一覧

TrueNAS 12 の API の正しい道筋を、API の仕様（`/api/v2.0`）から調べます。

```bash
read -r -p "TrueNAS管理者ユーザー名: " TN_USER
read -r -s -p "TrueNAS管理者パスワード: " TN_PASS
echo

curl -k -sS --connect-timeout 10 \
  -u "$TN_USER:$TN_PASS" \
  -o /tmp/truenas-api-schema.json \
  -w 'HTTP_STATUS=%{http_code}\nCONTENT_TYPE=%{content_type}\n' \
  https://192.168.0.254/api/v2.0

echo "===== API SCHEMA STRUCTURE ====="
jq '{
  swagger,
  openapi,
  info,
  basePath,
  nfs_paths: ((.paths // {}) | keys | map(select(test("nfs|sharing|dataset"; "i"))))
}' /tmp/truenas-api-schema.json

rm -f /tmp/truenas-api-schema.json
unset TN_USER TN_PASS
```

OpenAPI 3.0.0 の仕様が取れ、NFS の共有は `/sharing/nfs`、NFS のサービスは `/nfs`、データセットは `/pool/dataset` でした。

### 5.4　NFS の設定と共有とデータセット

```bash
read -r -p "TrueNAS管理者ユーザー名: " TN_USER
read -r -s -p "TrueNAS管理者パスワード: " TN_PASS
echo

echo "===== NFS SERVICE CONFIGURATION ====="
curl -k -sS --connect-timeout 10 \
  -u "$TN_USER:$TN_PASS" \
  https://192.168.0.254/api/v2.0/nfs | jq .

echo "===== NFS SHARE LIST ====="
curl -k -sS --connect-timeout 10 \
  -u "$TN_USER:$TN_PASS" \
  https://192.168.0.254/api/v2.0/sharing/nfs | jq .

echo "===== DATASET LIST ====="
curl -k -sS --connect-timeout 10 \
  -u "$TN_USER:$TN_PASS" \
  https://192.168.0.254/api/v2.0/pool/dataset \
  | jq '[.[] | {
      id,
      name,
      mountpoint,
      aclmode,
      acltype,
      readonly
    }]'

unset TN_USER TN_PASS
```

| 項目 | 値 |
|---|---|
| NFS の共有（id 1） | `/mnt/backup` |
| `maproot_user` / `maproot_group` | `itanaka` / `itanaka`（UID・GID 1000） |
| データセット | `backup`（ACL は NFSv4、`readonly=OFF`） |

**原因がわかりました。** Proxmox の root からのアクセスは、TrueNAS の上では `itanaka` として扱われます。共有のディレクトリは `root:root`・`755` なので、`itanaka` では書き込めません。

> **メモ**：構築時は、所有者を `root:root` のままにして、`itanaka`（UID 1000）に書き込みの ACL を足すことも試しました。ところが TrueNAS CORE 12 は、プールのいちばん上のデータセット（`/mnt/backup`）の ACL を変えることを許さず（`root level dataset is not permitted`）、ACL は変わりませんでした。

## 第6章　root として書き込めるようにする

### 6.1　NFS の共有の設定を変える

TrueNAS の側で、NFS の共有 `/mnt/backup` の root の割り当て（Maproot）を変えました。共有のディレクトリの持ち主は `root:root` のままです。変えたあとの設定を、Proxmox から API で読みます。

この手順では、パスワードを `curl` のコマンドの引数に出さないよう、`chmod 600` の一時ファイルに入れて `--config` で渡し、終わったら消します。

> **実行先：pve**

```bash
read -r -p "TrueNAS管理者ユーザー名: " TN_USER
read -r -s -p "TrueNAS管理者パスワード: " TN_PASS
echo

AUTH_CFG=$(mktemp)
chmod 600 "$AUTH_CFG"
printf 'user = "%s:%s"\n' "$TN_USER" "$TN_PASS" > "$AUTH_CFG"
unset TN_PASS

echo "===== EXISTING NFS SHARE ====="
curl -k -sS --connect-timeout 10 \
  --config "$AUTH_CFG" \
  https://192.168.0.254/api/v2.0/sharing/nfs \
  | jq '[.[] | {
      id, paths, enabled, ro, alldirs,
      networks, hosts,
      maproot_user, maproot_group,
      mapall_user, mapall_group
    }]'

echo "===== PARENT DATASET PROPERTIES ====="
curl -k -sS --connect-timeout 10 \
  --config "$AUTH_CFG" \
  https://192.168.0.254/api/v2.0/pool/dataset/id/backup \
  | jq '{
      id, mountpoint, type, acltype, aclmode,
      compression, sync, readonly, casesensitivity
    }'

rm -f "$AUTH_CFG"
unset TN_USER AUTH_CFG
```

```text
"paths": ["/mnt/backup"],
"enabled": true,
"ro": false,
"alldirs": true,
"maproot_user": "root",
"maproot_group": "builtin_administrators",
```

Proxmox の root は、TrueNAS の上でも `root`（グループは `builtin_administrators`）として扱われるようになりました。

### 6.2　書き込みの試験

```bash
TEST_FILE="/mnt/pve/backup/.pve-root-write-test-20261122"

echo "===== NFS WRITE TEST ====="
if [ -e "$TEST_FILE" ]; then
  echo "TEST_ABORTED: test file already exists"
else
  printf 'Proxmox root NFS write test\n' > "$TEST_FILE"
  WRITE_RC=$?
  echo "WRITE_EXIT=$WRITE_RC"

  if [ "$WRITE_RC" -eq 0 ]; then
    echo "===== READ BACK TEST ====="
    cat "$TEST_FILE"

    echo "===== FILE OWNERSHIP ====="
    stat -c 'owner=%U:%G uid=%u gid=%g mode=%a' "$TEST_FILE"

    echo "===== CLEANUP ====="
    rm -f "$TEST_FILE"
    echo "REMOVE_EXIT=$?"
    if [ ! -e "$TEST_FILE" ]; then
      echo "CLEANUP_VERIFIED"
    else
      echo "CLEANUP_FAILED"
    fi
  fi
fi
```

```text
===== NFS WRITE TEST =====
WRITE_EXIT=0
===== READ BACK TEST =====
Proxmox root NFS write test
===== FILE OWNERSHIP =====
owner=root:root uid=0 gid=0 mode=644
===== CLEANUP =====
REMOVE_EXIT=0
CLEANUP_VERIFIED
```

**Proxmox の root から TrueNAS の `/mnt/backup` に書き込めました。** 子のデータセットを作ったり、ACL を変えたりする必要はありません。

## おわりに

第38部で、TrueNAS をバックアップの保存先にする準備をしました。

| 項目 | 結果 |
|---|---|
| LVM-thin | `pve/data` は 61.66%。自動の拡張は未設定だが、VG の空きが 16GiB しかないため保留 |
| 定期のバックアップ | 0件（`vzdump.conf` も既定のまま） |
| 保存先 | TrueNAS（VM 100、192.168.0.254）の NFS `/mnt/backup`（1.9T、空） |
| マウント | NFSv3・TCP で `/mnt/pve/backup` に。初めの2回は `Cannot allocate memory`（原因不明）、3回目に成功 |
| 書き込めなかった原因 | NFS の root の割り当てが `itanaka` で、共有のディレクトリが `root:root`・`755` |
| 直したこと | TrueNAS の NFS の共有の Maproot を `root` / `builtin_administrators` に変えた |
| 書き込みの試験 | 成功（`root:root` で作れ、消せた） |

ただし、いまのマウントは手で行ったもので、Proxmox のストレージにもまだ登録していません。次の第39部では、起動のときに NFS が正しくマウントされるようにし、Proxmox にバックアップ専用のストレージとして登録して、定期のバックアップを準備します。

# 第39部　保存先の登録と定期バックアップの準備
## はじめに

### 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第2巻の第39部です。第38部で、TrueNAS の NFS の共有 `/mnt/backup` を `/mnt/pve/backup` にマウントし、Proxmox の root から書き込めることを確かめました。ここでは次のことを行います。

1. 起動のときにも NFS が正しくマウントされるようにする（systemd のマウントのユニットが古い設定のままだったのを直す）
2. Proxmox に、バックアップ専用のストレージ `truenas-backup` として登録する
3. バックアップする VM・LXC と容量を調べ、PostgreSQL のバックアップの方式・世代・時刻を決める
4. LXC 109 の定期バックアップのジョブを、**無効のまま**登録する
5. PostgreSQL の論理バックアップのスクリプトを置く

決めたことは次のとおりです。

| 項目 | 内容 |
|---|---|
| 世代 | 日次7・週次4・月次3 |
| PostgreSQL の論理バックアップ | 毎日 02:00（日本時間） |
| LXC 109 の Proxmox のバックアップ | 毎日 03:00（日本時間） |

この部は、スクリプトを置いたあと、週次・月次の世代に使うハードリンクが NFS で作れるかを試すところまでです。初めてのバックアップの実行と、ジョブ・タイマーの有効化は、第40部・第41部で行います。

### 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **pve**：Proxmox のホスト（root）

## 第1章　マウントのユニットを直す

### 1.1　いまの設定

> **実行先：pve**

```bash
echo "===== PROXMOX STORAGE CONFIGURATION ====="
cat /etc/pve/storage.cfg

echo "===== STORAGE STATUS ====="
pvesm status

echo "===== BACKUP DIRECTORY ====="
findmnt -T /mnt/pve/backup
df -hT /mnt/pve/backup

echo "===== VZDUMP CONFIGURATION ====="
if [ -f /etc/vzdump.conf ]; then
  cat /etc/vzdump.conf
else
  echo "No /etc/vzdump.conf"
fi
```

`/mnt/pve/backup` は NFS でマウントされていましたが、Proxmox のストレージにはまだ登録されていません。このマウントがどこで管理されているかを調べます。

```bash
echo "===== FSTAB NFS ENTRIES ====="
grep -nE 'nfs|/mnt/pve/backup' /etc/fstab || true

echo "===== SYSTEMD MOUNT STATUS ====="
systemctl status mnt-pve-backup.mount --no-pager

echo "===== MOUNT UNIT FILE ====="
systemctl cat mnt-pve-backup.mount

echo "===== PROXMOX NFS STORAGE REFERENCES ====="
grep -RniE '192\.168\.0\.254|/mnt/backup|/mnt/pve/backup' \
  /etc/pve/storage.cfg /etc/fstab /etc/systemd/system 2>/dev/null
```

`/etc/fstab` には何もなく、`/etc/systemd/system/mnt-pve-backup.mount`（`Description=Mount storage 'backup' under /mnt/pve`）がありました。**このユニットのファイルは、NFS ではなく ext4 のローカルのディスク（UUID `8cab893f-75f0-478d-842b-e94558853d14`）を指していました。**

### 1.2　食い違いを確かめる

```bash
echo "===== KERNEL MOUNT TABLE ====="
grep -E ' /mnt/pve/backup ' /proc/mounts

echo "===== FINDMNT DETAILS ====="
findmnt -T /mnt/pve/backup -o TARGET,SOURCE,FSTYPE,OPTIONS

echo "===== SYSTEMD MOUNT PROPERTIES ====="
systemctl show mnt-pve-backup.mount \
  -p ActiveState -p SubState -p What -p Where -p Type -p FragmentPath

echo "===== UUID DEVICE CHECK ====="
blkid -U 8cab893f-75f0-478d-842b-e94558853d14

echo "===== BLOCK DEVICE DETAILS ====="
lsblk -o NAME,TYPE,FSTYPE,UUID,SIZE,MOUNTPOINTS
```

実際のマウントは `192.168.0.254:/mnt/backup`（NFS）で、systemd がいま覚えている設定も NFS でした。その UUID のディスクはどこにもありません。

```bash
echo "===== SYSTEMD UNIT SOURCE ====="
systemctl show mnt-pve-backup.mount \
  -p FragmentPath -p SourcePath -p DropInPaths \
  -p What -p Where -p Type -p NeedDaemonReload

echo "===== UNIT FILE AND LINKS ====="
ls -l /etc/systemd/system/mnt-pve-backup.mount
ls -l /etc/systemd/system/multi-user.target.wants/mnt-pve-backup.mount

echo "===== UNIT FILE CONTENT WITH LINE NUMBERS ====="
nl -ba /etc/systemd/system/mnt-pve-backup.mount

echo "===== SYSTEMD UNIT OVERRIDES ====="
find /etc/systemd/system/mnt-pve-backup.mount.d \
  -maxdepth 2 -type f -print 2>/dev/null

echo "===== MOUNT UNIT REFERENCES ====="
grep -RniE 'mnt-pve-backup|192\.168\.0\.254:/mnt/backup' \
  /etc/systemd /run/systemd/generator /run/systemd/transient \
  /etc/pve 2>/dev/null
```

ファイルは5月24日から変わっておらず、`Type=ext4`・`What=/dev/disk/by-uuid/8cab893f-…` のままでした。上書きする設定（drop-in）もありません。

```bash
echo "===== SYSTEMD UNIT STATUS ====="
systemctl status mnt-pve-backup.mount --no-pager -l

echo "===== SYSTEMD UNIT TIMESTAMPS ====="
systemctl show mnt-pve-backup.mount \
  -p FragmentPath -p ActiveState -p SubState \
  -p ActiveEnterTimestamp -p StateChangeTimestamp \
  -p InactiveEnterTimestamp -p NeedDaemonReload \
  -p What -p Where -p Type

echo "===== MOUNT UNIT JOURNAL ====="
journalctl -b -u mnt-pve-backup.mount --no-pager -o short-iso

echo "===== ACTUAL KERNEL MOUNT ====="
findmnt -T /mnt/pve/backup -o TARGET,SOURCE,FSTYPE,OPTIONS

echo "===== PID 1 MOUNT TABLE ====="
grep ' /mnt/pve/backup ' /proc/1/mountinfo
```

いまの NFS のマウントは正しく動いています（systemd は、手でマウントした NFS を覚えています）。しかし、**このまま再起動すると、ファイルの ext4 の設定が読み込まれます。** ファイルを NFS の設定にそろえます。

> **注意**：ここでは `daemon-reload` も、マウントの解除も、再起動もしません。

### 1.3　ユニットのファイルを NFS にする

いまのファイルをバックアップしてから書き換え、`systemd-analyze verify` で検査します。

```bash
BACKUP="/root/mnt-pve-backup.mount.before-nfs-20261122"

echo "===== BACKUP EXISTENCE CHECK ====="
if [ -e "$BACKUP" ]; then
  echo "ERROR: backup file already exists: $BACKUP"
else
  cp -a /etc/systemd/system/mnt-pve-backup.mount "$BACKUP"
  echo "BACKUP_CREATED=$?"
fi

echo "===== WRITE NFS MOUNT UNIT ====="
if [ -f "$BACKUP" ]; then
  cat > /etc/systemd/system/mnt-pve-backup.mount <<'EOF'
[Unit]
Description=Mount TrueNAS NFS backup storage
Wants=network-online.target
After=network-online.target

[Mount]
What=192.168.0.254:/mnt/backup
Where=/mnt/pve/backup
Type=nfs
Options=defaults,_netdev,vers=3

[Install]
WantedBy=multi-user.target
EOF
  echo "WRITE_EXIT=$?"
else
  echo "WRITE_SKIPPED: backup was not created"
fi

echo "===== VERIFY UNIT SYNTAX ====="
systemd-analyze verify /etc/systemd/system/mnt-pve-backup.mount
echo "VERIFY_EXIT=$?"

echo "===== CURRENT UNIT FILE ====="
cat /etc/systemd/system/mnt-pve-backup.mount
```

バックアップ（`/root/mnt-pve-backup.mount.before-nfs-20261122`）ができ、書き換えたファイルは `VERIFY_EXIT=0` でした。

### 1.4　systemd に読み込ませる

いまの NFS のマウントは動いたままにし、マウントのやり直しや解除はしません。

```bash
echo "===== RELOAD SYSTEMD CONFIGURATION ====="
systemctl daemon-reload
echo "DAEMON_RELOAD_EXIT=$?"

echo "===== LOADED UNIT CONFIGURATION ====="
systemctl show mnt-pve-backup.mount \
  -p What -p Where -p Type -p ActiveState -p SubState \
  -p NeedDaemonReload -p FragmentPath

echo "===== MOUNT STATUS ====="
findmnt -T /mnt/pve/backup -o TARGET,SOURCE,FSTYPE,OPTIONS

echo "===== ENABLED AT BOOT ====="
systemctl is-enabled mnt-pve-backup.mount
```

```text
DAEMON_RELOAD_EXIT=0
Where=/mnt/pve/backup
What=192.168.0.254:/mnt/backup
Type=nfs
ActiveState=active
SubState=mounted
NeedDaemonReload=no
===== ENABLED AT BOOT =====
enabled
```

ファイルと動いている設定がそろい、起動のときにも NFS がマウントされます。

## 第2章　Proxmox のストレージに登録する

### 2.1　名前がぶつからないか

ストレージの ID は `truenas-backup` にします。

```bash
echo "===== EXISTING STORAGE CONFIGURATION ====="
cat /etc/pve/storage.cfg

echo "===== STORAGE ID COLLISION CHECK ====="
if grep -qE '^[[:space:]]*(dir|nfs|pbs|cifs):[[:space:]]+truenas-backup([[:space:]]|$)' /etc/pve/storage.cfg; then
  echo "COLLISION: truenas-backup already exists"
else
  echo "NO_COLLISION"
fi

echo "===== CURRENT STORAGE STATUS ====="
pvesm status
```

`NO_COLLISION` でした。

### 2.2　登録する

すでにある NFS のマウントを使う「ディレクトリ」のストレージとして登録し、Proxmox に二重にマウントさせないようにします。中身は `backup` だけにし（VM のディスクなどには使わない）、`--is_mountpoint 1` を付けます。これで、NFS がマウントされていないときに、ローカルの空のディレクトリへバックアップを書いてしまうことを防ぎます。登録の直前に、マウントの元と種類を確かめ、合っているときだけ登録します。

```bash
echo "===== PRE-REGISTRATION SAFETY CHECK ====="
SOURCE="$(findmnt -n -o SOURCE -T /mnt/pve/backup)"
FSTYPE="$(findmnt -n -o FSTYPE -T /mnt/pve/backup)"

echo "SOURCE=$SOURCE"
echo "FSTYPE=$FSTYPE"

if [ "$SOURCE" = "192.168.0.254:/mnt/backup" ] && \
   [ "$FSTYPE" = "nfs" ] && \
   mountpoint -q /mnt/pve/backup; then

  echo "===== ADD PROXMOX DIRECTORY STORAGE ====="
  pvesm add dir truenas-backup \
    --path /mnt/pve/backup \
    --content backup \
    --is_mountpoint 1 \
    --nodes pve

  echo "===== ADD COMMAND EXIT CODE ====="
  echo "$?"

else
  echo "REGISTRATION_ABORTED: NFS mount verification failed"
fi
```

`SOURCE=192.168.0.254:/mnt/backup`、`FSTYPE=nfs` で、終了コードは `0` でした。

```bash
echo "===== REGISTERED STORAGE CONFIGURATION ====="
grep -A6 -B1 -n 'truenas-backup' /etc/pve/storage.cfg

echo "===== STORAGE STATUS ====="
pvesm status --storage truenas-backup

echo "===== BACKUP CONTENT LIST ====="
pvesm list truenas-backup

echo "===== MOUNTPOINT VERIFICATION ====="
findmnt -T /mnt/pve/backup -o TARGET,SOURCE,FSTYPE,OPTIONS

echo "===== BACKUP DIRECTORY CONTENTS ====="
ls -lah /mnt/pve/backup
```

```text
dir: truenas-backup
     path /mnt/pve/backup
     content backup
     is_mountpoint 1
     nodes pve
```

`truenas-backup` は `active` で、空きは約 1.89TiB、バックアップの一覧はまだ空です。`/mnt/pve/backup/dump` もできました。

## 第3章　バックアップする対象を調べる

### 3.1　VM と LXC

```bash
echo "===== VM INVENTORY ====="
qm list

echo "===== LXC INVENTORY (ID BELOW 400) ====="
pct list | awk 'NR == 1 || $1 < 400'

echo "===== VZDUMP CURRENT CONFIGURATION ====="
if [ -f /etc/vzdump.conf ]; then
  cat /etc/vzdump.conf
else
  echo "No /etc/vzdump.conf"
fi

echo "===== BACKUP STORAGE STATUS ====="
pvesm status --storage truenas-backup
```

> **注意**：**VM 100（TrueNAS）は、この NFS の保存先を出しているサーバーそのものです。** 自分の NFS に自分のバックアップを書くと、壊れたときに戻せなくなる（循環する）ため、`truenas-backup` へのバックアップの対象にはしません。TrueNAS 自体の守りは、別に考えます。

### 3.2　ディスクの構成

```bash
echo "===== VM DISK CONFIGURATIONS ====="
for id in 101 102 104 126 220 230; do
  echo
  echo "--- VM $id ---"
  qm config "$id" | grep -E '^(name|boot|bios|machine|scsi[0-9]+|sata[0-9]+|virtio[0-9]+|ide[0-9]+|efidisk[0-9]+|tpmstate[0-9]+|unused[0-9]+):'
done

echo
echo "===== LXC ROOTFS AND MOUNT CONFIGURATIONS ====="
for id in 103 105 107 108 109 111 113 114 115 118 119 120 121 123 129 134 140 141 147 199 200 201 204 205 206 208 209 350; do
  echo
  echo "--- LXC $id ---"
  pct config "$id" | grep -E '^(hostname|rootfs|mp[0-9]+|unused[0-9]+|unprivileged|features):'
done

echo
echo "===== NFS BACKUP STORAGE CONTENT ====="
pvesm list truenas-backup
```

```bash
echo "===== VM 101 BACKUP SETTINGS ====="
qm config 101

echo "===== VM 220 BACKUP SETTINGS ====="
qm config 220

echo "===== VM 230 BACKUP SETTINGS ====="
qm config 230

echo "===== POSTGRESQL LXC 109 ====="
pct config 109

echo "===== NVIDIA LXC 208 ====="
pct config 208

echo "===== OLLAMA LXC 209 ====="
pct config 209

echo "===== NVIDIA HOST DIRECTORY ====="
ls -ld /opt/nvidia-lxc-570
du -sh /opt/nvidia-lxc-570 2>/dev/null
```

| 対象 | 気をつけること |
|---|---|
| VM 220 security-core・VM 230 ai-defense-manager | このシステムの中心。守る優先度が高い |
| LXC 109 postgresql | 追加のマウントなし、50GB。コンテナのバックアップに加えて、DB の論理バックアップも要る |
| VM 101 | GPU を PCI で渡しているため、戻すときは GPU の割り当てとホストのドライバーも確かめ直す |
| VM 220 | `vmbr0` と内部の `vmbr1` の2つのネットワークを使う |
| LXC 208・209 | ホストの `/opt/nvidia-lxc-570`（約72MB）を `mp8` でマウントしている。これは LXC のバックアップに入らないので、別に守る |

### 3.3　実際に使っている容量

```bash
echo "===== QEMU GUEST AGENT STATUS ====="
for id in 101 220 230; do
  echo
  echo "--- VM $id ---"
  if qm agent "$id" ping 2>/dev/null; then
    echo "--- FILESYSTEM USAGE ---"
    qm agent "$id" get-fsinfo
  else
    echo "GUEST_AGENT_UNAVAILABLE"
  fi
done

echo
echo "===== RUNNING LXC ROOT FILESYSTEM USAGE ====="
for id in 103 105 109 111 129 134 200 350; do
  echo
  echo "--- LXC $id ---"
  pct exec "$id" -- df -hP /
done

echo
echo "===== NVIDIA HOST DIRECTORY MOUNT ====="
findmnt -T /opt/nvidia-lxc-570 -o TARGET,SOURCE,FSTYPE,OPTIONS

echo
echo "===== VZDUMP AVAILABLE OPTIONS ====="
vzdump --help
```

（最後の `vzdump --help` は `Unknown option: help` になります。説明は `man vzdump` で読みます。）

| 対象 | 使っている量 |
|---|---:|
| VM 220 security-core | 約 26.1GiB |
| LXC 103 Prometheus | 1.9GB |
| LXC 105 Grafana | 2.4GB |
| LXC 109 PostgreSQL | 1.7GB |
| LXC 111 Wiki | 2.1GB |
| LXC 129 Open WebUI | 16GB |
| LXC 134 Qdrant | 1.2GB |
| LXC 200 Novel | 39GB |
| LXC 350 easywrider | 59GB |

測れた分だけで約 150GB（圧縮の前）です。VM 101 と 230 は QEMU Guest Agent に答えず、測れませんでした。

## 第4章　PostgreSQL のバックアップの方式

### 4.1　PostgreSQL の様子

```bash
echo "===== POSTGRESQL SERVICE STATUS ====="
pct exec 109 -- pg_isready

echo
echo "===== POSTGRESQL VERSION AND DATABASE SIZES ====="
pct exec 109 -- runuser -u postgres -- psql -X -v ON_ERROR_STOP=1 -At -F '|' -c "
SELECT version();
SELECT datname, pg_size_pretty(pg_database_size(datname))
FROM pg_database
WHERE datallowconn
ORDER BY pg_database_size(datname) DESC;
"

echo
echo "===== POSTGRESQL WAL CONFIGURATION ====="
pct exec 109 -- runuser -u postgres -- psql -X -v ON_ERROR_STOP=1 -At -F '|' -c "
SHOW archive_mode;
SHOW wal_level;
SHOW max_wal_size;
SHOW data_directory;
"

echo
echo "===== POSTGRESQL WAL DIRECTORY SIZE ====="
pct exec 109 -- runuser -u postgres -- psql -X -v ON_ERROR_STOP=1 -At -c "
SELECT pg_size_pretty(COALESCE(SUM(size), 0))
FROM pg_ls_waldir();
"
```

PostgreSQL は 17.11 で、いちばん大きい DB は `agent_memory`（約205MB）、次が `novel`（約78MB）でした。`archive_mode` は `off` で、WAL は約32MB です。

### 4.2　ロール・テーブルスペース・拡張

パスワードの情報は表示しません。

```bash
echo "===== BACKUP TOOL VERSIONS ====="
pct exec 109 -- pg_dump --version
pct exec 109 -- pg_dumpall --version

echo
echo "===== POSTGRESQL ROLES (NO PASSWORD DATA) ====="
pct exec 109 -- runuser -u postgres -- psql -X -d postgres -P pager=off -c "
SELECT rolname, rolsuper, rolcreatedb, rolcreaterole, rolreplication, rolcanlogin
FROM pg_roles
ORDER BY rolname;
"

echo
echo "===== TABLESPACES ====="
pct exec 109 -- runuser -u postgres -- psql -X -d postgres -P pager=off -c "
SELECT spcname, pg_tablespace_location(oid) AS location
FROM pg_tablespace
ORDER BY spcname;
"

echo
echo "===== INSTALLED EXTENSIONS PER DATABASE ====="
pct exec 109 -- bash -lc '
runuser -u postgres -- psql -X -d postgres -Atc "
SELECT datname
FROM pg_database
WHERE datallowconn = true AND NOT datistemplate
ORDER BY datname;
" | while IFS= read -r db; do
  echo "--- DATABASE: $db ---"
  runuser -u postgres -- psql -X -d "$db" -Atc "
  SELECT extname || '\'' | version='\'' || extversion
  FROM pg_extension
  ORDER BY extname;
  "
done
'
```

| 項目 | 結果 |
|---|---|
| `pg_dump` / `pg_dumpall` | サーバーと同じ 17.11 |
| ロール | 33（`wazuh_collector` はふつうのログインのロール） |
| テーブルスペース | `pg_default` と `pg_global` だけ |
| 拡張 | `plpgsql` と `vector` 0.8.7（`easywrider`・`postgres`・`vector_db` で使用） |

### 4.3　データの量と NFS の容量

```bash
echo "===== POSTGRESQL DATA DIRECTORY ====="
pct exec 109 -- du -sh /var/lib/postgresql/17/main
pct exec 109 -- du -sh /var/lib/postgresql/17/main/base
pct exec 109 -- du -sh /var/lib/postgresql/17/main/pg_wal

echo
echo "===== PGVECTOR PACKAGE ====="
pct exec 109 -- dpkg-query -W -f='${Package} ${Version}\n' postgresql-17-pgvector 2>/dev/null
pct exec 109 -- ls -l /usr/share/postgresql/17/extension/vector.control

echo
echo "===== NFS BACKUP CAPACITY ====="
findmnt /mnt/pve/backup
df -hP /mnt/pve/backup
pvesm status --storage truenas-backup
```

データは 475MB（`base` 442MB、WAL 33MB）で、pgvector 0.8.7 も入っていました。NFS には約 1.9TB の空きがあります。

### 4.4　LXC 109 のスナップショット

```bash
echo "===== LXC 109 CONFIGURATION ====="
pct config 109

echo
echo "===== LOCAL-LVM STORAGE CONFIGURATION ====="
grep -A8 -B1 '^lvmthin: local-lvm' /etc/pve/storage.cfg

echo
echo "===== LOCAL-LVM STATUS ====="
pvesm status --storage local-lvm

echo
echo "===== BACKUP STORAGE CONFIGURATION ====="
grep -A8 -B1 '^dir: truenas-backup' /etc/pve/storage.cfg

echo
echo "===== BACKUP DIRECTORY ====="
ls -ld /mnt/pve/backup /mnt/pve/backup/dump
```

```bash
echo "===== LVM-THIN POOL CAPACITY ====="
lvs -a -o vg_name,lv_name,lv_attr,lv_size,data_percent,metadata_percent

echo
echo "===== LXC 109 ROOTFS VOLUME ====="
lvs -o vg_name,lv_name,lv_attr,lv_size,data_percent,metadata_percent pve/vm-109-disk-0

echo
echo "===== SNAPSHOT CAPABILITY ====="
pvesm status --storage local-lvm
```

LXC 109 は Debian 13 の非特権の LXC で、ディスクは `local-lvm`（LVM-thin）の `pve/vm-109-disk-0` だけです。`local-lvm` は 61.66%、メタデータは 2.18% で、スナップショットの余裕は足ります。

### 4.5　方式を決める

| 対象 | 方式 | 目的 |
|---|---|---|
| PostgreSQL のすべての DB | `pg_dump` のカスタム形式（`-Fc`）で1つずつ | DB ごとに戻せる |
| PostgreSQL のロールなど | `pg_dumpall --globals-only` | ロール・権限を戻せる |
| LXC 109 | Proxmox の `vzdump` の snapshot | OS・PostgreSQL 本体・設定を戻せる |
| pgvector | パッケージと拡張の版を記録 | 戻す先で拡張を用意できる |

> **注意**：`pg_dumpall --globals-only` の出力には、ロールのパスワードのハッシュが入ることがあります。保存するファイルは root だけが読み書きできるようにします。

保存する世代は**日次7・週次4・月次3**にしました（構築時に確かめて決めました）。

## 第5章　スケジュールを決める

### 5.1　いまのジョブ

```bash
echo "===== PROXMOX BACKUP JOBS ====="
if [ -f /etc/pve/jobs.cfg ]; then
  cat /etc/pve/jobs.cfg
else
  echo "NO jobs.cfg"
fi

echo
echo "===== VZDUMP CRON ENTRIES ====="
grep -RniE 'vzdump|pg_dump|pg_dumpall' \
  /etc/cron.d /etc/cron.daily /etc/cron.weekly /etc/cron.monthly \
  /var/spool/cron/crontabs 2>/dev/null

echo
echo "===== BACKUP-RELATED SYSTEMD TIMERS ====="
systemctl list-timers --all --no-pager | grep -Ei 'backup|vzdump|postgres|dump'
```

Proxmox のバックアップのジョブも、PostgreSQL の cron も、バックアップのタイマーもありませんでした（`/etc/cron.d/vzdump` は標準のファイルで、中身はコメントだけです）。

時刻は次のように決めました（日本時間）。

| 時刻 | 処理 |
|---|---|
| 毎日 02:00 | PostgreSQL の論理バックアップ |
| 毎日 03:00 | LXC 109 の snapshot のバックアップ |
| 毎週日曜 | その日の分を週次の世代にする |
| 毎月1日 | その日の分を月次の世代にする |

### 5.2　Proxmox の版とバックアップのジョブの機能

```bash
echo "===== PROXMOX VERSION ====="
pveversion -v

echo
echo "===== VZDUMP COMMAND OPTIONS ====="
vzdump 109 --help 2>&1

echo
echo "===== PROXMOX BACKUP API ====="
pvesh get /cluster/backup --output-format json 2>&1

echo
echo "===== SYSTEMD VERSION ====="
systemctl --version | head -1
```

Proxmox VE は 8.4.20、systemd は 252 で、バックアップのジョブは `[]` でした。

```bash
echo "===== VZDUMP MANUAL ====="
if man -w vzdump >/dev/null 2>&1; then
  man -P cat vzdump | col -b | grep -n -A8 -B3 -E 'snapshot|prune-backups|keep-daily|keep-weekly|keep-monthly|storage|mode'
else
  echo "vzdump manual not found"
fi

echo
echo "===== BACKUP JOB API PARAMETERS ====="
pvesh usage /cluster/backup --verbose 2>&1

echo
echo "===== BACKUP JOB API SCHEMA ====="
pvesh get /cluster/backup --output-format json-pretty
```

世代は Proxmox の標準の機能（`--prune-backups 'keep-daily=7,keep-weekly=4,keep-monthly=3'`）で保てます。日・週・月の期間が重なると、実際に残る数は 14 より少なくなることがあります。

### 5.3　時刻の確かめ

```bash
echo "===== HOST TIMEZONE ====="
timedatectl show -p Timezone -p LocalRTC -p NTPSynchronized

echo
echo "===== DAILY 03:00 SCHEDULE VALIDATION ====="
systemd-analyze calendar '*-*-* 03:00:00'
```

Proxmox のホストは `Timezone=Asia/Tokyo`、NTP と同期していて、`*-*-* 03:00:00` は毎日 03:00（日本時間）と解釈されました。

## 第6章　LXC 109 のジョブを無効のまま登録する

無効（`--enabled 0`）で登録するので、この操作ではバックアップは行われず、スケジュールも動きません。

> **実行先：pve**

```bash
pvesh create /cluster/backup \
  --id lxc109-daily \
  --node pve \
  --vmid 109 \
  --storage truenas-backup \
  --mode snapshot \
  --compress zstd \
  --prune-backups 'keep-daily=7,keep-weekly=4,keep-monthly=3' \
  --schedule '*-*-* 03:00:00' \
  --enabled 0 \
  --repeat-missed 0 \
  --comment 'LXC 109 daily snapshot backup to TrueNAS'
```

何も表示されずに終わります。登録された内容を確かめます。

```bash
echo "===== REGISTERED BACKUP JOB ====="
pvesh get /cluster/backup --output-format json-pretty

echo
echo "===== BACKUP JOB CONFIGURATION ====="
cat /etc/pve/jobs.cfg
```

| 項目 | 値 |
|---|---|
| 対象 | LXC 109 だけ |
| 保存先 | `truenas-backup` |
| 時刻 | 毎日 03:00 |
| 方式・圧縮 | snapshot・zstd |
| 世代 | `keep-daily=7,keep-monthly=3,keep-weekly=4` |
| 実行の漏れの補い | しない（`repeat-missed 0`） |
| 有効 | `enabled 0`（無効） |

API の答えと `/etc/pve/jobs.cfg` は同じでした。

## 第7章　PostgreSQL の論理バックアップのスクリプト

### 7.1　保存先と道具

```bash
echo "===== BACKUP STORAGE DIRECTORY ====="
find /mnt/pve/backup -maxdepth 2 -printf '%M %u:%g %p\n' | sort

echo
echo "===== STORAGE MOUNT ====="
findmnt /mnt/pve/backup

echo
echo "===== STORAGE CAPACITY ====="
df -h /mnt/pve/backup
```

いまあるのは `/mnt/pve/backup` と `/mnt/pve/backup/dump` だけでした（どちらも `root:root`）。

```bash
echo "===== LXC 109 STATUS ====="
pct status 109

echo
echo "===== POSTGRESQL VERSION AND TIMEZONE ====="
pct exec 109 -- bash -lc '
  pg_dump --version
  pg_dumpall --version
  date "+%Y-%m-%d %H:%M:%S %Z %z"
  timedatectl show -p Timezone 2>/dev/null
'

echo
echo "===== DATABASE LIST ====="
pct exec 109 -- runuser -u postgres -- psql -X -At -d postgres -c "
SELECT datname
FROM pg_database
WHERE datallowconn
  AND NOT datistemplate
ORDER BY datname;
"

echo
echo "===== POSTGRESQL BACKUP TOOL AVAILABILITY ====="
pct exec 109 -- bash -lc '
  command -v pg_dump
  command -v pg_dumpall
  command -v psql
  command -v runuser
'
```

LXC 109 は動いていて、`pg_dump`・`pg_dumpall`・`psql`・`runuser` が使えます。LXC 109 も Proxmox のホストも `Asia/Tokyo` です。テンプレートを除いた DB は17個でした（`agent_db`・`agent_memory`・`aiagent`・`aipmo`・`cerebrum`・`easywrider`・`movie`・`nfaipmo`・`novel`・`orchivio`・`postgres`・`security_workbench`・`tester`・`vector_db`・`winfilemgr`・`writer`・`writers`）。

```bash
echo "===== DATABASE SIZES ====="
pct exec 109 -- runuser -u postgres -- psql -X -P pager=off -d postgres -c "
SELECT
  datname AS database,
  pg_size_pretty(pg_database_size(datname)) AS size
FROM pg_database
WHERE datallowconn
  AND NOT datistemplate
ORDER BY pg_database_size(datname) DESC;
"

echo
echo "===== INSTALLED EXTENSIONS ====="
pct exec 109 -- bash -lc '
for db in $(runuser -u postgres -- psql -X -At -d postgres -c "
  SELECT datname
  FROM pg_database
  WHERE datallowconn AND NOT datistemplate
  ORDER BY datname
"); do
  echo "--- $db ---"
  runuser -u postgres -- psql -X -At -d "$db" -c "
    SELECT extname || E'\'' '\''
           || extversion
    FROM pg_extension
    ORDER BY extname;
  "
done
'

echo
echo "===== PGVECTOR PACKAGE ====="
pct exec 109 -- dpkg-query -W -f='${Package} ${Version}\n' postgresql-17-pgvector
```

17個の DB はあわせて約 450MB で、`vector` の拡張を使うのは `easywrider`・`postgres`・`vector_db` の3つ、パッケージは `postgresql-17-pgvector 0.8.7-1.pgdg13+1` でした。

### 7.2　保存するもの

| ファイル | 内容 |
|---|---|
| `globals.sql` | ロールなど（パスワードのハッシュを含むので root だけが読める） |
| `<DB名>.dump` | DB ごとのカスタム形式のダンプ（17個） |
| `database-list.txt`・`postgresql-version.txt`・`extensions.tsv` | DB の一覧・PostgreSQL の版・拡張と版 |
| `SHA256SUMS` | すべてのファイルのチェックサム |

日次は `daily/<日付>`、週次（日曜）は `weekly/<年-W週>`、月次（1日）は `monthly/<年-月>` で、週次と月次は日次のファイルへのハードリンク（`cp -al`）にして、同じデータを3回保存しないようにします。

### 7.3　名前とディレクトリがぶつからないか

```bash
echo "===== POSTGRESQL BACKUP UNIT COLLISION CHECK ====="
for f in \
  /usr/local/sbin/pg-logical-backup.sh \
  /etc/systemd/system/pg-logical-backup.service \
  /etc/systemd/system/pg-logical-backup.timer
do
  if [ -e "$f" ]; then
    ls -l "$f"
  else
    echo "NOT_EXISTS: $f"
  fi
done

echo
echo "===== DAILY 02:00 JST SCHEDULE VALIDATION ====="
systemd-analyze calendar '*-*-* 02:00:00'

echo
echo "===== EXISTING RELATED SYSTEMD UNITS ====="
systemctl list-unit-files --no-legend | grep -Ei 'postgres.*backup|pg.*backup' || true
```

3つとも `NOT_EXISTS` で、`*-*-* 02:00:00` は毎日 02:00（日本時間）と解釈されました。

```bash
echo "===== BACKUP SCRIPT DIRECTORY ====="
ls -ld /usr/local/sbin

echo
echo "===== BACKUP STORAGE ROOT ====="
ls -ld /mnt/pve/backup
ls -ld /mnt/pve/backup/dump

echo
echo "===== LOCAL LOCK DIRECTORY ====="
ls -ld /run/lock
```

`/usr/local/sbin`・`/mnt/pve/backup`・`/run/lock` とも問題ありませんでした。

### 7.4　スクリプトを置く

スクリプトの安全のための作りは次のとおりです。

- NFS がマウントされていなければ止まる（マウントの元が `192.168.0.254:/mnt/backup` で NFS であることも確かめる）
- 同時に2つ動かないようにロックする（`flock`）
- 一時のディレクトリ（`.staging`）に書き、すべてのチェックサムを作って確かめてから、日次のディレクトリへ移す
- root だけが読み書きできる権限（`umask 077`、ディレクトリは `700`）
- 世代の数を超えた古いものだけを消す

この段階ではスクリプトを置くだけで、DB のダンプはしません。

> **実行先：pve**

```bash
cat > /usr/local/sbin/pg-logical-backup.sh <<'SCRIPT'
#!/bin/bash

# PostgreSQL logical backup for LXC 109
# Run as root on Proxmox host.

PATH=/usr/sbin:/usr/bin:/sbin:/bin
export PATH
umask 077

CTID=109
MOUNT=/mnt/pve/backup
BASE="$MOUNT/postgresql"
DAILY="$BASE/daily"
WEEKLY="$BASE/weekly"
MONTHLY="$BASE/monthly"
STAGING="$BASE/.staging"
LOCK=/run/lock/pg-logical-backup.lock

log() {
    printf '%s %s\n' "$(date '+%F %T %Z')" "$*"
}

fail() {
    log "ERROR: $*"
    exit 1
}

# Prevent concurrent runs.
exec 9>"$LOCK" || fail "Cannot open lock file"
flock -n 9 || fail "Another backup process is running"

# Confirm the expected NFS mount is active.
mountpoint -q "$MOUNT" || fail "Backup mount is unavailable"
findmnt -rn -T "$MOUNT" -o SOURCE,FSTYPE |
    grep -Fq '192.168.0.254:/mnt/backup nfs' ||
    fail "Unexpected backup filesystem"

# Confirm the container is running.
pct status "$CTID" | grep -q 'status: running' ||
    fail "LXC $CTID is not running"

# Prepare directories.
for dir in "$DAILY" "$WEEKLY" "$MONTHLY" "$STAGING"; do
    mkdir -p "$dir" || fail "Cannot create $dir"
    chmod 700 "$dir" || fail "Cannot secure $dir"
done

DATE=$(date '+%F')
WEEK=$(date '+%G-W%V')
MONTH=$(date '+%Y-%m')
DAY=$(date '+%d')

FINAL="$DAILY/$DATE"
WORK="$STAGING/${DATE}-$$"

[ ! -e "$FINAL" ] || fail "Daily backup already exists: $FINAL"

mkdir -m 700 "$WORK" || fail "Cannot create staging directory"

cleanup() {
    if [ -d "$WORK" ]; then
        rm -rf -- "$WORK"
    fi
}
trap cleanup EXIT

log "Starting PostgreSQL logical backup for LXC $CTID"

# Save global objects, including role password hashes.
pct exec "$CTID" -- runuser -u postgres -- \
    pg_dumpall --globals-only > "$WORK/globals.sql" ||
    fail "Global objects dump failed"

# Save database inventory.
pct exec "$CTID" -- runuser -u postgres -- \
    psql -X -At -d postgres -c "
        SELECT datname
        FROM pg_database
        WHERE datallowconn AND NOT datistemplate
        ORDER BY datname;
    " > "$WORK/database-list.txt" ||
    fail "Database inventory query failed"

[ -s "$WORK/database-list.txt" ] ||
    fail "Database inventory is empty"

# Save PostgreSQL version.
pct exec "$CTID" -- runuser -u postgres -- \
    psql -X -At -d postgres -c "SELECT version();" \
    > "$WORK/postgresql-version.txt" ||
    fail "PostgreSQL version query failed"

# Save extension inventory.
while IFS= read -r db; do
    [ -n "$db" ] || continue

    case "$db" in
        *[!A-Za-z0-9_-]*)
            fail "Unexpected database name: $db"
            ;;
    esac

    {
        printf '%s\t' "$db"
        pct exec "$CTID" -- runuser -u postgres -- \
            psql -X -At -F $'\t' -d "$db" -c \
            "SELECT extname, extversion FROM pg_extension ORDER BY extname;" ||
            fail "Extension query failed for $db"
    } >> "$WORK/extensions.tsv" ||
        fail "Cannot write extension inventory"

    log "Dumping database: $db"
    pct exec "$CTID" -- runuser -u postgres -- \
        pg_dump -Fc -d "$db" > "$WORK/${db}.dump" ||
        fail "Database dump failed: $db"

    [ -s "$WORK/${db}.dump" ] ||
        fail "Database dump is empty: $db"

done < "$WORK/database-list.txt"

[ -s "$WORK/globals.sql" ] ||
    fail "Global objects dump is empty"

# Create checksums for all backup files.
(
    cd "$WORK" || exit 1
    find . -maxdepth 1 -type f ! -name SHA256SUMS -printf '%f\n' |
        LC_ALL=C sort |
        while IFS= read -r file; do
            sha256sum -- "$file"
        done
) > "$WORK/SHA256SUMS" ||
    fail "Checksum generation failed"

# Verify checksums before publishing the backup.
(
    cd "$WORK" || exit 1
    sha256sum -c SHA256SUMS
) || fail "Checksum verification failed"

# Publish daily backup atomically.
mv "$WORK" "$FINAL" || fail "Cannot publish daily backup"
trap - EXIT
log "Daily backup published: $FINAL"

# Weekly generation: Sunday only.
if [ "$DAY" != "00" ] && [ "$(date '+%u')" = "7" ]; then
    if [ ! -e "$WEEKLY/$WEEK" ]; then
        cp -al "$FINAL" "$WEEKLY/$WEEK" ||
            fail "Cannot create weekly hard-link generation"
        log "Weekly generation created: $WEEK"
    fi
fi

# Monthly generation: first day of month only.
if [ "$DAY" = "01" ]; then
    if [ ! -e "$MONTHLY/$MONTH" ]; then
        cp -al "$FINAL" "$MONTHLY/$MONTH" ||
            fail "Cannot create monthly hard-link generation"
        log "Monthly generation created: $MONTH"
    fi
fi

prune_generations() {
    local dir="$1"
    local keep="$2"
    local remove_list

    remove_list=$(find "$dir" -mindepth 1 -maxdepth 1 -type d \
        -printf '%f\n' | LC_ALL=C sort -r | tail -n "+$((keep + 1))")

    if [ -n "$remove_list" ]; then
        while IFS= read -r name; do
            [ -n "$name" ] || continue
            case "$name" in
                *[!A-Za-z0-9_-]*)
                    fail "Unexpected generation name in $dir: $name"
                    ;;
            esac
            rm -rf -- "$dir/$name" ||
                fail "Cannot prune generation: $dir/$name"
            log "Pruned generation: $dir/$name"
        done <<< "$remove_list"
    fi
}

prune_generations "$DAILY" 7
prune_generations "$WEEKLY" 4
prune_generations "$MONTHLY" 3

log "PostgreSQL logical backup completed successfully"
SCRIPT

chmod 700 /usr/local/sbin/pg-logical-backup.sh

echo "===== SCRIPT PERMISSIONS ====="
stat -c '%A %U:%G %n' /usr/local/sbin/pg-logical-backup.sh

echo
echo "===== SCRIPT SYNTAX CHECK ====="
bash -n /usr/local/sbin/pg-logical-backup.sh
echo "BASH_SYNTAX_EXIT=$?"
```

```text
===== SCRIPT PERMISSIONS =====
-rwx------ root:root /usr/local/sbin/pg-logical-backup.sh

===== SCRIPT SYNTAX CHECK =====
BASH_SYNTAX_EXIT=0
```

スクリプトは root だけが読み・実行できる `700` で置かれ、構文の検査も通りました。**まだ実行はしていません。**

### 7.5　NFS でハードリンクが作れるか

週次・月次の世代は日次のファイルへのハードリンクで作るため、TrueNAS の NFS の上でハードリンクが作れることが前提です。一時のファイルを2つ（元とリンク）作り、同じ inode になるかを確かめて、すぐに消します。バックアップのデータには触りません。

```bash
echo "===== NFS MOUNT DETECTION ====="
findmnt -rn -T /mnt/pve/backup -o SOURCE,FSTYPE
if findmnt -rn -T /mnt/pve/backup -o SOURCE,FSTYPE |
   grep -Fq '192.168.0.254:/mnt/backup nfs'; then
  echo "MOUNT_CHECK=PASS"
else
  echo "MOUNT_CHECK=FAIL"
fi

echo
echo "===== NFS HARDLINK TEST ====="
TEST_FILE="/mnt/pve/backup/.pg-hardlink-test-$$"
LINK_FILE="${TEST_FILE}.link"

cleanup_test() {
  rm -f -- "$TEST_FILE" "$LINK_FILE"
}
trap cleanup_test EXIT

printf 'temporary hardlink test\n' > "$TEST_FILE"

if ln "$TEST_FILE" "$LINK_FILE"; then
  stat -c 'inode=%i links=%h file=%n' "$TEST_FILE" "$LINK_FILE"
  if [ "$(stat -c '%i' "$TEST_FILE")" = "$(stat -c '%i' "$LINK_FILE")" ]; then
    echo "HARDLINK_TEST=PASS"
  else
    echo "HARDLINK_TEST=FAIL"
  fi
else
  echo "HARDLINK_TEST=FAIL"
fi

cleanup_test
trap - EXIT

echo
echo "===== TEST FILE CLEANUP ====="
if [ ! -e "$TEST_FILE" ] && [ ! -e "$LINK_FILE" ]; then
  echo "CLEANUP=PASS"
else
  echo "CLEANUP=FAIL"
fi
```

`MOUNT_CHECK=PASS`・`HARDLINK_TEST=PASS`・`CLEANUP=PASS` であれば、いまの世代の管理の方式のまま進められます。試験の結果は第40部の第1章に載せています（合格でした）。

## おわりに

第39部で、TrueNAS の保存先を Proxmox に登録し、定期のバックアップを準備しました。

| 項目 | 結果 |
|---|---|
| マウントのユニット | `mnt-pve-backup.mount` を ext4（存在しない UUID）から NFS に直した。バックアップ `/root/mnt-pve-backup.mount.before-nfs-20261122`。起動のときも有効 |
| ストレージ | `truenas-backup`（dir、`content backup`、`is_mountpoint 1`）、約 1.89TiB |
| バックアップの対象外 | VM 100（TrueNAS 自身） |
| 世代 | 日次7・週次4・月次3 |
| LXC 109 のジョブ | `lxc109-daily`（毎日 03:00、snapshot、zstd、`truenas-backup`）を**無効のまま**登録 |
| PostgreSQL の論理バックアップ | `/usr/local/sbin/pg-logical-backup.sh`（`700`、構文の検査は合格）を置いた。毎日 02:00 に動かす予定 |
| まだのこと | ハードリンクの試験の結果、systemd のサービスとタイマー、初めての実行、ジョブとタイマーの有効化、復元の試験 |

次の第40部では、ハードリンクの試験の結果を確かめ、PostgreSQL の論理バックアップを systemd で毎日動くようにします。

# 第40部　PostgreSQLの論理バックアップを完成させる
## はじめに

### 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第2巻の第40部です。第39部で、PostgreSQL の論理バックアップのスクリプト `/usr/local/sbin/pg-logical-backup.sh` を置き、週次・月次の世代に使うハードリンクが NFS で作れるかを試すところまで進みました。ここでは次のことを行います。

1. ハードリンクの試験の結果を確かめる
2. スクリプトを静的に確かめ、systemd のサービスとタイマーを**無効のまま**登録する
3. 初めてのバックアップを手で実行し、ファイルの権限・チェックサム・ダンプの形式を確かめる
4. 途中で失敗しても再実行で直せるように、スクリプトを安全な版に置き換える
5. 毎日 02:00 のタイマーを有効にする

### 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **pve**：Proxmox のホスト（root）

## 第1章　ハードリンクの試験の結果

第39部の最後の試験（NFS の上に一時ファイルを2つ作り、同じ inode になるかを確かめて消す）の結果は次のとおりでした。

| 確かめたこと | 結果 |
|---|---|
| マウント | `192.168.0.254:/mnt/backup nfs`、`MOUNT_CHECK=PASS` |
| ハードリンク | 2つのファイルが `inode=5 links=2`、`HARDLINK_TEST=PASS` |
| 後片付け | `CLEANUP=PASS` |

TrueNAS の NFS の上でハードリンクが使えるので、日次・週次・月次の世代を同じデータの実体で持つ方式のまま進めます。テストのファイルは消えています。

## 第2章　スクリプトを確かめ、ユニットを登録する

### 2.1　構文と権限

> **実行先：pve**

```bash
echo "===== SCRIPT CONTENT ====="
nl -ba /usr/local/sbin/pg-logical-backup.sh

echo
echo "===== SHELLCHECK AVAILABILITY ====="
if command -v shellcheck >/dev/null 2>&1; then
  shellcheck /usr/local/sbin/pg-logical-backup.sh
  echo "SHELLCHECK_EXIT=$?"
else
  echo "SHELLCHECK_NOT_INSTALLED"
fi

echo
echo "===== SCRIPT SYNTAX ====="
bash -n /usr/local/sbin/pg-logical-backup.sh
echo "BASH_SYNTAX_EXIT=$?"

echo
echo "===== SCRIPT PERMISSIONS ====="
stat -c '%A %U:%G %n' /usr/local/sbin/pg-logical-backup.sh
```

結果は `BASH_SYNTAX_EXIT=0`、権限は `-rwx------ root:root` でした。ShellCheck は入っていませんでしたが、ここでは入れません。

### 2.2　02:00 の時刻の書き方を確かめる

> **実行先：pve**

```bash
echo "===== BACKUP TARGET AND DATABASE DUMP ====="
grep -n -E '^(CTID|MOUNT|BASE|DAILY|WEEKLY|MONTHLY|STAGING|LOCK)=|pct exec|pg_dump|pg_dumpall|database-list|extensions.tsv|SHA256SUMS' \
  /usr/local/sbin/pg-logical-backup.sh

echo
echo "===== PUBLISH AND RETENTION LOGIC ====="
grep -n -A35 -B5 -E 'Publish daily|prune_generations|rm -rf' \
  /usr/local/sbin/pg-logical-backup.sh

echo
echo "===== SYSTEMD SCHEDULE VALIDATION ====="
systemd-analyze calendar '*-*-* 02:00:00'
```

`Normalized form: *-*-* 02:00:00`、次の実行は `Mon 2026-11-23 02:00:00 JST` と表示されました。

### 2.3　保存・削除の処理を読む

> **実行先：pve**

```bash
echo "===== BACKUP TARGET AND DUMP COMMANDS ====="
grep -n -E '^(CTID|MOUNT|BASE|DAILY|WEEKLY|MONTHLY|STAGING|LOCK)=|pct exec|pg_dump|pg_dumpall|database-list|extensions.tsv|SHA256SUMS' \
  /usr/local/sbin/pg-logical-backup.sh

echo
echo "===== PUBLISH AND DELETE OPERATIONS ====="
grep -n -A35 -B5 -E 'Publish daily|prune_generations|rm -rf' \
  /usr/local/sbin/pg-logical-backup.sh
```

出力から次のことを確かめました。

- バックアップの対象は LXC 109 だけ
- グローバルオブジェクト（ロールなど）と、データベースごとのダンプを保存する
- チェックサムを作って確かめたあとで、正式な日次の保存先に移す
- 削除の対象は、日次・週次・月次それぞれの世代のディレクトリの中だけ

### 2.4　サービスとタイマーを無効のまま登録する

ここではスクリプトを実行せず、タイマーも有効にしません。

> **実行先：pve**

```bash
cat > /etc/systemd/system/pg-logical-backup.service <<'EOF'
[Unit]
Description=PostgreSQL logical backup from LXC 109 to TrueNAS
Wants=network-online.target
After=network-online.target mnt-pve-backup.mount
Requires=mnt-pve-backup.mount

[Service]
Type=oneshot
User=root
Group=root
UMask=0077
ExecStart=/usr/local/sbin/pg-logical-backup.sh
TimeoutStartSec=3h
EOF

cat > /etc/systemd/system/pg-logical-backup.timer <<'EOF'
[Unit]
Description=Daily PostgreSQL logical backup at 02:00 JST

[Timer]
OnCalendar=*-*-* 02:00:00
Persistent=false
Unit=pg-logical-backup.service

[Install]
WantedBy=timers.target
EOF

echo "===== SYSTEMD UNIT SYNTAX CHECK ====="
systemd-analyze verify \
  /etc/systemd/system/pg-logical-backup.service \
  /etc/systemd/system/pg-logical-backup.timer
echo "VERIFY_EXIT=$?"

echo
echo "===== SYSTEMD DAEMON RELOAD ====="
systemctl daemon-reload
echo "DAEMON_RELOAD_EXIT=$?"

echo
echo "===== TIMER ENABLEMENT STATE ====="
systemctl is-enabled pg-logical-backup.timer 2>&1
echo "TIMER_ACTIVE_STATE:"
systemctl is-active pg-logical-backup.timer 2>&1
```

`systemd-analyze verify` と `daemon-reload` は `0`、タイマーは `disabled`・`inactive` でした。

### 2.5　登録した内容を確かめる

> **実行先：pve**

```bash
echo "===== SERVICE UNIT ====="
systemctl cat pg-logical-backup.service

echo
echo "===== TIMER UNIT ====="
systemctl cat pg-logical-backup.timer

echo
echo "===== TIMER STATUS ====="
systemctl status pg-logical-backup.timer --no-pager

echo
echo "===== TIMER LIST ====="
systemctl list-timers --all pg-logical-backup.timer

echo
echo "===== SERVICE EXECUTION STATE ====="
systemctl show pg-logical-backup.service \
  -p ActiveState -p SubState -p Result -p ExecMainStartTimestamp
```

サービスの `Result=success`・`ExecMainStartTimestamp` は空（まだ一度も動いていない）、タイマーは `0 timers listed.` でした。`preset: enabled` と表示されますが、これは systemd の既定の推奨の値で、いまの `disabled` を変えるものではありません。

## 第3章　初めてのバックアップ

### 3.1　手で実行する

タイマーは無効のままで、サービスを1回だけ起動します。PostgreSQL のサービスは止めません。

> **実行先：pve**

```bash
echo "===== START FIRST POSTGRESQL LOGICAL BACKUP ====="
systemctl start pg-logical-backup.service
echo "BACKUP_START_EXIT=$?"

echo
echo "===== SERVICE RESULT ====="
systemctl show pg-logical-backup.service \
  -p ActiveState -p SubState -p Result \
  -p ExecMainStartTimestamp -p ExecMainExitTimestamp

echo
echo "===== BACKUP LOG ====="
journalctl -u pg-logical-backup.service -n 100 --no-pager

echo
echo "===== TIMER REMAINS DISABLED ====="
systemctl is-enabled pg-logical-backup.timer 2>&1
systemctl is-active pg-logical-backup.timer 2>&1
```

ログで、17個のデータベースのダンプとグローバルオブジェクトの保存が終わり、SHA-256 のチェックサムがすべて `OK` になったことを確かめました。かかった時間は約1分です。保存先は次の2つです。

- 日次：`/mnt/pve/backup/postgresql/daily/2026-11-22`
- 週次：`/mnt/pve/backup/postgresql/weekly/2026-W47`

11月22日は日曜日なので、週次の世代も作られています。

### 3.2　保存したファイルを確かめる

ファイルを読むだけです。復元や DB への書き込みはしません。

> **実行先：pve**

```bash
BACKUP="/mnt/pve/backup/postgresql/daily/2026-11-22"
WEEKLY="/mnt/pve/backup/postgresql/weekly/2026-W47"

echo "===== BACKUP FILE PERMISSIONS ====="
find "$BACKUP" -maxdepth 1 -type f -printf '%M %u:%g %s %f\n' | sort

echo
echo "===== SHA256 VERIFICATION ====="
(
  cd "$BACKUP" && sha256sum -c SHA256SUMS
)
echo "SHA256_EXIT=$?"

echo
echo "===== DATABASE DUMP READABILITY ====="
for file in "$BACKUP"/*.dump; do
  name=$(basename "$file")
  if pct exec 109 -- runuser -u postgres -- pg_restore --list < "$file" >/dev/null 2>&1; then
    echo "RESTORE_LIST_OK: $name"
  else
    echo "RESTORE_LIST_FAILED: $name"
  fi
done

echo
echo "===== DATABASE DUMP COUNT ====="
find "$BACKUP" -maxdepth 1 -type f -name '*.dump' | wc -l

echo
echo "===== WEEKLY HARDLINK CHECK ====="
stat -c '%i %h %n' "$BACKUP/globals.sql" "$WEEKLY/globals.sql"

echo
echo "===== TIMER STATE ====="
systemctl is-enabled pg-logical-backup.timer 2>&1
systemctl is-active pg-logical-backup.timer 2>&1
```

| 確かめたこと | 結果 |
|---|---|
| ファイルの権限 | すべて `root:root`、`600` |
| SHA256 のチェックサム | 21項目すべて `OK` |
| `pg_restore --list` | 17個のデータベースすべて成功 |
| ダンプの数 | 17 |
| daily と weekly のハードリンク | inode が同じ、リンクの数は2 |
| タイマー | `disabled`・`inactive` |

`pg_restore --list` がすべて成功したので、ファイルがあるだけでなく、PostgreSQL のカスタム形式のダンプとして読めることもわかりました。

### 3.3　世代のディレクトリを確かめる

> **実行先：pve**

```bash
BASE="/mnt/pve/backup/postgresql"

echo "===== DAILY GENERATIONS ====="
find "$BASE/daily" -mindepth 1 -maxdepth 1 -printf '%f  %y\n' | sort

echo
echo "===== WEEKLY GENERATIONS ====="
find "$BASE/weekly" -mindepth 1 -maxdepth 1 -printf '%f  %y\n' | sort

echo
echo "===== MONTHLY GENERATIONS ====="
find "$BASE/monthly" -mindepth 1 -maxdepth 1 -printf '%f  %y\n' | sort

echo
echo "===== STAGING CONTENTS ====="
find "$BASE/.staging" -mindepth 1 -maxdepth 2 -printf '%y %p\n' 2>/dev/null

echo
echo "===== BACKUP ROOT FILESYSTEM ====="
findmnt -T "$BASE" -o TARGET,SOURCE,FSTYPE,OPTIONS
```

daily は `2026-11-22`、weekly は `2026-W47`、monthly は無し（毎月1日に作るので正しい）、staging は空でした。

## 第4章　スクリプトを安全な版にする

### 4.1　直したい点

スクリプトを読み直して、定期の実行を始める前に直したい点が2つ見つかりました。

1. 週次・月次の世代を `cp -al` で作る途中で失敗すると、不完全なディレクトリが残る。次の実行ではディレクトリがあるだけで「作成済み」と判断してしまう
2. 日次の世代がすでにあると処理を終えるので、日次を作ったあとで週次・月次が失敗した場合、同じ日に再実行しても週次・月次を直せない

そこで次のように直します。

- 週次・月次は一時ディレクトリに作り、確かめてから `mv -T` で公開する
- 失敗したときは一時ディレクトリを消す
- 日次がすでにあるときは、SHA256 を確かめたうえでそれを使い、足りない週次・月次を作る
- 世代を消すときに、ディレクトリの名前と消す先を確かめる
- いまあるバックアップ・所有者・権限・世代の数は変えない

> **注意：** スクリプトの中の `cp -al "$FINAL" "$WEEKLY/$WEEK"` のような行は、スクリプトの中の変数を使った処理の例です。シェルで直接打つと、変数が空なので `cp: cannot stat ''` になります（バックアップは変わりません）。

### 4.2　置き換える

元のスクリプトを `/root/pg-logical-backup.sh.before-safety-fix-20261122` に保存し、新しい版を構文の検査をしてから置き換えます。バックアップの処理は実行せず、タイマーも有効にしません。

> **実行先：pve**

```bash
SCRIPT="/usr/local/sbin/pg-logical-backup.sh"
NEW="/root/pg-logical-backup.sh.new"
BACKUP="/root/pg-logical-backup.sh.before-safety-fix-20261122"

echo "===== 1. PRESERVE CURRENT SCRIPT ====="
if [ -e "$BACKUP" ]; then
  echo "ABORT: backup copy already exists: $BACKUP"
else
  cp -a "$SCRIPT" "$BACKUP"
  echo "SCRIPT_BACKUP_EXIT=$?"
fi

if [ -f "$BACKUP" ]; then
  cat > "$NEW" <<'SCRIPT_EOF'
#!/bin/bash

# PostgreSQL logical backup for LXC 109
# Run as root on Proxmox host.

PATH=/usr/sbin:/usr/bin:/sbin:/bin
export PATH
umask 077

CTID=109
MOUNT=/mnt/pve/backup
BASE="$MOUNT/postgresql"
DAILY="$BASE/daily"
WEEKLY="$BASE/weekly"
MONTHLY="$BASE/monthly"
STAGING="$BASE/.staging"
LOCK=/run/lock/pg-logical-backup.lock

log() {
    printf '%s %s\n' "$(date '+%F %T %Z')" "$*"
}

fail() {
    log "ERROR: $*"
    exit 1
}

verify_backup_dir() {
    local dir="$1"

    [ -d "$dir" ] && [ ! -L "$dir" ] ||
        return 1
    [ -f "$dir/SHA256SUMS" ] && [ ! -L "$dir/SHA256SUMS" ] ||
        return 1

    (
        cd "$dir" &&
        sha256sum --status -c SHA256SUMS
    )
}

# Prevent concurrent runs.
exec 9>"$LOCK" || fail "Cannot open lock file"
flock -n 9 || fail "Another backup process is running"

# Confirm the expected NFS mount is active.
mountpoint -q "$MOUNT" || fail "Backup mount is unavailable"
findmnt -rn -T "$MOUNT" -o SOURCE,FSTYPE |
    grep -Fqx '192.168.0.254:/mnt/backup nfs' ||
    fail "Unexpected backup filesystem"

# Confirm the container is running.
pct status "$CTID" | grep -q 'status: running' ||
    fail "LXC $CTID is not running"

# Prepare directories.
for dir in "$DAILY" "$WEEKLY" "$MONTHLY" "$STAGING"; do
    mkdir -p "$dir" || fail "Cannot create $dir"
    [ -d "$dir" ] && [ ! -L "$dir" ] ||
        fail "Backup directory is not a real directory: $dir"
    chmod 700 "$dir" || fail "Cannot secure $dir"
done

DATE=$(date '+%F')
WEEK=$(date '+%G-W%V')
MONTH=$(date '+%Y-%m')
DAY=$(date '+%d')

FINAL="$DAILY/$DATE"
WORK=""
ACTIVE_TMP=""

cleanup() {
    if [ -n "$WORK" ] &&
       [[ "$WORK" == "$STAGING/"* ]] &&
       [ -d "$WORK" ] && [ ! -L "$WORK" ]; then
        rm -rf -- "$WORK"
    fi

    if [ -n "$ACTIVE_TMP" ] &&
       { [[ "$ACTIVE_TMP" == "$WEEKLY/"* ]] ||
         [[ "$ACTIVE_TMP" == "$MONTHLY/"* ]]; } &&
       [ -d "$ACTIVE_TMP" ] && [ ! -L "$ACTIVE_TMP" ]; then
        rm -rf -- "$ACTIVE_TMP"
    fi
}
trap cleanup EXIT

# Reuse an existing daily generation only after checksum verification.
if [ -e "$FINAL" ]; then
    verify_backup_dir "$FINAL" ||
        fail "Existing daily backup failed verification: $FINAL"
    log "Existing daily backup verified; reusing: $FINAL"
else
    WORK="$STAGING/${DATE}-$$"
    mkdir -m 700 "$WORK" ||
        fail "Cannot create staging directory"

    log "Starting PostgreSQL logical backup for LXC $CTID"

    # Save global objects, including role password hashes.
    pct exec "$CTID" -- runuser -u postgres -- \
        pg_dumpall --globals-only > "$WORK/globals.sql" ||
        fail "Global objects dump failed"

    # Save database inventory.
    pct exec "$CTID" -- runuser -u postgres -- \
        psql -X -At -d postgres -c "
            SELECT datname
            FROM pg_database
            WHERE datallowconn AND NOT datistemplate
            ORDER BY datname;
        " > "$WORK/database-list.txt" ||
        fail "Database inventory query failed"

    [ -s "$WORK/database-list.txt" ] ||
        fail "Database inventory is empty"

    # Save PostgreSQL version.
    pct exec "$CTID" -- runuser -u postgres -- \
        psql -X -At -d postgres -c "SELECT version();" \
        > "$WORK/postgresql-version.txt" ||
        fail "PostgreSQL version query failed"

    # Save extension inventory and database dumps.
    while IFS= read -r db; do
        [ -n "$db" ] || continue

        case "$db" in
            *[!A-Za-z0-9_-]*)
                fail "Unexpected database name: $db"
                ;;
        esac

        {
            printf '%s\t' "$db"
            pct exec "$CTID" -- runuser -u postgres -- \
                psql -X -At -F $'\t' -d "$db" -c \
                "SELECT extname, extversion FROM pg_extension ORDER BY extname;" ||
                fail "Extension query failed for $db"
        } >> "$WORK/extensions.tsv" ||
            fail "Cannot write extension inventory"

        log "Dumping database: $db"
        pct exec "$CTID" -- runuser -u postgres -- \
            pg_dump -Fc -d "$db" > "$WORK/${db}.dump" ||
            fail "Database dump failed: $db"

        [ -s "$WORK/${db}.dump" ] ||
            fail "Database dump is empty: $db"

    done < "$WORK/database-list.txt"

    [ -s "$WORK/globals.sql" ] ||
        fail "Global objects dump is empty"

    # Create checksums for all backup files.
    (
        cd "$WORK" || exit 1
        find . -maxdepth 1 -type f ! -name SHA256SUMS -printf '%f\n' |
            LC_ALL=C sort |
            while IFS= read -r file; do
                sha256sum -- "$file"
            done
    ) > "$WORK/SHA256SUMS" ||
        fail "Checksum generation failed"

    verify_backup_dir "$WORK" ||
        fail "Staging checksum verification failed"

    # Publish daily backup atomically.
    [ ! -e "$FINAL" ] ||
        fail "Daily backup appeared during this run: $FINAL"

    mv -T -- "$WORK" "$FINAL" ||
        fail "Cannot publish daily backup"

    WORK=""
    log "Daily backup published: $FINAL"
fi

# Create a verified hard-link generation and publish it atomically.
create_generation() {
    local source="$1"
    local parent="$2"
    local name="$3"
    local target="$parent/$name"
    local tmp="$parent/.${name}.tmp.$$"

    case "$parent:$name" in
        "$WEEKLY":????-W??|"$MONTHLY":????-??)
            ;;
        *)
            fail "Invalid generation target: $target"
            ;;
    esac

    if [ -e "$target" ]; then
        verify_backup_dir "$target" ||
            fail "Existing generation failed verification: $target"
        log "Existing generation verified: $target"
        return 0
    fi

    [ ! -e "$tmp" ] ||
        fail "Temporary generation already exists: $tmp"

    ACTIVE_TMP="$tmp"

    cp -al -- "$source" "$tmp" ||
        fail "Cannot create temporary hard-link generation: $tmp"

    verify_backup_dir "$tmp" ||
        fail "Temporary generation failed verification: $tmp"

    [ ! -e "$target" ] ||
        fail "Generation target appeared during creation: $target"

    mv -T -- "$tmp" "$target" ||
        fail "Cannot publish generation: $target"

    ACTIVE_TMP=""
    log "Generation published: $target"
}

# Weekly generation: Sunday only.
if [ "$(date '+%u')" = "7" ]; then
    create_generation "$FINAL" "$WEEKLY" "$WEEK"
fi

# Monthly generation: first day of month only.
if [ "$DAY" = "01" ]; then
    create_generation "$FINAL" "$MONTHLY" "$MONTH"
fi

# Prune only validated generation directories.
prune_generations() {
    local dir="$1"
    local kind="$2"
    local keep="$3"
    local name
    local target
    local -a generations=()

    mapfile -t generations < <(
        find "$dir" -mindepth 1 -maxdepth 1 -type d \
            -printf '%f\n' | LC_ALL=C sort -r
    )

    for name in "${generations[@]}"; do
        case "$kind:$name" in
            daily:????-??-??|weekly:????-W??|monthly:????-??)
                ;;
            *)
                fail "Unexpected generation name in $dir: $name"
                ;;
        esac
    done

    if [ "${#generations[@]}" -gt "$keep" ]; then
        for name in "${generations[@]:$keep}"; do
            target="$dir/$name"

            [ -d "$target" ] && [ ! -L "$target" ] ||
                fail "Prune target is not a real directory: $target"

            rm -rf -- "$target" ||
                fail "Cannot prune generation: $target"

            log "Pruned generation: $target"
        done
    fi
}

prune_generations "$DAILY" daily 7
prune_generations "$WEEKLY" weekly 4
prune_generations "$MONTHLY" monthly 3

log "PostgreSQL logical backup completed successfully"
SCRIPT_EOF

  echo
  echo "===== 2. CHECK NEW SCRIPT SYNTAX ====="
  bash -n "$NEW"
  SYNTAX_EXIT=$?
  echo "BASH_SYNTAX_EXIT=$SYNTAX_EXIT"

  if [ "$SYNTAX_EXIT" -eq 0 ]; then
    echo
    echo "===== 3. INSTALL NEW SCRIPT ====="
    install -o root -g root -m 700 "$NEW" "$SCRIPT"
    INSTALL_EXIT=$?
    echo "INSTALL_EXIT=$INSTALL_EXIT"

    if [ "$INSTALL_EXIT" -eq 0 ]; then
      rm -f -- "$NEW"
      echo
      echo "===== 4. VERIFY INSTALLED SCRIPT ====="
      stat -c '%A %U:%G %n' "$SCRIPT"
      bash -n "$SCRIPT"
      echo "INSTALLED_SYNTAX_EXIT=$?"
    fi
  fi
else
  echo "ABORT: original script backup was not created"
fi

echo
echo "===== TIMER STATE (MUST REMAIN DISABLED) ====="
systemctl is-enabled pg-logical-backup.timer
systemctl is-active pg-logical-backup.timer
```

元のスクリプトの保存・置き換え・Bash の構文の検査は、すべて終了コード `0` でした。所有者と権限は `root:root`、`700` です。

### 4.3　置いた内容を確かめる

端末に貼り付けたときに文字が混ざっていないかを、ファイルの中身で確かめます。

> **実行先：pve**

```bash
SCRIPT="/usr/local/sbin/pg-logical-backup.sh"

echo "===== INSTALLED SCRIPT: FULL CONTENT ====="
nl -ba "$SCRIPT"

echo
echo "===== SCRIPT CHECKSUM ====="
sha256sum "$SCRIPT"

echo
echo "===== ORIGINAL SCRIPT BACKUP CHECKSUM ====="
sha256sum /root/pg-logical-backup.sh.before-safety-fix-20261122

echo
echo "===== IMPORTANT FUNCTION MARKERS ====="
grep -nE '^(verify_backup_dir|cleanup|create_generation|prune_generations)\(\)|Daily backup|Weekly generation|Monthly generation|completed successfully|rm -rf|cp -al|mv -T' "$SCRIPT"

echo
echo "===== TIMER STATE ====="
systemctl is-enabled pg-logical-backup.timer
systemctl is-active pg-logical-backup.timer
```

全279行を確かめ、意図した対策がすべて入っていることを確認しました。

| 対策 | 結果 |
|---|---|
| すでにある日次の SHA256 を確かめる | 入っている |
| 日次を再利用する | 入っている |
| 週次・月次を一時ディレクトリに作る | 入っている |
| 公開の前にチェックサムを確かめる | 入っている |
| `mv -T` で世代を公開する | 入っている |
| 異常で終わったときに一時データを消す | 入っている |
| 世代の名前を確かめる | 入っている |
| 世代の数 | 7日・4週・3か月 |

## 第5章　毎日 02:00 のタイマーを有効にする

この操作ではすぐにバックアップは動きません。次の実行は 2026年11月23日（月）02:00 です。LXC 109 の Proxmox のバックアップのジョブは、まだ無効のままにします。

> **実行先：pve**

```bash
echo "===== ENABLE POSTGRESQL BACKUP TIMER ====="
systemctl enable --now pg-logical-backup.timer
echo "ENABLE_EXIT=$?"

echo
echo "===== ENABLED STATE ====="
systemctl is-enabled pg-logical-backup.timer

echo
echo "===== ACTIVE STATE ====="
systemctl is-active pg-logical-backup.timer

echo
echo "===== TIMER STATUS ====="
systemctl status pg-logical-backup.timer --no-pager -l

echo
echo "===== NEXT SCHEDULE ====="
systemctl list-timers --all pg-logical-backup.timer --no-pager
```

| 項目 | 状態 |
|---|---|
| タイマー | `enabled`・`active (waiting)` |
| 実行の時刻 | 毎日 02:00（日本時間） |
| 次の実行 | 2026年11月23日 02:00 |
| 対象 | LXC 109 の PostgreSQL |
| 保存先 | TrueNAS の NFS `/mnt/pve/backup/postgresql` |
| 世代 | daily 7・weekly 4・monthly 3 |

次の日の実行の結果は第43部で確かめます。

## おわりに

第40部で、PostgreSQL の論理バックアップを完成させ、自動で動くようにしました。

| 項目 | 結果 |
|---|---|
| ハードリンクの試験 | 合格（同じ inode・リンク数2） |
| サービス・タイマー | `pg-logical-backup.service`・`.timer`（毎日 02:00）を登録 |
| 初めてのバックアップ | 17個の DB とグローバルオブジェクト。チェックサム21項目 `OK`、`pg_restore --list` 17個成功、権限 `600` |
| スクリプト | 再実行で直せる安全な版（279行）に置き換えた。元は `/root/pg-logical-backup.sh.before-safety-fix-20261122` |
| タイマー | 有効（`enabled`・`active`） |
| まだのこと | LXC 109 の Proxmox のバックアップ、復元の試験 |

次の第41部では、LXC 109 を Proxmox で TrueNAS にバックアップし、別の番号の LXC に復元して試験します。

# 第41部　LXC 109のバックアップと隔離した復元の試験
## はじめに

### 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第2巻の第41部です。第40部で、PostgreSQL の論理バックアップを毎日 02:00 に動くようにしました。ここでは、もう一つのバックアップである **LXC 109 全体の Proxmox のバックアップ**を仕上げ、実際に復元できるかを試します。

1. LXC 109 を TrueNAS の NFS（`truenas-backup`）に初めてバックアップし、アーカイブを確かめる
2. 毎日 03:00 のジョブ `lxc109-daily` を有効にする
3. バックアップのときに出た thin pool の警告を、読み取りだけで調べる
4. バックアップを別の番号の LXC（CTID 310）に、**ネットワークを切ったまま**復元する
5. 復元した PostgreSQL が起動し、17個のデータベース・拡張機能・ロールの権限が戻っていることを確かめる

本番の LXC 109 は止めず、変更もしません。

### 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **pve**：Proxmox のホスト（root）

## 第1章　LXC 109 を初めてバックアップする

### 1.1　実行の前に確かめる

> **実行先：pve**

```bash
echo "===== NFS MOUNT ====="
findmnt -T /mnt/pve/backup

echo
echo "===== PROXMOX STORAGE ====="
pvesm status --storage truenas-backup

echo
echo "===== LXC 109 STATUS ====="
pct status 109

echo
echo "===== LXC 109 CONFIGURATION ====="
pct config 109

echo
echo "===== BACKUP JOB STATE ====="
pvesh get /cluster/backup --output-format json
```

| 確かめたこと | 結果 |
|---|---|
| TrueNAS の NFS のマウント | 正常 |
| ストレージ `truenas-backup` | `active`、空きは約 1.9TB |
| LXC 109 | `running` |
| 対象 | LXC 109 の rootfs（50GB） |
| 方式・圧縮 | snapshot・zstd |
| 世代 | 日次7・週次4・月次3 |
| 毎日 03:00 のジョブ | `disabled` |

`pvesm status` の途中に `windows_d/windows_d` の VG のエラーが出ますが、これは以前からある別の問題で、今回の `truenas-backup` は `active` です。ここでは触りません。

### 1.2　バックアップを実行する

LXC を止めずに、snapshot の方式で1回だけ実行します。

> **実行先：pve**

```bash
echo "===== START LXC 109 FIRST BACKUP ====="
vzdump 109 \
  --storage truenas-backup \
  --mode snapshot \
  --compress zstd

BACKUP_EXIT=$?
echo
echo "===== BACKUP EXIT CODE ====="
echo "BACKUP_EXIT=$BACKUP_EXIT"

echo
echo "===== BACKUP FILES ====="
ls -lh /mnt/pve/backup/dump/ | tail -20
```

| 項目 | 結果 |
|---|---|
| 終わった時刻 | 2026年11月22日 20:29 |
| 元のデータ量 | 約 1.7GiB |
| 保存したファイル | 約 473MiB（`vzdump-lxc-109-2026_11_22-20_28_42.tar.zst`） |
| かかった時間 | 31秒 |
| 終了コード | `0` |
| 一時スナップショット | 正しく消えた |

ログに thin pool の警告（自動拡張の保護が無い・仮想ボリュームの割り当ての合計が実際の容量を超えている）が出ました。バックアップの失敗ではありません。第3章で調べます。

### 1.3　アーカイブを確かめる

> **実行先：pve**

```bash
BACKUP="/mnt/pve/backup/dump/vzdump-lxc-109-2026_11_22-20_28_42.tar.zst"

echo "===== ARCHIVE EXISTENCE ====="
stat "$BACKUP"

echo
echo "===== ZSTD INTEGRITY TEST ====="
zstd -t "$BACKUP"
echo "ZSTD_TEST_EXIT=$?"

echo
echo "===== ARCHIVE CONTENTS ====="
tar --use-compress-program=unzstd -tf "$BACKUP" | head -30
echo "TAR_LIST_EXIT=${PIPESTATUS[0]}"

echo
echo "===== LXC 109 STATUS ====="
pct status 109

echo
echo "===== PROXMOX BACKUP JOB STATE ====="
pvesh get /cluster/backup --output-format json

echo
echo "===== POSTGRESQL TIMER STATE ====="
systemctl is-enabled pg-logical-backup.timer
systemctl is-active pg-logical-backup.timer
```

| 確かめたこと | 結果 |
|---|---|
| ファイル | あり、495,241,299 バイト、`root:root` |
| zstd の整合性 | `ZSTD_TEST_EXIT=0` |
| アーカイブの中の一覧 | 読める |
| LXC 109 | `running` |
| PostgreSQL のタイマー | `enabled`・`active` |

`TAR_LIST_EXIT=141` と表示されますが、これは `head -30` が30行を読んだところでパイプを閉じたために `tar` が SIGPIPE を受けたもので、アーカイブの壊れではありません。

## 第2章　毎日 03:00 のジョブを有効にする

登録してあるジョブ `lxc109-daily` の `enabled` だけを `1` にします。ほかの設定は変えません。

> **実行先：pve**

```bash
echo "===== ENABLE LXC 109 BACKUP JOB ====="
pvesh set /cluster/backup/lxc109-daily --enabled 1
echo "ENABLE_EXIT=$?"

echo
echo "===== VERIFY BACKUP JOB ====="
pvesh get /cluster/backup --output-format json

echo
echo "===== VERIFY NEXT RUN ====="
systemd-analyze calendar '*-*-* 03:00:00'

echo
echo "===== VERIFY STORAGE ====="
pvesm status --storage truenas-backup
```

`ENABLE_EXIT=0` で、ジョブが有効になりました。これで2つのバックアップが自動になります。

| 時刻 | バックアップ | 対象 |
|---|---|---|
| 毎日 02:00 | PostgreSQL の論理バックアップ（systemd のタイマー） | LXC 109 の中の17個の DB |
| 毎日 03:00 | Proxmox のバックアップ（`lxc109-daily`、snapshot、zstd） | LXC 109 |

## 第3章　thin pool を調べる

thin pool がいっぱいになると、複数の VM・LXC のディスクの読み書きに影響します。ここでは設定を変えず、いまの状態だけを読みます。

### 3.1　使っている量と自動拡張の設定

> **実行先：pve**

```bash
echo "===== PHYSICAL VOLUMES ====="
pvs -o pv_name,vg_name,pv_size,pv_free

echo
echo "===== VOLUME GROUP ====="
vgs -o vg_name,vg_size,vg_free,pv_count,lv_count pve

echo
echo "===== THIN POOL AND LOGICAL VOLUMES ====="
lvs -a -o vg_name,lv_name,lv_attr,lv_size,data_percent,metadata_percent,segtype,devices pve

echo
echo "===== THIN POOL AUTOEXTEND CONFIGURATION ====="
lvmconfig --type current activation/thin_pool_autoextend_threshold
lvmconfig --type current activation/thin_pool_autoextend_percent

echo
echo "===== LVM CONFIGURATION FILE ====="
grep -n -E 'thin_pool_autoextend_threshold|thin_pool_autoextend_percent|thin_pool_autoextend' /etc/lvm/lvm.conf

echo
echo "===== LVM MONITOR SERVICE ====="
systemctl is-enabled lvm2-monitor.service
systemctl is-active lvm2-monitor.service

echo
echo "===== DEVICE MAPPER STATUS ====="
dmsetup status
```

thin pool `pve/data` のデータの使用率は **61.69%**、メタデータの使用率は **2.18%** で、すぐに容量が無くなる状態ではありません。自動拡張の設定は無く、VG `pve` の空きは 16GiB でした。

### 3.2　足せる容量があるか

> **実行先：pve**

```bash
echo "===== NVME DISK LAYOUT ====="
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS /dev/nvme0n1

echo
echo "===== PARTITION FREE SPACE ====="
parted -s /dev/nvme0n1 unit GiB print free

echo
echo "===== PVE PHYSICAL VOLUME ====="
pvs --units g -o pv_name,pv_size,pv_free,pv_pe_count,pv_pe_alloc_count /dev/nvme0n1p3

echo
echo "===== PVE THIN POOL ====="
lvs --units g -o lv_name,lv_size,data_percent,metadata_percent,seg_monitor,lv_attr pve/data

echo
echo "===== LVM DEFAULT AUTOEXTEND VALUES ====="
lvmconfig --type default activation/thin_pool_autoextend_threshold
lvmconfig --type default activation/thin_pool_autoextend_percent

echo
echo "===== LVM MONITOR PROCESS ====="
pgrep -a dmeventd
```

```bash
echo "===== ALL PHYSICAL DISKS ====="
lsblk -d -o NAME,SIZE,MODEL,SERIAL,TYPE

echo
echo "===== ALL PARTITIONS ====="
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS

echo
echo "===== ALL VOLUME GROUPS ====="
vgs -o vg_name,vg_size,vg_free,pv_count,lv_count

echo
echo "===== ALL PHYSICAL VOLUMES ====="
pvs -o pv_name,vg_name,pv_size,pv_free

echo
echo "===== PVE THIN POOL DETAILS ====="
lvs -a -o vg_name,lv_name,lv_size,data_percent,metadata_percent,seg_monitor,lv_attr pve
```

NVMe の3番目のパーティションはディスクの最後まで使われていて、まだ割り当てていない領域はありません。ほかの物理ディスクも、それぞれ別の VG に割り当て済みでした。

794GiB の thin pool を 5% 拡張するだけでも約 39.7GiB が必要なので、空きが 16GiB しかない状態で自動拡張を設定するのはやめます。ほかの VG からディスクを流用したり、いまのストレージを縮めたりもしません。PVE 用のディスクを増やす予定はないため、自動拡張は設定しないままにします（使用率は運用マニュアルの点検の項目にしています）。

## 第4章　CTID 310 に復元する

### 4.1　復元の前に確かめる

> **実行先：pve**

```bash
echo "===== TEST CTID 310 AVAILABILITY ====="
pct status 310
qm status 310

echo
echo "===== LOCAL-LVM STORAGE ====="
pvesm status --storage local-lvm

echo
echo "===== RESTORE COMMAND OPTIONS ====="
pct help restore

echo
echo "===== BACKUP ARCHIVE CONFIGURATION ====="
tar --use-compress-program=unzstd -xOf \
  /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_22-20_28_42.tar.zst \
  ./etc/vzdump/pct.conf

echo
echo "===== BACKUP ARCHIVE SIZE ====="
du -h /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_22-20_28_42.tar.zst
```

| 確かめたこと | 結果 |
|---|---|
| CTID 310 | 使われていない |
| `local-lvm` | `active`、空きは約 304GiB |
| バックアップ | 473MiB |
| バックアップの中の設定 | Debian・2 CPU・4GiB・rootfs 50GiB、非特権 |
| 元の IP アドレス | `192.168.0.151` |

バックアップの中には元の IP アドレスが入っています。そのままネットワークにつなぐと、本番の LXC 109 と IP アドレスが重なります。そこで、ネットワークを切った状態・自動で起動しない状態で復元します。

### 4.2　復元する

> **実行先：pve**

```bash
echo "===== RESTORE LXC 109 TO TEST CTID 310 ====="
pct restore 310 \
  /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_22-20_28_42.tar.zst \
  --storage local-lvm \
  --net0 name=eth0,bridge=vmbr0,link_down=1,ip=manual,ip6=manual \
  --onboot 0 \
  --start 0 \
  --unique 1

RESTORE_EXIT=$?
echo
echo "RESTORE_EXIT=$RESTORE_EXIT"

if [ "$RESTORE_EXIT" -eq 0 ]; then
  echo
  echo "===== RESTORED CONTAINER CONFIGURATION ====="
  pct config 310

  echo
  echo "===== RESTORED CONTAINER STATUS ====="
  pct status 310
fi
```

`RESTORE_EXIT=0` で、CTID 310 の rootfs（50GiB）が作られ、約 1.7GiB のデータが展開されました。コンテナは止まったままです。

ただし、復元したあとの設定には、`--net0` で指定した設定ではなく、**バックアップの中の設定（本番と同じ IP アドレス）が残っていました**（第37部と同じ動きです）。まだ起動していないので、IP アドレスは重なっていません。

### 4.3　ネットワークを切る

起動の前に、CTID 310 の `net0` をはっきり切った設定にします。

> **実行先：pve**

```bash
echo "===== DISABLE TEST CONTAINER NETWORK ====="
pct set 310 --net0 name=eth0,bridge=vmbr0,link_down=1,ip=manual,ip6=manual

echo
echo "===== VERIFY NETWORK CONFIGURATION ====="
pct config 310 | grep -E '^(net[0-9]+|onboot|rootfs):'

echo
echo "===== VERIFY CONTAINER IS STOPPED ====="
pct status 310
```

| 項目 | 状態 |
|---|---|
| `link_down` | `1`（仮想の NIC を切る） |
| IP アドレス | `ip=manual`・`ip6=manual`（本番の IP アドレスは無い） |
| `onboot` | `0` |
| 状態 | `stopped` |

## 第5章　復元した PostgreSQL を確かめる

### 5.1　起動する

ネットワークを切ったまま、CTID 310 だけを起動します。

> **実行先：pve**

```bash
echo "===== START ISOLATED TEST CONTAINER 310 ====="
pct start 310
START_EXIT=$?
echo "START_EXIT=$START_EXIT"

if [ "$START_EXIT" -eq 0 ]; then
  echo
  echo "===== CONTAINER STATUS ====="
  pct status 310

  echo
  echo "===== NETWORK CONFIGURATION ====="
  pct config 310 | grep -E '^(net[0-9]+|onboot):'

  echo
  echo "===== POSTGRESQL CLUSTER STATUS ====="
  pct exec 310 -- pg_lsclusters

  echo
  echo "===== POSTGRESQL SERVICE STATUS ====="
  pct exec 310 -- systemctl is-active postgresql
  echo "SERVICE_STATUS_EXIT=$?"

  echo
  echo "===== POSTGRESQL VERSION ====="
  pct exec 310 -- runuser -u postgres -- psql -Atqc "SELECT version();"

  echo
  echo "===== RESTORED DATABASE LIST ====="
  pct exec 310 -- runuser -u postgres -- psql -Atqc \
    "SELECT datname FROM pg_database WHERE datallowconn AND NOT datistemplate ORDER BY datname;"

  echo
  echo "===== RESTORED EXTENSIONS ====="
  pct exec 310 -- runuser -u postgres -- psql -Atqc \
    "SELECT current_database(), extname, extversion FROM pg_extension ORDER BY current_database(), extname;" \
    --dbname=postgres
fi
```

起動は `START_EXIT=0` でした。起動した直後は、SQL の接続が `the database system is starting up` で断られます。

### 5.2　起動が終わるのを確かめる

> **実行先：pve**

```bash
echo "===== POSTGRESQL CLUSTER STATUS ====="
pct exec 310 -- pg_lsclusters

echo
echo "===== POSTGRESQL SERVICE DETAILS ====="
pct exec 310 -- systemctl status postgresql --no-pager -l

echo
echo "===== POSTGRESQL 17 SERVICE DETAILS ====="
pct exec 310 -- systemctl status postgresql@17-main --no-pager -l

echo
echo "===== POSTGRESQL STARTUP LOG ====="
pct exec 310 -- journalctl -u postgresql@17-main -n 80 --no-pager

echo
echo "===== POSTGRESQL SERVER LOG ====="
pct exec 310 -- tail -n 80 /var/log/postgresql/postgresql-17-main.log

echo
echo "===== POSTGRESQL PROCESS ====="
pct exec 310 -- ps -eo pid,ppid,stat,etime,args | grep -E '[p]ostgres|[p]ostmaster'

echo
echo "===== POSTGRESQL READINESS ====="
pct exec 310 -- pg_isready -h /var/run/postgresql -p 5432
```

ログの最後に `database system is ready to accept connections` があり、`pg_isready` も `accepting connections` を返しました。ログの `automatic recovery in progress` は、バックアップの時点で終わっていなかった WAL を戻した動きで、そのあとにリカバリの完了と接続の受け付けの開始が記録されています。

`systemctl is-active postgresql` が `inactive` と出ることがありますが、Debian では親のサービス `postgresql.service` は `active (exited)` となる作りで、実際のクラスタのサービスは `postgresql@17-main.service` です。異常ではありません。

### 5.3　データベースと拡張機能

> **実行先：pve**

```bash
echo "===== POSTGRESQL VERSION ====="
pct exec 310 -- runuser -u postgres -- psql -X -d postgres -Atqc \
  "SELECT version();"

echo
echo "===== DATABASE INVENTORY ====="
pct exec 310 -- runuser -u postgres -- psql -X -d postgres -P pager=off -c \
  "SELECT datname, pg_size_pretty(pg_database_size(datname)) AS size
   FROM pg_database
   WHERE datallowconn AND NOT datistemplate
   ORDER BY datname;"

echo
echo "===== CONNECTIVITY TEST FOR ALL DATABASES ====="
pct exec 310 -- bash -lc '
while IFS= read -r db; do
  [ -n "$db" ] || continue
  printf "%-24s " "$db"
  runuser -u postgres -- psql -X -d "$db" -Atqc \
    "SELECT current_database() || E'\'' : CONNECTED'\'';" 2>&1
done < <(
  runuser -u postgres -- psql -X -d postgres -Atqc \
    "SELECT datname FROM pg_database WHERE datallowconn AND NOT datistemplate ORDER BY datname"
)
'

echo
echo "===== INSTALLED EXTENSIONS BY DATABASE ====="
pct exec 310 -- bash -lc '
while IFS= read -r db; do
  [ -n "$db" ] || continue
  echo "--- $db ---"
  runuser -u postgres -- psql -X -d "$db" -P pager=off -c \
    "SELECT extname, extversion FROM pg_extension ORDER BY extname;"
done < <(
  runuser -u postgres -- psql -X -d postgres -Atqc \
    "SELECT datname FROM pg_database WHERE datallowconn AND NOT datistemplate ORDER BY datname"
)
'
```

- PostgreSQL 17.11 が起動し、17個すべてのデータベースに接続できた
- `easywrider`・`postgres`・`vector_db` の3つで `vector 0.8.7`
- ほかのデータベースは `plpgsql 1.0`
- データベースの大きさも、元の記録と合っている

### 5.4　ロールと権限

パスワードのハッシュは表示しません。

> **実行先：pve**

```bash
echo "===== ROLE INVENTORY (NO PASSWORD DATA) ====="
pct exec 310 -- runuser -u postgres -- psql -X -d postgres -P pager=off -c \
  "SELECT rolname, rolsuper, rolinherit, rolcreaterole,
          rolcreatedb, rolcanlogin, rolreplication, rolbypassrls
   FROM pg_roles
   ORDER BY rolname;"

echo
echo "===== WAZUH_COLLECTOR ROLE ATTRIBUTES ====="
pct exec 310 -- runuser -u postgres -- psql -X -d postgres -P pager=off -c \
  "SELECT rolname, rolsuper, rolinherit, rolcreaterole,
          rolcreatedb, rolcanlogin, rolreplication, rolbypassrls
   FROM pg_roles
   WHERE rolname = 'wazuh_collector';"

echo
echo "===== WAZUH_COLLECTOR ROLE MEMBERSHIPS ====="
pct exec 310 -- runuser -u postgres -- psql -X -d postgres -P pager=off -c \
  "SELECT parent.rolname AS granted_role
   FROM pg_auth_members m
   JOIN pg_roles parent ON parent.oid = m.roleid
   JOIN pg_roles member ON member.oid = m.member
   WHERE member.rolname = 'wazuh_collector';"

echo
echo "===== WAZUH_COLLECTOR TABLE PRIVILEGES ====="
pct exec 310 -- bash -lc '
while IFS= read -r db; do
  [ -n "$db" ] || continue
  echo "--- $db ---"
  runuser -u postgres -- psql -X -d "$db" -P pager=off -c \
    "SELECT table_schema, table_name, privilege_type
     FROM information_schema.role_table_grants
     WHERE grantee = '\''wazuh_collector'\''
     ORDER BY table_schema, table_name, privilege_type;"
done < <(
  runuser -u postgres -- psql -X -d postgres -Atqc \
    "SELECT datname FROM pg_database WHERE datallowconn AND NOT datistemplate ORDER BY datname"
)
'

echo
echo "===== WAZUH_COLLECTOR DATABASE CONNECT PRIVILEGES ====="
pct exec 310 -- runuser -u postgres -- psql -X -d postgres -P pager=off -c \
  "SELECT datname,
          has_database_privilege('wazuh_collector', datname, 'CONNECT') AS can_connect
   FROM pg_database
   WHERE datallowconn AND NOT datistemplate
   ORDER BY datname;"
```

`wazuh_collector` は `SUPERUSER`・`CREATEDB`・`CREATEROLE`・`REPLICATION`・`INHERIT` がすべて無効で、所属するロールもありませんでした。テーブルの権限は `security_workbench.incident.alert_events` の `INSERT` だけです。

`information_schema.role_table_grants` だけでは、PUBLIC を通した権限や列ごとの権限まではわからないので、実効の権限も確かめます。

> **実行先：pve**

```bash
echo "===== EFFECTIVE TABLE PRIVILEGES ====="
pct exec 310 -- runuser -u postgres -- psql -X -d security_workbench -P pager=off -c \
  "SELECT
     has_table_privilege('wazuh_collector', 'incident.alert_events', 'SELECT') AS can_select,
     has_table_privilege('wazuh_collector', 'incident.alert_events', 'INSERT') AS can_insert,
     has_table_privilege('wazuh_collector', 'incident.alert_events', 'UPDATE') AS can_update,
     has_table_privilege('wazuh_collector', 'incident.alert_events', 'DELETE') AS can_delete,
     has_table_privilege('wazuh_collector', 'incident.alert_events', 'TRUNCATE') AS can_truncate,
     has_table_privilege('wazuh_collector', 'incident.alert_events', 'REFERENCES') AS can_references,
     has_table_privilege('wazuh_collector', 'incident.alert_events', 'TRIGGER') AS can_trigger;"

echo
echo "===== EFFECTIVE SCHEMA PRIVILEGES ====="
pct exec 310 -- runuser -u postgres -- psql -X -d security_workbench -P pager=off -c \
  "SELECT
     has_schema_privilege('wazuh_collector', 'incident', 'USAGE') AS can_use_schema,
     has_schema_privilege('wazuh_collector', 'incident', 'CREATE') AS can_create_in_schema;"

echo
echo "===== COLUMN-LEVEL PRIVILEGES ====="
pct exec 310 -- runuser -u postgres -- psql -X -d security_workbench -P pager=off -c \
  "SELECT table_schema, table_name, column_name, privilege_type
   FROM information_schema.column_privileges
   WHERE grantee = 'wazuh_collector'
   ORDER BY table_schema, table_name, column_name, privilege_type;"

echo
echo "===== EFFECTIVE PRIVILEGES ON ALL TABLES ====="
pct exec 310 -- runuser -u postgres -- psql -X -d security_workbench -P pager=off -c \
  "SELECT n.nspname AS schema_name, c.relname AS table_name,
          has_table_privilege('wazuh_collector', c.oid, 'SELECT') AS can_select,
          has_table_privilege('wazuh_collector', c.oid, 'INSERT') AS can_insert,
          has_table_privilege('wazuh_collector', c.oid, 'UPDATE') AS can_update,
          has_table_privilege('wazuh_collector', c.oid, 'DELETE') AS can_delete
   FROM pg_class c
   JOIN pg_namespace n ON n.oid = c.relnamespace
   WHERE c.relkind IN ('r','p')
     AND n.nspname NOT IN ('pg_catalog','information_schema')
   ORDER BY n.nspname, c.relname;"
```

| 対象 | 結果 |
|---|---|
| `incident.alert_events` の INSERT | 許可 |
| SELECT・UPDATE・DELETE | 不許可 |
| TRUNCATE・REFERENCES・TRIGGER | 不許可 |
| `incident` スキーマの USAGE | 許可 |
| `incident` スキーマの CREATE | 不許可 |
| 列ごとの権限 | 決めた14列への INSERT だけ |

全部のテーブルを対象にした検査でも、`incident.alert_events` 以外に権限はありませんでした。復元した `wazuh_collector` は、意図どおり INSERT だけの構成です。

> **参考：** ロールの一覧には `SUPERUSER` を持つロール（`agent_user`・`aiagent` など）もありますが、`wazuh_collector` とは別の話なので、この試験では変えていません。

### 5.5　CTID 310 を止める

検証が終わったので、CTID 310 を止めます。削除はせず、復元の検証用に残します。

> **実行先：pve**

```bash
echo "===== SHUTDOWN RESTORE TEST CONTAINER ====="
pct shutdown 310 --timeout 60
SHUTDOWN_EXIT=$?
echo "SHUTDOWN_EXIT=$SHUTDOWN_EXIT"

echo
echo "===== VERIFY CONTAINER STATUS ====="
pct status 310

echo
echo "===== VERIFY ISOLATION AND AUTOSTART ====="
pct config 310 | grep -E '^(hostname|onboot|net0|rootfs):'

echo
echo "===== VERIFY PRODUCTION CONTAINER 109 ====="
pct status 109
```

CTID 310 は止まり、`link_down=1`・`onboot=0` のままです。本番の CTID 109 は `running` のままでした。

## おわりに

第41部で、LXC 109 の Proxmox のバックアップを動かし、隔離した環境に復元できることを確かめました。

| 確かめたこと | 結果 |
|---|---|
| TrueNAS の NFS へのバックアップ | 合格（473MiB、31秒） |
| アーカイブの zstd の整合性 | 合格 |
| 毎日 03:00 のジョブ | 有効 |
| thin pool | 使用率 61.69%。足せる容量が無いので自動拡張は保留 |
| CTID 310 への復元 | 合格（ネットワークを切ったまま） |
| PostgreSQL 17.11 の起動・自動リカバリ | 合格 |
| 17個のデータベースへの接続 | 17/17 合格 |
| pgvector 0.8.7 | 3つの DB で確認 |
| `wazuh_collector` の最小の権限 | 合格 |
| 本番の CTID 109 | 動いたまま |

次の第42部では、バックアップのファイルそのものの読み取りの権限を点検し、保存先の TrueNAS で ZFS のスナップショットを取るようにします。

# 第42部　バックアップの保護とTrueNASのスナップショット
## はじめに

### 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第2巻の第42部です。第41部までで、PostgreSQL の論理バックアップ（毎日 02:00）と LXC 109 の Proxmox のバックアップ（毎日 03:00）が TrueNAS の NFS に保存されるようになり、復元の試験にも合格しました。ここでは、保存したバックアップそのものを守ります。

1. バックアップのファイルを、root 以外のユーザーが読めないかを点検し、LXC のバックアップのディレクトリを root だけにする
2. 定期のバックアップのタイマーとジョブの状態を確かめる
3. TrueNAS のコンソールを使わず、**Proxmox から TrueNAS の API** でデータセットとスナップショットを調べる
4. TrueNAS の `backup` データセットに、日次・週次・月次の ZFS のスナップショットのタスクを作る

PostgreSQL の `globals.sql` にはロールのパスワードのハッシュが入ることがあり、LXC のアーカイブにはコンテナの中の設定や認証の情報が入ることがあります。そのため、読める人を root に限ります。

### 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **pve**：Proxmox のホスト（root）
- TrueNAS の API のコマンドは `--user root` で、実行のたびに TrueNAS の root のパスワードを聞かれます。パスワードは端末に入力し、画面には表示されません。コマンドの中やチャット・メモには書かないでください。

## 第1章　バックアップの読み取りの権限を点検する

### 1.1　いまの権限

> **実行先：pve**

```bash
echo "===== BACKUP MOUNT ====="
findmnt -T /mnt/pve/backup

echo
echo "===== BACKUP DIRECTORY PERMISSIONS ====="
namei -l /mnt/pve/backup/postgresql/daily/2026-11-22/globals.sql
namei -l /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_22-20_28_42.tar.zst

echo
echo "===== POSTGRESQL BACKUP DIRECTORIES ====="
find /mnt/pve/backup/postgresql -maxdepth 3 -type d \
  -printf '%M %u:%g %p\n' | sort

echo
echo "===== POSTGRESQL BACKUP FILE PERMISSIONS ====="
find /mnt/pve/backup/postgresql -maxdepth 3 -type f \
  -printf '%M %u:%g %s bytes %p\n' | sort

echo
echo "===== LXC 109 BACKUP FILE PERMISSIONS ====="
stat -c '%A %a %U:%G %s bytes %n' \
  /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_22-20_28_42.tar.zst \
  /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_22-20_28_42.log

echo
echo "===== POSTGRESQL BACKUP ACL ====="
if command -v getfacl >/dev/null 2>&1; then
  getfacl -p /mnt/pve/backup/postgresql \
    /mnt/pve/backup/postgresql/daily \
    /mnt/pve/backup/postgresql/daily/2026-11-22 \
    /mnt/pve/backup/postgresql/daily/2026-11-22/globals.sql
else
  echo "getfacl is not installed; POSIX mode was checked above."
fi
```

PostgreSQL のバックアップは、ディレクトリがすべて `0700`、ファイル（`.dump`・`globals.sql`・`SHA256SUMS` など）がすべて `0600`、所有者は `root:root` でした。こちらは変える必要はありません。

一方、LXC 109 のアーカイブは `0644` でした。

### 1.2　LXC のバックアップのディレクトリ

> **実行先：pve**

```bash
echo "===== DUMP DIRECTORY PERMISSIONS ====="
namei -l /mnt/pve/backup/dump
stat -c '%A %a %U:%G %n' /mnt/pve/backup/dump

echo
echo "===== LXC 109 BACKUP FILE AND LOG ====="
stat -c '%A %a %U:%G %s bytes %n' \
  /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_22-20_28_42.tar.zst \
  /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_22-20_28_42.log

echo
echo "===== PROXMOX BACKUP JOB ====="
pvesh get /cluster/backup/lxc109-daily --output-format yaml

echo
echo "===== VZDUMP CONFIGURATION ====="
if test -f /etc/vzdump.conf; then
  sed -n '1,160p' /etc/vzdump.conf
else
  echo "/etc/vzdump.conf does not exist"
fi
```

| 対象 | 権限 | 評価 |
|---|---|---|
| `/mnt/pve/backup/dump/` | `0755` | 直す |
| LXC 109 のアーカイブ | `0644` | 直す |
| LXC 109 のログ | `0644` | 直す |
| PostgreSQL のバックアップ | `0700`・`0600` | よい |

`dump/` が `0755` で、アーカイブが `0644` なので、同じホストの一般のユーザーでもバックアップを読めます。

### 1.3　`dump/` を root だけにする

`dump/` ディレクトリだけを `0700` にします。所有者 `root:root`、TrueNAS の側の所有権・ACL、`/etc/vzdump.conf`、バックアップのジョブは変えません。root で動く Proxmox のバックアップ・復元・世代の管理はそのまま使えます。

> **実行先：pve**

```bash
chmod 700 /mnt/pve/backup/dump
```

### 1.4　変えたあとを確かめる

> **実行先：pve**

```bash
echo "===== DUMP DIRECTORY AFTER CHANGE ====="
stat -c '%A %a %U:%G %n' /mnt/pve/backup/dump
namei -l /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_22-20_28_42.tar.zst

echo
echo "===== DUMP DIRECTORY ACL ====="
getfacl -p /mnt/pve/backup/dump

echo
echo "===== POSTGRESQL BACKUP PERMISSIONS (UNCHANGED CHECK) ====="
stat -c '%A %a %U:%G %n' \
  /mnt/pve/backup/postgresql \
  /mnt/pve/backup/postgresql/daily \
  /mnt/pve/backup/postgresql/daily/2026-11-22 \
  /mnt/pve/backup/postgresql/daily/2026-11-22/globals.sql

echo
echo "===== NFS MOUNT STILL ACTIVE ====="
findmnt -T /mnt/pve/backup
```

`dump/` は `0700 root:root` になり、NFS の上にも反映されていました。アーカイブのファイル自体は `0644` のままですが、親のディレクトリが `0700` なので、root 以外はふつうのパスでは届きません。PostgreSQL のバックアップは `0700`・`0600` のままです。

> **注意：** この `0700` は、のちに LXC のバックアップの失敗の原因の一つになります（第43部）。対策は `dump/` を元に戻すことではなく、ジョブの一時ディレクトリをローカルにすることです。

### 1.5　定期のバックアップの状態

> **実行先：pve**

```bash
echo "===== POSTGRESQL BACKUP TIMER ====="
systemctl status pg-logical-backup.timer --no-pager -l

echo
echo "===== POSTGRESQL BACKUP SERVICE ====="
systemctl status pg-logical-backup.service --no-pager -l

echo
echo "===== POSTGRESQL BACKUP TIMER SCHEDULE ====="
systemctl list-timers --all pg-logical-backup.timer --no-pager

echo
echo "===== POSTGRESQL BACKUP RECENT LOG ====="
journalctl -u pg-logical-backup.service -n 40 --no-pager

echo
echo "===== PROXMOX LXC BACKUP JOB ====="
pvesh get /cluster/backup/lxc109-daily --output-format yaml

echo
echo "===== PROXMOX BACKUP TASKS ====="
pvenode task list --vmid 109 --limit 10
```

| 項目 | 結果 |
|---|---|
| `pg-logical-backup.timer` | `enabled`・`active`、次は11月23日 02:00 |
| `pg-logical-backup.service` | 前回は正常に終わった（`inactive (dead)` は oneshot のサービスとして正常） |
| `lxc109-daily` | `enabled=1`、次は11月23日 03:00 |
| 世代 | 日次7・週次4・月次3 |

## 第2章　Proxmox から TrueNAS の API を使う

TrueNAS（VM 100、`192.168.0.254`）の中の ZFS の情報は、Proxmox の `zfs list` では見えません。TrueNAS のコンソールで操作する代わりに、Proxmox から操作します。TrueNAS の SSH は待ち受けていない（`Connection refused`）ので、SSH は有効にせず、HTTPS の管理 API を使います。

### 2.1　API に届くか

認証の情報は送らず、応答だけを確かめます。

> **実行先：pve**

```bash
echo "===== TRUENAS HTTPS API V2 ====="
curl -k -sS --connect-timeout 5 --max-time 10 \
  -w '\nHTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/system/version

echo
echo "===== TRUENAS HTTPS API V1 ====="
curl -k -sS --connect-timeout 5 --max-time 10 \
  -w '\nHTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v1.0/system/version

echo
echo "===== TRUENAS HTTPS ROOT ====="
curl -k -sS -o /dev/null \
  --connect-timeout 5 --max-time 10 \
  -w 'HTTP_STATUS=%{http_code} CONNECT=%{time_connect}s TLS=%{time_appconnect}s\n' \
  https://192.168.0.254/
```

API v2.0 は `HTTP 401`（認証が必要）、v1.0 は `302` でした。ネットワークの問題ではなく、認証が要る状態です。

### 2.2　認証を確かめる

バージョンの情報を読むだけです。

> **実行先：pve**

```bash
echo "===== TRUENAS API AUTHENTICATION TEST ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 10 \
  --user root \
  -w '\nHTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/system/version

echo "===== API TEST COMPLETED ====="
```

`"TrueNAS-12.0-U8.1"`・`HTTP_STATUS=200` でした。これで SSH を有効にしなくても、Proxmox から API で調べられます。

### 2.3　バックアップのデータセット

> **実行先：pve**

```bash
echo "===== TRUENAS DATASET API RAW STRUCTURE ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 20 \
  --user root \
  -w '\nHTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/pool/dataset |
jq '
  if type == "array" then
    .[] | {
      name,
      mountpoint,
      encrypted,
      encryption,
      encryptionroot,
      key_loaded,
      compression,
      acltype
    }
  else
    .
  end
'
```

| 項目 | 結果 |
|---|---|
| データセット | `backup` |
| マウントポイント | `/mnt/backup` |
| 暗号化 | `false`（暗号化なし） |
| 圧縮 | LZ4 |
| ACL の方式 | NFSV4 |

`key_loaded: false` は暗号化していないためで、鍵が外れているという意味ではありません。最後の `jq` の `parse error` は、curl の `HTTP_STATUS=` の行が JSON の後ろに付いたためで、データセットの情報は取れています。

### 2.4　スナップショットの API を探す

TrueNAS CORE 12.0 では、新しい TrueNAS（SCALE など）で使われる `/pool/snapshot` のパスは無く、`HTTP 404` になります。TrueNAS 自身の OpenAPI の仕様から、スナップショットに関係するパスを取り出します。

> **実行先：pve**

```bash
echo "===== TRUENAS SNAPSHOT API PATH INVENTORY ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 30 \
  --user root \
  -o /tmp/truenas-openapi.json \
  -w 'HTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0

echo
echo "===== SNAPSHOT-RELATED ENDPOINTS ====="
if jq -e '.paths | type == "object"' /tmp/truenas-openapi.json >/dev/null 2>&1; then
  jq -r '
    .paths
    | to_entries[]
    | select(.key | test("snapshot"; "i"))
    | .key as $path
    | .value
    | to_entries[]
    | select(.key | IN("get","post","put","delete"))
    | [
        $path,
        (.key | ascii_upcase),
        (.value.summary // ""),
        (.value.description // "" | split("\n")[0])
      ]
    | @tsv
  ' /tmp/truenas-openapi.json
else
  echo "OPENAPI_JSON_INVALID"
  head -c 1500 /tmp/truenas-openapi.json
  echo
fi

rm -f /tmp/truenas-openapi.json
```

スナップショットの一覧は **`/api/v2.0/zfs/snapshot`**、定期のスナップショットのタスクは **`/api/v2.0/pool/snapshottask`** でした。

### 2.5　いまのスナップショット

> **実行先：pve**

```bash
echo "===== TRUENAS ZFS SNAPSHOT LIST ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 30 \
  --user root \
  -o /tmp/truenas-snapshots.json \
  -w 'HTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/zfs/snapshot

echo
echo "===== RESPONSE STRUCTURE ====="
if jq -e 'type == "array"' /tmp/truenas-snapshots.json >/dev/null 2>&1; then
  jq '{
    total_snapshots: length,
    first_entries: .[:3]
  }' /tmp/truenas-snapshots.json

  echo
  echo "===== BACKUP DATASET SNAPSHOTS ====="
  jq '
    [
      .[]
      | select(
          .dataset == "backup"
          or (.name // "" | startswith("backup@"))
          or (.id // "" | startswith("backup@"))
        )
    ]
  ' /tmp/truenas-snapshots.json
else
  echo "RESPONSE IS NOT A JSON ARRAY"
  head -c 2000 /tmp/truenas-snapshots.json
  echo
fi

rm -f /tmp/truenas-snapshots.json
```

TrueNAS 全体のスナップショットは2件で、`backup/.system/samba4@…`（TrueNAS の中の Samba の管理用）と `boot-pool/ROOT/default`（起動の環境用）でした。**`backup` データセット自体を守るスナップショットはありません。**

### 2.6　いまのスナップショットのタスク

> **実行先：pve**

```bash
echo "===== TRUENAS PERIODIC SNAPSHOT TASKS ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 30 \
  --user root \
  -o /tmp/truenas-snapshottasks.json \
  -w 'HTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/pool/snapshottask

echo
echo "===== TASK CONFIGURATION ====="
if jq -e 'type == "array"' /tmp/truenas-snapshottasks.json >/dev/null 2>&1; then
  jq '
    map({
      id,
      dataset,
      recursive,
      lifetime_value,
      lifetime_unit,
      naming_schema,
      enabled,
      schedule,
      begin,
      end_time: ."end",
      exclude
    })
  ' /tmp/truenas-snapshottasks.json
else
  echo "UNEXPECTED_RESPONSE"
  head -c 2000 /tmp/truenas-snapshottasks.json
  echo
fi

rm -f /tmp/truenas-snapshottasks.json
```

結果は `[]`、つまり定期のスナップショットのタスクは **0件** でした。

> **参考：** タスクの JSON には `end` という項目があり、`jq` の予約語とぶつかります。上のコマンドでは `."end"` と書いて避けています。

いまの状態では、バックアップのファイルを間違えて消したり、暗号化されたり、壊れたりしたときに、TrueNAS の側で前の状態に戻す方法がありません。

## 第3章　スナップショットのタスクを作る

### 3.1　作るときの項目

> **実行先：pve**

```bash
echo "===== TRUENAS PERIODIC SNAPSHOT POST SCHEMA ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 30 \
  --user root \
  -o /tmp/truenas-openapi.json \
  -w 'HTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0

echo
echo "===== POST REQUEST BODY ====="
jq '
  .paths["/pool/snapshottask"].post
  | {
      summary,
      description,
      requestBody,
      responses
    }
' /tmp/truenas-openapi.json

echo
echo "===== REFERENCED SNAPSHOT TASK SCHEMAS ====="
jq '
  .components.schemas
  | with_entries(
      select(.key | test("snapshottask|snapshot_task|periodic"; "i"))
    )
' /tmp/truenas-openapi.json

rm -f /tmp/truenas-openapi.json
```

| 項目 | 意味 |
|---|---|
| `dataset` | 対象のデータセット |
| `recursive` | 子のデータセットも対象にするか |
| `lifetime_value`・`lifetime_unit` | 残す期間 |
| `naming_schema` | スナップショットの名前の形（`%Y %m %d %H %M` が必要） |
| `schedule` | 分・時・日・月・曜日 |
| `enabled` | 有効・無効 |

### 3.2　データセットの階層

`recursive` を有効にすると、子のデータセットも対象になります。範囲を広げすぎないように、階層を確かめます。

> **実行先：pve**

```bash
echo "===== TRUENAS BACKUP DATASET HIERARCHY ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 30 \
  --user root \
  -o /tmp/truenas-datasets.json \
  -w 'HTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/pool/dataset

echo
echo "===== BACKUP DATASET AND CHILD DATASETS ====="
if jq -e 'type == "array"' /tmp/truenas-datasets.json >/dev/null 2>&1; then
  jq '
    [
      .[]
      | select(
          .name == "backup"
          or (.name | startswith("backup/"))
        )
      | {
          name,
          mountpoint,
          type,
          encrypted,
          used,
          available,
          acltype
        }
    ]
    | sort_by(.name)
  ' /tmp/truenas-datasets.json
else
  echo "UNEXPECTED_RESPONSE"
  head -c 2000 /tmp/truenas-datasets.json
  echo
fi

rm -f /tmp/truenas-datasets.json
```

`backup` に子のデータセットは無く、一つのファイルシステムでした。そこで **`backup` だけ・`recursive=false`** にします。

### 3.3　決めたスケジュール

バックアップが 02:00（PostgreSQL）と 03:00（LXC 109）に動くので、そのあとに取ります。

| 種類 | 実行 | 残す期間 | 名前 |
|---|---|---|---|
| 日次 | 毎日 04:00 | 7日 | `daily-%Y-%m-%d_%H-%M` |
| 週次 | 毎週日曜 04:10 | 4週 | `weekly-%Y-%m-%d_%H-%M` |
| 月次 | 毎月1日 04:20 | 3か月 | `monthly-%Y-%m-%d_%H-%M` |

TrueNAS の残す期間と、Proxmox の側のバックアップの世代の管理は、それぞれ別に動きます。なお、同じプールの上のスナップショットは、ディスクの故障や TrueNAS 本体を失ったときの独立したバックアップにはなりません。

### 3.4　日次のタスクを作る

次のコマンドは日次・週次・月次の3件をまとめて登録するものです。

> **実行先：pve**

```bash
echo "===== CREATE DAILY SNAPSHOT TASK ====="
curl -k -sS \
  --connect-timeout 5 --max-time 30 \
  --user root \
  -H 'Content-Type: application/json' \
  -X POST \
  -d '{
    "dataset": "backup",
    "recursive": false,
    "exclude": [],
    "lifetime_value": 7,
    "lifetime_unit": "DAY",
    "naming_schema": "daily-%Y-%m-%d_%H-%M",
    "schedule": {
      "minute": "0",
      "hour": "4",
      "dom": "*",
      "month": "*",
      "dow": "*",
      "begin": "00:00",
      "end": "23:59"
    },
    "allow_empty": false,
    "enabled": true
  }' \
  -o /tmp/truenas-task-daily.json \
  -w 'HTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/pool/snapshottask
cat /tmp/truenas-task-daily.json

echo
echo "===== CREATE WEEKLY SNAPSHOT TASK ====="
curl -k -sS \
  --connect-timeout 5 --max-time 30 \
  --user root \
  -H 'Content-Type: application/json' \
  -X POST \
  -d '{
    "dataset": "backup",
    "recursive": false,
    "exclude": [],
    "lifetime_value": 4,
    "lifetime_unit": "WEEK",
    "naming_schema": "weekly-%Y-%m-%d_%H-%M",
    "schedule": {
      "minute": "10",
      "hour": "4",
      "dom": "*",
      "month": "*",
      "dow": "0",
      "begin": "00:00",
      "end": "23:59"
    },
    "allow_empty": false,
    "enabled": true
  }' \
  -o /tmp/truenas-task-weekly.json \
  -w 'HTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/pool/snapshottask
cat /tmp/truenas-task-weekly.json

echo
echo "===== CREATE MONTHLY SNAPSHOT TASK ====="
curl -k -sS \
  --connect-timeout 5 --max-time 30 \
  --user root \
  -H 'Content-Type: application/json' \
  -X POST \
  -d '{
    "dataset": "backup",
    "recursive": false,
    "exclude": [],
    "lifetime_value": 3,
    "lifetime_unit": "MONTH",
    "naming_schema": "monthly-%Y-%m-%d_%H-%M",
    "schedule": {
      "minute": "20",
      "hour": "4",
      "dom": "1",
      "month": "*",
      "dow": "*",
      "begin": "00:00",
      "end": "23:59"
    },
    "allow_empty": false,
    "enabled": true
  }' \
  -o /tmp/truenas-task-monthly.json \
  -w 'HTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/pool/snapshottask
cat /tmp/truenas-task-monthly.json

echo
echo "===== VERIFY REGISTERED TASKS ====="
curl -k -sS \
  --connect-timeout 5 --max-time 30 \
  --user root \
  -o /tmp/truenas-task-list.json \
  -w 'HTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/pool/snapshottask

if jq -e 'type == "array"' /tmp/truenas-task-list.json >/dev/null 2>&1; then
  jq '
    map({
      id,
      dataset,
      recursive,
      lifetime_value,
      lifetime_unit,
      naming_schema,
      schedule,
      enabled,
      allow_empty
    })
  ' /tmp/truenas-task-list.json
else
  echo "TASK_LIST_RESPONSE_INVALID"
  head -c 2000 /tmp/truenas-task-list.json
  echo
fi

rm -f /tmp/truenas-task-daily.json \
      /tmp/truenas-task-weekly.json \
      /tmp/truenas-task-monthly.json \
      /tmp/truenas-task-list.json
```

日次のタスクは ID `1` で作られ（毎日 04:00、7日、`enabled: true`、状態 `PENDING`）ました。

> **注意：** このコマンドは curl を3回続けて実行し、そのたびにパスワードを聞かれます。構築の記録では、まとめて貼り付けたときに入力が乱れ、日次のタスクが2件（ID `1` と `2`）作られ、週次・月次は作られずにシェルが続きの入力を待つ状態（`>`）になりました。その場合は Ctrl+C で止め、重複した方を消してから、週次・月次を1件ずつ作ります。次のコマンドは、定期のタスクの設定（ID `2`）だけを消すもので、スナップショットの本体は消しません。
>
> **実行先：pve**

```bash
echo "===== DELETE DUPLICATE SNAPSHOT TASK ID 2 ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 30 \
  --user root \
  -X DELETE \
  -w '\nHTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/pool/snapshottask/id/2

echo
echo "===== VERIFY REMAINING SNAPSHOT TASKS ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 30 \
  --user root \
  https://192.168.0.254/api/v2.0/pool/snapshottask |
jq -r '.[] | [
  "ID=\(.id)",
  "NAME=\(.naming_schema)",
  "HOUR=\(.schedule.hour)",
  "MINUTE=\(.schedule.minute)",
  "ENABLED=\(.enabled)"
] | join(" ")'
```

### 3.5　週次のタスクを作る

> **実行先：pve**

```bash
echo "===== CREATE WEEKLY SNAPSHOT TASK ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 30 \
  --user root \
  -X POST \
  -H 'Content-Type: application/json' \
  --data-binary '{"dataset":"backup","recursive":false,"exclude":[],"lifetime_value":4,"lifetime_unit":"WEEK","naming_schema":"weekly-%Y-%m-%d_%H-%M","schedule":{"minute":"10","hour":"4","dom":"*","month":"*","dow":"0","begin":"00:00","end":"23:59"},"allow_empty":false,"enabled":true}' \
  -w '\nHTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/pool/snapshottask
```

ID `3`（毎週日曜 04:10、4週、`recursive: false`、`PENDING`）で作られました。

### 3.6　月次のタスクを作る

> **実行先：pve**

```bash
echo "===== CREATE MONTHLY SNAPSHOT TASK ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 30 \
  --user root \
  -X POST \
  -H 'Content-Type: application/json' \
  --data-binary '{"dataset":"backup","recursive":false,"exclude":[],"lifetime_value":3,"lifetime_unit":"MONTH","naming_schema":"monthly-%Y-%m-%d_%H-%M","schedule":{"minute":"20","hour":"4","dom":"1","month":"*","dow":"*","begin":"00:00","end":"23:59"},"allow_empty":false,"enabled":true}' \
  -w '\nHTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/pool/snapshottask
```

ID `4`（毎月1日 04:20、3か月、`recursive: false`、`PENDING`）で作られました。

### 3.7　全部を確かめる

> **実行先：pve**

```bash
echo "===== VERIFY ALL TRUENAS SNAPSHOT TASKS ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 30 \
  --user root \
  -o /tmp/truenas-snapshottasks-final.json \
  -w 'HTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/pool/snapshottask

echo
echo "===== TASK CONFIGURATION ====="
jq -r '.[] | [
  "ID=\(.id)",
  "DATASET=\(.dataset)",
  "NAME=\(.naming_schema)",
  "SCHEDULE=\(.schedule.dow) DOM=\(.schedule.dom) \(.schedule.hour):\(.schedule.minute)",
  "RETENTION=\(.lifetime_value) \(.lifetime_unit)",
  "RECURSIVE=\(.recursive)",
  "ENABLED=\(.enabled)",
  "STATE=\(.state.state)"
] | join(" | ")' /tmp/truenas-snapshottasks-final.json

echo
echo "===== TASK COUNT ====="
jq 'length' /tmp/truenas-snapshottasks-final.json
```

| 種類 | 実行 | 残す期間 | ID |
|---|---|---|---|
| 日次 | 毎日 04:00 | 7日 | 1 |
| 週次 | 毎週日曜 04:10 | 4週 | 3 |
| 月次 | 毎月1日 04:20 | 3か月 | 4 |

`HTTP 200`、登録は3件で重複はありません。すべて `dataset: backup`・`recursive: false`・`enabled: true`・空のスナップショットを作らない（`allow_empty: false`）・状態 `PENDING` です。

## 第4章　最初の実行の前の点検

### 4.1　バックアップと保存先

> **実行先：pve**

```bash
echo "===== 1. NFS MOUNT ====="
findmnt -T /mnt/pve/backup -o TARGET,SOURCE,FSTYPE,OPTIONS

echo
echo "===== 2. POSTGRESQL BACKUP GENERATIONS ====="
find /mnt/pve/backup/postgresql -maxdepth 2 -type d \
  \( -path '*/daily/*' -o -path '*/weekly/*' -o -path '*/monthly/*' \) \
  -printf '%TY-%Tm-%Td %TH:%TM %p\n' 2>/dev/null | sort

echo
echo "===== POSTGRESQL CHECKSUM VERIFICATION ====="
for f in /mnt/pve/backup/postgresql/daily/*/SHA256SUMS; do
  if [ -f "$f" ]; then
    echo "--- $f ---"
    (cd "$(dirname "$f")" && sha256sum -c SHA256SUMS)
  fi
done

echo
echo "===== 3. LXC 109 BACKUP FILES ====="
ls -lh /mnt/pve/backup/dump/vzdump-lxc-109-* 2>/dev/null

echo
echo "===== LXC 109 ARCHIVE INTEGRITY ====="
for f in /mnt/pve/backup/dump/vzdump-lxc-109-*.tar.zst; do
  if [ -f "$f" ]; then
    echo "--- $f ---"
    zstd -t "$f"
    echo "ZSTD_EXIT=$?"
  fi
done

echo
echo "===== 4. TRUENAS ZFS SNAPSHOTS ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 30 \
  --user root \
  https://192.168.0.254/api/v2.0/zfs/snapshot |
jq -r '.[] | [
  "NAME=\(.name)",
  "CREATED=\(.creation // "unknown")",
  "REFER=\(.refer // "unknown")"
] | join(" | ")'
```

NFS のマウントは正常で、PostgreSQL のバックアップは SHA-256 が21項目すべて `OK`、LXC 109 のアーカイブは `zstd -t` が `0` でした。`backup` データセットのスナップショットはまだありませんが、最初の定期の実行の前なので正常です。

### 4.2　タイマー・ジョブ・マウント

> **実行先：pve**

```bash
echo "===== SYSTEM TIME ====="
date '+%Y-%m-%d %H:%M:%S %Z'

echo
echo "===== POSTGRESQL BACKUP TIMER ====="
systemctl is-enabled pg-logical-backup.timer
systemctl is-active pg-logical-backup.timer
systemctl list-timers pg-logical-backup.timer --all

echo
echo "===== POSTGRESQL BACKUP SERVICE ====="
systemctl show pg-logical-backup.service \
  -p LoadState -p ActiveState -p SubState -p Result -p ExecStart

echo
echo "===== PROXMOX LXC 109 BACKUP JOB ====="
pvesh get /cluster/backup/lxc109-daily --output-format json |
jq '{id,enabled,schedule,storage,vmid,mode,compress,prune-backups,repeat-missed}'

echo
echo "===== NFS MOUNT UNIT ====="
systemctl is-enabled mnt-pve-backup.mount
systemctl is-active mnt-pve-backup.mount
systemctl show mnt-pve-backup.mount \
  -p What -p Where -p Type -p ActiveState -p SubState -p NeedDaemonReload

echo
echo "===== NEXT BACKUP CALENDAR TIMES ====="
systemd-analyze calendar '*-*-* 02:00:00'
systemd-analyze calendar '*-*-* 03:00:00'
```

```bash
echo "===== VERIFY LXC 109 BACKUP JOB ====="
pvesh get /cluster/backup/lxc109-daily --output-format json |
jq '{
  id: .id,
  enabled: .enabled,
  schedule: .schedule,
  storage: .storage,
  vmid: .vmid,
  mode: .mode,
  compress: .compress,
  retention: .["prune-backups"],
  repeat_missed: .["repeat-missed"]
}'
```

| 項目 | 結果 |
|---|---|
| PostgreSQL のタイマー | `enabled`・`active`、次は11月23日 02:00 |
| マウントのユニット | `enabled`・`active`・`mounted` |
| `lxc109-daily` | `enabled: 1`、`*-*-* 03:00:00`、`truenas-backup`、snapshot、zstd、日次7・週次4・月次3 |

## おわりに

第42部で、バックアップを読める人を root に限り、TrueNAS の側でも世代を残すようにしました。

| 項目 | 結果 |
|---|---|
| PostgreSQL のバックアップ | `0700`・`0600`（変えていない） |
| LXC のバックアップ | `dump/` を `0700` にした |
| TrueNAS の操作 | Proxmox から HTTPS の API（SSH は無効のまま） |
| データセット `backup` | 暗号化なし・LZ4・NFSV4 の ACL・子のデータセットなし |
| スナップショットのタスク | 日次（ID 1）・週次（ID 3）・月次（ID 4） |
| まだのこと | 11月23日の定期の実行の結果を確かめる |

次の第43部では、11月23日の定期の実行を確かめます。そこで、LXC 109 のバックアップの失敗と、Proxmox の再起動のあとに NFS がマウントされない問題が見つかり、それぞれを直します。

# 第43部　再起動のあとのバックアップ障害と復旧
## はじめに

### 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第2巻の第43部です。第42部までで、3つの定期の処理（PostgreSQL の論理バックアップ 02:00、LXC 109 のバックアップ 03:00、TrueNAS の ZFS のスナップショット 04:00）を用意しました。ここでは、11月23日の朝に最初の定期の実行の結果を確かめたところで見つかった、2つの別々の問題を直します。

| 問題 | 起きたこと | 原因 | 対策 |
|---|---|---|---|
| 1 | 06:50 に Proxmox が再起動したあと、NFS がマウントされていなかった | NFS のマウントが、TrueNAS の VM 100 が起動する前に始まり、90秒でタイムアウトした | TrueNAS の起動と NFS の応答を待ってからマウントするサービスを足す |
| 2 | 03:00 の LXC 109 のバックアップが `Permission denied` で失敗した | 非特権の LXC のファイルを読む `tar` は UID 100000 で動くが、一時ディレクトリが root だけの NFS の `dump/` の下に作られた | ジョブ `lxc109-daily` の一時ディレクトリを、Proxmox のローカルの `/var/tmp` にする |

02:00 の PostgreSQL のバックアップは成功していました。

### 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **pve**：Proxmox のホスト（root）
- TrueNAS の API のコマンドは、実行のたびに TrueNAS の root のパスワードを聞かれます。端末に入力し、ほかには書かないでください。

## 第1章　11月23日の結果を確かめる

### 1.1　3つの定期の処理

11月23日 08:58 に、ログ・保存したファイル・ZFS のスナップショットを読みます。

> **実行先：pve**

```bash
echo "===== CURRENT TIME ====="
date '+%Y-%m-%d %H:%M:%S %Z'

echo
echo "===== POSTGRESQL BACKUP RESULT ====="
systemctl show pg-logical-backup.service \
  -p Result -p ExecMainCode -p ExecMainStatus -p ExecMainStartTimestamp -p ExecMainExitTimestamp

journalctl -u pg-logical-backup.service \
  --since "2026-11-23 00:00:00" \
  --no-pager -o short-iso

echo
echo "===== POSTGRESQL BACKUP GENERATIONS ====="
find /mnt/pve/backup/postgresql \
  -mindepth 2 -maxdepth 2 -type d \
  -printf '%TY-%Tm-%Td %TH:%TM %p\n' 2>/dev/null | sort

echo
echo "===== TODAY'S POSTGRESQL CHECKSUM ====="
if [ -f /mnt/pve/backup/postgresql/daily/2026-11-23/SHA256SUMS ]; then
  cd /mnt/pve/backup/postgresql/daily/2026-11-23
  sha256sum -c SHA256SUMS
else
  echo "TODAY_BACKUP_NOT_FOUND"
fi

echo
echo "===== LXC 109 BACKUP ARCHIVES ====="
find /mnt/pve/backup/dump -maxdepth 1 -type f \
  -name 'vzdump-lxc-109-*' \
  -printf '%TY-%Tm-%Td %TH:%TM %s %p\n' | sort

echo
echo "===== PROXMOX LXC 109 TASK HISTORY ====="
pvenode task list --vmid 109 --limit 10

echo
echo "===== TODAY'S ZFS SNAPSHOTS ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 30 \
  --user root \
  https://192.168.0.254/api/v2.0/zfs/snapshot |
jq -r '.[] | select(.name | startswith("backup@") or startswith("backup/")) |
  ["NAME=\(.name)", "CREATED=\(.creation // "unknown")"] | join(" | ")'
```

PostgreSQL の論理バックアップは 02:01 に17個のデータベースのダンプを終え、`Result=success` でした。一方、次のことが見つかりました。

- `/mnt/pve/backup/postgresql` の世代の一覧が空
- `/mnt/pve/backup/dump` が無い
- LXC 109 の 03:00 のバックアップの記録が `ERR`

### 1.2　NFS がマウントされているか

> **実行先：pve**

```bash
echo "===== NFS MOUNT STATUS ====="
findmnt -T /mnt/pve/backup
mountpoint /mnt/pve/backup
systemctl status mnt-pve-backup.mount --no-pager -l

echo
echo "===== BACKUP PATH STATUS ====="
ls -ld /mnt/pve/backup
ls -la /mnt/pve/backup
df -hT /mnt/pve/backup

echo
echo "===== PROXMOX STORAGE STATUS ====="
pvesm status --storage truenas-backup

echo
echo "===== FAILED LXC 109 BACKUP TASK LOG ====="
pvenode task log 'UPID:pve:0010D698:00B3FB4F:6B032DA9:vzdump:109:root@pam:'

echo
echo "===== NFS MOUNT UNIT JOURNAL ====="
journalctl -u mnt-pve-backup.mount \
  --since "2026-11-23 01:30:00" \
  --no-pager -o short-iso
```

NFS はマウントされていませんでした。`mnt-pve-backup.mount` は 06:50:27 にマウントを始め、06:51:57 にタイムアウトして失敗していました。いま見えているのは、マウントポイントの下のローカルの空のディレクトリです。TrueNAS の上のバックアップが消えたわけではありません。

> **注意：** マウントされていない間は、ローカルの `/mnt/pve/backup` にファイルを作らないでください。

## 第2章　NFS がマウントされなかった原因

### 2.1　TrueNAS とログ

> **実行先：pve**

```bash
echo "===== NETWORK ROUTE TO TRUENAS ====="
ip route get 192.168.0.254

echo
echo "===== TRUENAS PING ====="
ping -c 3 -W 2 192.168.0.254

echo
echo "===== RPC SERVICES ====="
if command -v rpcinfo >/dev/null 2>&1; then
  timeout 10 rpcinfo -p 192.168.0.254
else
  echo "rpcinfo command not installed"
fi

echo
echo "===== NFS EXPORTS ====="
if command -v showmount >/dev/null 2>&1; then
  timeout 10 showmount -e 192.168.0.254
else
  echo "showmount command not installed"
fi

echo
echo "===== TRUENAS HTTPS API ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 15 \
  --user root \
  -w '\nHTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/system/version
```

TrueNAS への ping は損失0%、RPC（NFSv3・mountd）は応答し、`/mnt/backup` を公開していました。TrueNAS の API も `HTTP 200` でした。TrueNAS 全体や NFS のサービスが止まっているわけではありません。

> **実行先：pve**

```bash
echo "===== NFS KERNEL LOG ====="
journalctl -k --since "2026-11-23 01:30:00" --no-pager \
  | grep -Ei 'nfs|rpc|mount|not responding|timed out|server' \
  | tail -n 150

echo
echo "===== NFS SYSTEMD MOUNT LOG ====="
journalctl -u mnt-pve-backup.mount \
  --since "2026-11-23 01:30:00" \
  --no-pager -o short-iso

echo
echo "===== NFS CLIENT MOUNT STATUS ====="
if command -v nfsstat >/dev/null 2>&1; then
  nfsstat -m
else
  echo "nfsstat command not installed"
fi

echo
echo "===== NFS CLIENT SERVER STATE ====="
for f in /proc/fs/nfsfs/servers /proc/fs/nfsfs/volumes; do
  if [ -r "$f" ]; then
    echo "--- $f ---"
    cat "$f"
  else
    echo "$f not available"
  fi
done
```

カーネルのログから、**Proxmox のホストが 11月23日 06:50:22 ごろに起動し直していた**ことがわかりました。再起動の理由はわかっていません。

### 2.2　起動のときのネットワーク

> **実行先：pve**

```bash
echo "===== PVE UPTIME ====="
uptime
who -b

echo
echo "===== NETWORK INTERFACES ====="
ip -br address
ip route

echo
echo "===== NETWORK ONLINE TARGET ====="
systemctl status network-online.target --no-pager
systemctl show network-online.target -p ActiveState -p ActiveEnterTimestamp

echo
echo "===== NETWORK SERVICES ====="
systemctl status networking.service --no-pager
systemctl status systemd-networkd.service --no-pager

echo
echo "===== BOOT NETWORK JOURNAL ====="
journalctl -b --since "2026-11-23 06:49:30" --until "2026-11-23 06:53:30" --no-pager -o short-iso | grep -Ei 'network|vmbr|eno|link|carrier|dhcp|online|nfs|rpc|mount'

echo
echo "===== NFS MOUNT UNIT ====="
systemctl cat mnt-pve-backup.mount

echo
echo "===== RPC STATD STATUS ====="
systemctl status rpc-statd.service --no-pager
```

`networking.service` は 06:50:27 に終わり、`network-online.target` も同じ時刻に届いていました。物理の NIC `eno1` のリンクが上がったのは 06:50:29 で、マウントの開始はその約2秒前でした。

### 2.3　ホストの負荷

> **実行先：pve**

```bash
echo "===== LOAD AND CPU ====="
uptime
nproc
vmstat 1 5

echo
echo "===== TOP CPU PROCESSES ====="
ps -eo pid,ppid,stat,pcpu,pmem,etime,comm,args --sort=-pcpu | head -25

echo
echo "===== PROCESSES IN UNINTERRUPTIBLE SLEEP ====="
ps -eo pid,ppid,stat,wchan:32,etime,comm,args | awk '$3 ~ /^D/ {print}' | head -40

echo
echo "===== SYSTEMD JOBS ====="
systemctl list-jobs --no-pager

echo
echo "===== DISK IO SUMMARY ====="
iostat -xz 1 3

echo
echo "===== RECENT KERNEL STORAGE ERRORS ====="
journalctl -k -b --since "2026-11-23 06:50:00" --no-pager | grep -Ei 'I/O error|reset|timeout|blocked for more|hung task|buffer I/O|nvme|ata.*error|ext4.*error' | tail -60
```

ロードアベレージは約137、64個の論理 CPU に対して実行待ち（`vmstat` の `r`）が132〜146ありました。I/O 待ちは 0% で、目立っていたのは VM 101（`ollama-gpu`）と、その中で動く複数の `llama-server` でした。構築の記録では、ここで負荷の高すぎた LXC（このシステムとは関係のないもの）を止め、ロードアベレージは 39 まで下がりました。NFS の問題とは別の話として扱います。

### 2.4　TrueNAS の VM が起動した時刻

> **実行先：pve**

```bash
echo "===== VM100 STATUS AND CONFIG ====="
qm status 100
qm config 100 | grep -E '^(onboot|startup|boot|cores|sockets|memory):'

echo
echo "===== VM100 PROCESS START TIME ====="
ps -p 8278 -o pid,lstart,etime,stat,pcpu,comm

echo
echo "===== VM100 QEMU START JOURNAL ====="
journalctl -b --no-pager | grep -E '100 \(TrueNAS\)|vm-100|VM 100|qmstart|QEMU.*100' | head -60

echo
echo "===== NETWORK ONLINE SERVICES ====="
systemctl status networking.service network-online.target --no-pager -l
systemctl status ifupdown-wait-online.service --no-pager -l

echo
echo "===== NETWORK ONLINE UNIT CONFIGURATION ====="
systemctl cat networking.service
systemctl cat ifupdown-wait-online.service

echo
echo "===== NFS MOUNT UNIT CONFIGURATION ====="
systemctl cat mnt-pve-backup.mount
```

```bash
echo "===== PVE GUEST STARTUP SERVICE ====="
systemctl status pve-guests.service --no-pager -l
systemctl cat pve-guests.service

echo
echo "===== PVE GUEST STARTUP SERVICE DEPENDENCIES ====="
systemctl show pve-guests.service \
  -p After -p Before -p Wants -p Requires -p Type -p TimeoutStartUSec

echo
echo "===== VM100 STARTUP OPTIONS ====="
qm config 100 | grep -E '^(onboot|startup|boot|cores|sockets|memory):'

echo
echo "===== VM STARTUP TASK TIMELINE ====="
journalctl -b --no-pager | grep -E 'Starting VM 100|VM 100 started|start VM 100|starting task.*qmstart:100|Started pve-guests'

echo
echo "===== MOUNT UNIT DEPENDENCIES ====="
systemctl show mnt-pve-backup.mount \
  -p After -p Before -p Wants -p Requires -p TimeoutUSec -p JobTimeoutUSec

echo
echo "===== CURRENT NFS RPC READINESS ====="
timeout 5 rpcinfo -t 192.168.0.254 100005 3
timeout 5 rpcinfo -t 192.168.0.254 100003 3
```

| 時刻 | できごと |
|---|---|
| 06:50:27 | `network-online.target` に届き、NFS のマウントを始めた |
| 06:50:29 | `eno1` のリンクが上がった |
| 06:51:57 | NFS のマウントが90秒でタイムアウト |
| 06:54:12 | TrueNAS の VM 100 が起動 |
| 07:21:17 | `pve-guests.service` が全部のゲストを起動し終えた |

NFS のマウントを始めたとき、**保存先の TrueNAS の VM はまだ起動していませんでした**。これがタイムアウトの直接の理由です。

### 2.5　対策の方針

`pve-guests.service` の完了を待つ方式は使いません。今回の起動ではゲストを全部起動するまでに約29分かかり、バックアップの保存先を使えるまでが遅くなりすぎるからです。また、VM の起動の処理が終わっても、TrueNAS の中の NFS が使えるようになるまでには時間がかかります。そこで次のようにします。

1. マウントの前に、TrueNAS の VM 100 が起動しているかを確かめる
2. 起動するまで待つ
3. TrueNAS の NFSv3 の RPC（mountd と NFS）が応答するまで繰り返す
4. 両方が応答したときだけ、マウントする
5. 決めた時間（900秒）の中で用意ができなければマウントを失敗させる。`is_mountpoint 1` によって、ローカルのディレクトリに間違えて書き込むことは防がれたまま

## 第3章　TrueNAS を待ってからマウントする

### 3.1　待つスクリプトとサービスを置く

次の3つを置きます。マウントの実行や VM の再起動はしません。

| ファイル | 役割 |
|---|---|
| `/usr/local/sbin/truenas-nfs-ready.sh` | VM 100 の起動と NFSv3 の RPC の応答を待つ（最大900秒、5秒ごと） |
| `/etc/systemd/system/truenas-nfs-ready.service` | 上のスクリプトを oneshot で動かす |
| `/etc/systemd/system/mnt-pve-backup.mount.d/10-truenas-readiness.conf` | マウントを上のサービスのあとにする（`Requires`・`After`） |

> **実行先：pve**

```bash
BACKUP_DIR="/root/nfs-config-backup-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BACKUP_DIR"

echo "===== BACKUP EXISTING CONFIGURATION ====="
for f in \
  /etc/systemd/system/mnt-pve-backup.mount \
  /etc/systemd/system/mnt-pve-backup.mount.d/10-truenas-readiness.conf \
  /etc/systemd/system/truenas-nfs-ready.service \
  /usr/local/sbin/truenas-nfs-ready.sh
do
  if [ -e "$f" ]; then
    cp -a --parents "$f" "$BACKUP_DIR/"
    echo "BACKED_UP: $f"
  else
    echo "NOT_EXISTED: $f"
  fi
done
echo "BACKUP_DIR=$BACKUP_DIR"

echo
echo "===== INSTALL READINESS SCRIPT ====="
cat > /usr/local/sbin/truenas-nfs-ready.sh <<'EOF'
#!/bin/bash

TRUENAS_IP="192.168.0.254"
VMID="100"
TIMEOUT_SECONDS=900
INTERVAL_SECONDS=5
DEADLINE=$(( $(date +%s) + TIMEOUT_SECONDS ))

echo "Waiting for TrueNAS VM ${VMID} and NFSv3 readiness."

while [ "$(date +%s)" -lt "$DEADLINE" ]; do
    VM_STATUS="$(qm status "$VMID" 2>/dev/null)"

    if [[ "$VM_STATUS" == *"status: running"* ]]; then
        echo "TrueNAS VM ${VMID} is running."

        if timeout 5 rpcinfo -t "$TRUENAS_IP" 100005 3 >/dev/null 2>&1 &&
           timeout 5 rpcinfo -t "$TRUENAS_IP" 100003 3 >/dev/null 2>&1; then
            echo "TrueNAS NFSv3 mountd and NFS RPC are ready."
            exit 0
        fi

        echo "NFSv3 RPC services are not ready yet."
    else
        echo "Waiting for TrueNAS VM ${VMID}: ${VM_STATUS:-status unavailable}"
    fi

    sleep "$INTERVAL_SECONDS"
done

echo "ERROR: TrueNAS/NFSv3 readiness timeout after ${TIMEOUT_SECONDS}s." >&2
exit 1
EOF
chmod 0755 /usr/local/sbin/truenas-nfs-ready.sh

echo
echo "===== INSTALL SYSTEMD READINESS SERVICE ====="
cat > /etc/systemd/system/truenas-nfs-ready.service <<'EOF'
[Unit]
Description=Wait for TrueNAS VM and NFSv3 readiness
Wants=network-online.target
After=network-online.target

[Service]
Type=oneshot
ExecStart=/usr/local/sbin/truenas-nfs-ready.sh
TimeoutStartSec=16min
EOF

echo
echo "===== INSTALL NFS MOUNT DEPENDENCY ====="
mkdir -p /etc/systemd/system/mnt-pve-backup.mount.d
cat > /etc/systemd/system/mnt-pve-backup.mount.d/10-truenas-readiness.conf <<'EOF'
[Unit]
Requires=truenas-nfs-ready.service
After=truenas-nfs-ready.service
EOF

echo
echo "===== SCRIPT SYNTAX CHECK ====="
bash -n /usr/local/sbin/truenas-nfs-ready.sh
echo "BASH_SYNTAX_EXIT=$?"

echo
echo "===== RELOAD SYSTEMD ====="
systemctl daemon-reload
echo "DAEMON_RELOAD_EXIT=$?"

echo
echo "===== VERIFY SYSTEMD UNIT FILES ====="
systemd-analyze verify \
  /etc/systemd/system/truenas-nfs-ready.service \
  /etc/systemd/system/mnt-pve-backup.mount

echo
echo "===== VERIFY MOUNT DEPENDENCIES ====="
systemctl show mnt-pve-backup.mount -p Requires -p After -p Wants
systemctl show truenas-nfs-ready.service -p Type -p TimeoutStartUSec -p ExecStart

echo
echo "===== VERIFY INSTALLED FILES ====="
ls -l \
  /usr/local/sbin/truenas-nfs-ready.sh \
  /etc/systemd/system/truenas-nfs-ready.service \
  /etc/systemd/system/mnt-pve-backup.mount.d/10-truenas-readiness.conf
```

構文の検査と依存関係の反映はできましたが、最初の退避の処理で `cp --parents` がエラーになり、元のマウントの設定の控えが作れたかを確かめられませんでした（元の設定は変わっていません）。

### 3.2　元の設定を控え、スクリプトを試す

元のマウントの設定を別の名前で確実に保存し、待つスクリプトをマウントなしで実行します。

> **実行先：pve**

```bash
BACKUP_DIR="/root/nfs-config-backup-20261123-091709"

echo "===== CREATE VERIFIED BACKUP OF ORIGINAL MOUNT UNIT ====="
install -D -m 0644 \
  /etc/systemd/system/mnt-pve-backup.mount \
  "$BACKUP_DIR/original-mnt-pve-backup.mount"

cmp -s \
  /etc/systemd/system/mnt-pve-backup.mount \
  "$BACKUP_DIR/original-mnt-pve-backup.mount"
echo "ORIGINAL_CONFIG_BACKUP_MATCH=$?"

echo
echo "===== VERIFY ORIGINAL MOUNT CONFIGURATION ====="
cat "$BACKUP_DIR/original-mnt-pve-backup.mount"

echo
echo "===== VERIFY READINESS SCRIPT CONTENT ====="
sed -n '1,200p' /usr/local/sbin/truenas-nfs-ready.sh

echo
echo "===== VERIFY SYSTEMD CONFIGURATION SYNTAX ====="
systemd-analyze verify \
  /etc/systemd/system/truenas-nfs-ready.service \
  /etc/systemd/system/mnt-pve-backup.mount
echo "SYSTEMD_VERIFY_EXIT=$?"

echo
echo "===== RUN READINESS CHECK ONLY (NO MOUNT) ====="
 /usr/local/sbin/truenas-nfs-ready.sh
echo "READINESS_CHECK_EXIT=$?"

echo
echo "===== VERIFY BACKUP FILE ====="
ls -l "$BACKUP_DIR/original-mnt-pve-backup.mount"
sha256sum \
  "$BACKUP_DIR/original-mnt-pve-backup.mount" \
  /etc/systemd/system/mnt-pve-backup.mount
```

| 確かめたこと | 結果 |
|---|---|
| 元のマウントの設定の控え | SHA256 が一致 |
| `systemd-analyze verify` | `0` |
| 待つスクリプト | `0` |
| TrueNAS の VM 100 | 起動している |
| NFSv3 の mountd・NFS の RPC | 両方とも応答 |

### 3.3　マウントを試す

systemd を通して1回だけマウントし、書き込み・読み出し・削除を試します。バックアップのジョブは動かしません。

> **実行先：pve**

```bash
echo "===== PRE-MOUNT SAFETY CHECK ====="
findmnt -T /mnt/pve/backup
mountpoint -q /mnt/pve/backup
echo "ALREADY_MOUNTED=$?"

echo
echo "===== CHECK STORAGE ACTIVATION BEFORE MOUNT ====="
pvesm status --storage truenas-backup

echo
echo "===== START NFS MOUNT THROUGH SYSTEMD ====="
systemctl start mnt-pve-backup.mount
MOUNT_EXIT=$?
echo "MOUNT_START_EXIT=$MOUNT_EXIT"

echo
echo "===== VERIFY ACTUAL MOUNT SOURCE ====="
findmnt -T /mnt/pve/backup -o TARGET,SOURCE,FSTYPE,OPTIONS
mountpoint -q /mnt/pve/backup
echo "IS_MOUNTPOINT=$?"

echo
echo "===== VERIFY NFS STORAGE STATUS ====="
pvesm status --storage truenas-backup

echo
echo "===== VERIFY READ AND WRITE ACCESS ====="
if mountpoint -q /mnt/pve/backup; then
  TEST_FILE="/mnt/pve/backup/.pve-nfs-write-test-$(date +%s)"
  if printf 'PVE NFS write test\n' > "$TEST_FILE"; then
    echo "WRITE_TEST=PASS"
    cat "$TEST_FILE"
    rm -f "$TEST_FILE"
    echo "READ_DELETE_TEST=PASS"
  else
    echo "WRITE_TEST=FAIL"
  fi
else
  echo "NFS_NOT_MOUNTED: write test skipped"
fi

echo
echo "===== FINAL MOUNT UNIT STATUS ====="
systemctl status mnt-pve-backup.mount --no-pager -l
```

| 確かめたこと | 結果 |
|---|---|
| systemd を通したマウント | `0` |
| つないだ先 | `192.168.0.254:/mnt/backup`（NFSv3・TCP） |
| `truenas-backup` | `active` |
| 書き込み・読み出し・削除 | すべて成功 |
| 待つサービス | 正常に終わった |

### 3.4　11月23日のバックアップの影響

> **実行先：pve**

```bash
echo "===== NFS MOUNT CONFIRMATION ====="
findmnt -T /mnt/pve/backup -o TARGET,SOURCE,FSTYPE,OPTIONS

echo
echo "===== POSTGRESQL BACKUP SCRIPT ====="
sed -n '1,260p' /usr/local/sbin/pg-logical-backup.sh

echo
echo "===== POSTGRESQL DAILY BACKUP DIRECTORIES ====="
find /mnt/pve/backup/postgresql/daily \
  -mindepth 1 -maxdepth 1 -type d -printf '%f\n' 2>&1 | sort

echo
echo "===== NOVEMBER 23 POSTGRESQL BACKUP FILES ====="
if [ -d /mnt/pve/backup/postgresql/daily/2026-11-23 ]; then
  find /mnt/pve/backup/postgresql/daily/2026-11-23 \
    -maxdepth 2 -type f -printf '%P %s bytes\n' | sort
else
  echo "2026-11-23 DAILY DIRECTORY NOT FOUND"
fi

echo
echo "===== POSTGRESQL BACKUP MANIFESTS ====="
find /mnt/pve/backup/postgresql/daily/2026-11-23 \
  -maxdepth 2 -type f \( -iname '*sha256*' -o -iname '*manifest*' -o -iname '*metadata*' \) \
  -print 2>&1

echo
echo "===== LXC109 BACKUP ARCHIVES ====="
find /mnt/pve/backup/dump \
  -maxdepth 1 -type f -name 'vzdump-lxc-109-*' \
  -printf '%f %s bytes\n' 2>&1 | sort

echo
echo "===== LXC109 TEMPORARY FILES ====="
find /mnt/pve/backup/dump \
  -maxdepth 1 -name 'vzdump-lxc-109-*.tmp' \
  -printf '%f %s bytes\n' 2>&1

echo
echo "===== LATEST LXC109 BACKUP TASK LOG ====="
pvenode task log 'UPID:pve:0010D698:00B3FB4F:6B032DA9:vzdump:109:root@pam:' 2>&1 | tail -60

echo
echo "===== TRUE NAS BACKUP DATASET SNAPSHOTS ====="
zfs list -t snapshot -o name,creation \
  | grep '^backup@' | sort
```

```bash
BACKUP_DIR="/mnt/pve/backup/postgresql/daily/2026-11-23"

echo "===== VERIFY POSTGRESQL BACKUP CHECKSUMS ====="
cd "$BACKUP_DIR" && sha256sum -c SHA256SUMS
CHECKSUM_EXIT=$?
echo "CHECKSUM_EXIT=$CHECKSUM_EXIT"

echo
echo "===== COUNT DATABASE DUMP FILES ====="
find "$BACKUP_DIR" -maxdepth 1 -type f -name '*.dump' | wc -l

echo
echo "===== CHECK BACKUP FILES FOR ZERO SIZE ====="
find "$BACKUP_DIR" -maxdepth 1 -type f -size 0 -printf '%f\n'

echo
echo "===== POSTGRESQL BACKUP SERVICE RESULT ====="
journalctl -u pg-logical-backup.service \
  --since "2026-11-23 00:00:00" \
  --until "2026-11-23 23:59:59" \
  --no-pager -o short-iso | tail -100
```

- PostgreSQL の11月23日の分は、17個のダンプと `SHA256SUMS` があり、チェックサムはすべて `OK`、0バイトのファイルも無い。02:01:03 に正常に終わっている
- LXC 109 の 03:00 のバックアップは失敗していた。一時スナップショットは消え、`.tmp` も残っていない。11月22日の成功したアーカイブは残っている

時刻を並べると、LXC 109 の失敗は 03:00、再起動は 06:50 です。**03:00 の失敗は、NFS のマウントの失敗では説明できません。**別の原因として調べます。

## 第4章　LXC 109 のバックアップが失敗した原因

### 4.1　前回の成功との違い

> **実行先：pve**

```bash
echo "===== NFS MOUNT OPTIONS ====="
findmnt -T /mnt/pve/backup -o TARGET,SOURCE,FSTYPE,OPTIONS

echo
echo "===== BACKUP DIRECTORY PERMISSIONS ====="
namei -l /mnt/pve/backup/dump

echo
echo "===== BACKUP DIRECTORY METADATA ====="
stat -c '%A %a %U:%G uid=%u gid=%g %n' \
  /mnt/pve/backup \
  /mnt/pve/backup/dump

echo
echo "===== ACL OF BACKUP DIRECTORIES ====="
if command -v getfacl >/dev/null 2>&1; then
  getfacl -p /mnt/pve/backup /mnt/pve/backup/dump
else
  echo "getfacl command not installed"
fi

echo
echo "===== PREVIOUS SUCCESSFUL LXC109 BACKUP LOG ====="
cat /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_22-20_28_42.log

echo
echo "===== FAILED LXC109 BACKUP LOG ====="
cat /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_23-03_00_09.log

echo
echo "===== LXC109 CONFIGURATION (READ ONLY) ====="
pct config 109 | grep -E '^(unprivileged|rootfs|mp[0-9]+|features):'

echo
echo "===== NFS EXPORT VISIBILITY ====="
showmount -e 192.168.0.254
```

ログでは、バックアップの `tar` が次のユーザー名前空間で動いていました。

```text
lxc-usernsexec
u:0:100000:65536
g:0:100000:65536
```

LXC 109 は非特権のコンテナ（`unprivileged: 1`）なので、コンテナの中の root はホストでは UID・GID `100000` になります。一方、NFS の `dump/` は第42部で次のようにしていました。

```text
drwx------ 700 root:root /mnt/pve/backup/dump
```

### 4.2　UID 100000 で書き込めるか

権限は変えずに、UID・GID `100000:100000` で一時ファイルを作れるかを試します。

> **実行先：pve**

```bash
echo "===== UID/GID 100000 WRITE ACCESS TEST ====="
TEST_FILE="/mnt/pve/backup/dump/.uid100000-write-test-$(date +%s)"

setpriv --reuid=100000 --regid=100000 --clear-groups \
  -- sh -c 'umask 077; printf "UID 100000 NFS permission test\n" > "$1"' \
  sh "$TEST_FILE"
WRITE_EXIT=$?

echo "UID100000_WRITE_EXIT=$WRITE_EXIT"

if [ "$WRITE_EXIT" -eq 0 ]; then
  echo "===== TEST FILE OWNER ====="
  stat -c '%A %a %U:%G uid=%u gid=%g %n' "$TEST_FILE"

  echo
  echo "===== REMOVE TEST FILE ====="
  rm -f "$TEST_FILE"
  echo "TEST_FILE_REMOVED=$?"
else
  echo "UID 100000 cannot create a file in the dump directory."
fi

echo
echo "===== DUMP DIRECTORY TIMESTAMPS ====="
stat -c 'birth=%w modify=%y change=%z access=%x %n' \
  /mnt/pve/backup/dump

echo
echo "===== NFS4 ACL TOOL AVAILABILITY ====="
if command -v nfs4_getfacl >/dev/null 2>&1; then
  nfs4_getfacl /mnt/pve/backup/dump
else
  echo "nfs4_getfacl is not installed"
fi

echo
echo "===== VERIFY EXISTING BACKUP ARCHIVE REMAINS ====="
stat -c '%A %a %U:%G %s bytes %n' \
  /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_22-20_28_42.tar.zst
```

`cannot create` になり、UID 100000 からは `dump/` に入れないことを確かめました。

### 4.3　TrueNAS の ACL と NFS の共有

TrueNAS CORE 12 では、ACL の取得は POST で呼び出します。読み取りだけで、ACL は変えません。

> **実行先：pve**

```bash
echo "===== TRUENAS ACL: BACKUP DATASET ROOT (POST) ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 20 \
  --user root \
  -X POST \
  -H 'Content-Type: application/json' \
  -d '{"path":"/mnt/backup"}' \
  -w '\nHTTP_STATUS=%{http_code}\n' \
  'https://192.168.0.254/api/v2.0/filesystem/getacl'

echo
echo "===== TRUENAS ACL: DUMP DIRECTORY (POST) ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 20 \
  --user root \
  -X POST \
  -H 'Content-Type: application/json' \
  -d '{"path":"/mnt/backup/dump"}' \
  -w '\nHTTP_STATUS=%{http_code}\n' \
  'https://192.168.0.254/api/v2.0/filesystem/getacl'
```

`/mnt/backup` も `/mnt/backup/dump` も `acltype: NFS4`、所有者は `0:0` でした。`dump` は owner@ 以外にディレクトリを通る権限（`EXECUTE`）がありません。

> **実行先：pve**

```bash
echo "===== FETCH TRUENAS NFS SHARES ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 20 \
  --user root \
  -o /tmp/truenas-nfs-shares.json \
  -w 'HTTP_STATUS=%{http_code}\nCONTENT_TYPE=%{content_type}\n' \
  'https://192.168.0.254/api/v2.0/sharing/nfs'

echo
echo "===== PARSE NFS SHARE CONFIGURATION ====="
python3 - <<'PY'
import json
from pathlib import Path

p = Path("/tmp/truenas-nfs-shares.json")
try:
    data = json.loads(p.read_text())
    print("RESPONSE_TYPE:", type(data).__name__)
    if isinstance(data, list):
        print("SHARE_COUNT:", len(data))
        for item in data:
            if "/mnt/backup" in str(item.get("path", "")):
                print(json.dumps(item, indent=2, ensure_ascii=False))
    else:
        print(json.dumps(data, indent=2, ensure_ascii=False))
except Exception as e:
    print("JSON_PARSE_ERROR:", e)
    print(p.read_text(errors="replace")[:4000])
PY

echo
echo "===== VERIFY NFS EXPORT ====="
showmount -e 192.168.0.254

echo
echo "===== CURRENT DUMP DIRECTORY PERMISSIONS ====="
stat -c '%A %a %U:%G uid=%u gid=%g %n' /mnt/pve/backup/dump
```

```bash
echo "===== RAW TRUENAS NFS SHARE JSON ====="
python3 -m json.tool /tmp/truenas-nfs-shares.json

echo
echo "===== TOP-LEVEL KEYS AND PATH VALUES ====="
python3 - <<'PY'
import json
with open("/tmp/truenas-nfs-shares.json") as f:
    data = json.load(f)

for i, item in enumerate(data):
    print(f"ITEM {i}:")
    print("TYPE:", type(item).__name__)
    if isinstance(item, dict):
        print("KEYS:", list(item.keys()))
        for key, value in item.items():
            if "path" in key.lower() or "map" in key.lower() or "security" in key.lower():
                print(f"{key} = {value!r}")
PY
```

NFS の共有は `maproot_user = root`（クライアントの UID 0 だけをサーバーの root にする）、`mapall_user` は空でした。UID 100000 は root として扱われません。

### 4.4　失敗したときのログ

> **実行先：pve**

```bash
echo "===== FAILED LXC109 BACKUP LOG ====="
grep -R -n -C 8 \
  '2026_11_23-03_00_09\|Cannot open: Permission denied\|vzdump-lxc-109' \
  /var/log/vzdump \
  /var/log/pve \
  2>/dev/null | tail -180

echo
echo "===== LXC ARCHIVE CALLER ====="
grep -n -C 10 -E '->archive\(|archive\(\$task|tmptar|target\}' \
  /usr/share/perl5/PVE/VZDump.pm \
  /usr/share/perl5/PVE/VZDump/LXC.pm 2>/dev/null | head -220

echo
echo "===== VZDUMP ARCHIVE PIPELINE ====="
grep -n -C 8 -E 'compress|tmptar|rename|target.*tmp|file.*target' \
  /usr/share/perl5/PVE/VZDump.pm | tail -220
```

ログから、失敗していたのはアーカイブの書き込み先ではなく、`tar` が読み込む**一時ディレクトリ**だとわかりました。

```text
--directory=/mnt/pve/backup/dump/vzdump-lxc-109-2026_11_23-03_00_09.tmp
...
tar: /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_23-03_00_09.tmp: Cannot open: Permission denied
```

Proxmox は、非特権の LXC のファイルを読む `tar` を、UID・GID 100000 にした名前空間の中で動かします。一時ディレクトリは保存先の `dump/` の下に作られ、`dump/` が root だけの `0700` なので、UID 100000 はそこに届きません。一方、最終のアーカイブ（`.tar.dat`）はパイプの出力先で、ホストの root が開くので問題になりません。

したがって、TrueNAS の所有者・ACL・NFS の共有を変える必要はありません。**一時ディレクトリだけをローカルのディスクに置けば**よいことになります。

### 4.5　ジョブごとに一時ディレクトリを指定できるか

> **実行先：pve**

```bash
echo "===== TMPDIR PARAMETER DEFINITION ====="
sed -n '225,265p' /usr/share/perl5/PVE/VZDump/Common.pm

echo
echo "===== VZDUMP JOB API SCHEMA ====="
grep -R -n -C 5 -E 'tmpdir|job.*param|prune-backups|schedule' \
  /usr/share/perl5/PVE/API2/VZDump.pm \
  /usr/share/perl5/PVE/Jobs \
  2>/dev/null | head -240

echo
echo "===== LOCAL TMP DIRECTORY ====="
stat -c '%A %a %U:%G %n' /var/tmp
findmnt -T /var/tmp
df -h /var/tmp
```

`/var/tmp` は Proxmox のローカルの ext4 の上にあり、空きは約 66GB です。一時ディレクトリには主に LXC の設定のファイルが置かれるので、バックアップの本体の容量は要りません。

> **実行先：pve**

```bash
echo "===== BACKUP JOB UPDATE API ====="
sed -n '344,475p' /usr/share/perl5/PVE/API2/Backup.pm

echo
echo "===== JOB CONFIG PROPERTY INHERITANCE ====="
grep -n -A 45 -B 8 'sub json_config_properties' \
  /usr/share/perl5/PVE/VZDump/Common.pm

echo
echo "===== STORAGE CONFIGURATION ====="
cat /etc/pve/storage.cfg

echo
echo "===== CURRENT JOB DETAILS ====="
pvesh get /cluster/backup/lxc109-daily --output-format json-pretty
```

バックアップのジョブの更新の API（`update_job`）は、共通の設定（`json_config_properties()`）から `tmpdir` を取り込んでいて、**ジョブごとに `tmpdir` を指定できる**ことを確かめました。`/etc/vzdump.conf` の全体の設定にしなくても、`lxc109-daily` だけを変えられます。

## 第5章　ジョブの一時ディレクトリをローカルにする

### 5.1　変える内容

```text
対象ジョブ: lxc109-daily
変更項目: tmpdir
設定値: /var/tmp
```

### 5.2　設定する

変える前の `/etc/pve/jobs.cfg` を控え、設定し、API と設定ファイルの両方で反映を確かめます。バックアップは動かしません。

> **実行先：pve**

```bash
echo "===== BACKUP CURRENT JOB CONFIGURATION ====="
BACKUP_DIR="/root/lxc109-job-config-backup-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BACKUP_DIR"

if cp -a /etc/pve/jobs.cfg "$BACKUP_DIR/jobs.cfg"; then
    sha256sum /etc/pve/jobs.cfg "$BACKUP_DIR/jobs.cfg"
    echo "CONFIG_BACKUP=$BACKUP_DIR/jobs.cfg"
else
    echo "ERROR: Configuration backup failed. No changes made."
fi

if [ -f "$BACKUP_DIR/jobs.cfg" ]; then
    echo
    echo "===== APPLY TMPDIR TO LXC109 JOB ONLY ====="
    pvesh set /cluster/backup/lxc109-daily --tmpdir /var/tmp
    UPDATE_EXIT=$?
    echo "UPDATE_EXIT=$UPDATE_EXIT"

    if [ "$UPDATE_EXIT" -eq 0 ]; then
        echo
        echo "===== VERIFY JOB THROUGH API ====="
        pvesh get /cluster/backup/lxc109-daily --output-format json-pretty

        echo
        echo "===== VERIFY PERSISTED JOB CONFIG ====="
        grep -A 16 '^vzdump: lxc109-daily' /etc/pve/jobs.cfg
    fi
fi
```

- 変える前の `/etc/pve/jobs.cfg` を保存した（SHA256 が一致）
- API の応答に `"tmpdir": "/var/tmp"` がある
- `/etc/pve/jobs.cfg` に `tmpdir /var/tmp` が書かれた
- スケジュール・圧縮・保存先・世代・対象の CTID は変わっていない

### 5.3　名前空間から `/var/tmp` を読めるか

> **実行先：pve**

```bash
echo "===== LOCAL TMPDIR NAMESPACE ACCESS TEST ====="
TEST_DIR="$(mktemp -d /var/tmp/lxc109-tmpdir-check.XXXXXX)"
TEST_FILE="$TEST_DIR/metadata-test"

if [ -d "$TEST_DIR" ]; then
    chmod 755 "$TEST_DIR"
    printf 'LXC109 temporary metadata access test\n' > "$TEST_FILE"
    chmod 644 "$TEST_FILE"

    echo "--- Host permissions ---"
    stat -c '%A %a %U:%G %n' "$TEST_DIR" "$TEST_FILE"

    echo
    echo "--- Read test from LXC unprivileged user namespace ---"
    lxc-usernsexec \
      -m u:0:100000:65536 \
      -m g:0:100000:65536 \
      -- sh -c 'test -r "$1" && cat "$1"' sh "$TEST_FILE"
    TEST_EXIT=$?
    echo "NAMESPACE_READ_EXIT=$TEST_EXIT"

    rm -f "$TEST_FILE"
    rmdir "$TEST_DIR"
    echo "TEST_CLEANUP=completed"
else
    echo "ERROR: Could not create local test directory."
fi

echo
echo "===== VERIFY JOB SETTINGS AGAIN ====="
pvesh get /cluster/backup/lxc109-daily --output-format json-pretty

echo
echo "===== VERIFY NO BACKUP WAS STARTED BY THIS CHECK ====="
pgrep -af 'vzdump.*109' || echo "No matching vzdump process found."
```

非特権の LXC の名前空間から、`/var/tmp` の下の一時ディレクトリのファイルを読めました。テストのファイルは消え、バックアップの処理は動いていません。

いまのバックアップの構成は次のとおりです。

```text
対象: LXC 109 (PostgreSQL)
方式: snapshot
圧縮: zstd

一時ディレクトリ:
  /var/tmp              ← PVEローカル

最終保存先:
  /mnt/pve/backup/dump  ← TrueNAS NFS

スケジュール:
  毎日 03:00

世代管理:
  daily   7
  weekly  4
  monthly 3
```

### 5.4　バックアップをやり直す

定期のジョブと同じ保存先・方式で、一時ディレクトリに `/var/tmp` を指定して1回だけ実行し、そのあとアーカイブの圧縮の整合性も確かめます。いまある世代は消しません。

> **実行先：pve**

```bash
echo "===== PRE-BACKUP SAFETY CHECK ====="

if ! mountpoint -q /mnt/pve/backup; then
    echo "ERROR: TrueNAS backup mount is not mounted. Backup skipped."
else
    findmnt -T /mnt/pve/backup
    pvesm status --storage truenas-backup

    if pgrep -x vzdump >/dev/null 2>&1; then
        echo "ERROR: Another vzdump process is running. Backup skipped."
    else
        echo
        echo "===== START LXC109 BACKUP ====="
        START_TIME="$(date '+%Y-%m-%d %H:%M:%S')"
        START_EPOCH="$(date +%s)"

        vzdump 109 \
          --storage truenas-backup \
          --mode snapshot \
          --compress zstd \
          --tmpdir /var/tmp

        BACKUP_EXIT=$?
        echo "BACKUP_EXIT=$BACKUP_EXIT"

        echo
        echo "===== NEW ARCHIVE CHECK ====="
        ARCHIVE="$(find /mnt/pve/backup/dump \
          -maxdepth 1 -type f \
          -name 'vzdump-lxc-109-*.tar.zst' \
          -newermt "@$START_EPOCH" \
          -printf '%T@ %p\n' 2>/dev/null |
          sort -nr | head -1 | cut -d' ' -f2-)"

        if [ -n "$ARCHIVE" ]; then
            echo "ARCHIVE=$ARCHIVE"
            ls -lh "$ARCHIVE"

            echo
            echo "===== ZSTD INTEGRITY TEST ====="
            zstd -t "$ARCHIVE"
            echo "ZSTD_TEST_EXIT=$?"
        else
            echo "No new LXC109 archive found."
        fi

        echo
        echo "===== BACKUP LOGS ====="
        find /var/log/vzdump -maxdepth 1 -type f \
          -newermt "@$START_EPOCH" -printf '%TY-%Tm-%Td %TH:%TM:%TS %p\n' \
          2>/dev/null | sort
    fi
fi
```

| 項目 | 結果 |
|---|---|
| 実行の日時 | 2026-11-23 09:43:34 |
| 一時ディレクトリ | `/var/tmp` |
| かかった時間 | 20秒 |
| 終了コード | `0` |
| アーカイブ | `vzdump-lxc-109-2026_11_23-09_43_34.tar.zst`（約 473MiB） |
| zstd の整合性 | `ZSTD_TEST_EXIT=0` |

### 5.5　中身と後片付けを確かめる

> **実行先：pve**

```bash
ARCHIVE="/mnt/pve/backup/dump/vzdump-lxc-109-2026_11_23-09_43_34.tar.zst"
LOG="/var/log/vzdump/lxc-109.log"

echo "===== VERIFY ARCHIVE CONTENTS ====="
tar --use-compress-program=unzstd -tf "$ARCHIVE" | sed -n '1,30p'
TAR_LIST_EXIT=${PIPESTATUS[0]}
echo "TAR_LIST_EXIT=$TAR_LIST_EXIT"

echo
echo "===== VERIFY BACKUP LOG ====="
grep -nE '09:43:34|09:43:54|tmpdir|archive file size|Finished Backup|successfully' "$LOG" | tail -60

echo
echo "===== VERIFY TEMPORARY ARTIFACTS ====="
find /mnt/pve/backup/dump -maxdepth 1 \
  \( -name 'vzdump-lxc-109-2026_11_23-09_43_34.tmp' \
     -o -name 'vzdump-lxc-109-2026_11_23-09_43_34.tar.dat' \) \
  -print

echo
echo "===== VERIFY FINAL ARCHIVE ====="
stat -c 'FILE=%n SIZE=%s bytes MODE=%a OWNER=%U:%G' "$ARCHIVE"
```

| 確かめたこと | 結果 |
|---|---|
| tar の一覧 | `TAR_LIST_EXIT=0` |
| ログ | 正常に終わった |
| 一時ファイル | 残っていない |
| アーカイブ | `root:root`、495,748,185 バイト |

アーカイブの中に `./etc/vzdump/pct.conf`・`./etc/vzdump/pct.fw`、`./var/ossec/` の下の Wazuh 関係のデータ、PostgreSQL のコンテナのルートのファイルシステムがあることも確かめました。

## おわりに

第43部で、11月23日に見つかった2つのバックアップの問題を直しました。

| 項目 | 結果 |
|---|---|
| PostgreSQL の 02:00 のバックアップ | 成功（17個、チェックサム `OK`） |
| 再起動のあとの NFS | `truenas-nfs-ready.service` で TrueNAS の VM 100 の起動と NFSv3 の応答を待ってからマウントするようにした。マウントの試験は合格 |
| LXC 109 の 03:00 のバックアップ | 原因は、UID 100000 の `tar` が NFS の上の一時ディレクトリに届かないこと。ジョブに `tmpdir: /var/tmp` を設定し、やり直して成功 |
| TrueNAS の所有者・ACL・NFS の共有 | 変えていない |
| 別の課題 | `windows_d/windows_d` の VG のエラー、thin pool の容量の警告（設定は変えていない） |

次の第44部では、Proxmox がバックアップを正しく認識しているかを確かめ、復元したデータベースを本番と細かく比べます。

# 第44部　復元したデータベースを本番と比べる
## はじめに

### 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第2巻の第44部で、第2巻の最後の部です。第43部で、再起動のあとの NFS のマウントと、LXC 109 のバックアップの失敗を直しました。ここでは、バックアップの仕組みが全体として正しく動いているかを確かめ、第41部で復元した CTID 310 のデータベースを、本番の CTID 109 と細かく比べます。

1. Proxmox がバックアップを正式なバックアップとして認識しているか、ジョブと起動の依存関係が残っているかを確かめる
2. 復元の試験の用の CTID 310 と thin pool の状態を確かめる
3. CTID 310 をネットワークを切ったまま起動し、PostgreSQL を確かめる
4. 17個のデータベースの、テーブル・ビュー・インデックス・制約・拡張機能・スキーマの定義を、CTID 109 と比べる

データの変更・設定の変更・サービスの再起動はしません。すべて読み取りだけです。

### 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **pve**：Proxmox のホスト（root）

## 第1章　バックアップの仕組みを確かめる

### 1.1　カタログ・ジョブ・起動の依存関係

> **実行先：pve**

```bash
echo "===== PVE BACKUP CATALOG ====="
pvesm list truenas-backup --content backup --vmid 109

echo
echo "===== LXC109 SCHEDULED JOB ====="
pvesh get /cluster/backup/lxc109-daily --output-format json-pretty

echo
echo "===== NFS MOUNT READINESS DEPENDENCY ====="
systemctl show mnt-pve-backup.mount \
  -p LoadState \
  -p ActiveState \
  -p SubState \
  -p Requires \
  -p After

echo
echo "===== TRUENAS READINESS SERVICE ====="
systemctl show truenas-nfs-ready.service \
  -p LoadState \
  -p ActiveState \
  -p SubState

echo
echo "===== BACKUP ARCHIVE AND LOG ====="
ls -lh \
  /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_23-09_43_34.tar.zst \
  /var/log/vzdump/lxc-109.log
```

| 項目 | 結果 |
|---|---|
| バックアップのカタログ | LXC 109 の2世代（11月22日 20:28、11月23日 09:43）が登録されている |
| `lxc109-daily` | 毎日 03:00、snapshot、zstd、`truenas-backup`、日次7・週次4・月次3、`/var/tmp`、有効 |
| `mnt-pve-backup.mount` | `Requires=truenas-nfs-ready.service`・`After=truenas-nfs-ready.service` |
| `truenas-nfs-ready.service` | `inactive/dead`（oneshot のサービスが正常に終わった状態） |

アーカイブは NFS の上にあるだけでなく、Proxmox のバックアップのカタログにも登録されています。

### 1.2　復元の方法と、アーカイブの中の設定

> **実行先：pve**

```bash
echo "===== PCT RESTORE OPTIONS ====="
pct help restore

echo
echo "===== BACKUP ARCHIVE CONTAINER CONFIG ====="
tar --use-compress-program=unzstd \
  -xOf /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_23-09_43_34.tar.zst \
  ./etc/vzdump/pct.conf

echo
echo "===== STORAGE STATUS ====="
pvesm status

echo
echo "===== EXISTING CONTAINER 109 CONFIG ====="
pct config 109
```

アーカイブに記録された設定は、いまの CT109 と同じでした（Debian・amd64、2 vCPU、メモリ 4GB、ルートのディスク 50GB、非特権、`nesting=1,keyctl=1`、`192.168.0.151/24`、`onboot=1`）。本番の CT109 を上書きせず、別の CTID で確かめます。

### 1.3　CTID 310 と thin pool

> **実行先：pve**

```bash
echo "===== PVE THIN POOL STATUS ====="
lvs -a -o vg_name,lv_name,lv_size,lv_attr,pool_lv,data_percent,metadata_percent pve

echo
echo "===== LOCAL-LVM POOL ONLY ====="
lvs -o vg_name,lv_name,lv_size,lv_attr,data_percent,metadata_percent pve/data

echo
echo "===== CT310 DISK VOLUME ====="
lvs -a | grep -E 'vm-310|snap_vm-310|LV'

echo
echo "===== CT109 DISK VOLUME ====="
lvs -a | grep -E 'vm-109|snap_vm-109|LV'

echo
echo "===== CT310 AND CT109 STATUS ====="
pct status 310
pct status 109
```

| 項目 | 状態 |
|---|---|
| `pve/data` | 794.30GiB、データの使用率 61.90%、メタデータ 2.19% |
| VG のまだ割り当てていない領域 | 16GiB |
| CTID 310 | 止まっている。rootfs `local-lvm:vm-310-disk-0`（50GB、使用率 5.47%）、`link_down=1`、`onboot=0` |
| CTID 109 | 動いている |

CTID 310 は第41部で復元したものがそのまま残っていて、ネットワークも切れています。新しい復元先は作らず、これを使います。

## 第2章　CTID 310 を起動して確かめる

### 2.1　ネットワークを切ったまま起動する

> **実行先：pve**

```bash
echo "===== VERIFY CT310 IS STOPPED ====="
pct status 310

echo
echo "===== VERIFY NETWORK IS DISCONNECTED ====="
pct config 310 | grep -E '^(net[0-9]+|onboot|rootfs):'

echo
echo "===== START RESTORE TEST CONTAINER CT310 ====="
pct start 310
START_EXIT=$?
echo "START_EXIT=$START_EXIT"

echo
echo "===== VERIFY CT310 STATUS ====="
pct status 310

echo
echo "===== VERIFY CT109 REMAINS RUNNING ====="
pct status 109

echo
echo "===== VERIFY CT310 NETWORK CONFIGURATION ====="
pct config 310 | grep -E '^(net[0-9]+|onboot|rootfs):'
```

CTID 310 は `running`、本番の CTID 109 も `running`、CTID 310 は `link_down=1`・`onboot=0` のままです。

### 2.2　PostgreSQL の状態

> **実行先：pve**

```bash
echo "===== CT310 POSTGRESQL SERVICE STATUS ====="
pct exec 310 -- systemctl status postgresql --no-pager

echo
echo "===== POSTGRESQL CLUSTER LIST ====="
pct exec 310 -- pg_lsclusters

echo
echo "===== POSTGRESQL LOCAL READINESS ====="
pct exec 310 -- pg_isready -h 127.0.0.1

echo
echo "===== POSTGRESQL LISTENING SOCKETS ====="
pct exec 310 -- ss -lntp

echo
echo "===== CT310 NETWORK INTERFACES ====="
pct exec 310 -- ip -brief address

echo
echo "===== CT310 NETWORK ROUTES ====="
pct exec 310 -- ip route
```

PostgreSQL 17 の `main` は `online`、`127.0.0.1:5432` で接続を受け付け、`eth0` は `DOWN`、経路は無しでした。PostgreSQL は `0.0.0.0:5432` と `[::]:5432` でも待ち受けていますが、仮想の NIC が切れているので外には届きません。検証の間はこの隔離を保ちます。

### 2.3　データベースの一覧

> **実行先：pve**

```bash
echo "===== POSTGRESQL VERSION ====="
pct exec 310 -- runuser -u postgres -- psql -X -d postgres -c "SELECT version();"

echo
echo "===== DATABASE INVENTORY ====="
pct exec 310 -- runuser -u postgres -- psql -X -d postgres -c "
SELECT
    datname AS database_name,
    pg_size_pretty(pg_database_size(datname)) AS database_size,
    datallowconn AS connections_allowed
FROM pg_database
WHERE datistemplate = false
ORDER BY datname;
"

echo
echo "===== USER TABLE COUNTS BY DATABASE ====="
pct exec 310 -- bash -c '
for db in $(runuser -u postgres -- psql -X -At -d postgres -c "SELECT datname FROM pg_database WHERE datistemplate = false AND datallowconn = true ORDER BY datname"); do
    echo "--- DATABASE: $db ---"
    runuser -u postgres -- psql -X -d "$db" -c "
    SELECT
        count(*) FILTER (WHERE table_type = '\''BASE TABLE'\'') AS base_tables,
        count(*) FILTER (WHERE table_type = '\''VIEW'\'') AS views
    FROM information_schema.tables
    WHERE table_schema NOT IN ('\''pg_catalog'\'', '\''information_schema'\'');
    "
done
'

echo
echo "===== DATABASE RECOVERY STATUS ====="
pct exec 310 -- runuser -u postgres -- psql -X -d postgres -c "
SELECT
    pg_is_in_recovery() AS in_recovery,
    current_setting('data_directory') AS data_directory,
    current_setting('server_version') AS server_version;
"
```

PostgreSQL 17.11、クラスタ `17/main` は `online`、データベースは17個、`pg_is_in_recovery()` は `false` でした。`postgresql.service` が `active (exited)` なのは、Debian の管理用のサービスとしては正常です。

### 2.4　所有者・拡張機能・インデックス・ログ

> **実行先：pve**

```bash
echo "===== DATABASE OWNERS ====="
pct exec 310 -- runuser -u postgres -- psql -X -d postgres -c "
SELECT datname, pg_get_userbyid(datdba) AS owner
FROM pg_database
WHERE datistemplate = false
ORDER BY datname;
"

echo
echo "===== POSTGRESQL ROLES ====="
pct exec 310 -- runuser -u postgres -- psql -X -d postgres -c "
SELECT rolname, rolsuper, rolcreaterole, rolcreatedb, rolcanlogin
FROM pg_roles
WHERE rolname !~ '^pg_'
ORDER BY rolname;
"

echo
echo "===== INSTALLED EXTENSIONS BY DATABASE ====="
pct exec 310 -- bash -c '
for db in $(runuser -u postgres -- psql -X -At -d postgres -c "SELECT datname FROM pg_database WHERE datistemplate = false AND datallowconn = true ORDER BY datname"); do
    echo "--- DATABASE: $db ---"
    runuser -u postgres -- psql -X -d "$db" -c "
    SELECT extname, extversion
    FROM pg_extension
    ORDER BY extname;
    "
done
'

echo
echo "===== INVALID INDEX CHECK ====="
pct exec 310 -- bash -c '
for db in $(runuser -u postgres -- psql -X -At -d postgres -c "SELECT datname FROM pg_database WHERE datistemplate = false AND datallowconn = true ORDER BY datname"); do
    echo "--- DATABASE: $db ---"
    runuser -u postgres -- psql -X -d "$db" -c "
    SELECT n.nspname AS schema_name, c.relname AS index_name,
           i.indisvalid, i.indisready
    FROM pg_index i
    JOIN pg_class c ON c.oid = i.indexrelid
    JOIN pg_namespace n ON n.oid = c.relnamespace
    WHERE NOT i.indisvalid OR NOT i.indisready;
    "
done
'

echo
echo "===== POSTGRESQL STARTUP LOG ====="
pct exec 310 -- bash -c \
'tail -n 100 /var/log/postgresql/postgresql-17-main.log'
```

各データベースに所有者があり、`vector` は `easywrider`・`postgres`・`vector_db` で `0.8.7`、全部のデータベースで無効なインデックス（`indisvalid=false` または `indisready=false`）は0件でした。

ロールの一覧のコマンドでは、`!~` が Bash の履歴の展開として解釈され、システムのロールを除く条件が効いていませんでした。データの壊れではありません。直したコマンドで取り直し、`pg_amcheck` があるかも確かめます。

> **実行先：pve**

```bash
echo "===== POSTGRESQL ROLES (CORRECTED) ====="
pct exec 310 -- runuser -u postgres -- psql -X -d postgres -c "
SELECT rolname, rolsuper, rolcreaterole, rolcreatedb, rolcanlogin
FROM pg_roles
WHERE left(rolname, 3) <> 'pg_'
ORDER BY rolname;
"

echo
echo "===== PG_AMCHECK AVAILABILITY ====="
pct exec 310 -- bash -c '
if command -v pg_amcheck >/dev/null 2>&1; then
    command -v pg_amcheck
    pg_amcheck --version
else
    echo "pg_amcheck: NOT INSTALLED"
fi
'

echo
echo "===== POSTGRESQL ERROR LOG SUMMARY ====="
pct exec 310 -- bash -c "
grep -Ei 'FATAL|PANIC|ERROR|corrupt|invalid page|checksum' \
  /var/log/postgresql/postgresql-17-main.log | tail -n 80
"

echo
echo "===== CT310 ROOT FILESYSTEM USAGE ====="
pct exec 310 -- df -h /
```

| 項目 | 結果 |
|---|---|
| ロール | 18個を取得できた |
| CTID 310 の rootfs | 空き 45GB |
| `pg_amcheck` | 入っていない（ここでは入れない） |

### 2.5　ログのエラーを切り分ける

ログには、`alert_events_pkey` の重複のキーのエラー（Wazuh の Collector の重複した INSERT の記録）、`security_workbench` の診断の SQL のエラー、起動の途中の接続による `FATAL` がありました。

> **実行先：pve**

```bash
echo "===== CT310 POSTGRESQL LOG TIMELINE ====="
pct exec 310 -- bash -c '
echo "--- First log entries ---"
head -n 25 /var/log/postgresql/postgresql-17-main.log

echo
echo "--- Latest log entries ---"
tail -n 35 /var/log/postgresql/postgresql-17-main.log
'

echo
echo "===== CT310 POSTGRESQL START TIME ====="
pct exec 310 -- systemctl show postgresql@17-main \
  -p ActiveState -p ActiveEnterTimestamp -p ExecMainStartTimestamp

echo
echo "===== CT310 SYSTEM BOOT TIME ====="
pct exec 310 -- uptime -s

echo
echo "===== BACKUP ARCHIVE TIMESTAMP ====="
stat -c 'File=%n%nSize=%s bytes%nModified=%y' \
  /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_23-09_43_34.tar.zst

echo
echo "===== CT310 CURRENT STATUS ====="
pct status 310
```

時刻を並べると、これらはバックアップの前から本番で記録されていたものや、診断のクエリの失敗、起動の途中の接続によるもので、データベースの壊れを示すものではありませんでした。

## 第3章　本番と比べる

バックアップを取ったあとも CT109 は動いているので、データが完全に同じであることは求めません。構造が同じかを比べます。

### 3.1　データベースの名前と大きさ

> **実行先：pve**

```bash
echo "===== CT109 PRODUCTION STATUS ====="
pct status 109

echo
echo "===== CT310 RESTORE TEST STATUS ====="
pct status 310

echo
echo "===== DATABASE INVENTORY COMPARISON ====="
for CT in 109 310; do
    echo
    echo "===== CT${CT} ====="
    pct exec "$CT" -- runuser -u postgres -- psql -X -d postgres -P pager=off -c "
    SELECT
        d.datname AS database_name,
        pg_database_size(d.datname) AS size_bytes,
        pg_size_pretty(pg_database_size(d.datname)) AS size,
        (
            SELECT count(*)
            FROM information_schema.tables t
            WHERE t.table_schema NOT IN ('pg_catalog', 'information_schema')
              AND t.table_type = 'BASE TABLE'
              AND t.table_catalog = d.datname
        ) AS base_tables
    FROM pg_database d
    WHERE d.datistemplate = false
    ORDER BY d.datname;
    "
done

echo
echo "===== RESTORE TEST CONTAINER CONFIGURATION ====="
pct config 310 | grep -E '^(hostname|onboot|net[0-9]+|rootfs|unprivileged):'
```

CT109 と CT310 の両方に17個のデータベースがあり、名前もすべて同じでした。大きさには数KB〜約1MB の差がありますが、バックアップのあとの本番の更新による差と考えられます。CT310 は `onboot: 0`・`link_down=1` のままです。

### 3.2　テーブルとビューの数

`information_schema.tables` は接続しているデータベースしか見ないので、データベースごとに接続して数えます。

> **実行先：pve**

```bash
for CT in 109 310; do
    echo
    echo "===== CT${CT}: PER-DATABASE OBJECT COUNTS ====="

    pct exec "$CT" -- bash -c '
    DB_LIST=$(runuser -u postgres -- psql -X -At -d postgres \
        -c "SELECT datname FROM pg_database WHERE datistemplate = false ORDER BY datname")

    while IFS= read -r DB; do
        [ -n "$DB" ] || continue

        runuser -u postgres -- psql -X -At -F "|" -d "$DB" -c "
        SELECT
            current_database(),
            count(*) FILTER (WHERE c.relkind IN (chr(114), chr(112))),
            count(*) FILTER (WHERE c.relkind = chr(118)),
            count(*) FILTER (WHERE c.relkind = chr(109))
        FROM pg_class c
        JOIN pg_namespace n ON n.oid = c.relnamespace
        WHERE left(n.nspname, 3) <> chr(112)||chr(103)||chr(95)
          AND n.nspname <> chr(105)||chr(110)||chr(102)||chr(111)||chr(114)||chr(109)||chr(97)||chr(116)||chr(105)||chr(111)||chr(110)||chr(95)||chr(115)||chr(99)||chr(104)||chr(101)||chr(109)||chr(97)
          AND c.relkind IN (chr(114), chr(112), chr(118), chr(109));
        " 2>&1
    done <<< "$DB_LIST"
    '
done
```

出力は `データベース名|テーブル数|ビュー数|マテリアライズドビュー数` です。**17個のデータベースすべてで、CT109 と CT310 の数が同じでした**（テーブル 合計266、ビュー 1、マテリアライズドビュー 0）。

| データベース | テーブル（CT109） | テーブル（CT310） |
|---|---|---|
| agent_db | 18 | 18 |
| agent_memory | 31（ビュー 1） | 31（ビュー 1） |
| aipmo | 23 | 23 |
| easywrider | 29 | 29 |
| movie | 22 | 22 |
| novel | 22 | 22 |
| orchivio | 55 | 55 |
| winfilemgr | 8 | 8 |
| writers | 12 | 12 |

ほかの8個のデータベースも同じです。

### 3.3　インデックス・制約・拡張機能

> **実行先：pve**

```bash
for CT in 109 310; do
    echo
    echo "========================================"
    echo " CT${CT}: INDEX / CONSTRAINT / EXTENSION"
    echo "========================================"

    pct exec "$CT" -- bash -c '
    DB_LIST=$(runuser -u postgres -- psql -X -At -d postgres \
        -c "SELECT datname FROM pg_database WHERE datistemplate = false ORDER BY datname")

    while IFS= read -r DB; do
        [ -n "$DB" ] || continue

        echo
        echo "--- DATABASE: $DB ---"

        echo "[INDEXES]"
        runuser -u postgres -- psql -X -At -F "|" -d "$DB" -c "
        SELECT
            count(*),
            count(*) FILTER (WHERE NOT i.indisvalid),
            count(*) FILTER (WHERE NOT i.indisready)
        FROM pg_index i
        JOIN pg_class ic ON ic.oid = i.indexrelid
        JOIN pg_namespace n ON n.oid = ic.relnamespace
        WHERE left(n.nspname, 3) <> chr(112)||chr(103)||chr(95)
          AND n.nspname <> chr(105)||chr(110)||chr(102)||chr(111)||chr(114)||chr(109)||chr(97)||chr(116)||chr(105)||chr(111)||chr(110)||chr(95)||chr(115)||chr(99)||chr(104)||chr(101)||chr(109)||chr(97);
        "

        echo "[CONSTRAINTS: PRIMARY / FOREIGN / UNIQUE / CHECK / EXCLUSION]"
        runuser -u postgres -- psql -X -At -F "|" -d "$DB" -c "
        SELECT
            count(*) FILTER (WHERE contype = chr(112)),
            count(*) FILTER (WHERE contype = chr(102)),
            count(*) FILTER (WHERE contype = chr(117)),
            count(*) FILTER (WHERE contype = chr(99)),
            count(*) FILTER (WHERE contype = chr(120))
        FROM pg_constraint c
        JOIN pg_namespace n ON n.oid = c.connamespace
        WHERE left(n.nspname, 3) <> chr(112)||chr(103)||chr(95)
          AND n.nspname <> chr(105)||chr(110)||chr(102)||chr(111)||chr(114)||chr(109)||chr(97)||chr(116)||chr(105)||chr(111)||chr(110)||chr(95)||chr(115)||chr(99)||chr(104)||chr(101)||chr(109)||chr(97);
        "

        echo "[EXTENSIONS]"
        runuser -u postgres -- psql -X -At -F "|" -d "$DB" -c "
        SELECT extname, extversion
        FROM pg_extension
        ORDER BY extname;
        "
    done <<< "$DB_LIST"
    '
done
```

インデックスは全部で534個（無効・未準備は0個）、主キー・外部キー・一意制約・CHECK 制約の数、拡張機能の名前とバージョン（`vector 0.8.7` が3つ、`plpgsql 1.0` が17個）が、すべて同じでした。

### 3.4　スキーマの定義

数だけでなく、テーブルの定義・列・データの型・インデックスや制約の定義まで比べます。`pg_dump --schema-only` の出力を SHA256 にします。データの本体は出力しません。

> **実行先：pve**

```bash
for DB in agent_db agent_memory aiagent aipmo cerebrum easywrider movie nfaipmo novel orchivio postgres security_workbench tester vector_db winfilemgr writer writers; do
    echo
    echo "===== DATABASE: $DB ====="

    for CT in 109 310; do
        echo -n "CT${CT}: "

        pct exec "$CT" -- runuser -u postgres -- \
            pg_dump --schema-only --dbname="$DB" 2>/dev/null |
            sed '/^\\restrict /d; /^\\unrestrict /d' |
            sha256sum
    done
done
```

17個のうち16個は、CT109 と CT310 の SHA256 が同じでした。違ったのは `novel` だけです。

### 3.5　`novel` の差

> **実行先：pve**

```bash
echo "===== NOVEL SCHEMA DIFFERENCE CHECK ====="

WORKDIR="$(mktemp -d /var/tmp/novel-schema-diff.XXXXXX)"
echo "WORKDIR=$WORKDIR"

echo
echo "===== EXPORT CT109 ====="
pct exec 109 -- runuser -u postgres -- \
  pg_dump --schema-only --dbname=novel \
  > "$WORKDIR/ct109.raw.sql" \
  2> "$WORKDIR/ct109.stderr"
echo "CT109_PG_DUMP_EXIT=$?"

echo
echo "===== EXPORT CT310 ====="
pct exec 310 -- runuser -u postgres -- \
  pg_dump --schema-only --dbname=novel \
  > "$WORKDIR/ct310.raw.sql" \
  2> "$WORKDIR/ct310.stderr"
echo "CT310_PG_DUMP_EXIT=$?"

echo
echo "===== NORMALIZE DUMP HEADERS ====="
sed '/^\\restrict /d; /^\\unrestrict /d' \
  "$WORKDIR/ct109.raw.sql" > "$WORKDIR/ct109.sql"
sed '/^\\restrict /d; /^\\unrestrict /d' \
  "$WORKDIR/ct310.raw.sql" > "$WORKDIR/ct310.sql"

echo
echo "===== DUMP SIZES ====="
wc -c "$WORKDIR/ct109.sql" "$WORKDIR/ct310.sql"

echo
echo "===== STDERR ====="
cat "$WORKDIR/ct109.stderr"
cat "$WORKDIR/ct310.stderr"

echo
echo "===== SCHEMA DIFF ====="
diff -u "$WORKDIR/ct109.sql" "$WORKDIR/ct310.sql" | head -240
echo "DIFF_EXIT=${PIPESTATUS[0]}"

echo
echo "===== TEMPORARY FILES ====="
echo "$WORKDIR"
```

CT109 にあって CT310 に無い列が2つありました（`ollama_api_key`・`controller_ollama_api_key`、`character varying(500)`）。列の値（API キー）には触れず、どのテーブルの列かを確かめます。

> **実行先：pve**

```bash
for CT in 109 310; do
    echo
    echo "===== CT${CT}: NOVEL TARGET COLUMN DEFINITIONS ====="

    pct exec "$CT" -- runuser -u postgres -- psql -X -d novel -P pager=off -c "
SELECT
    n.nspname AS schema_name,
    c.relname AS table_name,
    a.attname AS column_name,
    format_type(a.atttypid, a.atttypmod) AS data_type,
    a.attnotnull AS not_null,
    (d.adbin IS NOT NULL) AS has_default,
    a.attidentity AS identity_type,
    a.attgenerated AS generated_type
FROM pg_attribute a
JOIN pg_class c ON c.oid = a.attrelid
JOIN pg_namespace n ON n.oid = c.relnamespace
LEFT JOIN pg_attrdef d
    ON d.adrelid = a.attrelid
   AND d.adnum = a.attnum
WHERE a.attnum > 0
  AND NOT a.attisdropped
  AND n.nspname NOT IN ('pg_catalog', 'information_schema')
  AND a.attname IN (
      'translator_pool',
      'ollama_api_key',
      'controller_ollama_api_key'
  )
ORDER BY n.nspname, c.relname, a.attnum;
"
done
```

| 列 | CT109 | CT310 |
|---|---|---|
| `translator_pool` | ある | ある |
| `ollama_api_key` | ある | 無い |
| `controller_ollama_api_key` | ある | 無い |

対象は `novel.public.runtime_config` テーブルです。この2列は、開発中のアプリケーションのスキーマの変更による差です（構築の記録では「開発中のもの」として扱いました）。障害やバックアップの壊れではないので、直す対象にしません。

## おわりに

第44部で、バックアップの仕組みを確かめ、復元したデータベースを本番と比べました。

| 確かめたこと | 結果 |
|---|---|
| バックアップのカタログ | LXC 109 の2世代が登録されている |
| ジョブ・起動の依存関係 | `tmpdir: /var/tmp`、TrueNAS を待つサービスが残っている |
| CTID 310 の隔離 | `link_down=1`・`onboot=0`、`eth0` は `DOWN` |
| PostgreSQL 17.11 | 起動し、17個のデータベースに接続できる |
| テーブル・ビューの数 | 17個すべて同じ |
| インデックス・制約・拡張機能 | すべて同じ。無効なインデックスは0 |
| スキーマの定義 | 16個が同じ。`novel` の差は開発中の変更 |

これで、第2巻で用意したバックアップの仕組みは次のようになりました。

| 時刻 | 処理 | 保存先 |
|---|---|---|
| 毎日 02:00 | PostgreSQL の論理バックアップ（17個の DB とグローバルオブジェクト） | TrueNAS の NFS `postgresql/`（日次7・週次4・月次3） |
| 毎日 03:00 | LXC 109 の Proxmox のバックアップ（一時ディレクトリは `/var/tmp`） | TrueNAS の NFS `dump/`（日次7・週次4・月次3） |
| 毎日 04:00・日曜 04:10・1日 04:20 | TrueNAS の ZFS のスナップショット | `backup` データセット（7日・4週・3か月） |
| 起動のとき | TrueNAS の VM 100 と NFSv3 の応答を待ってからマウント | `/mnt/pve/backup` |

CTID 310 は、ネットワークを切ったまま残しておきます。止めるときは第41部の 5.5 の手順で行います。全部のテーブルのデータが同じかどうかや、アプリケーションからの接続までは確かめていません。

第2巻はここまでです。第3巻（第45部〜）では、AI Defense Manager の LLM まわりの仕上げ（LLM に渡す入力の形、VM 230 の固定 IP、出力の検査、API トークンの認証、ログの改ざんの検知、Wazuh のルールの修復）に進みます。
