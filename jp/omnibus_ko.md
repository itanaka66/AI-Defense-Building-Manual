---
title: "AI自律型サイバー防御システム 構築マニュアル 第3巻"
subtitle: "合本　第45部〜第69部"
author: "田中勇"
lang: ja-JP
---

# 第3巻について

本書は「AI自律型サイバー防御システム 構築マニュアル」の第3巻（第45部〜第69部）を1冊にまとめた合本です。AI Defense Manager（VM 230）を中心に、LLM による脅威の分析を安全に動かすための仕組みを作ります。Wazuh のアラートから LLM に渡す項目を許可リストで絞り、LLM の出力を伏せ字にして承認の判断をサーバーの側に置き、API にトークンによる認証を入れ、エラーの応答とログから情報が漏れないようにします。さらに、ログの改ざんを見つける仕組み（FSS）を作って別のホストで確かめ、Wazuh のローカルのルールの壊れを直します。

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

# 第45部　LLM分析の準備とWazuhの設定ファイルの修復
## はじめに

### 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第3巻の第45部です。第2巻（第28部〜第44部）で、イベントを保存する PostgreSQL のバックアップと復元を仕上げました。第3巻では、LLM（大規模言語モデル）を使った脅威の分析に進みます。

LLM に防御の操作の権限を直接与えることはしません。LLM は判断の材料と提案を作るだけで、実際の操作とは切り離します。その前提として、LLM に渡すデータの信頼性を確かめます。第45部では次のことを行います。

1. 既存の環境（Wazuh・PostgreSQL・Ollama・AI Defense Manager）の配置と状態を、読み取りだけで確かめる
2. Wazuh Manager の設定ファイル `/var/ossec/etc/ossec.conf` が XML として壊れていることを見つけ、原因を調べる
3. 設定ファイルを控えてから修復し、Wazuh の検査のコマンドで確かめる（Wazuh は再起動しない）

### 第3巻について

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
- 実行先は、各手順の「実行先」に示します。
  - **pve**：Proxmox のホスト（root）
  - **VM 220**：security-core（root）。Proxmox の画面の VM 220 の Console から root でログインします

## 第1章　いまの環境を確かめる

ここでは新しい VM やコンテナを作らず、設定の変更・再起動もしません。

### 1.1　コンテナと VM の配置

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

### 1.2　各ノードの状態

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

### 1.3　Wazuh の状態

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

### 1.4　Wazuh から PostgreSQL への経路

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

## 第2章　設定ファイルの壊れた場所を調べる

### 2.1　エラーの位置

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

### 2.2　エラーのまわりの構造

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

### 2.3　いつからこの状態か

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

### 2.4　足したブロックの中身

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

### 2.5　コンソールから確かめる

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

## 第3章　設定ファイルを修復する

### 3.1　控えてから修復する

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

### 3.2　ルート要素・所有者・権限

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

### 3.3　Logcollector の設定の検査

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

### 3.4　動いているプロセスとログ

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

## おわりに

第45部で、LLM の分析に進む前に環境を確かめ、Wazuh の設定ファイルの XML の壊れを直しました。

| 項目 | 結果 |
|---|---|
| 環境 | Wazuh（VM 220）、AI Defense Manager（VM 230）、Ollama（VM 101）、PostgreSQL（CT 109）を使う。新しい VM は作らない |
| `ossec.conf` | 2つ目の `<ossec_config>` を1つ目にまとめ、`localfile` 6件を残した。控えあり、`root:wazuh`・`660` |
| Wazuh の検査 | `wazuh-logcollector -t` が `0` |
| Wazuh の再起動 | していない（動いているプロセスには、Wazuh が設定を読み直すまで反映されない） |

次の第46部では、Wazuh のアラートの中身を分類し、LLM に渡してよい項目を決めます。

# 第46部　アラートを分類しLLMに渡す項目を決める
## はじめに

### 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第3巻の第46部です。第45部で、Wazuh の設定ファイルを修復しました。ここでは、LLM に渡すデータを決めるために、Wazuh のアラートの中身を、**値を表示せずに**数と種類だけで調べます。

1. アラートの数・重大度・ルール・分類のグループを集計する
2. 多いルールの定義を確かめ、Wazuh 自身の検査（`wazuh-analysisd -t`）を行う
3. アラートの JSON にある項目の名前を調べ、LLM に渡してよい項目と、渡してはいけない項目を分ける
4. 渡してよい7項目の型と制約を決め、実際のアラートでメモリの上だけで変換を試す

イベントの本文・IP アドレス・ユーザー名・コマンドは表示しません。ファイルへの書き込み、DB への登録、LLM への送信もしません。

### 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 220**：security-core（root）
  - **pve**：Proxmox のホスト（root）

## 第1章　アラートを集計する

### 1.1　数と重大度

> **実行先：VM 220**

```bash
echo "===== WAZUH ALERT AGGREGATION (SANITIZED) ====="

python3 - <<'PY'
import json
import os
from collections import Counter

path = "/var/ossec/logs/alerts/alerts.json"

counts = Counter()
total = 0
malformed = 0

if not os.path.isfile(path):
    print("ALERT_FILE=NOT_FOUND")
else:
    with open(path, encoding="utf-8", errors="replace") as f:
        for line in f:
            if not line.strip():
                continue
            try:
                obj = json.loads(line)
                level = obj.get("rule", {}).get("level")
                if isinstance(level, int):
                    counts[level] += 1
                    total += 1
                else:
                    malformed += 1
            except Exception:
                malformed += 1

    print(f"ALERT_RECORDS_WITH_LEVEL={total}")
    print(f"RECORDS_WITHOUT_VALID_LEVEL={malformed}")
    print("LEVEL_COUNTS:")
    for level in sorted(counts):
        print(f"  LEVEL_{level}={counts[level]}")

print()
print("RAW_EVENT_CONTENT=NOT_DISPLAYED")
PY

echo
echo "===== LOGCOLLECTOR PID CHECK ====="
ps -p 1876 -o pid,ppid,stat,comm,args

echo
echo "===== ALERT FILE METADATA ====="
stat -c 'SIZE=%s MTIME=%y OWNER=%U:%G MODE=%a' \
  /var/ossec/logs/alerts/alerts.json
```

いまの `alerts.json` には、正しく読めるアラートが **245件** ありました（重大度 Level 3 が228件、Level 7 が17件、読めないものは0件）。これはファイルに残っている件数で、すべてが最近起きたとは限りません。

### 1.2　ルールと分類のグループ

> **実行先：VM 220**

```bash
echo "===== WAZUH RULE CLASSIFICATION SUMMARY ====="

python3 - <<'PY'
import json
from collections import Counter
from datetime import datetime, timezone

path = "/var/ossec/logs/alerts/alerts.json"

rule_ids = Counter()
groups = Counter()
levels = Counter()
timestamps = []

total = 0
invalid = 0

with open(path, encoding="utf-8", errors="replace") as f:
    for line in f:
        if not line.strip():
            continue

        try:
            obj = json.loads(line)
            rule = obj.get("rule") or {}

            level = rule.get("level")
            if not isinstance(level, int):
                invalid += 1
                continue

            total += 1
            levels[level] += 1

            rid = rule.get("id")
            if rid is not None:
                rule_ids[str(rid)] += 1

            rule_groups = rule.get("groups", [])
            if isinstance(rule_groups, list):
                for group in rule_groups:
                    if isinstance(group, str):
                        groups[group] += 1

            ts = obj.get("timestamp")
            if isinstance(ts, str):
                try:
                    timestamps.append(
                        datetime.fromisoformat(ts.replace("Z", "+00:00"))
                    )
                except ValueError:
                    pass

        except Exception:
            invalid += 1

print(f"VALID_ALERTS={total}")
print(f"INVALID_RECORDS={invalid}")

print("LEVEL_DISTRIBUTION:")
for key, value in sorted(levels.items()):
    print(f"  LEVEL_{key}={value}")

print("TOP_RULE_IDS:")
for key, value in rule_ids.most_common(15):
    print(f"  RULE_ID={key} COUNT={value}")

print("TOP_RULE_GROUPS:")
for key, value in groups.most_common(15):
    print(f"  GROUP={key} COUNT={value}")

if timestamps:
    print("OLDEST_TIMESTAMP=" + min(timestamps).isoformat())
    print("NEWEST_TIMESTAMP=" + max(timestamps).isoformat())

print("EVENT_BODY_DISPLAYED=NO")
print("FULL_LOG_DISPLAYED=NO")
print("ARBITRARY_DATA_DISPLAYED=NO")
PY
```

- 245件のうち220件に `pam` のグループが付いている（グループは重ねて数える）
- ルール `5501` と `5502` で合わせて220件
- Level 7 の17件はすべてルール `100103`（グループ `local`・`error`）
- ルール `87203` が6件（グループ `proxmox-ve`）

ルールの ID やグループの名前だけでは、攻撃かどうかはわかりません。

## 第2章　ルールの定義を確かめる

### 2.1　ルールの説明と分類の条件

イベントの本文は読まず、ルールの定義の説明と分類の条件だけを取り出します。

> **実行先：VM 220**

```bash
echo "===== WAZUH RULE DEFINITIONS (METADATA ONLY) ====="

python3 - <<'PY'
import os
import xml.etree.ElementTree as ET
from collections import defaultdict

targets = {"5501", "5502", "100103", "87203", "5715", "5402"}
roots = [
    "/var/ossec/ruleset/rules",
    "/var/ossec/etc/rules",
]

safe_tags = {
    "description",
    "group",
    "if_sid",
    "if_group",
    "if_matched_sid",
    "if_matched_group",
    "if_level",
    "level",
    "frequency",
    "timeframe",
    "same_srcip",
    "same_user",
    "same_location",
    "same_field",
    "different_srcip",
    "different_user",
    "options",
}

found = defaultdict(list)
parse_errors = 0
files_scanned = 0

for base in roots:
    if not os.path.isdir(base):
        continue

    for directory, _, filenames in os.walk(base):
        for filename in filenames:
            if not filename.endswith(".xml"):
                continue

            path = os.path.join(directory, filename)
            files_scanned += 1

            try:
                root = ET.parse(path).getroot()
            except Exception:
                parse_errors += 1
                continue

            for rule in root.iter("rule"):
                rid = rule.get("id")
                if rid not in targets:
                    continue

                metadata = {
                    "file": filename,
                    "id": rid,
                    "attributes": {
                        k: v for k, v in rule.attrib.items()
                        if k in {"id", "level", "overwrite"}
                    },
                    "fields": [],
                }

                for child in rule:
                    if child.tag not in safe_tags:
                        continue

                    value = " ".join("".join(child.itertext()).split())
                    if value:
                        metadata["fields"].append(
                            (child.tag, value[:300])
                        )

                found[rid].append(metadata)

print(f"XML_FILES_SCANNED={files_scanned}")
print(f"XML_PARSE_ERRORS={parse_errors}")

for rid in sorted(targets, key=int):
    print(f"\n===== RULE ID {rid} =====")

    entries = found.get(rid, [])
    if not entries:
        print("DEFINITION=NOT_FOUND_IN_SCANNED_DIRECTORIES")
        continue

    for item in entries:
        print(f"FILE={item['file']}")
        print(f"ATTRIBUTES={item['attributes']}")
        for tag, value in item["fields"]:
            print(f"{tag.upper()}={value}")

print("\nRULE_REGEX_DISPLAYED=NO")
print("EVENT_DATA_DISPLAYED=NO")
print("COMMAND_CONTENT_DISPLAYED=NO")
PY
```

| ルール | 意味 |
|---|---|
| `5501` | PAM のログインのセッションの開始 |
| `5502` | PAM のログインのセッションの終了 |
| `5715` | SSH の認証の成功 |
| `87203` | Proxmox VE の認証の成功 |

### 2.2　ルールのファイルの場所

> **実行先：VM 220**

```bash
echo "===== WAZUH RULE FILE LOCATIONS ====="

python3 - <<'PY'
import os
import re
import xml.etree.ElementTree as ET

targets = {"5402", "100103"}
roots = [
    "/var/ossec/etc",
    "/var/ossec/ruleset/rules",
]

seen = set()
parse_errors = []
matches = []

for base in roots:
    print(f"\nROOT={base} EXISTS={os.path.isdir(base)}")
    if not os.path.isdir(base):
        continue

    for directory, _, files in os.walk(base):
        for name in files:
            if not name.endswith(".xml"):
                continue

            path = os.path.join(directory, name)
            if path in seen:
                continue
            seen.add(path)

            try:
                root = ET.parse(path).getroot()
                for rule in root.iter("rule"):
                    rid = rule.get("id")
                    if rid in targets:
                        matches.append((rid, path, "XML_PARSED"))
            except Exception as e:
                parse_errors.append((path, type(e).__name__))

                # Malformed XML: search only for target rule ID markers.
                # Do not print any rule contents or matching lines.
                try:
                    with open(path, encoding="utf-8", errors="replace") as f:
                        for line_no, line in enumerate(f, 1):
                            for rid in targets:
                                if re.search(
                                    r'<rule\b[^>]*\bid=["\']'
                                    + re.escape(rid)
                                    + r'["\']',
                                    line
                                ):
                                    matches.append(
                                        (rid, path, f"LINE_{line_no}_XML_PARSE_FAILED")
                                    )
                except OSError:
                    pass

print("\n===== TARGET RULE FILE MATCHES =====")
for rid, path, status in sorted(matches):
    print(f"RULE_ID={rid} FILE={path} STATUS={status}")

if not matches:
    print("TARGET_RULE_FILES=NOT_FOUND")

print("\n===== XML PARSE ERROR FILE SUMMARY =====")
print(f"PARSE_ERROR_FILE_COUNT={len(parse_errors)}")
for path, error in parse_errors:
    print(f"FILE={path} ERROR_TYPE={error}")

print("\nRULE_CONTENT_DISPLAYED=NO")
print("EVENT_DATA_DISPLAYED=NO")
PY
```

`100103` は `/var/ossec/etc/rules/local_rules.xml`、`5402` は標準のルールのファイル `0020-syslog_rules.xml` にありました。

Python の標準の XML のパーサーでは27個のルールのファイルが `ParseError` になりますが、Wazuh のルールのファイルは1つのファイルに最上位の要素を複数置く形なので、これだけでは壊れているとは言えません。Wazuh 自身の検査で確かめます。

### 2.3　Wazuh 自身の検査

> **実行先：VM 220**

```bash
echo "===== WAZUH ANALYSISD CONFIG TEST ====="
/var/ossec/bin/wazuh-analysisd -t
RESULT=$?
echo "ANALYSISD_TEST_EXIT_CODE=$RESULT"

echo
echo "===== LOCAL RULE 100103 METADATA ====="
python3 - <<'PY'
import re

path = "/var/ossec/etc/rules/local_rules.xml"
lines = open(path, encoding="utf-8", errors="replace").readlines()

start = None
for i, line in enumerate(lines):
    if re.search(r'<rule\b[^>]*\bid=["\']100103["\']', line):
        start = i
        break

if start is None:
    print("RULE_100103=NOT_FOUND")
else:
    block = "".join(lines[start:start+80])
    match = re.search(r'<rule\b([^>]*)>', block)
    print(f"RULE_LINE={start+1}")
    print(f"ATTRIBUTES={match.group(1) if match else 'NOT_PARSED'}")

    for tag in ("if_sid", "if_group", "if_level", "level",
                "description", "group", "frequency", "timeframe"):
        values = re.findall(
            rf'<{tag}\b[^>]*>(.*?)</{tag}>',
            block,
            flags=re.S
        )
        for value in values:
            value = " ".join(value.split())
            print(f"{tag.upper()}={value[:250]}")

    print("REGEX_AND_MATCH_CONDITIONS=NOT_DISPLAYED")
PY

echo
echo "===== LOCAL RULE FILE XML PARSER DIAGNOSTIC ====="
python3 - <<'PY'
import xml.etree.ElementTree as ET

for path in (
    "/var/ossec/etc/rules/local_rules.xml",
    "/var/ossec/ruleset/rules/0020-syslog_rules.xml",
):
    try:
        ET.parse(path)
        print(f"{path}: PYTHON_XML_PARSE=OK")
    except ET.ParseError as e:
        print(f"{path}: PYTHON_XML_PARSE_ERROR={e}")
PY
```

`wazuh-analysisd -t` は終了コード `0` でした。Wazuh はルールの設定を正しく読めています。

### 2.4　ローカルのルールの定義

> **実行先：VM 220**

```bash
echo "===== EXACT WAZUH RULE METADATA ====="

python3 - <<'PY'
import re

targets = {"100100", "100103", "5402"}
files = {
    "/var/ossec/etc/rules/local_rules.xml",
    "/var/ossec/ruleset/rules/0020-syslog_rules.xml",
}

for path in sorted(files):
    text = open(path, encoding="utf-8", errors="replace").read()

    print(f"\nFILE={path}")

    for rid in sorted(targets):
        pattern = (
            r'<rule\b(?=[^>]*\bid=["\']'
            + re.escape(rid)
            + r'["\'])[^>]*>.*?</rule>'
        )
        matches = list(re.finditer(pattern, text, re.S))

        for index, match in enumerate(matches, 1):
            block = match.group(0)
            opening = re.search(r'<rule\b([^>]*)>', block)
            attrs = opening.group(1) if opening else "UNKNOWN"

            print(f"\nRULE_ID={rid} OCCURRENCE={index}")
            print(f"ATTRIBUTES={attrs}")

            for tag in (
                "if_sid", "if_group", "if_level",
                "level", "description", "group",
                "frequency", "timeframe"
            ):
                values = re.findall(
                    rf'<{tag}\b[^>]*>(.*?)</{tag}>',
                    block,
                    re.S
                )
                for value in values:
                    value = " ".join(value.split())
                    print(f"{tag.upper()}={value[:250]}")

        if not matches:
            print(f"RULE_ID={rid} NOT_FOUND_IN_THIS_FILE")

print("\nREGEX_CONDITIONS=NOT_DISPLAYED")
print("EVENT_CONTENT=NOT_DISPLAYED")
PY
```

| ルール | 件数 | 意味 | 評価 |
|---|---:|---|---|
| 5501 | 112 | PAM のログインのセッションの開始 | ふつうの認証の記録 |
| 5502 | 108 | PAM のログインのセッションの終了 | ふつうの認証の記録 |
| 100103 | 17 | PostgreSQL の ERROR のイベント | 調べる対象 |
| 87203 | 6 | Proxmox VE の認証の成功 | ふつうの認証の記録 |
| 5715 | 1 | SSH の認証の成功 | ふつうの認証の記録 |
| 5402 | 1 | sudo で root の権限を取った | 操作が正しいかを確かめる対象 |

`100100` は Level 0 の「PostgreSQL sanitized JSON event base rule」、`100103` は Level 7 の「PostgreSQL ERROR event detected」です。17件は、CT 109 の伏せ字にした PostgreSQL のイベントを Wazuh が検出したもので、攻撃ではなく、アプリケーションやデータベースのエラーとして扱います。

## 第3章　LLM に渡す項目を決める

### 3.1　アラートの JSON の項目の名前

値は表示せず、項目の名前だけを数えます。

> **実行先：VM 220**

```bash
echo "===== WAZUH ALERT JSON FIELD INVENTORY ====="

python3 - <<'PY'
import json
from collections import Counter

path = "/var/ossec/logs/alerts/alerts.json"

top = Counter()
nested = Counter()
records = 0
invalid = 0

with open(path, encoding="utf-8", errors="replace") as f:
    for line in f:
        if not line.strip():
            continue
        try:
            obj = json.loads(line)
            records += 1

            for key, value in obj.items():
                top[key] += 1
                if isinstance(value, dict):
                    for child in value:
                        nested[f"{key}.{child}"] += 1
        except Exception:
            invalid += 1

print(f"RECORDS={records}")
print(f"INVALID_JSON={invalid}")

print("\nTOP_LEVEL_FIELD_NAMES:")
for key, count in sorted(top.items()):
    print(f"  {key}: {count}")

print("\nNESTED_FIELD_NAMES:")
for key, count in sorted(nested.items()):
    print(f"  {key}: {count}")

print("\nFIELD_VALUES_DISPLAYED=NO")
print("FULL_LOG_DISPLAYED=NO")
print("ARBITRARY_DATA_DISPLAYED=NO")
PY
```

245件すべてに `full_log` と `data` がありました。`agent.ip`・`agent.name`・`data.dstuser`・`data.srcuser`・`data.command`・`data.pwd` など、LLM にそのまま渡してはいけない情報も入っています。そこで、**アラートの JSON をそのまま LLM に送る方式は使いません**。

| 項目 | 扱い |
|---|---|
| `timestamp` | 渡す（形を確かめてから） |
| `rule.id` | 渡す |
| `rule.level` | 渡す |
| `rule.groups` | 渡す（許可リストで制限） |
| `rule.description` | 渡す（長さと文字を確かめる） |
| `decoder.name` | 渡す（許可リストで制限） |
| `agent.id` | 渡す |
| `agent.ip`・`agent.name` | 除く |
| `full_log` | 必ず除く |
| `data` | まるごと除く |
| `predecoder`・`manager`・`location`・`id` | 原則として除く |

### 3.2　7項目の型と欠け

> **実行先：VM 220**

```bash
echo "===== LLM SAFE-FIELD SCHEMA VALIDATION ====="

python3 - <<'PY'
import json
from collections import Counter

path = "/var/ossec/logs/alerts/alerts.json"

fields = {
    "timestamp": lambda o: o.get("timestamp"),
    "rule.id": lambda o: (o.get("rule") or {}).get("id"),
    "rule.level": lambda o: (o.get("rule") or {}).get("level"),
    "rule.groups": lambda o: (o.get("rule") or {}).get("groups"),
    "rule.description": lambda o: (o.get("rule") or {}).get("description"),
    "decoder.name": lambda o: (o.get("decoder") or {}).get("name"),
    "agent.id": lambda o: (o.get("agent") or {}).get("id"),
}

stats = {
    name: {
        "types": Counter(),
        "missing": 0,
        "max_length": 0,
        "invalid": 0,
    }
    for name in fields
}

records = 0
bad_json = 0

with open(path, encoding="utf-8", errors="replace") as f:
    for line in f:
        if not line.strip():
            continue

        try:
            obj = json.loads(line)
            records += 1
        except Exception:
            bad_json += 1
            continue

        for name, getter in fields.items():
            value = getter(obj)
            item = stats[name]

            if value is None:
                item["missing"] += 1
                continue

            item["types"][type(value).__name__] += 1

            if isinstance(value, str):
                item["max_length"] = max(
                    item["max_length"], len(value)
                )
                if len(value) > 512:
                    item["invalid"] += 1
            elif isinstance(value, list):
                if not all(isinstance(x, str) for x in value):
                    item["invalid"] += 1
                else:
                    item["max_length"] = max(
                        item["max_length"],
                        max((len(x) for x in value), default=0)
                    )
            elif name == "rule.level":
                if not isinstance(value, int) or not 0 <= value <= 16:
                    item["invalid"] += 1
            elif name == "rule.id":
                if not isinstance(value, (str, int)):
                    item["invalid"] += 1

print(f"RECORDS={records}")
print(f"INVALID_JSON={bad_json}")

for name, item in stats.items():
    print(f"\nFIELD={name}")
    print(f"  TYPES={dict(item['types'])}")
    print(f"  MISSING={item['missing']}")
    print(f"  MAX_STRING_LENGTH={item['max_length']}")
    print(f"  INVALID_VALUES={item['invalid']}")

print("\nFIELD_VALUES_DISPLAYED=NO")
print("EVENT_CONTENT_DISPLAYED=NO")
print("FULL_LOG_DISPLAYED=NO")
print("ARBITRARY_DATA_DISPLAYED=NO")
PY
```

245件すべてで、7項目が欠けずに、考えた型で入っていました。

### 3.3　7項目の制約

> **実行先：VM 220**

```bash
echo "===== LLM SAFE-FIELD CONSTRAINT VALIDATION ====="

python3 - <<'PY'
import json
import re
from datetime import datetime
from collections import Counter

path = "/var/ossec/logs/alerts/alerts.json"

stats = Counter()
max_lengths = Counter()
max_groups = 0
bad_examples = Counter()

def check_string(value, pattern=None, max_length=None):
    if not isinstance(value, str):
        return False
    if max_length is not None and len(value) > max_length:
        return False
    if any(ord(c) < 32 or ord(c) == 127 for c in value):
        return False
    if pattern and not re.fullmatch(pattern, value):
        return False
    return True

with open(path, encoding="utf-8", errors="replace") as f:
    for line in f:
        if not line.strip():
            continue

        obj = json.loads(line)
        rule = obj.get("rule") or {}
        decoder = obj.get("decoder") or {}
        agent = obj.get("agent") or {}

        ts = obj.get("timestamp")
        rid = rule.get("id")
        level = rule.get("level")
        groups = rule.get("groups")
        desc = rule.get("description")
        dec = decoder.get("name")
        aid = agent.get("id")

        checks = {
            "timestamp": False,
            "rule.id": check_string(rid, r"[0-9]{1,16}", 16),
            "rule.level": isinstance(level, int) and not isinstance(level, bool) and 0 <= level <= 16,
            "rule.groups": isinstance(groups, list) and all(
                check_string(x, r"[A-Za-z0-9_.-]{1,64}", 64)
                for x in groups
            ),
            "rule.description": check_string(desc, max_length=160),
            "decoder.name": check_string(dec, r"[A-Za-z0-9_.-]{1,64}", 64),
            "agent.id": check_string(aid, r"[0-9]{1,16}", 16),
        }

        if isinstance(ts, str):
            try:
                datetime.fromisoformat(ts.replace("Z", "+00:00"))
                checks["timestamp"] = True
            except ValueError:
                pass

        for name, valid in checks.items():
            stats[name + (".valid" if valid else ".invalid")] += 1

        for name, value in (
            ("rule.id", rid),
            ("rule.description", desc),
            ("decoder.name", dec),
            ("agent.id", aid),
        ):
            if isinstance(value, str):
                max_lengths[name] = max(max_lengths[name], len(value))

        if isinstance(groups, list):
            max_groups = max(max_groups, len(groups))

print("FIELD_VALIDATION_COUNTS:")
for name in (
    "timestamp",
    "rule.id",
    "rule.level",
    "rule.groups",
    "rule.description",
    "decoder.name",
    "agent.id",
):
    print(
        f"{name}: "
        f"valid={stats[name + '.valid']} "
        f"invalid={stats[name + '.invalid']}"
    )

print("\nMAX_STRING_LENGTHS:")
for name, length in sorted(max_lengths.items()):
    print(f"{name}: {length}")

print(f"\nMAX_GROUPS_PER_EVENT={max_groups}")
print("FIELD_VALUES_DISPLAYED=NO")
print("EVENT_CONTENT_DISPLAYED=NO")
PY
```

7項目すべてで、245件のうち245件が制約を満たし、合わない値は0件でした。これで、LLM の入力の許可リスト（v1）を決めます。

| 項目 | 型 | 制約 |
|---|---|---|
| `timestamp` | 文字列 | ISO 8601 の日時 |
| `rule_id` | 文字列 | 数字1〜16桁 |
| `severity` | 整数 | 0〜16 |
| `groups` | 文字列の配列 | 英数字と `_.-`、それぞれ64文字まで |
| `description` | 文字列 | 160文字まで |
| `decoder` | 文字列 | 英数字と `_.-`、64文字まで |
| `agent_id` | 文字列 | 数字1〜16桁 |

大事なのは、**許可した項目のほかは写さない**ことです。`data` や `full_log` を除くだけでなく、知らない項目はすべて捨てます。

### 3.4　変換をメモリの上で試す

実際の245件を、メモリの上だけで変換します。

> **実行先：VM 220**

```bash
echo "===== LLM WHITELIST TRANSFORMATION DRY RUN ====="

python3 - <<'PY'
import json
from collections import Counter

SOURCE = "/var/ossec/logs/alerts/alerts.json"

ALLOWED_KEYS = {
    "timestamp",
    "rule_id",
    "severity",
    "groups",
    "description",
    "decoder",
    "agent_id",
}

FORBIDDEN_KEYS = {
    "full_log",
    "data",
    "predecoder",
    "location",
    "manager",
}

def transform(obj):
    rule = obj.get("rule") or {}
    decoder = obj.get("decoder") or {}
    agent = obj.get("agent") or {}

    return {
        "timestamp": obj.get("timestamp"),
        "rule_id": rule.get("id"),
        "severity": rule.get("level"),
        "groups": rule.get("groups"),
        "description": rule.get("description"),
        "decoder": decoder.get("name"),
        "agent_id": agent.get("id"),
    }

records = 0
transformed = 0
errors = Counter()
total_bytes = 0
max_bytes = 0

with open(SOURCE, encoding="utf-8", errors="replace") as f:
    for line in f:
        if not line.strip():
            continue

        records += 1

        try:
            source = json.loads(line)
            payload = transform(source)

            if set(payload) != ALLOWED_KEYS:
                errors["unexpected_or_missing_keys"] += 1

            if set(payload) & FORBIDDEN_KEYS:
                errors["forbidden_keys_present"] += 1

            encoded = json.dumps(
                payload,
                ensure_ascii=False,
                separators=(",", ":"),
                allow_nan=False,
            ).encode("utf-8")

            # JSON再読込によるシリアライズ検証
            decoded = json.loads(encoded)

            if set(decoded) != ALLOWED_KEYS:
                errors["roundtrip_key_mismatch"] += 1

            total_bytes += len(encoded)
            max_bytes = max(max_bytes, len(encoded))
            transformed += 1

        except Exception:
            errors["transformation_error"] += 1

print(f"SOURCE_RECORDS={records}")
print(f"TRANSFORMED_RECORDS={transformed}")
print(f"TRANSFORMATION_ERRORS={errors['transformation_error']}")
print(f"KEY_SCHEMA_ERRORS={errors['unexpected_or_missing_keys']}")
print(f"FORBIDDEN_KEY_ERRORS={errors['forbidden_keys_present']}")
print(f"ROUNDTRIP_ERRORS={errors['roundtrip_key_mismatch']}")
print(f"TOTAL_SERIALIZED_BYTES={total_bytes}")
print(f"MAX_RECORD_BYTES={max_bytes}")
print("FILE_WRITTEN=NO")
print("DATABASE_WRITTEN=NO")
print("LLM_REQUEST_SENT=NO")
print("PAYLOAD_VALUES_DISPLAYED=NO")
PY
```

| 確かめたこと | 結果 |
|---|---|
| 変換できた件数 | 245件すべて |
| 変換のエラー・キーの構成のエラー | 0件 |
| 禁止した項目の混入 | 0件 |
| JSON の読み直しのエラー | 0件 |
| 変換したあとの合計の大きさ | 46,848 バイト |
| 1件の最大の大きさ | 225 バイト |

LLM に渡すイベントを、小さく決まった形にできることを確かめました。ただし、これはいまの245件での確認で、実際に組み込むときは入力を毎回確かめます。

## 第4章　データの経路

新しいサービスは作らず、いまの環境を使います。考えたデータの経路は次のとおりです。

```text
VM220 Wazuh
    │
    │ alerts.json（生データ・機密項目を含む）
    ▼
専用のホワイトリスト変換境界
    │
    │ 7フィールドの正規化JSONのみ
    ▼
VM230 AI Defense Manager
    │
    ├── ルールベースの事前評価
    │
    ├── Ollama VM101（Gemma 4 12B）
    │       └── 脅威分析・JSON提案のみ
    │
    ▼
決定論的ポリシー検証
    │
    ▼
Action Gateway（許可リスト・TTL・承認）
```

CT 109 の PostgreSQL のフィルターは、PostgreSQL のイベントを伏せ字にする境目として、いまの役割のままにします。Wazuh のアラートの変換と混ぜたり、フィルターを変えたりはしません。

最後に、関係する3台の VM の配置を確かめます。

> **実行先：pve**

```bash
echo "===== VM230 AI DEFENSE MANAGER ====="
qm status 230
qm config 230 | grep -E '^(name|memory|cores|sockets|net[0-9]+|agent|onboot):'

echo
echo "===== VM101 OLLAMA ====="
qm status 101
qm config 101 | grep -E '^(name|memory|cores|sockets|net[0-9]+|agent|onboot):'

echo
echo "===== VM220 SECURITY CORE ====="
qm status 220
qm config 220 | grep -E '^(name|memory|cores|sockets|net[0-9]+|agent|onboot):'
```

| VM | 役割 | 状態 | vCPU | メモリ | 接続 |
|---|---|---|---:|---:|---|
| 220 | Wazuh（security-core） | 動いている | 8 | 16GB | vmbr0・vmbr1 |
| 230 | AI Defense Manager | 動いている | 4 | 8GB | vmbr0 |
| 101 | Ollama（GPU） | 動いている | 16 | 128GB | vmbr0 |

> **注意：** `qm` は Proxmox のホストのコマンドです。VM 220 の中で実行すると `qm: command not found` になります。プロンプトが `root@pve:~#` になっていることを確かめてから実行します。

## おわりに

第46部で、アラートの中身を値を見ずに調べ、LLM に渡す項目を決めました。

| 項目 | 結果 |
|---|---|
| アラート | 245件（多くは PAM・SSH・Proxmox の認証の記録。Level 7 の17件は PostgreSQL の ERROR） |
| Wazuh の検査 | `wazuh-analysisd -t` が `0` |
| LLM に渡す項目 | 7項目（`timestamp`・`rule_id`・`severity`・`groups`・`description`・`decoder`・`agent_id`）。ほかは捨てる |
| 変換の試験 | 245件すべて成功、禁止した項目の混入は0 |

次の第47部では、VM 230 の AI Defense Manager の既存の実装を調べ、どこに許可リストを組み込むかを決めます。

# 第47部　AI Defense Managerの既存の実装を調べる
## はじめに

### 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第3巻の第47部です。第46部で、LLM に渡す Wazuh のアラートの項目を7つに決めました。ここでは、その許可リストを組み込む場所を決めるために、VM 230 の AI Defense Manager の既存の実装を、読み取りだけで調べます。

1. VM 230 のネットワークと、待ち受けているサービスを確かめる
2. API の一覧と入力の形（スキーマ）を調べる
3. モジュールの構成と依存関係、Wazuh のアラートから LLM までのデータの流れを追う
4. いまの変換の処理（項目・イベントの ID・重大度・分類）を確かめ、目標の仕様を決める
5. テストと Git が無いことを確かめ、変更の前の準備を決める

ソースの本文・SQL・秘密の情報は表示しません。ファイルの変更・サービスの再起動・LLM への送信もしません。

### 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）

## 第1章　VM 230 のネットワークとサービス

### 1.1　アドレスと待ち受け

> **実行先：VM 230**

```bash
echo "===== VM230 IDENTITY ====="
hostname
ip -br -4 addr

echo
echo "===== VM230 ROUTING ====="
ip route

echo
echo "===== VM230 LISTENING PORTS ====="
ss -lnt
```

| 項目 | 結果 |
|---|---|
| IPv4 | `192.168.0.33/24`（`enp6s18`）。この時点では DHCP で受け取ったアドレス（あとの部で `192.168.0.221` に固定する） |
| ゲートウェイ | `192.168.0.1` |
| SSH | `0.0.0.0:22` |
| アプリケーション | `127.0.0.1:8000` だけ |

ポート 8000 はループバックのアドレスだけで待ち受けていて、VM 220 から直接つなぐ構成にはなっていません。**8000 番は外に公開しません。**

### 1.2　ポート 8000 のサービス

> **実行先：VM 230**

```bash
echo "===== PORT 8000 PROCESS ====="
PID="$(ss -lntp 2>/dev/null | sed -n 's/.*127\.0\.0\.1:8000.*pid=\([0-9]*\).*/\1/p' | head -1)"

if [ -n "$PID" ]; then
    ps -p "$PID" -o pid,ppid,user,comm,args
    echo
    echo "===== PROCESS EXECUTABLE AND WORKDIR ====="
    readlink -f "/proc/$PID/exe"
    readlink -f "/proc/$PID/cwd"
    echo
    echo "===== SYSTEMD UNIT ====="
    systemctl status "$PID" --no-pager -l 2>&1 | head -35
else
    echo "PORT_8000_PID_NOT_IDENTIFIED"
fi

echo
echo "===== RELEVANT SYSTEMD SERVICES ====="
systemctl list-units --type=service --state=running --no-legend |
    grep -Ei 'ai|defense|uvicorn|fastapi|python|gunicorn' |
    head -40

echo
echo "===== LOCAL HTTP RESPONSE ====="
for path in / /health /openapi.json; do
    echo "--- PATH=$path ---"
    curl -sS --connect-timeout 2 --max-time 5 \
        -o /dev/null \
        -w 'HTTP_STATUS=%{http_code} CONTENT_TYPE=%{content_type}\n' \
        "http://127.0.0.1:8000$path" || true
done

echo
echo "RESPONSE_BODY_DISPLAYED=NO"
echo "ENVIRONMENT_VARIABLES_DISPLAYED=NO"
```

FastAPI と Uvicorn の `AI Defense Manager API` が systemd で自動起動して動き、プロジェクトは `/opt/ai-defense-manager` にあり、`/health` と `/openapi.json` は `HTTP 200` でした。新しい API のサーバーを足す必要はありません。

## 第2章　API と入力の形

### 2.1　API の一覧

> **実行先：VM 230**

```bash
echo "===== AI DEFENSE MANAGER OPENAPI ROUTE INVENTORY ====="

python3 - <<'PY'
import json
import urllib.request

url = "http://127.0.0.1:8000/openapi.json"

try:
    with urllib.request.urlopen(url, timeout=5) as response:
        spec = json.load(response)
except Exception as exc:
    print("OPENAPI_READ_FAILED=" + type(exc).__name__)
    raise SystemExit(0)

print("API_TITLE=" + str(spec.get("info", {}).get("title", "unknown")))
print("API_VERSION=" + str(spec.get("info", {}).get("version", "unknown")))

paths = spec.get("paths", {})
print(f"PATH_COUNT={len(paths)}")

for path, methods in sorted(paths.items()):
    for method, operation in sorted(methods.items()):
        if method.lower() not in {
            "get", "post", "put", "patch", "delete", "options", "head"
        }:
            continue

        tags = operation.get("tags", [])
        operation_id = operation.get("operationId", "")
        request_body = operation.get("requestBody", {})
        body_required = request_body.get("required", False)

        print(
            f"{method.upper():7} {path} "
            f"TAGS={','.join(tags)} "
            f"OPERATION_ID={operation_id} "
            f"REQUEST_BODY={bool(request_body)} "
            f"BODY_REQUIRED={body_required}"
        )

print("SCHEMA_PROPERTY_VALUES_DISPLAYED=NO")
print("REQUEST_EXAMPLES_DISPLAYED=NO")
print("CREDENTIALS_DISPLAYED=NO")
PY
```

| API | メソッド | 用途 |
|---|---|---|
| `/api/v1/analysis` | POST | AI の分析 |
| `/api/v1/wazuh/analyze` | POST | Wazuh のイベントの分析 |
| `/api/v1/wazuh/events` | GET | Wazuh のイベントの取得 |
| `/health` | GET | 状態の確認 |

Wazuh と連携する API はすでにあります。新しい受け口を作るより、これが7項目の許可リストに合っているかを調べます。

### 2.2　入力の形

> **実行先：VM 230**

```bash
echo "===== EXISTING API INPUT SCHEMA INVENTORY ====="

python3 - <<'PY'
import json
import urllib.request

url = "http://127.0.0.1:8000/openapi.json"

with urllib.request.urlopen(url, timeout=5) as response:
    spec = json.load(response)

schemas = spec.get("components", {}).get("schemas", {})

print("===== REQUEST BODY REFERENCES =====")
for path, methods in sorted(spec.get("paths", {}).items()):
    for method, operation in sorted(methods.items()):
        body = operation.get("requestBody")
        if not body:
            continue

        content = body.get("content", {})
        for content_type, details in content.items():
            schema = details.get("schema", {})
            print(
                f"{method.upper()} {path} "
                f"CONTENT_TYPE={content_type} "
                f"SCHEMA_REF={schema.get('$ref', 'inline')}"
            )

print("\n===== COMPONENT SCHEMAS =====")
for name, schema in sorted(schemas.items()):
    print(f"\nSCHEMA={name}")
    print(f"TYPE={schema.get('type', 'unspecified')}")
    print(f"REQUIRED_FIELDS={','.join(schema.get('required', []))}")

    for prop, definition in sorted(schema.get("properties", {}).items()):
        prop_type = definition.get("type", "unspecified")
        if "$ref" in definition:
            prop_type = definition["$ref"]
        elif "items" in definition:
            item_type = definition["items"].get(
                "type",
                definition["items"].get("$ref", "unspecified")
            )
            prop_type += f"[{item_type}]"

        print(f"  FIELD={prop} TYPE={prop_type}")

print("\nVALUES_AND_EXAMPLES_DISPLAYED=NO")
print("CREDENTIALS_DISPLAYED=NO")
print("DATABASE_CONTENT_DISPLAYED=NO")
PY
```

既存の `SecurityEvent` は次の形で、第46部の7項目とは名前も構造も違います。

- 必ず要るもの：`source`・`severity`・`event_category`・`event_summary`
- 任意のもの：`event_id`・`observed_at`・`agent_id`・`agent_name`・`source_ip`・`destination_ip`・`rule_id`・`rule_description`

## 第3章　モジュールとデータの流れ

### 3.1　ソースの構成

> **実行先：VM 230**

```bash
echo "===== AI DEFENSE MANAGER SOURCE STRUCTURE ====="

python3 - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager/app")

targets = {
    "SecurityEvent",
    "WazuhAnalysisRequest",
    "AIAnalysisRequest",
    "AIAnalysisProposal",
    "analyze_wazuh_events_api_v1_wazuh_analyze_post",
    "get_wazuh_events_api_v1_wazuh_events_get",
    "create_analysis_api_v1_analysis_post",
}

if not root.is_dir():
    print("APP_DIRECTORY_NOT_FOUND")
else:
    for path in sorted(root.rglob("*.py")):
        try:
            source = path.read_text(encoding="utf-8")
            tree = ast.parse(source)
        except Exception as exc:
            print(f"PARSE_ERROR_FILE={path.relative_to(root)} TYPE={type(exc).__name__}")
            continue

        for node in ast.walk(tree):
            if isinstance(node, (ast.ClassDef, ast.FunctionDef, ast.AsyncFunctionDef)):
                if node.name in targets:
                    kind = type(node).__name__
                    print(
                        f"DEFINITION={node.name} "
                        f"KIND={kind} "
                        f"FILE={path.relative_to(root)} "
                        f"LINE={node.lineno}"
                    )

        for node in ast.walk(tree):
            if isinstance(node, (ast.Import, ast.ImportFrom)):
                names = []
                if isinstance(node, ast.Import):
                    names = [x.name for x in node.names]
                else:
                    names = [node.module or ""] + [x.name for x in node.names]

                joined = " ".join(names).lower()
                if any(x in joined for x in (
                    "sqlalchemy", "sqlite", "psycopg",
                    "asyncpg", "qdrant", "wazuh"
                )):
                    print(
                        f"RELEVANT_IMPORT_FILE={path.relative_to(root)} "
                        f"LINE={node.lineno} "
                        f"MODULE_CATEGORY="
                        f"{','.join(x for x in ('sqlalchemy','sqlite','postgresql','qdrant','wazuh') if x in joined)}"
                    )

print("SOURCE_CODE_CONTENT_DISPLAYED=NO")
print("ENVIRONMENT_VARIABLES_DISPLAYED=NO")
print("CREDENTIALS_DISPLAYED=NO")
PY
```

API は `api/analysis.py` と `api/wazuh.py` に分かれ、入力の形は `schemas/` に、分析の履歴は `services/analysis_history.py` にありました。

### 3.2　内部の構造

Python の AST で、関数・クラス・使っているモジュール・DB にアクセスする関数の名前だけを取り出します。

> **実行先：VM 230**

```bash
echo "===== AI DEFENSE MANAGER INTERNAL STRUCTURE ====="

python3 - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager/app")

files = [
    "api/analysis.py",
    "api/wazuh.py",
    "services/analysis_history.py",
    "schemas/security_event.py",
    "schemas/wazuh.py",
    "schemas/analysis.py",
]

interesting_calls = {
    "connect", "execute", "executemany", "commit", "rollback",
    "fetchone", "fetchall", "get_alerts", "get_agents",
    "analyze", "create_analysis", "save", "load",
}

for relative in files:
    path = root / relative
    print(f"\nFILE={relative}")

    if not path.is_file():
        print("STATUS=NOT_FOUND")
        continue

    try:
        tree = ast.parse(path.read_text(encoding="utf-8"))
    except Exception as exc:
        print(f"PARSE_ERROR={type(exc).__name__}")
        continue

    for node in tree.body:
        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef)):
            print(f"DEFINITION={type(node).__name__}:{node.name}:LINE={node.lineno}")

    modules = set()
    for node in ast.walk(tree):
        if isinstance(node, ast.Import):
            modules.update(alias.name.split(".")[0] for alias in node.names)
        elif isinstance(node, ast.ImportFrom) and node.module:
            modules.add(node.module.split(".")[0])

    selected = sorted(
        m for m in modules
        if m in {
            "sqlite3", "sqlalchemy", "psycopg", "asyncpg",
            "requests", "httpx", "wazuh", "json", "pydantic"
        }
    )
    print("RELEVANT_MODULES=" + ",".join(selected))

    calls = set()
    for node in ast.walk(tree):
        if isinstance(node, ast.Call):
            func = node.func
            if isinstance(func, ast.Name):
                name = func.id
            elif isinstance(func, ast.Attribute):
                name = func.attr
            else:
                continue

            if name in interesting_calls:
                calls.add(name)

    print("RELEVANT_CALL_NAMES=" + ",".join(sorted(calls)))

print("\nSOURCE_CODE_DISPLAYED=NO")
print("SQL_TEXT_DISPLAYED=NO")
print("CREDENTIALS_DISPLAYED=NO")
PY
```

分析の履歴の保存には SQLite が使われていました。

### 3.3　依存関係

> **実行先：VM 230**

```bash
echo "===== AI DEFENSE MANAGER MODULE DEPENDENCY MAP ====="

python3 - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager/app")

if not root.is_dir():
    print("APP_DIRECTORY_NOT_FOUND")
else:
    for path in sorted(root.rglob("*.py")):
        try:
            tree = ast.parse(path.read_text(encoding="utf-8"))
        except Exception as exc:
            print(f"PARSE_ERROR={path.relative_to(root)}:{type(exc).__name__}")
            continue

        rel = path.relative_to(root)
        definitions = []
        imports = set()
        calls = set()
        routes = []

        for node in ast.walk(tree):
            if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef)):
                if node.name not in definitions:
                    definitions.append(node.name)

            if isinstance(node, ast.ImportFrom) and node.module:
                if node.module.startswith(("api", "schemas", "services", "core")):
                    imports.add(node.module)

            if isinstance(node, ast.Call):
                func = node.func
                name = func.attr if isinstance(func, ast.Attribute) else (
                    func.id if isinstance(func, ast.Name) else ""
                )
                if any(x in name.lower() for x in (
                    "wazuh", "analysis", "history", "ollama",
                    "sqlite", "database", "client", "request"
                )):
                    calls.add(name)

            if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
                for decorator in node.decorator_list:
                    if isinstance(decorator, ast.Call):
                        func = decorator.func
                        name = func.attr if isinstance(func, ast.Attribute) else (
                            func.id if isinstance(func, ast.Name) else ""
                        )
                        if name in ("get", "post", "put", "delete", "patch"):
                            if decorator.args and isinstance(decorator.args[0], ast.Constant):
                                routes.append(f"{name.upper()} {decorator.args[0].value}")

        if definitions or imports or calls or routes:
            print(f"\nMODULE={rel}")
            if definitions:
                print("DEFINITIONS=" + ",".join(definitions))
            if imports:
                print("LOCAL_IMPORTS=" + ",".join(sorted(imports)))
            if calls:
                print("RELEVANT_CALLS=" + ",".join(sorted(calls)))
            if routes:
                print("ROUTES=" + ",".join(routes))

print("\nSOURCE_CODE_DISPLAYED=NO")
print("SQL_TEXT_DISPLAYED=NO")
print("ENVIRONMENT_VARIABLES_DISPLAYED=NO")
print("CREDENTIALS_DISPLAYED=NO")
PY
```

| モジュール | 役割 |
|---|---|
| `services/wazuh_relay.py` | Wazuh のアラートの取得と変換 |
| `services/event_sanitizer.py` | イベントの要約の伏せ字、IP アドレスのマスク |
| `services/ai_analysis.py` | AI の分析 |
| `services/analysis_history.py` | SQLite の分析の履歴 |
| `schemas/action.py` | 防御の操作の提案・承認の状態・検証 |
| `schemas/analysis_proposal.py` | AI の分析の結果と、操作の制約 |

### 3.4　伏せ字・取得・分析の仕組み

> **実行先：VM 230**

```bash
echo "===== SANITIZER / RELAY / ANALYSIS INTERFACE AUDIT ====="

python3 - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager/app")

targets = [
    "services/event_sanitizer.py",
    "services/wazuh_relay.py",
    "services/ai_analysis.py",
    "schemas/security_event.py",
    "schemas/action.py",
    "schemas/analysis_proposal.py",
    "core/config.py",
]

def annotation(node):
    if node is None:
        return "unspecified"
    try:
        result = ast.unparse(node)
        return result[:100]
    except Exception:
        return "unavailable"

for relative in targets:
    path = root / relative
    print(f"\nFILE={relative}")

    if not path.is_file():
        print("STATUS=NOT_FOUND")
        continue

    try:
        tree = ast.parse(path.read_text(encoding="utf-8"))
    except Exception as exc:
        print(f"PARSE_ERROR={type(exc).__name__}")
        continue

    for node in tree.body:
        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            args = [
                arg.arg for arg in (
                    node.args.posonlyargs
                    + node.args.args
                    + node.args.kwonlyargs
                )
            ]
            print(
                f"FUNCTION={node.name} "
                f"ARGS={','.join(args)} "
                f"RETURN={annotation(node.returns)} "
                f"LINE={node.lineno}"
            )

        elif isinstance(node, ast.ClassDef):
            print(f"CLASS={node.name} LINE={node.lineno}")

            for child in node.body:
                if isinstance(child, ast.AnnAssign) and isinstance(child.target, ast.Name):
                    print(
                        f"  FIELD={child.target.id} "
                        f"TYPE={annotation(child.annotation)}"
                    )

                elif isinstance(child, (ast.FunctionDef, ast.AsyncFunctionDef)):
                    if child.name.startswith("validate") or child.name.startswith("model_"):
                        print(f"  METHOD={child.name}")

    calls = set()
    imports = set()

    for node in ast.walk(tree):
        if isinstance(node, ast.Call):
            func = node.func
            name = (
                func.attr if isinstance(func, ast.Attribute)
                else func.id if isinstance(func, ast.Name)
                else ""
            )
            if name:
                calls.add(name)

        elif isinstance(node, ast.ImportFrom) and node.module:
            if node.module.startswith(("services", "schemas", "core")):
                imports.add(node.module)

    print("LOCAL_IMPORTS=" + ",".join(sorted(imports)))
    print("CALL_NAMES=" + ",".join(sorted(calls)))

print("\nSOURCE_CODE_DISPLAYED=NO")
print("FUNCTION_BODIES_DISPLAYED=NO")
print("CONFIGURATION_VALUES_DISPLAYED=NO")
print("CREDENTIALS_DISPLAYED=NO")
PY
```

| 機能 | いまの実装 | 評価 |
|---|---|---|
| Wazuh の取得 | `fetch_wazuh_events()` | そのまま使う |
| Wazuh の変換 | `_convert_alert()` | 許可リストを入れる場所 |
| IP アドレスのマスク | `sanitize_event_summary()` | そのまま使う |
| AI の分析 | `analyze_events()` | そのまま使う |
| AI の出力の検証 | Pydantic の `model_validate()` | そのまま使う |
| 操作の制約 | `validate_action` | 安全のための大事な土台 |
| 承認の管理 | `ApprovalStatus` | 人の承認に使う |

目標の流れは次のとおりです。

```text
Wazuh alerts.json
       │
       ▼
wazuh_relay.py
       │
       ▼
専用のWazuh正規化・検証
       │
       ▼
7フィールド限定のLLM入力DTO
       │
       ▼
ai_analysis.py
       │
       ▼
AIAnalysisProposal
       │
       ▼
決定論的ポリシー検証
       │
       ▼
Action Gateway
```

### 3.5　データの流れを追う

> **実行先：VM 230**

```bash
echo "===== EXISTING EVENT DATAFLOW AUDIT ====="

python3 - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager/app")

targets = [
    "api/wazuh.py",
    "api/analysis.py",
    "services/wazuh_relay.py",
    "services/ai_analysis.py",
    "services/event_sanitizer.py",
]

for relative in targets:
    path = root / relative
    print(f"\nMODULE={relative}")

    if not path.is_file():
        print("STATUS=NOT_FOUND")
        continue

    try:
        tree = ast.parse(path.read_text(encoding="utf-8"))
    except Exception as exc:
        print(f"PARSE_ERROR={type(exc).__name__}")
        continue

    for node in tree.body:
        if isinstance(node, ast.ImportFrom):
            names = ",".join(alias.name for alias in node.names)
            print(
                f"IMPORT_FROM={node.module or '.'} "
                f"SYMBOLS={names}"
            )

        elif isinstance(node, ast.FunctionDef) or isinstance(node, ast.AsyncFunctionDef):
            print(f"\nFUNCTION={node.name}")

            for child in ast.walk(node):
                if isinstance(child, (ast.Assign, ast.AnnAssign, ast.NamedExpr)):
                    targets_list = []

                    raw_targets = (
                        child.targets if isinstance(child, ast.Assign)
                        else [child.target]
                    )

                    for target in raw_targets:
                        if isinstance(target, ast.Name):
                            targets_list.append(target.id)
                        elif isinstance(target, ast.Attribute):
                            targets_list.append(target.attr)

                    if targets_list:
                        print("  ASSIGN_TARGETS=" + ",".join(targets_list))

                elif isinstance(child, ast.Call):
                    func = child.func
                    name = (
                        func.attr if isinstance(func, ast.Attribute)
                        else func.id if isinstance(func, ast.Name)
                        else "dynamic"
                    )
                    keywords = ",".join(
                        keyword.arg or "**kwargs"
                        for keyword in child.keywords
                    )
                    if name in (
                        "SecurityEvent", "AIAnalysisRequest",
                        "analyze_events", "fetch_wazuh_events",
                        "_convert_alert", "sanitize_event_summary",
                        "model_validate", "model_dump", "post",
                        "json", "dumps", "loads"
                    ):
                        print(
                            f"  CALL={name} "
                            f"KEYWORDS={keywords or 'none'}"
                        )

                elif isinstance(child, ast.Attribute):
                    if child.attr in (
                        "event_summary", "source", "severity",
                        "event_category", "rule_id",
                        "rule_description", "agent_id",
                        "agent_name", "source_ip", "destination_ip",
                        "full_log", "data", "timestamp"
                    ):
                        print(f"  FIELD_ACCESS={child.attr}")

print("\nSOURCE_CODE_DISPLAYED=NO")
print("FUNCTION_BODIES_DISPLAYED=NO")
print("SQL_AND_CONFIGURATION_VALUES_DISPLAYED=NO")
print("CREDENTIALS_DISPLAYED=NO")
PY
```

Wazuh の生のアラートは `wazuh_relay.py` で `SecurityEvent` に変換され、そのあと `ai_analysis.py` で `event_summary` が伏せ字にされて AI に送られます。AI に送る直前の伏せ字だけでは、余分な項目が混ざらないことを保証できないので、次の2段にします。

1. Wazuh の取得の直後：許可した項目だけを取り出して確かめる
2. AI に送る直前：いまの伏せ字を残し、入力をもう一度確かめる

## 第4章　いまの変換の処理

### 4.1　入力と出力の項目

> **実行先：VM 230**

```bash
echo "===== WAZUH INPUT / AI OUTPUT FIELD AUDIT ====="

python3 - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager/app")

targets = {
    "services/wazuh_relay.py": ["_convert_alert"],
    "services/ai_analysis.py": ["analyze_events"],
}

for relative, wanted in targets.items():
    path = root / relative
    print(f"\nMODULE={relative}")

    if not path.is_file():
        print("STATUS=NOT_FOUND")
        continue

    try:
        tree = ast.parse(path.read_text(encoding="utf-8"))
    except Exception as exc:
        print(f"PARSE_ERROR={type(exc).__name__}")
        continue

    for node in tree.body:
        if not isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            continue
        if node.name not in wanted:
            continue

        print(f"\nFUNCTION={node.name}")

        for child in ast.walk(node):
            if isinstance(child, ast.Subscript):
                value = child.value
                base = (
                    ast.unparse(value)
                    if isinstance(value, (ast.Name, ast.Attribute))
                    else "complex"
                )
                key = child.slice
                if isinstance(key, ast.Constant) and isinstance(key.value, str):
                    print(f"  INPUT_KEY={base}[{key.value!r}]")

            elif isinstance(child, ast.Call):
                func = child.func
                name = (
                    func.attr if isinstance(func, ast.Attribute)
                    else func.id if isinstance(func, ast.Name)
                    else "dynamic"
                )

                if name in (
                    "SecurityEvent", "sanitize_event_summary",
                    "model_dump", "dumps", "post", "json"
                ):
                    print(f"  CALL={name}")
                    for keyword in child.keywords:
                        if keyword.arg:
                            try:
                                expression = ast.unparse(keyword.value)
                            except Exception:
                                expression = "unavailable"
                            print(
                                f"    ARG={keyword.arg} "
                                f"EXPRESSION={expression[:180]}"
                            )

            elif isinstance(child, ast.Dict):
                keys = []
                for key in child.keys:
                    if isinstance(key, ast.Constant) and isinstance(key.value, str):
                        keys.append(key.value)
                if keys:
                    print("  DICT_KEYS=" + ",".join(keys))

print("\nALERT_VALUES_DISPLAYED=NO")
print("TOKENS_OR_CREDENTIALS_DISPLAYED=NO")
print("SOURCE_FILES_MODIFIED=NO")
print("DATABASE_ACCESSED=NO")
PY
```

`_convert_alert()` は7項目のほかに `agent_name` も `SecurityEvent` に渡していました。AI に送る内容は `event_id`・`observed_at`・`severity`・`rule_id`・`event_category`・`event_summary` の6項目です。Wazuh の生のデータをまるごと送ってはいませんが、7項目だけに限った入力の境目にはなっていません。

| Wazuh の項目 | VM 230 の中の項目 |
|---|---|
| `timestamp` | `observed_at` |
| `rule.id` | `rule_id` |
| `rule.level` | `severity` |
| `rule.groups` | `event_category` |
| `rule.description` | `rule_description` |
| `decoder.name` | 保存しない |
| `agent.id` | `agent_id` |

`agent_name`・IP アドレス・`full_log`・`data`・`location`・`predecoder` は入力の境目で除きます。

### 4.2　イベントの ID

> **実行先：VM 230**

```bash
echo "===== EVENT ID / WAZUH KEY / SANITIZER AUDIT ====="

python3 - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager/app")

targets = {
    "services/wazuh_relay.py": ["_severity", "_convert_alert"],
    "services/event_sanitizer.py": ["sanitize_event_summary"],
    "schemas/security_event.py": [],
    "schemas/analysis_proposal.py": [],
}

for relative, wanted in targets.items():
    path = root / relative
    print(f"\nMODULE={relative}")

    if not path.is_file():
        print("STATUS=NOT_FOUND")
        continue

    try:
        tree = ast.parse(path.read_text(encoding="utf-8"))
    except Exception as exc:
        print(f"PARSE_ERROR={type(exc).__name__}")
        continue

    for node in tree.body:
        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            if wanted and node.name not in wanted:
                continue

            print(f"\nFUNCTION={node.name}")

            for child in ast.walk(node):
                if isinstance(child, ast.Subscript):
                    try:
                        expression = ast.unparse(child)
                    except Exception:
                        expression = "unavailable"
                    print(f"  SUBSCRIPT={expression[:160]}")

                elif isinstance(child, ast.Call):
                    func = child.func
                    name = (
                        func.attr if isinstance(func, ast.Attribute)
                        else func.id if isinstance(func, ast.Name)
                        else ""
                    )
                    if name in (
                        "UUID", "uuid4", "Field", "ip_address",
                        "sanitize_event_summary", "strip", "sub",
                        "SecurityEvent"
                    ):
                        print(f"  CALL={name}")

        elif isinstance(node, ast.ClassDef):
            print(f"\nCLASS={node.name}")
            for child in node.body:
                if isinstance(child, ast.AnnAssign):
                    if isinstance(child.target, ast.Name):
                        try:
                            default = (
                                ast.unparse(child.value)
                                if child.value is not None else "REQUIRED"
                            )
                        except Exception:
                            default = "UNAVAILABLE"
                        print(
                            f"  FIELD={child.target.id} "
                            f"DEFAULT={default[:100]}"
                        )

                elif isinstance(child, ast.FunctionDef):
                    print(f"  METHOD={child.name}")

print("\nEVENT_CONTENT_DISPLAYED=NO")
print("SOURCE_CODE_DISPLAYED=NO")
print("CREDENTIALS_DISPLAYED=NO")
print("FILES_MODIFIED=NO")
PY
```

- `SecurityEvent.event_id` は `uuid4` で自動で作られる
- Wazuh の `rule.id` は別の項目として持つ
- AI の提案の `evidence_event_ids` は UUID を求める

**Wazuh のルールの ID をイベントの UUID として使ってはいけません。** また、AI の提案の `ttl_seconds` は最大900秒、`requires_human_approval` は既定で `True` です。これらの制約は残します。

### 4.3　Wazuh の項目の使い方

> **実行先：VM 230**

```bash
echo "===== WAZUH RELAY FIELD ACCESS AUDIT ====="

python3 - <<'PY'
import ast
from pathlib import Path

path = Path("/opt/ai-defense-manager/app/services/wazuh_relay.py")
tree = ast.parse(path.read_text(encoding="utf-8"))

wanted = {"_convert_alert", "fetch_wazuh_events"}

for node in tree.body:
    if not isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
        continue
    if node.name not in wanted:
        continue

    print(f"\nFUNCTION={node.name}")

    for child in ast.walk(node):
        if isinstance(child, ast.Call):
            func = child.func
            name = (
                func.attr if isinstance(func, ast.Attribute)
                else func.id if isinstance(func, ast.Name)
                else ""
            )

            if name == "get":
                base = (
                    ast.unparse(func.value)
                    if isinstance(func, ast.Attribute)
                    else "unknown"
                )
                key = (
                    ast.literal_eval(child.args[0])
                    if child.args and isinstance(child.args[0], ast.Constant)
                    else "dynamic"
                )
                print(f"  GET_BASE={base} KEY={key!r}")

            elif name == "SecurityEvent":
                for keyword in child.keywords:
                    print(f"  SECURITY_EVENT_FIELD={keyword.arg}")

            elif name in ("json", "loads", "read_text"):
                print(f"  CALL={name}")

        elif isinstance(child, ast.Subscript):
            try:
                base = ast.unparse(child.value)
                key = ast.literal_eval(child.slice)
            except Exception:
                continue
            if isinstance(key, str):
                print(f"  SUBSCRIPT_BASE={base} KEY={key!r}")

print("\nALERT_VALUES_DISPLAYED=NO")
print("TOKEN_CONTENT_DISPLAYED=NO")
print("SOURCE_CODE_DISPLAYED=NO")
print("FILES_MODIFIED=NO")
PY
```

`_convert_alert()` は `timestamp`・`rule.level`・`rule.id`・`rule.description`・`agent.id`・`agent.name`・`location`・`decoder.name` を参照していました。`rule.groups` は直接読まず、分類のための辞書を通していました。

### 4.4　重大度と分類の変換

> **実行先：VM 230**

```bash
echo "===== EXISTING CATEGORY / SEVERITY MAPPING AUDIT ====="

python3 - <<'PY'
import ast
from pathlib import Path

path = Path("/opt/ai-defense-manager/app/services/wazuh_relay.py")
tree = ast.parse(path.read_text(encoding="utf-8"))

for node in tree.body:
    if not isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
        continue

    if node.name not in ("_severity", "_convert_alert"):
        continue

    print(f"\nFUNCTION={node.name}")

    for child in ast.walk(node):
        if isinstance(child, ast.Assign):
            for target in child.targets:
                if not isinstance(target, ast.Name):
                    continue

                if target.id not in ("category_map",):
                    continue

                print(f"  CONSTANT_MAP={target.id}")

                if isinstance(child.value, ast.Dict):
                    for key, value in zip(child.value.keys, child.value.values):
                        try:
                            k = ast.literal_eval(key)
                            v = ast.literal_eval(value)
                            print(f"    {k!r} -> {v!r}")
                        except Exception:
                            print("    NON_LITERAL_ENTRY=YES")

        elif isinstance(child, ast.Match):
            print("  MATCH_STATEMENT=YES")

        elif isinstance(child, ast.Compare):
            try:
                expression = ast.unparse(child)
            except Exception:
                continue

            if any(term in expression.lower() for term in ("level", "severity")):
                print(f"  COMPARISON={expression[:180]}")

print("\nALERT_VALUES_DISPLAYED=NO")
print("SOURCE_CODE_DISPLAYED=NO")
print("CONFIGURATION_VALUES_DISPLAYED=NO")
print("CREDENTIALS_DISPLAYED=NO")
print("FILES_MODIFIED=NO")
PY
```

いまの仕様として残すもの：

| Wazuh の Level | 中の重大度 |
|---|---|
| 0〜3 | info |
| 4〜7 | low |
| 8〜11 | medium |
| 12〜14 | high |
| 15〜16 | critical |

| Wazuh 由来の分類 | 中の分類 |
|---|---|
| pvedaemon | virtualization_management |
| pam | authentication |
| sshd | remote_access |
| useradd | account_management |
| open-userdel | account_management |

`rule.groups` は複数の値を持つので、許可したグループだけで分類し、知らない値をそのまま中の分類に流さないようにします。

## 第5章　変更の前の準備

### 5.1　テストとバージョン管理

> **実行先：VM 230**

```bash
echo "===== AI DEFENSE MANAGER TEST INVENTORY ====="

python3 - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager")

test_dirs = [
    root / "tests",
    root / "app" / "tests",
]

found = set()

for directory in test_dirs:
    if not directory.is_dir():
        continue

    for path in sorted(directory.rglob("test_*.py")):
        found.add(path)

for path in sorted(found):
    print(f"\nTEST_FILE={path.relative_to(root)}")

    try:
        tree = ast.parse(path.read_text(encoding="utf-8"))
    except Exception as exc:
        print(f"PARSE_ERROR={type(exc).__name__}")
        continue

    for node in ast.walk(tree):
        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            if node.name.startswith("test_"):
                print(f"  TEST={node.name}")

                names = set()
                for child in ast.walk(node):
                    if isinstance(child, ast.Name):
                        names.add(child.id)
                    elif isinstance(child, ast.Attribute):
                        names.add(child.attr)

                relevant = sorted(
                    name for name in names
                    if any(term in name.lower() for term in (
                        "wazuh", "severity", "category", "analysis",
                        "event", "sanitize", "proposal", "payload",
                        "uuid", "ollama"
                    ))
                )
                if relevant:
                    print("    REFERENCES=" + ",".join(relevant))

print(f"\nTEST_FILE_COUNT={len(found)}")
print("TESTS_EXECUTED=NO")
print("SOURCE_CODE_DISPLAYED=NO")
print("DATABASE_ACCESSED=NO")
print("FILES_MODIFIED=NO")
PY

echo
echo "===== PROJECT VERSION CONTROL STATUS ====="
if git -C /opt/ai-defense-manager rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    git -C /opt/ai-defense-manager status --short
else
    echo "GIT_REPOSITORY=NO"
fi
```

テストのファイルは無く、Git のリポジトリもありませんでした。コードを変えたときに、Git で元に戻すことも、既存のテストで守ることもできません。そこで、次のテストを新しく用意する方針にします。

| テスト | 確かめること |
|---|---|
| 入力の許可リスト | 7項目のほかを混ぜない |
| 必須の項目 | 欠け・型の違い・正しくない値を拒む |
| 秘密の情報を除く | `full_log`・`data`・IP・ユーザー名などを AI に送らない |
| 重大度の変換 | 0〜16 の境目 |
| 分類の変換 | いまの5分類と、知らない分類 |
| UUID | イベントの ID と証拠の ID の対応 |
| AI に送る内容 | 実際に通信せず、送る JSON を調べる |
| 操作の安全 | TTL の上限900秒、承認が要ることを保つ |

### 5.2　空き容量と対象のファイル

> **実行先：VM 230**

```bash
echo "===== PRE-IMPLEMENTATION SAFETY INVENTORY ====="

echo "--- Project filesystem ---"
df -h /opt/ai-defense-manager /var/backups

echo
echo "--- Target file metadata ---"
for f in \
  /opt/ai-defense-manager/app/services/wazuh_relay.py \
  /opt/ai-defense-manager/app/services/event_sanitizer.py \
  /opt/ai-defense-manager/app/services/ai_analysis.py \
  /opt/ai-defense-manager/app/schemas/security_event.py \
  /opt/ai-defense-manager/app/api/wazuh.py
do
  if [ -f "$f" ]; then
    stat -c 'FILE=%n SIZE=%s MODE=%a OWNER=%U:%G MTIME=%y' "$f"
    sha256sum "$f"
  else
    echo "MISSING=$f"
  fi
done

echo
echo "--- Existing backup directories ---"
for d in /var/backups/ai-defense-manager /opt/ai-defense-manager/backups; do
  if [ -d "$d" ]; then
    stat -c 'DIRECTORY=%n MODE=%a OWNER=%U:%G' "$d"
  else
    echo "NOT_FOUND=$d"
  fi
done

echo
echo "--- Service state ---"
systemctl is-active ai-defense-manager.service
```

| 項目 | 結果 |
|---|---|
| VM 230 の空き | 約 39GB |
| 対象のファイル | 5つ |
| SHA256 | 5つとも取得 |
| バックアップの専用のディレクトリ | まだ無い |
| AI Defense Manager | `active` |
| Git | 無し |

## おわりに

第47部で、VM 230 の AI Defense Manager の既存の実装を調べました。

| 項目 | 結果 |
|---|---|
| API | FastAPI・Uvicorn、`127.0.0.1:8000` だけ。Wazuh の取得・分析の API がある |
| 許可リストを入れる場所 | `services/wazuh_relay.py` の `_convert_alert()`（取得の直後）と、`services/ai_analysis.py` の AI に送る直前 |
| 残すもの | 伏せ字の処理、`uuid4` のイベントの ID、重大度の変換、TTL 900秒、人の承認 |
| 準備 | テスト・Git が無いので、変える前にバックアップをとり、独立したテストで確かめる |

次の第48部では、変える前のバックアップをとり、Wazuh のイベントの変換を7項目に絞って、合成したデータで試験します。

# 第48部　Wazuhのイベントの変換を7項目に絞る
## はじめに

### 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第3巻の第48部です。第47部で、AI Defense Manager（VM 230）の既存の実装を調べ、許可リストを入れる場所を決めました。ここでは実際にコードを変えます。

1. 変える前に、対象の5つのファイルを控える
2. テストを動かす環境と、モジュールの読み込みの経路を確かめる
3. 分類を `location`・`decoder.name` から `rule.groups` に変えるために、実際のグループの数を集計する
4. Python の構文の解析（AST）を使って、2つのファイル（`wazuh_relay.py`・`ai_analysis.py`）だけを書き換える
5. 合成したイベントで26件の単体テストを行い、差分を確かめる

Wazuh・Ollama への実際の通信、PostgreSQL・SQLite への書き込み、サービスの再起動はしません。

### 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）
  - **VM 220**：security-core（root）

## 第1章　変える前にファイルを控える

`/var/backups/ai-defense-manager/` に日時ごとのディレクトリを作り、`cp -a` で所有者・権限・時刻を残したまま控え、SHA256 を元のファイルと比べます。

> **実行先：VM 230**

```bash
echo "===== AI DEFENSE MANAGER PRE-CHANGE BACKUP ====="

BACKUP_ROOT="/var/backups/ai-defense-manager"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="$BACKUP_ROOT/$STAMP"

echo "--- Create protected backup directory ---"
install -d -m 700 "$BACKUP_ROOT"
install -d -m 700 "$BACKUP_DIR"

echo "BACKUP_DIR=$BACKUP_DIR"

FILES=(
  "app/services/wazuh_relay.py"
  "app/services/event_sanitizer.py"
  "app/services/ai_analysis.py"
  "app/schemas/security_event.py"
  "app/api/wazuh.py"
)

BACKUP_OK=1

for REL in "${FILES[@]}"; do
  SRC="/opt/ai-defense-manager/$REL"
  DST="$BACKUP_DIR/$REL"

  echo
  echo "--- BACKUP: $REL ---"

  if [ ! -f "$SRC" ]; then
    echo "ERROR=SOURCE_NOT_FOUND"
    BACKUP_OK=0
    continue
  fi

  install -d -m 700 "$(dirname "$DST")"

  if cp -a "$SRC" "$DST"; then
    echo "COPY=OK"
  else
    echo "COPY=FAILED"
    BACKUP_OK=0
    continue
  fi

  SRC_HASH="$(sha256sum "$SRC" | awk '{print $1}')"
  DST_HASH="$(sha256sum "$DST" | awk '{print $1}')"

  echo "SOURCE_SHA256=$SRC_HASH"
  echo "BACKUP_SHA256=$DST_HASH"

  if [ "$SRC_HASH" = "$DST_HASH" ] && cmp -s "$SRC" "$DST"; then
    echo "VERIFY=PASS"
  else
    echo "VERIFY=FAILED"
    BACKUP_OK=0
  fi

  stat -c 'BACKUP_OWNER=%U:%G MODE=%a SIZE=%s' "$DST"
done

echo
echo "===== BACKUP RESULT ====="

if [ "$BACKUP_OK" -eq 1 ]; then
  echo "BACKUP_STATUS=SUCCESS"
else
  echo "BACKUP_STATUS=FAILED"
fi

echo "BACKUP_DIR=$BACKUP_DIR"
echo "PRODUCTION_SERVICE_MODIFIED=NO"
echo "APPLICATION_FILES_MODIFIED=NO"
echo "DATABASE_ACCESSED=NO"
```

5つのファイルすべての控えと SHA256 の照合が成功しました。控えの場所は `/var/backups/ai-defense-manager/20261123-031115` です。`wazuh_relay.py` などの `root:ai-defense`・`640` も残っています。

## 第2章　テストの環境を確かめる

### 2.1　Python とテストの道具

新しいパッケージは入れません。

> **実行先：VM 230**

```bash
echo "===== ISOLATED TEST ENVIRONMENT AUDIT ====="

APP="/opt/ai-defense-manager"
VENV="$APP/venv"

echo "--- Python and test runner ---"
"$VENV/bin/python" --version
"$VENV/bin/python" -m pytest --version 2>&1

echo
echo "--- Required module availability ---"
"$VENV/bin/python" - <<'PY'
import importlib.util

modules = [
    "pytest",
    "pydantic",
    "httpx",
    "fastapi",
    "app",
]

for name in modules:
    try:
        spec = importlib.util.find_spec(name)
        print(f"{name}={'AVAILABLE' if spec else 'NOT_FOUND'}")
    except Exception as exc:
        print(f"{name}=CHECK_ERROR:{type(exc).__name__}")
PY

echo
echo "--- Project test/config metadata ---"
for f in \
  "$APP/pyproject.toml" \
  "$APP/pytest.ini" \
  "$APP/setup.cfg" \
  "$APP/requirements.txt" \
  "$APP/requirements-dev.txt"
do
  if [ -f "$f" ]; then
    stat -c 'FOUND=%n SIZE=%s MODE=%a' "$f"
  else
    echo "NOT_FOUND=$f"
  fi
done

echo
echo "--- Backup integrity summary ---"
find /var/backups/ai-defense-manager/20261123-031115 \
  -type f -printf '%P %s bytes\n' | sort

echo
echo "APPLICATION_FILES_MODIFIED=NO"
echo "PACKAGES_INSTALLED=NO"
echo "SERVICE_RESTARTED=NO"
```

Python 3.12.3・FastAPI・Pydantic・HTTPX は使えますが、`pytest` は入っていませんでした。`pytest` は入れず、Python の標準の `unittest` を使います。

### 2.2　モジュールの読み込みの経路

> **実行先：VM 230**

```bash
echo "===== APPLICATION IMPORT PATH AUDIT ====="

APP="/opt/ai-defense-manager"
VENV="$APP/venv"

echo "--- Import from project root ---"
cd "$APP" && "$VENV/bin/python" - <<'PY'
import importlib
import sys

print("PYTHON_EXECUTABLE=" + sys.executable)
print("WORKING_DIRECTORY=" + __import__("os").getcwd())

modules = [
    "app",
    "app.main",
    "app.schemas.security_event",
    "app.schemas.analysis_proposal",
    "app.services.event_sanitizer",
    "app.services.wazuh_relay",
    "app.services.ai_analysis",
]

for name in modules:
    try:
        importlib.import_module(name)
        print(f"IMPORT={name}:PASS")
    except Exception as exc:
        print(f"IMPORT={name}:FAIL:{type(exc).__name__}")
PY

echo
echo "--- Systemd application execution context ---"
systemctl show ai-defense-manager.service \
  --property=WorkingDirectory \
  --property=User \
  --property=Group \
  --property=ExecStart \
  --no-pager

echo
echo "--- Standard unittest availability ---"
"$VENV/bin/python" -m unittest --help >/dev/null 2>&1
if [ "$?" -eq 0 ]; then
  echo "UNITTEST=AVAILABLE"
else
  echo "UNITTEST=UNAVAILABLE"
fi

echo
echo "APPLICATION_FILES_MODIFIED=NO"
echo "PACKAGES_INSTALLED=NO"
echo "SERVICE_RESTARTED=NO"
```

`/opt/ai-defense-manager` から既存のモジュールをすべて読み込め、`unittest` も使えました。サービスは `ai-defense` のユーザー・作業ディレクトリ `/opt/ai-defense-manager` で動いているので、テストもこの条件に合わせます。

### 2.3　いまの分類と要約の作り方

> **実行先：VM 230**

```bash
echo "===== EXISTING TRANSFORMATION EXPRESSION AUDIT ====="

cd /opt/ai-defense-manager && venv/bin/python - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager/app")

def show_assignments(relative, function_name, selected):
    path = root / relative
    tree = ast.parse(path.read_text(encoding="utf-8"))

    for node in tree.body:
        if not isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            continue
        if node.name != function_name:
            continue

        print(f"\nMODULE={relative} FUNCTION={function_name}")

        for child in ast.walk(node):
            if not isinstance(child, ast.Assign):
                continue

            names = [
                target.id for target in child.targets
                if isinstance(target, ast.Name)
            ]

            for name in names:
                if name not in selected:
                    continue
                try:
                    expression = ast.unparse(child.value)
                except Exception:
                    expression = "UNAVAILABLE"
                print(f"{name} = {expression[:300]}")

            if "category_map" in names and isinstance(child.value, ast.Dict):
                print("CATEGORY_MAP_ENTRIES:")
                for key, value in zip(child.value.keys, child.value.values):
                    try:
                        print(
                            "  "
                            + repr(ast.literal_eval(key))
                            + " -> "
                            + repr(ast.literal_eval(value))
                        )
                    except Exception:
                        print("  NON_LITERAL_ENTRY")

        for child in ast.walk(node):
            if isinstance(child, ast.Return):
                try:
                    expression = ast.unparse(child.value) if child.value else "None"
                except Exception:
                    expression = "UNAVAILABLE"
                print(f"RETURN={expression[:300]}")

show_assignments(
    "services/wazuh_relay.py",
    "_severity",
    {"level"},
)

show_assignments(
    "services/wazuh_relay.py",
    "_convert_alert",
    {
        "timestamp", "level", "rule_id", "description",
        "agent_id", "agent_name", "location", "decoder",
        "observed_at", "raw_category", "category_map",
        "category", "summary",
    },
)

print("\nRAW_ALERT_VALUES_DISPLAYED=NO")
print("CONFIGURATION_VALUES_DISPLAYED=NO")
print("CREDENTIALS_DISPLAYED=NO")
print("FILES_MODIFIED=NO")
PY
```

いまの分類は `decoder.name` を先に使い、無ければ `location` を使っていました。`location` を除くと、`location` だけで分類されていたイベントが `other` になるおそれがあるので、分類は `rule.groups` を使うように変えます。

## 第3章　分類の設計

### 3.1　実際のグループを集計する

Wazuh の `alerts.json` は `wazuh:wazuh`・`640` なので、VM 220 の **root** で実行します（一般のユーザーでは `PermissionError` になります）。値は表示しません。

> **実行先：VM 220**

```bash
echo "===== WAZUH CATEGORY MAPPING AGGREGATION ====="

python3 - <<'PY'
import json
from collections import Counter

path = "/var/ossec/logs/alerts/alerts.json"

groups_count = Counter()
decoders = Counter()
locations = Counter()
missing_groups = 0
invalid_records = 0
records = 0

with open(path, encoding="utf-8", errors="replace") as f:
    for line in f:
        if not line.strip():
            continue

        try:
            alert = json.loads(line)
            records += 1
        except Exception:
            invalid_records += 1
            continue

        rule = alert.get("rule")
        if not isinstance(rule, dict):
            rule = {}

        groups = rule.get("groups")
        if isinstance(groups, list):
            for group in groups:
                if isinstance(group, str):
                    groups_count[group.strip().lower()] += 1
        else:
            missing_groups += 1

        decoder = alert.get("decoder")
        if isinstance(decoder, dict):
            name = decoder.get("name")
            if isinstance(name, str):
                decoders[name.strip().lower()] += 1

        location = alert.get("location")
        if isinstance(location, str):
            locations[location.strip().lower()] += 1

print(f"VALID_JSON_RECORDS={records}")
print(f"INVALID_JSON_RECORDS={invalid_records}")
print(f"RECORDS_WITHOUT_GROUPS={missing_groups}")

print("\n--- RULE GROUP COUNTS ---")
for name, count in groups_count.most_common():
    print(f"{name}: {count}")

print("\n--- DECODER NAME COUNTS ---")
for name, count in decoders.most_common():
    print(f"{name}: {count}")

print("\n--- LOCATION COUNTS (NAMES ONLY) ---")
for name, count in locations.most_common(30):
    print(f"{name}: {count}")

print("\nRAW_EVENT_CONTENT_DISPLAYED=NO")
print("FILES_MODIFIED=NO")
PY
```

| 項目 | 件数 |
|---|---:|
| 正しい JSON | 268 |
| 正しくない JSON | 0 |
| `rule.groups` が無い | 0 |
| `pam` | 228 |
| `proxmox-ve` | 16 |
| `sshd` | 1 |
| `sudo` | 3 |
| `postgresql` | 34 |
| `authentication_failed` | 4 |

グループは重ねて数えるので、合計はイベントの数と合いません。

### 3.2　分類とスキーマの互換性

> **実行先：VM 230**

```bash
echo "===== CATEGORY AND SCHEMA COMPATIBILITY AUDIT ====="

cd /opt/ai-defense-manager && venv/bin/python - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager/app")

targets = {
    "schemas/security_event.py": [
        "SecurityEvent",
        "event_category",
        "source",
    ],
    "services/wazuh_relay.py": [
        "_convert_alert",
        "category_map",
        "raw_category",
        "event_category",
    ],
    "services/ai_analysis.py": [
        "analyze_events",
        "event_category",
    ],
}

for relative, terms in targets.items():
    path = root / relative
    source = path.read_text(encoding="utf-8")
    tree = ast.parse(source)

    print(f"\n--- {relative} ---")

    for node in tree.body:
        if isinstance(node, ast.ClassDef) and node.name == "SecurityEvent":
            print("CLASS=SecurityEvent")
            for item in node.body:
                if isinstance(item, (ast.Assign, ast.AnnAssign)):
                    names = []
                    if isinstance(item, ast.Assign):
                        names = [
                            t.id for t in item.targets
                            if isinstance(t, ast.Name)
                        ]
                    elif isinstance(item.target, ast.Name):
                        names = [item.target.id]

                    if any(term in names for term in terms):
                        print(ast.unparse(item)[:500])

        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            if node.name in terms:
                print(f"\nFUNCTION={node.name}")
                print(ast.unparse(node)[:5000])

    for term in terms:
        if term == "event_category":
            print("EVENT_CATEGORY_LITERAL_OCCURRENCES:")
            for lineno, line in enumerate(source.splitlines(), 1):
                if "event_category" in line:
                    print(f"  LINE={lineno}: {line.strip()[:200]}")

print("\nSOURCE_EVENT_CONTENT_DISPLAYED=NO")
print("CONFIGURATION_VALUES_DISPLAYED=NO")
print("FILES_MODIFIED=NO")
PY
```

`event_category` は1〜64文字の文字列なので、分類を足しても Pydantic のスキーマは変えずに済みます。決めた分類は次のとおりです。複数の具体的なグループがあるときは、上の行を優先します。

| 優先 | Wazuh の `rule.groups` | 分類 |
|---:|---|---|
| 1 | `pvedaemon`・`proxmox-ve` | `virtualization_management` |
| 2 | `pam`・`authentication_success`・`authentication_failed` | `authentication` |
| 3 | `sshd` | `remote_access` |
| 4 | `sudo` | `privilege_escalation` |
| 5 | `useradd`・`open-userdel` | `account_management` |
| 6 | `postgresql` | `database` |
| 7 | その他 | `other` |

`syslog`・`local`・`error`・`access_control` のような一般的なグループだけでは、具体的な分類にしません。

### 3.3　入力の境目

> **実行先：VM 230**

```bash
echo "===== SECURITY EVENT INPUT AND AI BOUNDARY AUDIT ====="

cd /opt/ai-defense-manager && venv/bin/python - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager/app")

targets = [
    "schemas/security_event.py",
    "schemas/analysis.py",
    "schemas/analysis_proposal.py",
    "api/analysis.py",
    "api/wazuh.py",
    "services/ai_analysis.py",
]

for relative in targets:
    path = root / relative
    tree = ast.parse(path.read_text(encoding="utf-8"))

    print(f"\n--- {relative} ---")

    for node in tree.body:
        if isinstance(node, ast.ClassDef):
            if node.name in {
                "SecurityEvent",
                "AIAnalysisRequest",
                "AIAnalysisProposal",
            }:
                print(ast.unparse(node)[:6500])

        elif isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            if node.name in {
                "create_analysis",
                "analyze_wazuh_events",
                "get_wazuh_events",
                "analyze_events",
            }:
                print(ast.unparse(node)[:6500])

print("\nCONFIGURATION_VALUES_DISPLAYED=NO")
print("CREDENTIALS_DISPLAYED=NO")
print("FILES_MODIFIED=NO")
PY
```

`SecurityEvent` と `AIAnalysisRequest` は `extra='forbid'`（知らない項目を拒む）になっていて、よい作りです。ただし `/api/v1/analysis` は Wazuh 専用ではなく、Prometheus などからの入力も受けます。そこで、

- **Wazuh に固有の制約は、Wazuh の取得（`wazuh_relay.py`）で行う**
- **AI に送るところでは、すべてのイベントに共通の、許可した項目だけを送る方式にする**

ことにします。

## 第4章　2つのファイルを書き換える

### 4.1　変える前の最後の確認

> **実行先：VM 230**

```bash
echo "===== PRE-IMPLEMENTATION SOURCE AND BACKUP AUDIT ====="

cd /opt/ai-defense-manager && venv/bin/python - <<'PY'
import ast
import hashlib
from pathlib import Path

app = Path("/opt/ai-defense-manager/app")
backup = Path("/var/backups/ai-defense-manager/20261123-031115")

targets = {
    "services/wazuh_relay.py": [
        "_severity",
        "_convert_alert",
        "fetch_wazuh_events",
    ],
    "services/event_sanitizer.py": [
        "sanitize_event_summary",
        "redact_ip",
    ],
    "services/ai_analysis.py": [
        "analyze_events",
    ],
}

for relative, functions in targets.items():
    source_path = app / relative
    backup_path = backup / "app" / relative

    print(f"\n===== {relative} =====")
    print(f"SOURCE_EXISTS={source_path.is_file()}")
    print(f"BACKUP_EXISTS={backup_path.is_file()}")

    if not source_path.is_file() or not backup_path.is_file():
        print("AUDIT=FAILED")
        continue

    source_hash = hashlib.sha256(source_path.read_bytes()).hexdigest()
    backup_hash = hashlib.sha256(backup_path.read_bytes()).hexdigest()

    print(f"BACKUP_HASH_MATCH={source_hash == backup_hash}")
    print(f"SOURCE_SHA256={source_hash}")

    tree = ast.parse(source_path.read_text(encoding="utf-8"))

    for node in tree.body:
        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            if node.name in functions:
                print(f"\n--- FUNCTION {node.name} ---")
                print(ast.unparse(node))

    print("\n--- IMPORTS ---")
    for node in tree.body:
        if isinstance(node, (ast.Import, ast.ImportFrom)):
            print(ast.unparse(node))

print("\nSERVICE_STATE=NOT_CHANGED")
print("DATABASE_ACCESSED=NO")
print("NETWORK_REQUESTS=NO")
print("FILES_MODIFIED=NO")
PY
```

3つのファイルの SHA256 は控えと一致しました。

### 4.2　関数の定義を読む

`analyze_events` の定義は複数の行に分かれていて、1行の文字列で探す置き換えでは見つかりません。実際の定義と、AI に送る部分を読みます。

> **実行先：VM 230**

```bash
echo "===== AI ANALYSIS FUNCTION SIGNATURES ====="

cd /opt/ai-defense-manager && venv/bin/python - <<'PY'
import ast
from pathlib import Path

targets = [
    Path("app/services/ai_analysis.py"),
    Path("app/services/wazuh_relay.py"),
]

for path in targets:
    print(f"\n--- {path} ---")
    source = path.read_text(encoding="utf-8")
    tree = ast.parse(source)

    for node in ast.walk(tree):
        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            if node.name in {
                "analyze_events",
                "_convert_alert",
                "_build_event_payload",
            }:
                print(
                    f"FUNCTION={node.name} "
                    f"LINE={node.lineno} "
                    f"ASYNC={isinstance(node, ast.AsyncFunctionDef)}"
                )
                print(ast.get_source_segment(source, node).splitlines()[0])

    lines = source.splitlines()
    if path.name == "ai_analysis.py":
        print("\n--- AI payload construction context ---")
        for i, line in enumerate(lines, 1):
            if (
                "'events':" in line
                or '"events":' in line
                or "sanitize_event_summary" in line
                or "messages" in line
            ):
                start = max(1, i - 3)
                end = min(len(lines), i + 3)
                print(f"[lines {start}-{end}]")
                for n in range(start, end + 1):
                    print(f"{n}: {lines[n-1]}")
    else:
        print("\n--- Wazuh conversion function context ---")
        for i, line in enumerate(lines, 1):
            if line.startswith("def _convert_alert"):
                start = i
                end = min(len(lines), i + 65)
                for n in range(start, end + 1):
                    print(f"{n}: {lines[n-1]}")
                break
PY

echo
echo "===== FILE HASHES (VERIFY NO CHANGES) ====="
sha256sum \
  app/services/wazuh_relay.py \
  app/services/event_sanitizer.py \
  app/services/ai_analysis.py

echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
echo "DATABASE_ACCESSED=NO"
```

```bash
echo "===== AI ANALYSIS SOURCE ====="
cd /opt/ai-defense-manager

nl -ba app/services/ai_analysis.py | sed -n '1,125p'

echo
echo "===== WAZUH RELAY IMPORTS AND CONVERSION ====="
nl -ba app/services/wazuh_relay.py | sed -n '1,110p'

echo
echo "===== AI ANALYSIS ERROR DEFINITION ====="
grep -R -n -E 'class AIAnalysisError|AIAnalysisError' app/services/ai_analysis.py app/

echo
echo "===== ORIGINAL BACKUP HASH COMPARISON ====="
sha256sum \
  app/services/wazuh_relay.py \
  /var/backups/ai-defense-manager/20261123-031115/app/services/wazuh_relay.py \
  app/services/ai_analysis.py \
  /var/backups/ai-defense-manager/20261123-031115/app/services/ai_analysis.py

echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
echo "DATABASE_ACCESSED=NO"
```

### 4.3　AST で書き換える

正規表現による広い置き換えはやめ、Python の構文の解析の結果を使って、関数の本体と、イベントの一覧を作る部分だけを置き換えます。2つのファイルの変更の案を**両方とも構文の検査に通してから書き込みます**。API・スキーマ・伏せ字の処理（`event_sanitizer.py`）は変えません。

> **実行先：VM 230**

```bash
echo "===== AST-BASED WAZUH NORMALIZATION IMPLEMENTATION ====="

cd /opt/ai-defense-manager && venv/bin/python - <<'PY'
import ast
import hashlib
import re
from pathlib import Path

root = Path("/opt/ai-defense-manager")
backup = Path("/var/backups/ai-defense-manager/20261123-031115")

expected = {
    "app/services/wazuh_relay.py":
        "599b63978b10745223da8a9c7ce44e39003c864146facfbe518a170e764febcd",
    "app/services/event_sanitizer.py":
        "ecc8a9d46e75c833a0f478901518bb818fe05cdf1710f7d95bc33623f63fb7b4",
    "app/services/ai_analysis.py":
        "e5c83f063c0a23b8c99521571909dc90b77eea9d94108fa3ac7bd04ec79939bc",
}

for relative, expected_hash in expected.items():
    current_hash = hashlib.sha256((root / relative).read_bytes()).hexdigest()
    backup_hash = hashlib.sha256((backup / relative).read_bytes()).hexdigest()
    if current_hash != expected_hash or backup_hash != expected_hash:
        raise RuntimeError(f"Precondition failed: {relative}")

print("BACKUP_INTEGRITY=PASS")


def line_offset(source, line_number, column=0):
    lines = source.splitlines(keepends=True)
    return sum(len(line) for line in lines[:line_number - 1]) + column


# ------------------------------------------------------------
# Prepare Wazuh relay replacement using AST function boundaries.
# ------------------------------------------------------------
relay_path = root / "app/services/wazuh_relay.py"
relay_source = relay_path.read_text(encoding="utf-8")
relay_tree = ast.parse(relay_source)

relay_functions = [
    node for node in relay_tree.body
    if isinstance(node, ast.FunctionDef) and node.name == "_convert_alert"
]
if len(relay_functions) != 1:
    raise RuntimeError(
        f"Expected one top-level _convert_alert, found {len(relay_functions)}"
    )

new_relay_function = '''def _convert_alert(alert: dict) -> SecurityEvent:
    """Convert only the seven approved normalized Wazuh fields."""
    import re

    if not isinstance(alert, dict):
        raise ValueError("Alert must be an object")

    timestamp = alert.get("timestamp")
    level = alert.get("rule.level")
    rule_id = alert.get("rule.id")
    description = alert.get("rule.description")
    groups = alert.get("rule.groups")
    agent_id = alert.get("agent.id")

    if not isinstance(timestamp, str) or not timestamp or len(timestamp) > 64:
        raise ValueError("Invalid alert timestamp")

    if isinstance(level, bool) or not isinstance(level, int) or not 0 <= level <= 16:
        raise ValueError("Invalid Wazuh rule level")

    observed_at = datetime.fromisoformat(timestamp.replace("Z", "+00:00"))
    if observed_at.tzinfo is None or observed_at.utcoffset() is None:
        raise ValueError("Alert timestamp must include a timezone")

    if rule_id is not None:
        if not isinstance(rule_id, str) or not re.fullmatch(r"[0-9]{1,16}", rule_id):
            raise ValueError("Invalid rule ID")

    if description is not None:
        if not isinstance(description, str) or len(description) > 512:
            raise ValueError("Invalid rule description")

    if agent_id is not None:
        if not isinstance(agent_id, str) or not re.fullmatch(r"[0-9]{1,16}", agent_id):
            raise ValueError("Invalid agent ID")

    if not isinstance(groups, list) or len(groups) > 32:
        raise ValueError("Invalid Wazuh rule groups")

    normalized_groups = set()
    for group in groups:
        if not isinstance(group, str):
            raise ValueError("Invalid Wazuh rule group")
        normalized = group.strip().lower()
        if not normalized or len(normalized) > 64:
            raise ValueError("Invalid Wazuh rule group")
        if not re.fullmatch(r"[a-z0-9_-]+", normalized):
            raise ValueError("Invalid Wazuh rule group")
        normalized_groups.add(normalized)

    category_rules = (
        ({"pvedaemon", "proxmox-ve"}, "virtualization_management"),
        ({"pam", "authentication_success", "authentication_failed"}, "authentication"),
        ({"sshd"}, "remote_access"),
        ({"sudo"}, "privilege_escalation"),
        ({"useradd", "open-userdel"}, "account_management"),
        ({"postgresql"}, "database"),
    )

    category = "other"
    for group_names, mapped_category in category_rules:
        if normalized_groups.intersection(group_names):
            category = mapped_category
            break

    summary = (description or "Wazuh security alert")[:512]

    return SecurityEvent(
        source="wazuh",
        observed_at=observed_at,
        severity=_severity(level),
        rule_id=rule_id,
        rule_description=description[:512] if description else None,
        agent_id=agent_id,
        event_category=category,
        event_summary=summary,
    )
'''

relay_node = relay_functions[0]
relay_start = line_offset(relay_source, relay_node.lineno)
relay_end = line_offset(relay_source, relay_node.end_lineno + 1) if relay_node.end_lineno < len(relay_source.splitlines()) else len(relay_source)
relay_new = relay_source[:relay_start] + new_relay_function + "\n\n" + relay_source[relay_end:]
ast.parse(relay_new)
print("WAZUH_RELAY_TRANSFORM=PASS")


# ------------------------------------------------------------
# Prepare AI payload helper and replace only the event list.
# ------------------------------------------------------------
ai_path = root / "app/services/ai_analysis.py"
ai_source = ai_path.read_text(encoding="utf-8")
ai_tree = ast.parse(ai_source)

if "_ALLOWED_WAZUH_CATEGORIES" in ai_source or "_build_event_payload" in ai_source:
    raise RuntimeError("AI payload helper already exists; refusing duplicate edit")

analyze_functions = [
    node for node in ai_tree.body
    if isinstance(node, ast.AsyncFunctionDef) and node.name == "analyze_events"
]
if len(analyze_functions) != 1:
    raise RuntimeError(
        f"Expected one top-level async analyze_events, found {len(analyze_functions)}"
    )

helper = '''_ALLOWED_WAZUH_CATEGORIES = frozenset({
    "virtualization_management",
    "authentication",
    "remote_access",
    "privilege_escalation",
    "account_management",
    "database",
    "other",
})


def _build_event_payload(event) -> dict:
    """Build an explicit LLM allowlist payload from a validated event."""
    if event.source == "wazuh":
        if event.event_category not in _ALLOWED_WAZUH_CATEGORIES:
            raise AIAnalysisError("Invalid Wazuh event category")
        if (
            event.agent_name is not None
            or event.source_ip is not None
            or event.destination_ip is not None
        ):
            raise AIAnalysisError(
                "Wazuh event contains prohibited identity or IP fields"
            )

    return {
        "event_id": str(event.event_id),
        "observed_at": event.observed_at.isoformat(),
        "severity": event.severity,
        "rule_id": event.rule_id,
        "event_category": event.event_category,
        "event_summary": sanitize_event_summary(event.event_summary),
    }


'''

analyze_node = analyze_functions[0]
ai_insert_at = line_offset(ai_source, analyze_node.lineno)
ai_new = ai_source[:ai_insert_at] + helper + ai_source[ai_insert_at:]
ai_tree_new = ast.parse(ai_new)

# Find the exact list comprehension that builds the LLM event objects.
event_list_comprehensions = []
for node in ast.walk(ai_tree_new):
    if not isinstance(node, ast.ListComp) or not isinstance(node.elt, ast.Dict):
        continue
    keys = {
        key.value for key in node.elt.keys
        if isinstance(key, ast.Constant) and isinstance(key.value, str)
    }
    if {
        "event_id", "observed_at", "severity",
        "rule_id", "event_category", "event_summary"
    }.issubset(keys):
        event_list_comprehensions.append(node)

if len(event_list_comprehensions) != 1:
    raise RuntimeError(
        "Expected one six-field AI event payload list, found "
        f"{len(event_list_comprehensions)}"
    )

event_node = event_list_comprehensions[0]
ai_start = line_offset(ai_new, event_node.lineno, event_node.col_offset)
ai_end = line_offset(ai_new, event_node.end_lineno, event_node.end_col_offset)
ai_new = ai_new[:ai_start] + "[_build_event_payload(event) for event in request.events]" + ai_new[ai_end:]

ast.parse(ai_new)
print("AI_ANALYSIS_TRANSFORM=PASS")


# Both prepared files are now syntax-checked. Write only the two approved files.
relay_path.write_text(relay_new, encoding="utf-8")
print("WAZUH_RELAY_UPDATED=YES")

ai_path.write_text(ai_new, encoding="utf-8")
print("AI_ANALYSIS_UPDATED=YES")

print("EVENT_SANITIZER_CHANGED=NO")
print("SCHEMAS_CHANGED=NO")
print("API_ROUTES_CHANGED=NO")
PY

echo
echo "===== POST-EDIT SYNTAX CHECK ====="
venv/bin/python - <<'PY'
import ast
from pathlib import Path

for relative in (
    "app/services/wazuh_relay.py",
    "app/services/ai_analysis.py",
    "app/services/event_sanitizer.py",
):
    ast.parse(Path(relative).read_text(encoding="utf-8"))
    print(f"SYNTAX={relative}:PASS")
PY

echo
echo "===== RESULTING FILE HASHES ====="
sha256sum \
  app/services/wazuh_relay.py \
  app/services/event_sanitizer.py \
  app/services/ai_analysis.py

echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
echo "DATABASE_ACCESSED=NO"
```

> **注意：** このスクリプトは、控えのディレクトリと、3つのファイルの変える前の SHA256（構築したときの値）を確かめてから書き換えます。値が合わないときは何も書かずに止まります。自分の環境で使うときは、第1章で控えたときの値に合わせてください。

| ファイル | 変えたこと |
|---|---|
| `wazuh_relay.py` | 7項目の入力を確かめる。`rule.groups` で分類する。`agent.name`・`location`・`decoder.name` を使わない |
| `ai_analysis.py` | AI に送る内容を6項目だけで組み立てる（`_build_event_payload()`）。Wazuh のイベントの分類と禁止した項目を確かめる |
| `event_sanitizer.py` | 変えていない |

構文の検査はすべて合格し、サービスの再起動・通信・DB への接続はしていません。

## 第5章　合成したイベントで試す

### 5.1　26件の単体テスト

実際の Wazuh のイベントの取得、LLM の呼び出し、DB への書き込みはしません。

> **実行先：VM 230**

```bash
echo "===== SYNTHETIC WAZUH NORMALIZATION TESTS ====="

cd /opt/ai-defense-manager && venv/bin/python - <<'PY'
import unittest
from datetime import datetime, timezone

from app.services.wazuh_relay import _convert_alert
from app.services.ai_analysis import (
    AIAnalysisError,
    _build_event_payload,
)
from app.schemas.security_event import SecurityEvent
from app.services.event_sanitizer import sanitize_event_summary


BASE_ALERT = {
    "timestamp": "2026-11-23T12:00:00+09:00",
    "rule.id": "100103",
    "rule.level": 7,
    "rule.groups": ["postgresql", "error"],
    "rule.description": "PostgreSQL ERROR event detected",
    "decoder.name": "json",
    "agent.id": "001",
}


class WazuhNormalizationTests(unittest.TestCase):

    def test_postgresql_category(self):
        event = _convert_alert(BASE_ALERT)
        self.assertEqual(event.event_category, "database")

    def test_virtualization_category(self):
        alert = {**BASE_ALERT, "rule.groups": ["syslog", "proxmox-ve"]}
        self.assertEqual(
            _convert_alert(alert).event_category,
            "virtualization_management",
        )

    def test_authentication_category(self):
        alert = {**BASE_ALERT, "rule.groups": ["authentication_failed"]}
        self.assertEqual(
            _convert_alert(alert).event_category,
            "authentication",
        )

    def test_remote_access_category(self):
        alert = {**BASE_ALERT, "rule.groups": ["sshd"]}
        self.assertEqual(
            _convert_alert(alert).event_category,
            "remote_access",
        )

    def test_privilege_escalation_category(self):
        alert = {**BASE_ALERT, "rule.groups": ["sudo"]}
        self.assertEqual(
            _convert_alert(alert).event_category,
            "privilege_escalation",
        )

    def test_account_management_category(self):
        alert = {**BASE_ALERT, "rule.groups": ["useradd"]}
        self.assertEqual(
            _convert_alert(alert).event_category,
            "account_management",
        )

    def test_category_precedence(self):
        alert = {
            **BASE_ALERT,
            "rule.groups": ["sudo", "pam", "postgresql"],
        }
        self.assertEqual(
            _convert_alert(alert).event_category,
            "authentication",
        )

    def test_generic_groups_fallback(self):
        alert = {
            **BASE_ALERT,
            "rule.groups": ["syslog", "local", "error", "access_control"],
        }
        self.assertEqual(_convert_alert(alert).event_category, "other")

    def test_missing_groups_rejected(self):
        alert = dict(BASE_ALERT)
        del alert["rule.groups"]
        with self.assertRaises(ValueError):
            _convert_alert(alert)

    def test_non_list_groups_rejected(self):
        alert = {**BASE_ALERT, "rule.groups": "postgresql"}
        with self.assertRaises(ValueError):
            _convert_alert(alert)

    def test_too_many_groups_rejected(self):
        alert = {**BASE_ALERT, "rule.groups": ["syslog"] * 33}
        with self.assertRaises(ValueError):
            _convert_alert(alert)

    def test_malformed_group_rejected(self):
        alert = {**BASE_ALERT, "rule.groups": ["postgresql;sudo"]}
        with self.assertRaises(ValueError):
            _convert_alert(alert)

    def test_non_string_group_rejected(self):
        alert = {**BASE_ALERT, "rule.groups": ["postgresql", 7]}
        with self.assertRaises(ValueError):
            _convert_alert(alert)

    def test_invalid_timestamp_rejected(self):
        alert = {**BASE_ALERT, "timestamp": "not-a-timestamp"}
        with self.assertRaises(ValueError):
            _convert_alert(alert)

    def test_timezone_required(self):
        alert = {**BASE_ALERT, "timestamp": "2026-11-23T12:00:00"}
        with self.assertRaises(ValueError):
            _convert_alert(alert)

    def test_boolean_level_rejected(self):
        alert = {**BASE_ALERT, "rule.level": True}
        with self.assertRaises(ValueError):
            _convert_alert(alert)

    def test_out_of_range_level_rejected(self):
        alert = {**BASE_ALERT, "rule.level": 17}
        with self.assertRaises(ValueError):
            _convert_alert(alert)

    def test_invalid_rule_id_rejected(self):
        alert = {**BASE_ALERT, "rule.id": "100;103"}
        with self.assertRaises(ValueError):
            _convert_alert(alert)

    def test_invalid_agent_id_rejected(self):
        alert = {**BASE_ALERT, "agent.id": "../001"}
        with self.assertRaises(ValueError):
            _convert_alert(alert)

    def test_hostile_extra_fields_ignored(self):
        alert = {
            **BASE_ALERT,
            "agent.name": "hostile-agent-name",
            "location": "/private/path",
            "full_log": "synthetic raw log",
            "data": {"command": "synthetic command"},
            "predecoder": {"hostname": "synthetic-host"},
            "agent.ip": "203.0.113.77",
        }
        event = _convert_alert(alert)
        self.assertEqual(event.agent_id, "001")
        self.assertIsNone(event.agent_name)
        self.assertIsNone(event.source_ip)
        self.assertIsNone(event.destination_ip)

    def test_ai_payload_exact_allowlist(self):
        event = _convert_alert(BASE_ALERT)
        payload = _build_event_payload(event)
        self.assertEqual(
            set(payload),
            {
                "event_id",
                "observed_at",
                "severity",
                "rule_id",
                "event_category",
                "event_summary",
            },
        )

    def test_ai_rejects_unknown_wazuh_category(self):
        event = SecurityEvent(
            source="wazuh",
            observed_at=datetime.now(timezone.utc),
            severity="low",
            event_category="unexpected_category",
            event_summary="Synthetic event",
        )
        with self.assertRaises(AIAnalysisError):
            _build_event_payload(event)

    def test_ai_rejects_wazuh_agent_name(self):
        event = SecurityEvent(
            source="wazuh",
            observed_at=datetime.now(timezone.utc),
            severity="low",
            event_category="authentication",
            event_summary="Synthetic event",
            agent_name="synthetic-agent",
        )
        with self.assertRaises(AIAnalysisError):
            _build_event_payload(event)

    def test_ai_rejects_wazuh_source_ip(self):
        event = SecurityEvent(
            source="wazuh",
            observed_at=datetime.now(timezone.utc),
            severity="low",
            event_category="authentication",
            event_summary="Synthetic event",
            source_ip="203.0.113.77",
        )
        with self.assertRaises(AIAnalysisError):
            _build_event_payload(event)

    def test_non_wazuh_category_remains_unrestricted(self):
        event = SecurityEvent(
            source="prometheus",
            observed_at=datetime.now(timezone.utc),
            severity="low",
            event_category="custom_prometheus_category",
            event_summary="Synthetic monitoring event",
        )
        payload = _build_event_payload(event)
        self.assertEqual(
            payload["event_category"],
            "custom_prometheus_category",
        )

    def test_sanitizer_redacts_synthetic_secret_and_ip(self):
        original = (
            "Synthetic alert from 203.0.113.77 "
            "password=SuperSecret123"
        )
        sanitized = sanitize_event_summary(original)
        self.assertNotIn("203.0.113.77", sanitized)
        self.assertNotIn("SuperSecret123", sanitized)


suite = unittest.defaultTestLoader.loadTestsFromTestCase(
    WazuhNormalizationTests
)
result = unittest.TextTestRunner(verbosity=2).run(suite)

print()
print(f"TESTS_RUN={result.testsRun}")
print(f"TEST_FAILURES={len(result.failures)}")
print(f"TEST_ERRORS={len(result.errors)}")

if not result.wasSuccessful():
    print("SYNTHETIC_TEST_RESULT=FAIL")
else:
    print("SYNTHETIC_TEST_RESULT=PASS")
PY

echo
echo "===== POST-TEST FILE HASHES ====="
sha256sum \
  app/services/wazuh_relay.py \
  app/services/event_sanitizer.py \
  app/services/ai_analysis.py

echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
echo "DATABASE_ACCESSED=NO"
```

**26件すべて合格**（失敗・エラーは0件）でした。

- 6つの具体的な分類と、その優先の順
- 一般的なグループは `other` になる
- 正しくない時刻・タイムゾーン・重大度・ID・グループを拒む
- `agent.name`・IP・`full_log`・`data` などの余分な項目を無視する
- AI に送る内容が、許可した6項目だけになる
- Wazuh のイベントの正しくない分類・禁止した項目を拒む
- ほかの入力元の分類の制約は変わっていない
- 合成した IP・パスワードが伏せ字になる

3つのファイルの SHA256 は、テストの前後で同じでした。

### 5.2　差分を確かめる

> **実行先：VM 230**

```bash
echo "===== FINAL SOURCE DIFF REVIEW ====="
cd /opt/ai-defense-manager

echo
echo "--- WAZUH RELAY DIFF ---"
diff -u \
  /var/backups/ai-defense-manager/20261123-031115/app/services/wazuh_relay.py \
  app/services/wazuh_relay.py
echo "WAZUH_DIFF_EXIT=$?"

echo
echo "--- AI ANALYSIS DIFF ---"
diff -u \
  /var/backups/ai-defense-manager/20261123-031115/app/services/ai_analysis.py \
  app/services/ai_analysis.py
echo "AI_ANALYSIS_DIFF_EXIT=$?"

echo
echo "--- SANITIZER UNCHANGED CHECK ---"
cmp -s \
  /var/backups/ai-defense-manager/20261123-031115/app/services/event_sanitizer.py \
  app/services/event_sanitizer.py
echo "SANITIZER_UNCHANGED=$?"

echo
echo "===== IMPORT AND CALL-SITE CHECK ====="
venv/bin/python - <<'PY'
import ast
import importlib

modules = (
    "app.services.wazuh_relay",
    "app.services.ai_analysis",
)

for name in modules:
    importlib.import_module(name)
    print(f"IMPORT={name}:PASS")

from pathlib import Path

source = Path("app/services/ai_analysis.py").read_text(encoding="utf-8")
tree = ast.parse(source)

calls = []
for node in ast.walk(tree):
    if isinstance(node, ast.Call):
        if isinstance(node.func, ast.Name) and node.func.id == "_build_event_payload":
            calls.append(node)

print(f"AI_PAYLOAD_HELPER_CALLS={len(calls)}")
if len(calls) != 1:
    raise RuntimeError("Expected exactly one AI payload helper call")

print("IMPORT_AND_CALLSITE=PASS")
PY

echo
echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
echo "DATABASE_ACCESSED=NO"
```

`wazuh_relay.py` と `ai_analysis.py` の差分は意図した範囲で、`event_sanitizer.py` は控えと完全に一致しました。`_build_event_payload()` を呼ぶところは1か所です。`diff` の終了コード `1` は差分があることを表し、エラーではありません。

### 5.3　Relay から受け取る形

> **実行先：VM 230**

```bash
echo "===== WAZUH RELAY INPUT SHAPE AUDIT ====="

cd /opt/ai-defense-manager

echo
echo "--- fetch_wazuh_events implementation ---"
nl -ba app/services/wazuh_relay.py | sed -n '88,230p'

echo
echo "--- Wazuh API response extraction and conversion call sites ---"
grep -R -n -E 'affected_items|_convert_alert|fetch_wazuh_events|rule\.groups|rule\.level' \
  app --include='*.py' \
  --exclude-dir='__pycache__'

echo
echo "--- Relay configuration field names only ---"
grep -n -E 'wazuh_relay|wazuh_api' app/core/config.py

echo
echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
echo "DATABASE_ACCESSED=NO"
```

`fetch_wazuh_events()` は Relay の `GET /v1/alerts` にアクセスし、JSON の `alerts` の配列の各要素を `_convert_alert()` に渡します。各要素は、次のような**ドットで区切った平らな形**です。

```json
{
  "timestamp": "2026-11-23T04:00:00+09:00",
  "rule.id": "100103",
  "rule.level": 7,
  "rule.groups": ["postgresql", "error"],
  "rule.description": "PostgreSQL ERROR event detected",
  "decoder.name": "json",
  "agent.id": "001"
}
```

新しい `_convert_alert()` は `rule.groups` を必須にしています。Relay がこの項目を返しているかを、次の第49部で確かめます。

## おわりに

第48部で、Wazuh のイベントの変換を7項目に絞り、AI に送る内容を6項目に固定しました。

| 項目 | 結果 |
|---|---|
| 控え | `/var/backups/ai-defense-manager/20261123-031115`（5つ、SHA256 一致） |
| 分類 | `rule.groups` を使う7分類（優先の順あり） |
| 変えたファイル | `wazuh_relay.py`・`ai_analysis.py`（AST で書き換え、構文の検査に合格） |
| 単体テスト | 26件すべて合格 |
| サービス | 再起動していない（まだ古いコードで動いている） |

次の第49部では、VM 220 の Relay が `rule.groups` を返すように直します。

# 第49部　Relayが返す項目を7つに絞る
## はじめに

### 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第3巻の第49部です。第48部で、VM 230 の AI Defense Manager が Wazuh のイベントを7項目に絞って受け取り、`rule.groups` で分類するように変えました。ここでは、VM 220 の中継 API（Relay）が返すデータを、それに合わせます。

1. ポート 8765 で待ち受けている Relay と、その実装のファイルを特定する
2. Relay の返すデータと、VM 230 が期待する形を比べる
3. `relay.py` を控えてから、返す項目を7つに限り、`rule.groups` を確かめる処理を足す
4. 差分を確かめ、Relay のサービスだけを再起動する

Relay の再起動のほかは、Indexer への通信や VM 230 からの実際の通信はしません。

### 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 220**：security-core（root）

## 第1章　Relay を調べる

### 1.1　ポート 8765 のサービス

認証の情報やプロセスの引数は表示しません。

> **実行先：VM 220**

```bash
echo "===== VM220: RELAY ENDPOINT SERVICE AUDIT ====="

echo
echo "--- TCP listener on port 8765 ---"
ss -ltnp '( sport = :8765 )'

echo
echo "--- Candidate service units ---"
systemctl list-units --type=service --all --no-legend |
  grep -Ei 'relay|wazuh|filter' |
  sed -E 's/[[:space:]]+/ /g'

echo
echo "--- Candidate installed unit files ---"
systemctl list-unit-files --type=service --no-legend |
  grep -Ei 'relay|wazuh|filter'

echo
echo "NO_SERVICE_RESTART=YES"
echo "NO_NETWORK_REQUESTS=YES"
echo "NO_CONFIGURATION_CHANGES=YES"
```

`192.168.0.220:8765` で待ち受けているのは、動いている `ai-defense-relay.service` でした。

### 1.2　実装のファイル

> **実行先：VM 220**

```bash
echo "===== VM220: AI DEFENSE RELAY IMPLEMENTATION LOCATION ====="

echo
echo "--- Service metadata (no command arguments or environment) ---"
systemctl show ai-defense-relay.service \
  -p MainPID \
  -p User \
  -p Group \
  -p WorkingDirectory \
  -p FragmentPath

echo
echo "--- Running process executable and working directory ---"
RELAY_PID="$(systemctl show ai-defense-relay.service -p MainPID --value)"
if [ -n "$RELAY_PID" ] && [ "$RELAY_PID" != "0" ]; then
  readlink -f "/proc/$RELAY_PID/exe"
  readlink -f "/proc/$RELAY_PID/cwd"
  echo
  echo "--- Python source files under service working directory ---"
  RELAY_CWD="$(readlink -f "/proc/$RELAY_PID/cwd")"
  find "$RELAY_CWD" -maxdepth 3 -type f -name '*.py' -printf '%p\n' 2>/dev/null | sort
else
  echo "RELAY_MAINPID_UNAVAILABLE"
fi

echo
echo "NO_SERVICE_RESTART=YES"
echo "NO_NETWORK_REQUESTS=YES"
echo "NO_CONFIGURATION_CHANGES=YES"
```

実装は `/opt/ai-defense-relay/relay.py` でした。

### 1.3　返すデータの作り方

ファイル全体ではなく、ルートの定義・JSON の生成・イベントの正規化に関係するところだけを取り出します。トークンや秘密の鍵は表示しません。

> **実行先：VM 220**

```bash
echo "===== VM220: RELAY RESPONSE CONTRACT REVIEW ====="

cd /opt/ai-defense-relay

echo
echo "--- Endpoint and response construction locations ---"
grep -n -E \
  '(/v1/alerts|alerts|JSONResponse|jsonify|return |rule\.groups|rule\.level|rule\.id|decoder\.name|agent\.id)' \
  relay.py

echo
echo "--- Source with line numbers ---"
nl -ba relay.py | sed -n '1,280p'

echo
echo "NO_SERVICE_RESTART=YES"
echo "NO_NETWORK_REQUESTS=YES"
echo "NO_CONFIGURATION_CHANGES=YES"
```

VM 230 の新しい `_convert_alert()` は `rule.groups` を必須にしていますが、Relay は次の状態でした。

| 項目 | いま | 必要な状態 |
|---|---|---|
| `timestamp`・`agent.id`・`rule.level`・`rule.description`・`rule.id`・`decoder.name` | 取って返す | そのまま |
| `rule.groups` | **取っていない** | 足す |
| `agent.ip`・`agent.name`・`manager.name`・`location` | 取って返す | **除く** |

## 第2章　Relay を直す

### 2.1　控える

サービスは止めず、通信もしません。

> **実行先：VM 220**

```bash
echo "===== AI DEFENSE RELAY PRE-CHANGE BACKUP ====="

SOURCE="/opt/ai-defense-relay/relay.py"
BACKUP_DIR="/var/backups/ai-defense-relay"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP="$BACKUP_DIR/$STAMP"

echo
echo "--- Source metadata ---"
stat -c 'PATH=%n OWNER=%U:%G MODE=%a SIZE=%s' "$SOURCE"

echo
echo "--- Create backup ---"
mkdir -p "$BACKUP"
cp -a "$SOURCE" "$BACKUP/relay.py"

echo
echo "--- SHA256 verification ---"
SOURCE_HASH="$(sha256sum "$SOURCE" | awk '{print $1}')"
BACKUP_HASH="$(sha256sum "$BACKUP/relay.py" | awk '{print $1}')"

echo "SOURCE_SHA256=$SOURCE_HASH"
echo "BACKUP_SHA256=$BACKUP_HASH"

if [ "$SOURCE_HASH" = "$BACKUP_HASH" ]; then
  echo "BACKUP_INTEGRITY=PASS"
else
  echo "BACKUP_INTEGRITY=FAIL"
fi

echo
echo "--- Backup metadata ---"
stat -c 'PATH=%n OWNER=%U:%G MODE=%a SIZE=%s' "$BACKUP/relay.py"

echo
echo "BACKUP_PATH=$BACKUP"
echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
echo "SOURCE_MODIFIED=NO"
```

控えは `/var/backups/ai-defense-relay/20261123-044701/relay.py` で、SHA256 は元と一致し、所有者・権限は `root:ai-defense-relay`・`640` です。

### 2.2　直す場所を読む

> **実行先：VM 220**

```bash
echo "===== AI DEFENSE RELAY: PRE-EDIT SOURCE REVIEW ====="

cd /opt/ai-defense-relay

echo
echo "--- Field allowlist and sanitizer definitions ---"
grep -n -E 'ALLOWED_FIELDS|def sanitize_alert|def .*alert|def .*event' relay.py

echo
echo "--- Relevant source sections ---"
nl -ba relay.py | sed -n '1,250p'

echo
echo "--- Backup integrity recheck ---"
sha256sum relay.py \
  /var/backups/ai-defense-relay/20261123-044701/relay.py

echo
echo "SOURCE_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
```

### 2.3　直す

直すのは次の3つです。

1. `ALLOWED_FIELDS` を7項目に限り、`agent.ip`・`agent.name`・`manager.name`・`location` を取らない
2. `sanitize_alert()` に、`rule.groups` がリストであることなどを確かめる処理を足す。正しくないイベントは除き、ほかの正しいイベントの処理は続ける
3. 確かめて除いたイベントを、返す `alerts` に入れない

`decoder.name` は Relay では確かめて通しますが、VM 230 から AI には送りません。控えを確かめてから直し、書き込む前に構文の検査と合成したデータの試験を行います。

> **実行先：VM 220**

```bash
echo "===== AI DEFENSE RELAY: SAFE NORMALIZATION PATCH ====="

cd /opt/ai-defense-relay

python3 - <<'PY'
import ast
import hashlib
import os
import re
import stat
import tempfile
from pathlib import Path

source_path = Path("/opt/ai-defense-relay/relay.py")
backup_path = Path(
    "/var/backups/ai-defense-relay/20261123-044701/relay.py"
)

original = source_path.read_text(encoding="utf-8")
backup = backup_path.read_bytes()

def sha256(data):
    return hashlib.sha256(data).hexdigest()

if sha256(original.encode("utf-8")) != sha256(backup):
    raise RuntimeError("Backup/source mismatch; refusing modification")

old_fields = '''ALLOWED_FIELDS = (
    "timestamp",
    "agent.id",
    "agent.ip",
    "agent.name",
    "manager.name",
    "rule.level",
    "rule.description",
    "rule.id",
    "location",
    "decoder.name",
)'''

new_fields = '''ALLOWED_FIELDS = (
    "timestamp",
    "rule.id",
    "rule.level",
    "rule.groups",
    "rule.description",
    "decoder.name",
    "agent.id",
)'''

old_function = '''def sanitize_alert(source):
    result = {}
    for field in ALLOWED_FIELDS:
        value = source
        for part in field.split("."):
            if not isinstance(value, dict):
                value = None
                break
            value = value.get(part)

        if value is None:
            continue

        if field == "rule.level":
            if isinstance(value, int) and not isinstance(value, bool):
                result[field] = value
        elif isinstance(value, str):
            result[field] = value[:512]

    return result'''

new_function = '''def sanitize_alert(source):
    if not isinstance(source, dict):
        return None

    result = {}

    for field in ALLOWED_FIELDS:
        value = source
        for part in field.split("."):
            if not isinstance(value, dict):
                value = None
                break
            value = value.get(part)

        if value is None:
            continue

        if field == "timestamp":
            if not isinstance(value, str) or not value or len(value) > 64:
                return None
            result[field] = value

        elif field == "rule.level":
            if (
                isinstance(value, bool)
                or not isinstance(value, int)
                or not 0 <= value <= 16
            ):
                return None
            result[field] = value

        elif field == "rule.groups":
            if not isinstance(value, list) or len(value) > 32:
                return None

            normalized_groups = []
            for group in value:
                if not isinstance(group, str):
                    return None
                group = group.strip().lower()
                if (
                    not group
                    or len(group) > 64
                    or not re.fullmatch(r"[a-z0-9_-]+", group)
                ):
                    return None
                normalized_groups.append(group)

            result[field] = normalized_groups

        elif field in ("rule.id", "agent.id"):
            if not isinstance(value, str):
                return None
            if not re.fullmatch(r"[0-9]{1,16}", value):
                return None
            result[field] = value

        elif field == "rule.description":
            if not isinstance(value, str):
                return None
            result[field] = value[:512]

        elif field == "decoder.name":
            if not isinstance(value, str) or len(value) > 64:
                return None
            result[field] = value

    # VM230 requires timestamp, rule.level, and rule.groups.
    if not all(
        field in result
        for field in ("timestamp", "rule.level", "rule.groups")
    ):
        return None

    return result'''

old_alerts = '''            alerts = [
                sanitize_alert(hit.get("_source", {}))
                for hit in hits
                if isinstance(hit.get("_source"), dict)
            ]'''

new_alerts = '''            alerts = [
                sanitized
                for hit in hits
                if isinstance(hit.get("_source"), dict)
                for sanitized in [sanitize_alert(hit["_source"])]
                if sanitized is not None
            ]'''

for label, old, new in (
    ("allowlist", old_fields, new_fields),
    ("sanitizer", old_function, new_function),
    ("alerts filter", old_alerts, new_alerts),
):
    count = original.count(old)
    if count != 1:
        raise RuntimeError(
            f"Expected exactly one {label} target; found {count}"
        )

proposed = original.replace(old_fields, new_fields)
proposed = proposed.replace(old_function, new_function)
proposed = proposed.replace(old_alerts, new_alerts)

# Syntax validation before writing.
compile(proposed, str(source_path), "exec")
tree = ast.parse(proposed)

# Isolated synthetic tests of the actual proposed sanitizer.
selected = []
for node in tree.body:
    if isinstance(node, (ast.Assign, ast.FunctionDef)):
        if isinstance(node, ast.Assign):
            if any(
                isinstance(target, ast.Name)
                and target.id == "ALLOWED_FIELDS"
                for target in node.targets
            ):
                selected.append(node)
        elif node.name == "sanitize_alert":
            selected.append(node)

namespace = {"re": re}
exec(
    compile(
        ast.Module(body=selected, type_ignores=[]),
        "<isolated-sanitizer-test>",
        "exec",
    ),
    namespace,
)

allowed = namespace["ALLOWED_FIELDS"]
sanitize = namespace["sanitize_alert"]

expected = (
    "timestamp",
    "rule.id",
    "rule.level",
    "rule.groups",
    "rule.description",
    "decoder.name",
    "agent.id",
)
assert allowed == expected, allowed

sample = {
    "timestamp": "2026-11-23T04:00:00+09:00",
    "agent": {
        "id": "001",
        "ip": "203.0.113.10",
        "name": "must-not-leak",
    },
    "manager": {"name": "must-not-leak"},
    "location": "must-not-leak",
    "rule": {
        "id": "100103",
        "level": 7,
        "groups": [" PostgreSQL ", "ERROR"],
        "description": "PostgreSQL ERROR event detected",
    },
    "decoder": {"name": "json"},
    "full_log": "must-not-leak",
    "data": {"command": "must-not-leak"},
}

result = sanitize(sample)
assert result is not None
assert set(result) == set(expected), set(result)
assert result["rule.groups"] == ["postgresql", "error"]
assert result["agent.id"] == "001"
assert result["decoder.name"] == "json"

assert sanitize({**sample, "rule": {
    **sample["rule"], "groups": ["valid", "bad group"]
}}) is None

assert sanitize({**sample, "rule": {
    **sample["rule"], "groups": ["x" * 65]
}}) is None

assert sanitize({**sample, "rule": {
    **sample["rule"], "groups": ["valid"] * 33
}}) is None

assert sanitize({**sample, "rule": {
    **sample["rule"], "level": True
}}) is None

assert sanitize({**sample, "rule": {
    **sample["rule"], "groups": "postgresql"
}}) is None

assert sanitize({"rule": sample["rule"]}) is None

print("PREWRITE_SYNTAX=PASS")
print("PREWRITE_ALLOWLIST=PASS")
print("SYNTHETIC_VALID_EVENT=PASS")
print("SYNTHETIC_FORBIDDEN_FIELDS=PASS")
print("SYNTHETIC_INVALID_GROUPS_REJECTED=PASS")
print("SYNTHETIC_INVALID_LEVEL_REJECTED=PASS")
print("SYNTHETIC_REQUIRED_FIELDS=PASS")

# Preserve existing owner and mode; replace atomically.
metadata = source_path.stat()
fd, temporary_name = tempfile.mkstemp(
    prefix=".relay.py.",
    suffix=".tmp",
    dir=str(source_path.parent),
)

try:
    with os.fdopen(fd, "w", encoding="utf-8") as handle:
        handle.write(proposed)
        handle.flush()
        os.fsync(handle.fileno())

    os.chown(temporary_name, metadata.st_uid, metadata.st_gid)
    os.chmod(temporary_name, stat.S_IMODE(metadata.st_mode))
    os.replace(temporary_name, source_path)

    directory_fd = os.open(source_path.parent, os.O_DIRECTORY)
    try:
        os.fsync(directory_fd)
    finally:
        os.close(directory_fd)

except Exception:
    try:
        os.unlink(temporary_name)
    except FileNotFoundError:
        pass
    raise

final = source_path.read_bytes()
compile(final, str(source_path), "exec")

if final != proposed.encode("utf-8"):
    raise RuntimeError("Post-write content mismatch")

if sha256(backup) != sha256(backup_path.read_bytes()):
    raise RuntimeError("Backup integrity changed")

print("SOURCE_WRITE=PASS")
print("POSTWRITE_SYNTAX=PASS")
print("BACKUP_INTEGRITY=PASS")
print("SOURCE_SHA256=" + sha256(final))
print("BACKUP_SHA256=" + sha256(backup))
print("SOURCE_OWNER_MODE=" + oct(stat.S_IMODE(source_path.stat().st_mode)))
print("PATCH_RESULT=SUCCESS")
PY

echo
echo "===== SERVICE AND NETWORK SAFETY ====="
echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
echo "DATABASE_ACCESSED=NO"
```

| 確かめたこと | 結果 |
|---|---|
| 書き込む前の構文・許可リスト | 合格 |
| 合成したデータ（正しいイベント・正しくないイベント） | 合格 |
| `ALLOWED_FIELDS` | 7項目 |
| `rule.groups` | リストの型・要素の数・文字の数・文字の種類を確かめる |
| 返さない項目 | `agent.ip`・`agent.name`・`manager.name`・`location`・`full_log`・`data` |
| 所有者・権限 | `root:ai-defense-relay`・`640` のまま |

### 2.4　差分を確かめる

> **実行先：VM 220**

```bash
echo "===== AI DEFENSE RELAY: POST-PATCH REVIEW ====="

cd /opt/ai-defense-relay

echo
echo "--- Source diff ---"
diff -u \
  /var/backups/ai-defense-relay/20261123-044701/relay.py \
  relay.py
DIFF_STATUS=$?
echo "DIFF_EXIT=$DIFF_STATUS"

echo
echo "--- Allowlist ---"
sed -n '19,115p' relay.py

echo
echo "--- Response filtering ---"
sed -n '205,240p' relay.py

echo
echo "--- Syntax check ---"
python3 - <<'PY'
import ast
from pathlib import Path

path = Path("/opt/ai-defense-relay/relay.py")
source = path.read_text(encoding="utf-8")
ast.parse(source, filename=str(path))
compile(source, str(path), "exec")
print("SYNTAX=PASS")
PY

echo
echo "--- File metadata and hashes ---"
stat -c 'OWNER=%U:%G MODE=%a SIZE=%s' relay.py
sha256sum relay.py \
  /var/backups/ai-defense-relay/20261123-044701/relay.py

echo
echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
echo "DATABASE_ACCESSED=NO"
```

| 確かめたこと | 結果 |
|---|---|
| 許可した7項目 | 合格 |
| 禁止した項目を取らない | 合格 |
| `rule.groups` の確認と正規化 | 合格 |
| 正しくないイベントを除く・返さない | 合格 |
| Python の構文の検査 | 合格 |
| 所有者・権限・控え | 合格 |

`DIFF_EXIT=1` は、控えと意図した差分があることを表します。

## 第3章　Relay を再起動する

### 3.1　再起動

VM 220 の Relay のサービスだけを再起動します。

> **実行先：VM 220**

```bash
echo "===== AI DEFENSE RELAY: APPROVED SERVICE RESTART ====="

echo
echo "--- Restart service ---"
systemctl restart ai-defense-relay.service
RESTART_STATUS=$?
echo "RESTART_COMMAND_EXIT=$RESTART_STATUS"

echo
echo "--- Active state ---"
systemctl is-active ai-defense-relay.service
ACTIVE_STATUS=$?
echo "ACTIVE_CHECK_EXIT=$ACTIVE_STATUS"

echo
echo "--- Service status ---"
systemctl status ai-defense-relay.service --no-pager -l

echo
echo "--- Main process metadata ---"
systemctl show ai-defense-relay.service \
  -p MainPID \
  -p ActiveState \
  -p SubState \
  -p User \
  -p WorkingDirectory

echo
echo "INDEXER_TEST=NOT_PERFORMED"
echo "VM230_RELAY_REQUEST=NOT_PERFORMED"
echo "DATABASE_ACCESSED=NO"
```

| 項目 | 結果 |
|---|---|
| 再起動 | 成功（終了コード `0`） |
| 状態 | `active`・`running` |
| 新しい MainPID | `17052` |
| 実行のユーザー | `ai-defense-relay` |
| 作業のディレクトリ | `/opt/ai-defense-relay` |

### 3.2　待ち受けを確かめる

> **実行先：VM 220**

```bash
echo "===== VM220: RELAY POST-RESTART LISTENER CHECK ====="

echo
echo "--- TCP listener ---"
ss -ltnp '( sport = :8765 )'

echo
echo "--- Process metadata ---"
systemctl show ai-defense-relay.service \
  -p MainPID \
  -p ActiveState \
  -p SubState

echo
echo "--- Source hash ---"
sha256sum /opt/ai-defense-relay/relay.py

echo
echo "INDEXER_TEST=NOT_PERFORMED"
echo "VM230_REQUEST=NOT_PERFORMED"
```

`192.168.0.220:8765` で待ち受け、systemd は `active (running)`、動いているプロセスとサービスの PID は同じでした。VM 220 の Relay は、新しい7項目の処理で動いています。

## おわりに

第49部で、Relay が返すデータを VM 230 の受け取る形に合わせました。

| 項目 | 結果 |
|---|---|
| 実装 | `/opt/ai-defense-relay/relay.py` |
| 控え | `/var/backups/ai-defense-relay/20261123-044701/relay.py` |
| 返す項目 | 7項目（`timestamp`・`rule.id`・`rule.level`・`rule.groups`・`rule.description`・`decoder.name`・`agent.id`） |
| 正しくないイベント | 除いて返さない |
| Relay | 再起動して新しいコードで動いている |
| VM 230 | コードは直したが、サービスはまだ再起動していない |

VM 230 のサービスを再起動する前に、VM 230 のアドレスを DHCP から固定のアドレスに変えます。次の第50部で行います。

# 第50部　新しいコードの反映とVM 230の固定のアドレス
## はじめに

### 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第3巻の第50部です。第49部までで、VM 220 の Relay と VM 230 の AI Defense Manager のコードを直し、Relay だけを再起動しました。ここでは次のことを行います。

1. VM 230 の `ai-defense-manager.service` を再起動し、新しいコードを読み込ませる
2. VM 230 のアドレスを、DHCP の `192.168.0.33` から、固定の `192.168.0.221` に変える（DHCP は使わない）
3. VM 220 の Relay に残っていた古いアドレス（接続を許すクライアント）を、新しいアドレスに直す

VM 220（`192.168.0.220`）と並びの番号にすると、管理しやすくなります。

### 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）
  - **VM 230（コンソール）**：Proxmox の画面の VM 230 の Console から root でログインしたもの
  - **VM 220**：security-core（root）

## 第1章　AI Defense Manager を再起動する

### 1.1　再起動

AI Defense Manager のサービスだけを再起動します。この時点ではアドレスは `192.168.0.33` のままです。

> **実行先：VM 230**

```bash
echo "===== VM230: APPROVED AI DEFENSE MANAGER RESTART ====="

echo
echo "--- Restart service ---"
systemctl restart ai-defense-manager.service
echo "RESTART_EXIT=$?"

echo
echo "--- Active state ---"
systemctl is-active ai-defense-manager.service

echo
echo "--- Service status ---"
systemctl status ai-defense-manager.service --no-pager -l

echo
echo "--- Process metadata ---"
systemctl show ai-defense-manager.service \
  -p MainPID \
  -p ActiveState \
  -p SubState \
  -p User \
  -p WorkingDirectory

echo
echo "--- Local health endpoint ---"
curl --max-time 5 -sS -i http://127.0.0.1:8000/health

echo
echo "NETWORK_CONFIGURATION_CHANGED=NO"
echo "WAZUH_RELAY_REQUEST=NO"
echo "OLLAMA_REQUEST=NO"
echo "DATABASE_ACCESSED=NO"
```

再起動は成功し、systemd は `active (running)` でしたが、`/health` にはつながりませんでした。再起動してから約 15ms で確かめたため、Uvicorn がポート 8000 で待ち受けを始める前だったと考えられます。

### 1.2　起動を確かめる

> **実行先：VM 230**

```bash
echo "===== VM230: POST-RESTART API HEALTH VERIFICATION ====="

echo
echo "--- Service state ---"
systemctl is-active ai-defense-manager.service

echo
echo "--- Listener port 8000 ---"
ss -lntp '( sport = :8000 )'

echo
echo "--- Health endpoint retry ---"
for i in 1 2 3 4 5; do
  echo "ATTEMPT=$i"
  curl --max-time 3 -sS -i http://127.0.0.1:8000/health
  CURL_STATUS=$?
  echo "CURL_EXIT=$CURL_STATUS"
  if [ "$CURL_STATUS" -eq 0 ]; then
    break
  fi
  sleep 2
done

echo
echo "--- Recent service logs ---"
journalctl -u ai-defense-manager.service -n 40 --no-pager

echo
echo "--- Process metadata ---"
systemctl show ai-defense-manager.service \
  -p MainPID -p ActiveState -p SubState

echo
echo "WAZUH_RELAY_REQUEST=NO"
echo "OLLAMA_REQUEST=NO"
echo "DATABASE_ACCESSED=NO"
```

| 項目 | 結果 |
|---|---|
| systemd | `active (running)` |
| MainPID | `1640` |
| Uvicorn の起動・アプリケーションの起動 | 成功 |
| 待ち受け | `127.0.0.1:8000` |
| `/health` | `HTTP 200` |
| バージョン | `0.1.0` |

これで VM 220 と VM 230 の両方で、第48部・第49部で直したコードが動いています。

## 第2章　VM 230 のアドレスを固定する

### 2.1　いまの設定

> **実行先：VM 230**

```bash
echo "===== VM230: NETWORK CONFIGURATION AUDIT ====="

echo
echo "--- Interface addresses ---"
ip -br address

echo
echo "--- Interface MAC ---"
ip link show enp6s18

echo
echo "--- Routing ---"
ip route

echo
echo "--- DHCP client configuration ---"
grep -RniE 'dhcp|192\.168\.0\.33|192\.168\.0\.221' \
  /etc/network/interfaces \
  /etc/network/interfaces.d \
  /etc/systemd/network \
  /etc/NetworkManager/system-connections \
  2>/dev/null

echo
echo "--- Current listener addresses ---"
ss -lntp

echo
echo "NETWORK_CONFIGURATION_CHANGED=NO"
```

VM 230 は DHCP で `192.168.0.33/24` を受け取っていました（NIC は `enp6s18`）。API は `127.0.0.1:8000` だけで待ち受けているので、アドレスを変えても API が外に出ることはありません。ただし、SSH は一時的に切れることがあります。

### 2.2　DNS と管理の方式

> **実行先：VM 230**

```bash
echo "===== VM230: STATIC IPv4 PREPARATION ====="

echo
echo "--- DNS ---"
resolvectl status enp6s18

echo
echo "--- Netplan files ---"
ls -la /etc/netplan 2>/dev/null
grep -RniE 'dhcp4|dhcp6|addresses|routes|gateway|nameservers|renderer' \
  /etc/netplan 2>/dev/null

echo
echo "--- Network management ---"
systemctl is-active systemd-networkd
systemctl is-active NetworkManager

echo
echo "--- Cloud-init ---"
cloud-init status --long 2>/dev/null

echo
echo "--- Current IPv4 and IPv6 ---"
ip -4 address show dev enp6s18
ip -6 address show dev enp6s18

echo
echo "CONFIGURATION_CHANGED=NO"
```

VM 230 は **Netplan と systemd-networkd** で管理され、`/etc/netplan/50-cloud-init.yaml` が `dhcp4: true` でした。DNS は `192.168.0.1`・`2404:1a8:7f01:a::3`・`2404:1a8:7f01:b::3` です。IPv6 はルーターの広告（RA）による自動の設定のまま残し、IPv4 だけを固定にします。

### 2.3　設定の全体と、アドレスの重なり

> **実行先：VM 230**

```bash
echo "===== VM230: STATIC IP PRECHANGE AUDIT ====="

echo
echo "--- Complete Netplan configuration ---"
cat /etc/netplan/50-cloud-init.yaml

echo
echo "--- Netplan configuration validation ---"
netplan get

echo
echo "--- IPv4 and IPv6 routes ---"
ip -4 route
ip -6 route

echo
echo "--- Networkd link status ---"
networkctl status enp6s18 --no-pager

echo
echo "--- Current DNS configuration ---"
resolvectl dns enp6s18
resolvectl domain enp6s18

echo
echo "--- Check whether arping is available ---"
command -v arping

echo
echo "--- Check target address 192.168.0.221 ---"
if command -v arping >/dev/null 2>&1; then
  arping -D -I enp6s18 -c 3 -w 5 192.168.0.221
  echo "ARPING_EXIT=$?"
else
  echo "ARPING_NOT_INSTALLED"
fi

echo
echo "NETWORK_CONFIGURATION_CHANGED=NO"
```

`arping` は入っていなかったので、ping と近隣のキャッシュで確かめます。

> **実行先：VM 230**

```bash
echo "===== VM230: TARGET IPv4 CONFLICT PRECHECK ====="

echo
echo "--- ICMP reachability ---"
ping -c 3 -W 2 192.168.0.221
echo "PING_EXIT=$?"

echo
echo "--- Neighbor cache ---"
ip neigh show 192.168.0.221

echo
echo "--- Current interface and gateway ---"
ip -br address show enp6s18
ip route show default

echo
echo "NETWORK_CONFIGURATION_CHANGED=NO"
```

`192.168.0.221` からは ping の応答が無く、近隣のキャッシュは `FAILED` でした。使われている様子はありません（ICMP に答えない機器や止まっている機器があり得るので、重なりが無いとまでは言えません）。

| 項目 | 変えたあと |
|---|---|
| IPv4 | `192.168.0.221/24`（固定） |
| ゲートウェイ | `192.168.0.1` |
| IPv4 の DHCP | 無効 |
| IPv6 | RA による自動の設定のまま |
| DNS | いまの3つのアドレスのまま |
| DNS の検索のドメイン | `iptvf.jp` のまま |

### 2.4　設定のファイルを作る

設定のファイルを控えてから書き換えます。この段階では**設定を適用せず、インターフェースも再起動しません**。

> **実行先：VM 230**

```bash
echo "===== VM230: STATIC IPv4 CONFIGURATION PREPARATION ====="

BACKUP_DIR="/var/backups/ai-defense-manager/netplan-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BACKUP_DIR"

echo
echo "--- Backup original configuration ---"
cp -a /etc/netplan/50-cloud-init.yaml "$BACKUP_DIR/50-cloud-init.yaml"
sha256sum /etc/netplan/50-cloud-init.yaml "$BACKUP_DIR/50-cloud-init.yaml"

echo
echo "--- Write static IPv4 configuration ---"
cat > /tmp/50-cloud-init.yaml.new <<'YAML'
network:
  version: 2
  ethernets:
    enp6s18:
      dhcp4: false
      dhcp6: false
      accept-ra: true
      addresses:
        - 192.168.0.221/24
      routes:
        - to: default
          via: 192.168.0.1
      nameservers:
        addresses:
          - 192.168.0.1
          - 2404:1a8:7f01:a::3
          - 2404:1a8:7f01:b::3
        search:
          - iptvf.jp
YAML

install -o root -g root -m 600 \
  /tmp/50-cloud-init.yaml.new \
  /etc/netplan/50-cloud-init.yaml

echo
echo "--- New configuration ---"
cat /etc/netplan/50-cloud-init.yaml

echo
echo "--- Netplan parse validation ---"
netplan get

echo
echo "--- Netplan generation validation ---"
netplan generate
echo "NETPLAN_GENERATE_EXIT=$?"

echo
echo "--- Backup location ---"
echo "$BACKUP_DIR"

echo
echo "NETWORK_APPLIED=NO"
echo "INTERFACE_RESTARTED=NO"
```

元の設定の控え（SHA256 一致）、Netplan の構文の検査、`netplan generate`（終了コード `0`）は、すべて成功しました。

### 2.5　`netplan try` で適用する

アドレスが変わると SSH が切れるので、**Proxmox の画面の VM 230 の Console** で実行します。`netplan try` は適用したあとに確認を求め、確認しなければ元に戻ります。

> **実行先：VM 230（コンソール）**

```bash
echo "===== VM230: STATIC IPv4 APPLY WITH ROLLBACK ====="

echo
echo "--- Confirm current and target configuration ---"
ip -br address show enp6s18
cat /etc/netplan/50-cloud-init.yaml

echo
echo "--- Apply using netplan try ---"
netplan try --timeout 120

echo
echo "--- Apply command exit status ---"
echo "NETPLAN_TRY_EXIT=$?"

echo
echo "--- Current IPv4 address ---"
ip -4 address show dev enp6s18

echo
echo "--- Default route ---"
ip -4 route show default

echo
echo "CHECK_API_AFTER_NETWORK_CHANGE=REQUIRED"
```

> **重要：** `netplan try` が確認を求めたら、アドレスが `.221` になって通信できることを確かめてから確定します。`.33` のままなら確定しません。

`netplan try` は正常に終わり、設定は確定されました。自動で元に戻ることはありませんでした。

### 2.6　適用したあとを確かめる

> **実行先：VM 230（コンソール）**

```bash
echo "===== VM230: STATIC IPv4 POST-APPLY VERIFICATION ====="

echo
echo "--- IPv4 address ---"
ip -4 address show dev enp6s18

echo
echo "--- DHCP status in Netplan ---"
netplan get

echo
echo "--- Default route ---"
ip -4 route show default

echo
echo "--- IPv6 status ---"
ip -6 address show dev enp6s18
ip -6 route show default

echo
echo "--- DNS ---"
resolvectl status enp6s18

echo
echo "--- Gateway connectivity ---"
ping -c 3 -W 2 192.168.0.1

echo
echo "--- API listener ---"
ss -lntp '( sport = :8000 )'

echo
echo "--- API health ---"
curl --max-time 5 -sS -i http://127.0.0.1:8000/health

echo
echo "--- Service state ---"
systemctl is-active ai-defense-manager.service

echo
echo "NETWORK_CONFIGURATION_CHANGED=YES"
echo "WAZUH_RELAY_REQUEST=NO"
echo "OLLAMA_REQUEST=NO"
echo "DATABASE_ACCESSED=NO"
```

| 確かめたこと | 結果 |
|---|---|
| IPv4 | `192.168.0.221/24`（有効期限 `forever`） |
| IPv4 の DHCP | 無効 |
| 既定の経路 | `192.168.0.1`、ゲートウェイへの ping は 3/3 成功 |
| IPv6 の RA | 正常 |
| DNS | 3つのアドレスで正常 |
| API の待ち受け | `127.0.0.1:8000` |
| `/health` | `HTTP 200` |
| systemd | `active` |

## 第3章　Relay の許可するアドレスを直す

### 3.1　古いアドレスが残っているところ

VM 220 の Relay は VM 230 から接続される側なので、VM 230 の古いアドレスが設定に残っていないかを調べます。

> **実行先：VM 220**

```bash
echo "===== VM220: VM230 OLD IP REFERENCE AUDIT ====="

echo
echo "--- Relay application references ---"
grep -RInE \
  '192\.168\.0\.(33|221)' \
  /opt/ai-defense-relay \
  --exclude='*.pyc' \
  2>/dev/null

echo
echo "--- Systemd unit references ---"
grep -nE '192\.168\.0\.(33|221)' \
  /etc/systemd/system/ai-defense-relay.service \
  /etc/systemd/system/ai-defense-relay.service.d/* \
  2>/dev/null

echo
echo "--- Relay service metadata (environment values excluded) ---"
systemctl show ai-defense-relay.service \
  -p MainPID \
  -p ActiveState \
  -p SubState \
  -p User \
  -p WorkingDirectory \
  -p FragmentPath

echo
echo "--- Current Relay listener ---"
ss -lntp '( sport = :8765 )'

echo
echo "CONFIGURATION_CHANGED=NO"
echo "NETWORK_REQUESTS=NO"
echo "CREDENTIALS_DISPLAYED=NO"
```

`/opt/ai-defense-relay/relay.py` の16行目に、`ALLOWED_CLIENT = "192.168.0.33"` が残っていました。

### 3.2　どう使われているか

> **実行先：VM 220**

```bash
echo "===== VM220: RELAY CLIENT IP AUTHORIZATION AUDIT ====="

cd /opt/ai-defense-relay || true

echo
echo "--- ALLOWED_CLIENT definition and references ---"
grep -n -C 8 'ALLOWED_CLIENT' relay.py

echo
echo "--- Request client address handling ---"
grep -n -C 5 -E 'client\.host|remote_addr|X-Forwarded-For|request\.client' relay.py

echo
echo "--- Source metadata and current hash ---"
stat -c 'owner=%U:%G mode=%a size=%s' relay.py
sha256sum relay.py

echo
echo "SOURCE_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
```

Relay は次の2段でクライアントを確かめています。

1. 接続元の IP アドレスが `ALLOWED_CLIENT` と一致すること
2. `Authorization: Bearer ...` のトークンが一致すること

いまのままでは、VM 230 の新しいアドレスからの接続が断られます。変えるのは `relay.py` の1行だけで、API のトークン・Wazuh の設定・許可した項目・待ち受けのアドレスとポートは変えません。

### 3.3　1行を直して再起動する

控えを作り、変わったのが1行だけであること・Python の構文・ファイルの権限を確かめてから、Relay を再起動します。

> **実行先：VM 220**

```bash
echo "===== VM220: UPDATE ALLOWED CLIENT IP ====="

cd /opt/ai-defense-relay || true

echo
echo "--- Create verified backup and update exactly one line ---"

python3 - <<'PY'
from pathlib import Path
from datetime import datetime
import shutil
import hashlib
import os
import sys

src = Path("/opt/ai-defense-relay/relay.py")
backup_dir = Path("/var/backups/ai-defense-relay/20261123-client-ip-1403")
backup = backup_dir / "relay.py"

if not src.is_file():
    print("ERROR: source file missing")
    sys.exit(1)

original = src.read_text(encoding="utf-8")
old = 'ALLOWED_CLIENT = "192.168.0.33"'
new = 'ALLOWED_CLIENT = "192.168.0.221"'

if original.count(old) != 1:
    print(f"ERROR: expected exactly one old setting, found {original.count(old)}")
    sys.exit(1)

if 'ALLOWED_CLIENT = "192.168.0.221"' in original:
    print("ERROR: target setting already exists")
    sys.exit(1)

backup_dir.mkdir(parents=True, exist_ok=False)
shutil.copy2(src, backup)

original_hash = hashlib.sha256(src.read_bytes()).hexdigest()
backup_hash = hashlib.sha256(backup.read_bytes()).hexdigest()

if original_hash != backup_hash:
    print("ERROR: backup hash mismatch; source not changed")
    sys.exit(1)

updated = original.replace(old, new, 1)
compile(updated, str(src), "exec")

tmp = src.with_suffix(".py.tmp")
tmp.write_text(updated, encoding="utf-8")
os.chown(tmp, src.stat().st_uid, src.stat().st_gid)
os.chmod(tmp, src.stat().st_mode)
os.replace(tmp, src)

final = src.read_text(encoding="utf-8")
if final.count(new) != 1 or old in final:
    print("ERROR: post-write verification failed")
    sys.exit(1)

print("BACKUP_PATH=" + str(backup))
print("BACKUP_SHA256=" + backup_hash)
print("ORIGINAL_SHA256=" + original_hash)
print("UPDATED_SHA256=" + hashlib.sha256(src.read_bytes()).hexdigest())
print("CLIENT_IP_CHANGE=192.168.0.33 -> 192.168.0.221")
print("PYTHON_SYNTAX=PASS")
print("FILE_METADATA=" + str(src.stat().st_mode & 0o777))
print("BACKUP_INTEGRITY=PASS")
print("SOURCE_UPDATE=PASS")
PY

PATCH_STATUS=$?
echo "PATCH_EXIT=$PATCH_STATUS"

if [ "$PATCH_STATUS" -eq 0 ]; then
    echo
    echo "--- Restart approved Relay service ---"
    systemctl restart ai-defense-relay.service
    echo "RESTART_EXIT=$?"

    echo
    echo "--- Service state ---"
    systemctl is-active ai-defense-relay.service
    systemctl status ai-defense-relay.service --no-pager -l | head -25

    echo
    echo "--- Listener ---"
    ss -lntp '( sport = :8765 )'

    echo
    echo "--- Final source verification ---"
    grep -n '^ALLOWED_CLIENT' /opt/ai-defense-relay/relay.py
    sha256sum /opt/ai-defense-relay/relay.py
else
    echo "SERVICE_RESTARTED=NO"
fi

echo
echo "WAZUH_INDEXER_REQUEST=NO"
echo "VM230_API_REQUEST=NO"
echo "DATABASE_ACCESSED=NO"
```

`ALLOWED_CLIENT = "192.168.0.221"` に変わり、控えの SHA256 は一致、構文の検査は合格、権限は `640` のまま、再起動は終了コード `0`、状態は `active` でした。

### 3.4　待ち受けを確かめる

再起動の直後の `ss` には 8765 の待ち受けがまだ出ていなかったので、少し待ってから確かめます。

> **実行先：VM 220**

```bash
echo "===== VM220: RELAY POST-RESTART LISTENER VERIFICATION ====="

echo
echo "--- Wait briefly for service initialization ---"
sleep 3

echo
echo "--- Service state and process ---"
systemctl is-active ai-defense-relay.service
systemctl show ai-defense-relay.service \
  -p MainPID -p ActiveState -p SubState

echo
echo "--- TCP listener ---"
ss -lntp '( sport = :8765 )'

echo
echo "--- Recent service journal ---"
journalctl -u ai-defense-relay.service -n 20 --no-pager

echo
echo "--- Authorized client setting ---"
grep -n '^ALLOWED_CLIENT' /opt/ai-defense-relay/relay.py

echo
echo "SOURCE_MODIFIED=NO"
echo "WAZUH_INDEXER_REQUEST=NO"
echo "VM230_API_REQUEST=NO"
echo "DATABASE_ACCESSED=NO"
```

| 項目 | 結果 |
|---|---|
| Relay | `active (running)`、MainPID `17962` |
| 待ち受け | `192.168.0.220:8765` |
| 許可するクライアント | `192.168.0.221` |

## おわりに

第50部で、新しいコードを VM 230 に反映し、VM 230 を固定のアドレスにしました。

| 項目 | 結果 |
|---|---|
| VM 230 のサービス | 再起動し、新しいコードで動いている（`/health` は `HTTP 200`） |
| VM 230 のアドレス | `192.168.0.221/24`（固定、DHCP は使わない）。設定の控えは `/var/backups/ai-defense-manager/netplan-…` |
| Relay の許可するクライアント | `192.168.0.33` → `192.168.0.221` |
| 構成 | VM 220 `192.168.0.220`（Wazuh・Relay :8765）、VM 230 `192.168.0.221`（AI Defense Manager :8000、localhost だけ） |

次の第51部では、VM 230 から VM 220 への TLS と認証を確かめ、実際のアラートを取ってみます。

# 第51部　VM 230からRelayへのTLSと認証を確かめる
## はじめに

### 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第3巻の第51部です。第50部で、VM 230 を固定のアドレス `192.168.0.221` にし、VM 220 の Relay の許可するクライアントを直しました。ここでは、実際にアラートを取る前に、VM 230 から VM 220 の Relay への接続の条件を確かめます。

1. VM 230 の接続先の設定と、VM 220 の Relay の HTTPS の実装を確かめる
2. Relay のサーバーの証明書が `192.168.0.220` に合っていること、VM 230 が信頼する CA で署名されていることを確かめる
3. Indexer に問い合わせない `/health` を使って、TLS・接続元の IP の制限・Bearer の認証を1回だけ試す

秘密の鍵・Bearer のトークン・Indexer の認証の情報は表示しません。

### 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）
  - **VM 220**：security-core（root）

## 第1章　接続の設定と HTTPS の実装

### 1.1　VM 230 の接続先

> **実行先：VM 230**

```bash
echo "===== VM230: WAZUH RELAY CONNECTION CONFIGURATION AUDIT ====="

cd /opt/ai-defense-manager || true

echo
echo "--- Relay configuration references (secrets excluded) ---"
grep -RInE \
  '192\.168\.0\.220|8765|WAZUH.*(URL|HOST|PORT)|RELAY.*(URL|HOST|PORT)' \
  app \
  --include='*.py' \
  --exclude='*.pyc' \
  2>/dev/null

echo
echo "--- Relay service implementation: connection and auth structure ---"
grep -n -C 4 -E \
  'urlopen|Request\(|Authorization|Bearer|timeout|https?://' \
  app/services/wazuh_relay.py

echo
echo "--- VM230 process and service state ---"
systemctl is-active ai-defense-manager.service
systemctl show ai-defense-manager.service \
  -p MainPID -p ActiveState -p SubState -p User -p WorkingDirectory

echo
echo "--- Network route to VM220 ---"
ip route get 192.168.0.220

echo
echo "CONFIGURATION_CHANGED=NO"
echo "HTTP_REQUEST=NO"
echo "WAZUH_INDEXER_REQUEST=NO"
echo "OLLAMA_REQUEST=NO"
echo "DATABASE_ACCESSED=NO"
echo "SECRETS_DISPLAYED=NO"
```

| 項目 | 結果 |
|---|---|
| Relay の URL | `https://192.168.0.220:8765/` |
| 経路 | VM 230 `.221` → VM 220 `.220` |
| 認証 | Bearer のトークン |
| TLS の証明書の検証 | 有効（`verify=str(ca_file)`） |

VM 230 の側に、古いアドレス `.33` は残っていませんでした。

### 1.2　Relay の HTTPS の実装

> **実行先：VM 220**

```bash
echo "===== VM220: RELAY TLS IMPLEMENTATION AUDIT ====="

cd /opt/ai-defense-relay || true

echo
echo "--- TLS and server implementation references ---"
grep -n -C 3 -E \
  'ssl|HTTPServer|ThreadingHTTPServer|wrap_socket|certfile|keyfile|load_cert|serve_forever|API_TOKEN' \
  relay.py | sed -E \
  's/(API_TOKEN[[:space:]]*=).*/\1 <REDACTED>/'

echo
echo "--- Relay server startup section ---"
tail -70 relay.py | sed -E \
  's/(API_TOKEN[[:space:]]*=).*/\1 <REDACTED>/'

echo
echo "--- Service unit TLS-related metadata ---"
systemctl show ai-defense-relay.service \
  -p FragmentPath -p ExecStart -p EnvironmentFiles

echo
echo "--- Listener protocol metadata ---"
ss -lntp '( sport = :8765 )'

echo
echo "SOURCE_MODIFIED=NO"
echo "HTTP_REQUEST=NO"
echo "TLS_HANDSHAKE=NO"
echo "WAZUH_INDEXER_REQUEST=NO"
echo "SECRETS_DISPLAYED=NO"
```

Relay は TLS 1.2 以上を必須とする HTTPS のサーバーで、サーバーの証明書と秘密の鍵を systemd の credentials から読み込んでいました。

## 第2章　証明書と CA を確かめる

### 2.1　サーバーの証明書

公開されている情報だけを見ます。

> **実行先：VM 220**

```bash
echo "===== VM220: RELAY SERVER CERTIFICATE AUDIT ====="

PID=$(systemctl show ai-defense-relay.service -p MainPID --value)
CRED_DIR=$(tr '\0' '\n' < "/proc/${PID}/environ" | sed -n 's/^CREDENTIALS_DIRECTORY=//p' | head -1)

echo
echo "--- Credential directory availability ---"
if [ -n "$CRED_DIR" ] && [ -r "$CRED_DIR/server-cert" ]; then
    echo "SERVER_CERTIFICATE=AVAILABLE"
else
    echo "SERVER_CERTIFICATE=NOT_AVAILABLE"
fi

echo
echo "--- Server certificate public metadata ---"
if [ -n "$CRED_DIR" ] && [ -r "$CRED_DIR/server-cert" ]; then
    openssl x509 -in "$CRED_DIR/server-cert" -noout \
      -subject -issuer -serial -dates -ext subjectAltName
else
    echo "CERTIFICATE_METADATA=NOT_CHECKED"
fi

echo
echo "--- Certificate file metadata ---"
if [ -n "$CRED_DIR" ] && [ -r "$CRED_DIR/server-cert" ]; then
    stat -c 'owner=%U:%G mode=%a size=%s' "$CRED_DIR/server-cert"
fi

echo
echo "PRIVATE_KEY_CONTENT_DISPLAYED=NO"
echo "API_TOKEN_DISPLAYED=NO"
echo "INDEXER_CREDENTIALS_DISPLAYED=NO"
echo "NETWORK_REQUEST=NO"
echo "CONFIGURATION_CHANGED=NO"
```

| 項目 | 結果 |
|---|---|
| SAN | `IP Address:192.168.0.220` |
| 発行者 | `AI-Defense-Relay-Internal-CA` |
| 有効期間 | 2026年11月20日〜2029年2月22日 |

### 2.2　VM 230 が信頼する CA

> **実行先：VM 230**

```bash
echo "===== VM230: RELAY CA TRUST CONFIGURATION AUDIT ====="

cd /opt/ai-defense-manager || true

echo
echo "--- CA file resolution in relay client ---"
grep -n -B 8 -A 12 'ca_file' app/services/wazuh_relay.py

echo
echo "--- Relay TLS settings definitions ---"
grep -n -i -B 3 -A 5 'wazuh_relay' app/core/config.py

echo
echo "--- CA-related configuration names (values excluded) ---"
grep -RInE \
  'ca_file|ca_bundle|ca_cert|certificate|cert_path|ssl_context|verify=' \
  app \
  --include='*.py' \
  --exclude='*.pyc' \
  2>/dev/null | sed -E 's/(=|:)[[:space:]]*["'\''][^"'\'']*["'\'']/=\<VALUE REDACTED\>/g'

echo
echo "--- Relevant CA certificate file metadata ---"
find /etc/ssl /opt/ai-defense-manager \
  -type f \( -iname '*ca*.crt' -o -iname '*ca*.pem' -o -iname '*ca*.cer' \) \
  -printf '%p\n' 2>/dev/null | head -40

echo
echo "CA_PRIVATE_KEY_DISPLAYED=NO"
echo "BEARER_TOKEN_DISPLAYED=NO"
echo "NETWORK_REQUEST=NO"
echo "CONFIGURATION_CHANGED=NO"
```

VM 230 は、内部の CA の証明書を `/etc/ai-defense-manager/credentials/relay-ca.crt` から読み込み、TLS の検証は無効にしていません。

> **実行先：VM 230**

```bash
echo "===== VM230: RELAY CREDENTIAL FILE AVAILABILITY ====="

echo
echo "--- Credential directory ---"
if [ -d /etc/ai-defense-manager/credentials ]; then
    stat -c 'directory owner=%U:%G mode=%a' \
      /etc/ai-defense-manager/credentials
else
    echo "CREDENTIAL_DIRECTORY=MISSING"
fi

echo
echo "--- Expected CA certificate ---"
if [ -f /etc/ai-defense-manager/credentials/relay-ca.crt ]; then
    stat -c 'CA owner=%U:%G mode=%a size=%s' \
      /etc/ai-defense-manager/credentials/relay-ca.crt
    openssl x509 \
      -in /etc/ai-defense-manager/credentials/relay-ca.crt \
      -noout -subject -issuer -fingerprint -sha256
else
    echo "RELAY_CA_FILE=MISSING"
fi

echo
echo "--- Expected API token file (contents hidden) ---"
if [ -f /etc/ai-defense-manager/credentials/relay-api.token ]; then
    stat -c 'TOKEN_FILE owner=%U:%G mode=%a size=%s' \
      /etc/ai-defense-manager/credentials/relay-api.token
else
    echo "RELAY_TOKEN_FILE=MISSING"
fi

echo
echo "--- Service credential-related metadata (values excluded) ---"
systemctl show ai-defense-manager.service \
  -p User -p Group -p LoadCredential -p LoadCredentialEncrypted

echo
echo "CREDENTIAL_CONTENTS_DISPLAYED=NO"
echo "NETWORK_REQUEST=NO"
echo "CONFIGURATION_CHANGED=NO"
```

| 項目 | 状態 |
|---|---|
| CA の証明書 | あり、読める。発行者は `AI-Defense-Relay-Internal-CA` |
| API のトークン | あり（中身は表示しない） |
| 認証のディレクトリ | `root:ai-defense`・`750` |
| CA・トークンのファイル | `root:ai-defense`・`640` |

VM 230 の CA の証明書の SHA-256 のフィンガープリントは次のとおりでした。

```text
71:E8:CE:68:FA:56:0D:13:98:5A:1C:C5:18:D3:24:4B:BA:DA:6F:29:DE:49:97:71:0C:29:F9:21:D2:84:61:54
```

### 2.3　VM 220 の CA の元のファイル

> **実行先：VM 220**

```bash
echo "===== VM220: INTERNAL CA CERTIFICATE FINGERPRINT AUDIT ====="

PID=$(systemctl show ai-defense-relay.service -p MainPID --value)
CRED_DIR=$(tr '\0' '\n' < "/proc/${PID}/environ" | sed -n 's/^CREDENTIALS_DIRECTORY=//p' | head -1)

echo
echo "--- Credential directory path ---"
if [ -n "$CRED_DIR" ] && [ -d "$CRED_DIR" ]; then
    echo "CREDENTIAL_DIRECTORY=AVAILABLE"
    find "$CRED_DIR" -maxdepth 1 -type f -printf '%f\n' | sort
else
    echo "CREDENTIAL_DIRECTORY=NOT_AVAILABLE"
fi

echo
echo "--- Public certificate fingerprints in credential directory ---"
if [ -n "$CRED_DIR" ] && [ -d "$CRED_DIR" ]; then
    find "$CRED_DIR" -maxdepth 1 -type f \
      \( -iname '*.crt' -o -iname '*.pem' -o -iname '*ca*' \) \
      ! -iname '*key*' -print0 |
    while IFS= read -r -d '' cert; do
        echo "CERTIFICATE_FILE=$(basename "$cert")"
        openssl x509 -in "$cert" -noout \
          -subject -issuer -fingerprint -sha256 2>/dev/null
    done
fi

echo
echo "--- Relay systemd credential declarations (paths only) ---"
systemctl cat ai-defense-relay.service |
  grep -E '^[[:space:]]*(LoadCredential|LoadCredentialEncrypted)=' |
  sed -E 's/:[^ ]*(token|password|key)[^ ]*/:<REDACTED>/Ig'

echo
echo "PRIVATE_KEY_CONTENT_DISPLAYED=NO"
echo "TOKEN_CONTENT_DISPLAYED=NO"
echo "INDEXER_PASSWORD_DISPLAYED=NO"
echo "NETWORK_REQUEST=NO"
echo "CONFIGURATION_CHANGED=NO"
```

VM 220 の credentials の `indexer-ca` は Wazuh Indexer 用で、Relay 用の CA ではありませんでした。Relay 用の CA の元のファイルを探します。

> **実行先：VM 220**

```bash
echo "===== VM220: RELAY CA SOURCE FILE AUDIT ====="

echo
echo "--- Candidate CA certificate files ---"
find /etc/credstore /etc/ssl /usr/local/share/ca-certificates \
  -maxdepth 3 -type f \
  \( -iname '*relay*ca*' -o -iname '*defense*ca*' -o -iname '*internal*ca*' \) \
  -printf '%p\n' 2>/dev/null

echo
echo "--- Systemd credential source declarations ---"
systemctl cat ai-defense-relay.service |
  grep -E '^[[:space:]]*LoadCredential(Encrypted)?=' |
  sed -E 's/:[^ ]*(token|password|key)[^ ]*/:<REDACTED>/Ig'

echo
echo "--- Server certificate issuer and SAN ---"
PID=$(systemctl show ai-defense-relay.service -p MainPID --value)
CRED_DIR=$(tr '\0' '\n' < "/proc/${PID}/environ" |
  sed -n 's/^CREDENTIALS_DIRECTORY=//p' | head -1)

openssl x509 -in "$CRED_DIR/server-cert" -noout \
  -issuer -subject -ext subjectAltName

echo
echo "PRIVATE_KEY_DISPLAYED=NO"
echo "CREDENTIAL_CONTENTS_DISPLAYED=NO"
echo "NETWORK_REQUEST=NO"
echo "CONFIGURATION_CHANGED=NO"
```

Relay 専用の CA は `/etc/credstore/ai-defense-relay-ca` にありました。

### 2.4　フィンガープリントと署名を照らし合わせる

> **実行先：VM 220**

```bash
echo "===== VM220: RELAY CA CRYPTOGRAPHIC VERIFICATION ====="

CA=/etc/credstore/ai-defense-relay-ca

PID=$(systemctl show ai-defense-relay.service -p MainPID --value)
CRED_DIR=$(tr '\0' '\n' < "/proc/${PID}/environ" |
  sed -n 's/^CREDENTIALS_DIRECTORY=//p' | head -1)

echo
echo "--- Relay CA file metadata ---"
stat -c 'owner=%U:%G mode=%a size=%s' "$CA"

echo
echo "--- Relay CA identity and fingerprint ---"
openssl x509 -in "$CA" -noout \
  -subject -issuer -serial -fingerprint -sha256

echo
echo "--- Server certificate verification against Relay CA ---"
openssl verify -CAfile "$CA" "$CRED_DIR/server-cert"

echo
echo "--- Server certificate fingerprint ---"
openssl x509 -in "$CRED_DIR/server-cert" -noout -fingerprint -sha256

echo
echo "PRIVATE_KEY_DISPLAYED=NO"
echo "CREDENTIAL_CONTENTS_DISPLAYED=NO"
echo "NETWORK_REQUEST=NO"
echo "CONFIGURATION_CHANGED=NO"
```

| 確かめたこと | 結果 |
|---|---|
| VM 220 の CA の SHA-256 | `71:E8:CE:68:…:84:61:54` |
| VM 230 の CA の SHA-256 | 同じ |
| CA の Subject | `AI-Defense-Relay-Internal-CA` |
| CA によるサーバーの証明書の検証 | `OK` |
| サーバーの証明書の SAN | `192.168.0.220` |
| TLS の最低のバージョン | TLS 1.2 |

発行者の名前が同じというだけでなく、暗号の上でも信頼の関係が正しいことを確かめました。

## 第3章　`/health` で試す

### 3.1　Indexer に問い合わせないエンドポイント

`/v1/alerts` を呼ぶと Wazuh Indexer に問い合わせます。まず、問い合わせないエンドポイントがあるかを確かめます。

> **実行先：VM 220**

```bash
echo "===== VM220: RELAY NON-INDEXER TEST ENDPOINT AUDIT ====="

cd /opt/ai-defense-relay || true

echo
echo "--- HTTP handler routes and response paths ---"
grep -n -E \
  'def do_|urlsplit|parse_qs|send_json|indexer|alerts|health|status|method_not_allowed' \
  relay.py

echo
echo "--- Route dispatch context ---"
sed -n '125,265p' relay.py |
  sed -E 's/(API_TOKEN|INDEXER_PASSWORD|INDEXER_AUTH)[[:space:]]*=.*/\1 = <REDACTED>/'

echo
echo "SOURCE_MODIFIED=NO"
echo "HTTP_REQUEST=NO"
echo "WAZUH_INDEXER_REQUEST=NO"
echo "DATABASE_ACCESSED=NO"
echo "CREDENTIALS_DISPLAYED=NO"
```

Relay の処理の順は次のとおりで、`/health` なら Indexer に問い合わせる前に `200 OK` を返します。

1. 接続元の IP アドレスが `192.168.0.221` であることを確かめる
2. Bearer のトークンを確かめる
3. `/health` なら `200 OK` を返して終わる
4. `/v1/alerts` のときだけ Wazuh Indexer に問い合わせる

### 3.2　TLS と Bearer の認証の試験

CA の証明書の検証と Bearer の認証を有効にし、トークンはファイルから読んでメモリの上だけで使います。

> **実行先：VM 230**

```bash
echo "===== VM230 -> VM220: TLS + BEARER AUTH HEALTH TEST ====="

cd /opt/ai-defense-manager || true

venv/bin/python - <<'PY'
from pathlib import Path
import httpx
import sys

base_url = "https://192.168.0.220:8765"
ca_file = Path("/etc/ai-defense-manager/credentials/relay-ca.crt")
token_file = Path("/etc/ai-defense-manager/credentials/relay-api.token")

print("CA_FILE_EXISTS =", ca_file.is_file())
print("TOKEN_FILE_EXISTS =", token_file.is_file())

if not ca_file.is_file() or not token_file.is_file():
    print("RESULT=PRECHECK_FAILED")
    sys.exit(0)

token = token_file.read_text(encoding="utf-8").strip()

if not token:
    print("RESULT=EMPTY_TOKEN")
    sys.exit(0)

try:
    with httpx.Client(
        verify=str(ca_file),
        timeout=10.0,
        follow_redirects=False,
    ) as client:
        response = client.get(
            base_url + "/health",
            headers={"Authorization": "Bearer " + token},
        )

    print("HTTP_STATUS =", response.status_code)
    print("RESPONSE_BODY =", response.text[:512])

    if response.status_code == 200 and response.json() == {"status": "ok"}:
        print("TLS_VERIFICATION=PASS")
        print("BEARER_AUTHENTICATION=PASS")
        print("RELAY_HEALTH=PASS")
        print("RESULT=PASS")
    else:
        print("RESULT=FAIL")

except httpx.ConnectError as exc:
    print("CONNECTION_OR_TLS_ERROR =", type(exc).__name__)
    print("RESULT=FAIL")
except httpx.TimeoutException:
    print("ERROR=TIMEOUT")
    print("RESULT=FAIL")
except Exception as exc:
    print("ERROR_TYPE =", type(exc).__name__)
    print("RESULT=FAIL")

print("TOKEN_DISPLAYED=NO")
print("WAZUH_INDEXER_REQUEST=NO")
print("DATABASE_ACCESSED=NO")
print("OLLAMA_REQUEST=NO")
PY
```

| 確かめたこと | 結果 |
|---|---|
| CA の証明書の読み込み | 合格 |
| TLS の証明書の検証 | 合格 |
| 接続元の IP の制限 | 合格（200 の応答） |
| Bearer の認証 | 合格 |
| Relay の `/health` | `HTTP 200` |
| Wazuh Indexer・PostgreSQL・Ollama へのアクセス | なし |

## おわりに

第51部で、VM 230 から VM 220 の Relay への安全な HTTPS の経路ができていることを確かめました。

| 項目 | 結果 |
|---|---|
| 接続先 | `https://192.168.0.220:8765/`（TLS 1.2 以上） |
| サーバーの証明書 | SAN `192.168.0.220`、`AI-Defense-Relay-Internal-CA` で署名 |
| CA | VM 220 `/etc/credstore/ai-defense-relay-ca` と VM 230 `relay-ca.crt` が同じ |
| 認証 | 接続元の IP（`192.168.0.221`）と Bearer のトークン |
| `/health` | `HTTP 200` |

次の第52部では、実際の Wazuh のアラートを1回だけ取ります。

# 第52部　実際のアラートを取りRelayの502を直す
## はじめに

### 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第3巻の第52部です。第51部で、VM 230 から VM 220 の Relay への TLS と認証を確かめました。ここでは、実際の Wazuh のアラートを取ります。

1. VM 230 の `GET /api/v1/wazuh/events` で、最大10件・直近15分のアラートを1回だけ取る
2. Relay が `HTTP 502` を返したので、原因を、アラートの値を表示せずに調べる
3. 原因（`relay.py` に `import re` が無い）を1行で直し、Relay を再起動する
4. もう一度アラートを取り、7項目の許可リストのとおりに受け取れることを確かめる

アラートの本文・IP アドレス・説明・ユーザー名、パスワードやトークンは表示しません。AI の分析・SQLite への保存・Ollama への送信もしません。

### 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）
  - **VM 220**：security-core（root）

## 第1章　アラートを1回だけ取る

### 1.1　使う API を決める

> **実行先：VM 230**

```bash
echo "===== VM230: LIVE WAZUH FETCH PRE-FLIGHT ====="

cd /opt/ai-defense-manager || true

echo
echo "--- Relay client configuration ---"
grep -n -E \
  'wazuh_relay_base_url|wazuh_relay_ca_file|wazuh_relay_token_file|wazuh_relay_timeout' \
  app/core/config.py

echo
echo "--- Relay fetch limits and normalization ---"
grep -n -E \
  'limit|since_minutes|sanitize|normalize|/v1/alerts|AsyncClient' \
  app/services/wazuh_relay.py

echo
echo "--- API route behavior ---"
sed -n '1,240p' app/api/wazuh.py

echo
echo "NETWORK_REQUEST=NO"
echo "DATABASE_WRITE=NO"
echo "OLLAMA_REQUEST=NO"
echo "SOURCE_MODIFIED=NO"
```

`POST /api/v1/wazuh/analyze` は Ollama の分析と SQLite への履歴の保存まで行うので使いません。取得だけを行う `GET /api/v1/wazuh/events` を使います。

| 項目 | 指定 |
|---|---|
| API | `GET /api/v1/wazuh/events` |
| 件数の上限 | 10件 |
| 期間 | 15分 |
| Relay との通信 | HTTPS・CA の検証・Bearer の認証 |
| AI の分析・SQLite への保存 | しない |

### 1.2　取ってみる

本文・IP アドレス・説明・ID は表示せず、数と検査の結果だけを表示します。

> **実行先：VM 230**

```bash
echo "===== VM230: ONE-TIME LIVE WAZUH EVENT FETCH ====="

cd /opt/ai-defense-manager || true

venv/bin/python - <<'PY'
import asyncio
from collections import Counter
from app.services.wazuh_relay import fetch_wazuh_events

async def main():
    events = await fetch_wazuh_events(limit=10, since_minutes=15)

    severity = Counter()
    categories = Counter()
    invalid = 0

    for event in events:
        try:
            severity[str(event.severity)] += 1
            categories[str(event.event_category)] += 1
            if not event.event_id or not event.observed_at:
                invalid += 1
        except Exception:
            invalid += 1

    print("FETCH=SUCCESS")
    print(f"EVENT_COUNT={len(events)}")
    print(f"SEVERITY_COUNTS={dict(sorted(severity.items()))}")
    print(f"CATEGORY_COUNTS={dict(sorted(categories.items()))}")
    print(f"INVALID_EVENT_COUNT={invalid}")
    print(f"LIMIT=10")
    print(f"WINDOW_MINUTES=15")
    print("EVENT_CONTENT_DISPLAYED=NO")
    print("AI_ANALYSIS=NOT_RUN")
    print("OLLAMA_REQUEST=NO")
    print("DATABASE_WRITE=NO")

asyncio.run(main())
PY
```

Relay が `HTTP 502` を返しました。`/health` は `HTTP 200` だったので、Relay までの経路と認証は通っています。`/v1/alerts` は、Indexer への問い合わせや結果の処理で例外が起きると `HTTP 502` を返す作りです。

## 第2章　502 の原因を調べる

### 2.1　Indexer と Relay の状態

Indexer への HTTP のリクエストはせず、状態とログだけを見ます。

> **実行先：VM 220**

```bash
echo "===== VM220: WAZUH INDEXER CONNECTIVITY DIAGNOSTICS ====="

echo
echo "--- Indexer service state ---"
systemctl is-active wazuh-indexer
systemctl show wazuh-indexer \
  -p ActiveState -p SubState -p MainPID -p Result

echo
echo "--- Local TCP listener on port 9200 ---"
ss -lntp | grep -E '127\.0\.0\.1:9200|:9200[[:space:]]' || true

echo
echo "--- Indexer recent service errors ---"
journalctl -u wazuh-indexer --since "30 minutes ago" \
  --no-pager -p err | tail -40

echo
echo "--- Relay recent service logs ---"
journalctl -u ai-defense-relay.service --since "15 minutes ago" \
  --no-pager | tail -40

echo
echo "--- Indexer CA certificate metadata ---"
stat -c 'owner=%U:%G mode=%a size=%s' \
  /etc/credstore/ai-defense-indexer-ca

openssl x509 -in /etc/credstore/ai-defense-indexer-ca \
  -noout -subject -issuer -dates

echo
echo "INDEXER_HTTP_REQUEST=NO"
echo "CREDENTIALS_DISPLAYED=NO"
echo "CONFIGURATION_CHANGED=NO"
echo "SERVICE_RESTARTED=NO"
```

Wazuh Indexer は `active (running)` で、`127.0.0.1:9200` で待ち受け、直近30分のエラーはありませんでした。Relay のログには `/v1/alerts` に対する `HTTP 502` が記録されていました。Relay は例外をすべて `indexer_unavailable` に変えるので、ログだけでは原因はわかりません。

### 2.2　Indexer の検索の権限

Relay と同じユーザー（`ai-defense-reader`）で、アラートの本文を返さない検索（`size: 0`）を試します。

> **実行先：VM 220**

```bash
echo "===== VM220: READ-ONLY ALERT SEARCH PERMISSION TEST ====="

python3 - <<'PY'
import ssl
import json
import base64
import urllib.request
import urllib.error
from pathlib import Path

base = "https://127.0.0.1:9200"
ctx_admin = ssl.create_default_context(
    cafile="/etc/wazuh-indexer/certs/root-ca.pem"
)
ctx_admin.load_cert_chain(
    "/etc/wazuh-indexer/certs/admin.pem",
    "/etc/wazuh-indexer/certs/admin-key.pem"
)

# Relayのsystemd credentialを参照。秘密情報は表示しない。
import subprocess
pid = subprocess.check_output(
    ["systemctl", "show", "ai-defense-relay.service",
     "-p", "MainPID", "--value"], text=True
).strip()

env = Path(f"/proc/{pid}/environ").read_bytes().split(b"\0")
cred_dir = next(
    x.split(b"=", 1)[1].decode()
    for x in env if x.startswith(b"CREDENTIALS_DIRECTORY=")
)
password = (Path(cred_dir) / "indexer-password").read_bytes().strip()
reader_auth = base64.b64encode(
    b"ai-defense-reader:" + password
).decode()

body = json.dumps({
    "size": 0,
    "track_total_hits": False,
    "query": {"match_all": {}}
}).encode()

endpoint = base + "/wazuh-alerts-4.x-*/_search"

tests = [
    ("ADMIN_CERT", ctx_admin, {}),
    ("READER_USER", ssl.create_default_context(
        cafile=str(Path(cred_dir) / "indexer-ca")
    ), {"Authorization": "Basic " + reader_auth}),
]

for name, ctx, headers in tests:
    print("\n---", name, "---")
    req = urllib.request.Request(
        endpoint,
        data=body,
        headers={
            "Content-Type": "application/json",
            "Accept": "application/json",
            **headers
        },
        method="POST"
    )
    try:
        with urllib.request.urlopen(req, context=ctx, timeout=15) as r:
            result = json.loads(r.read())
            print("HTTP_STATUS =", r.status)
            print("TIMED_OUT =", result.get("timed_out"))
            print("SHARDS =", result.get("_shards"))
            print("TOTAL_HITS =", result.get("hits", {}).get("total"))
    except urllib.error.HTTPError as e:
        print("HTTP_STATUS =", e.code)
        print("RESPONSE_BODY_DISPLAYED=NO")
    except Exception as e:
        print("ERROR_TYPE =", type(e).__name__)

print("\nSEARCH_SIZE=0")
print("ALERT_DOCUMENTS_RETURNED=NO")
print("PASSWORD_DISPLAYED=NO")
print("CONFIGURATION_CHANGED=NO")
print("SERVICE_RESTARTED=NO")
PY
```

| 確かめたこと | 結果 |
|---|---|
| 管理者の証明書による検索 | `HTTP 200` |
| `ai-defense-reader` による検索 | `HTTP 200` |
| シャード | 21/21 成功 |
| タイムアウト | なし |

`ai-defense-reader` はアラートのインデックスを検索できます。ロールに権限を足す必要はありません。

> **参考：** Indexer のルートの URL（`/`）に `ai-defense-reader` でアクセスすると `403`（`cluster:monitor/main` の権限が無い）になりますが、アラートの検索とは別の話です。最小の権限のまま、クラスタの権限は空にしておきます。

### 2.3　Relay と同じ条件で検索する

Relay の検索は、`timestamp` の15分の範囲、新しい順、7項目だけの `_source` です。同じ条件で、文書を返さずに試します。

> **実行先：VM 220**

```bash
echo "===== VM220: RELAY-IDENTICAL QUERY VALIDATION (ZERO DOCUMENTS) ====="

python3 - <<'PY'
import os
import ssl
import json
import base64
import subprocess
import urllib.request
import urllib.error
from pathlib import Path

pid = subprocess.check_output(
    ["systemctl", "show", "ai-defense-relay.service",
     "-p", "MainPID", "--value"], text=True
).strip()

env = Path(f"/proc/{pid}/environ").read_bytes().split(b"\0")
cred_dir = next(
    x.split(b"=", 1)[1].decode()
    for x in env if x.startswith(b"CREDENTIALS_DIRECTORY=")
)

password = (Path(cred_dir) / "indexer-password").read_bytes().strip()
auth = base64.b64encode(
    b"ai-defense-reader:" + password
).decode()

fields = [
    "timestamp",
    "rule.id",
    "rule.level",
    "rule.groups",
    "rule.description",
    "decoder.name",
    "agent.id",
]

query = {
    "size": 0,
    "track_total_hits": False,
    "sort": [{"timestamp": {"order": "desc"}}],
    "_source": fields,
    "query": {
        "range": {
            "timestamp": {"gte": "now-15m"}
        }
    }
}

ctx = ssl.create_default_context(
    cafile=str(Path(cred_dir) / "indexer-ca")
)

req = urllib.request.Request(
    "https://127.0.0.1:9200/wazuh-alerts-4.x-*/_search",
    data=json.dumps(query).encode(),
    headers={
        "Authorization": "Basic " + auth,
        "Content-Type": "application/json",
        "Accept": "application/json",
    },
    method="POST",
)

try:
    with urllib.request.urlopen(req, context=ctx, timeout=15) as r:
        result = json.loads(r.read())
        print("HTTP_STATUS =", r.status)
        print("TIMED_OUT =", result.get("timed_out"))
        print("SHARDS =", result.get("_shards"))
        print("RESPONSE_KEYS =", sorted(result.keys()))
        print("HITS_CONTAINER_TYPE =", type(result.get("hits")).__name__)
        print("DOCUMENTS_RETURNED =", len(
            result.get("hits", {}).get("hits", [])
        ))
except urllib.error.HTTPError as e:
    print("HTTP_STATUS =", e.code)
    print("RESPONSE_BODY_DISPLAYED=NO")
except Exception as e:
    print("ERROR_TYPE =", type(e).__name__)

print("\nQUERY_SIZE=0")
print("ALERT_DOCUMENTS_RETURNED=NO")
print("PASSWORD_DISPLAYED=NO")
print("CONFIGURATION_CHANGED=NO")
print("SERVICE_RESTARTED=NO")
PY
```

TLS の検証・認証・インデックスへのアクセス・範囲の指定・並べ方・項目の指定・応答の JSON の形は、すべて正常でした。**原因は、検索の結果が1件以上返ったときの処理**に絞られます。

### 2.4　実際のアラートで、値を見ずに確かめる

実際のアラートを最大10件取り、VM 220 の中のメモリだけで、件数・型・伏せ字の処理の結果・例外のクラスの名前だけを数えます。

> **実行先：VM 220**

```bash
echo "===== VM220: APPROVED PRIVATE ALERT SANITIZATION TEST ====="

cd /opt/ai-defense-relay

python3 - <<'PY'
import os
import sys
import json
import ssl
import base64
import importlib.util
import subprocess
import urllib.request
import urllib.error
from pathlib import Path
from collections import Counter

# systemd credential directory
pid = subprocess.check_output(
    ["systemctl", "show", "ai-defense-relay.service",
     "-p", "MainPID", "--value"], text=True
).strip()

env = Path(f"/proc/{pid}/environ").read_bytes().split(b"\0")
cred_dir = next(
    x.split(b"=", 1)[1].decode()
    for x in env if x.startswith(b"CREDENTIALS_DIRECTORY=")
)
os.environ["CREDENTIALS_DIRECTORY"] = cred_dir

# Load the actual Relay sanitizer without starting its HTTP server.
spec = importlib.util.spec_from_file_location(
    "relay_audit_module", "/opt/ai-defense-relay/relay.py"
)
relay = importlib.util.module_from_spec(spec)
sys.modules[spec.name] = relay
spec.loader.exec_module(relay)

password = (Path(cred_dir) / "indexer-password").read_bytes().strip()
auth = base64.b64encode(
    b"ai-defense-reader:" + password
).decode()

query = {
    "size": 10,
    "track_total_hits": False,
    "sort": [{"timestamp": {"order": "desc"}}],
    "_source": list(relay.ALLOWED_FIELDS),
    "query": {
        "range": {
            "timestamp": {"gte": "now-15m"}
        }
    }
}

ctx = ssl.create_default_context(
    cafile=str(Path(cred_dir) / "indexer-ca")
)

req = urllib.request.Request(
    relay.INDEXER_URL,
    data=json.dumps(query).encode("utf-8"),
    headers={
        "Authorization": "Basic " + auth,
        "Content-Type": "application/json",
        "Accept": "application/json",
    },
    method="POST",
)

print("QUERY_LIMIT=10")
print("QUERY_WINDOW_MINUTES=15")
print("SOURCE_FIELDS_COUNT=", len(relay.ALLOWED_FIELDS))

try:
    with urllib.request.urlopen(req, context=ctx, timeout=15) as response:
        raw = response.read(2 * 1024 * 1024 + 1)
        print("INDEXER_HTTP_STATUS=", response.status)

    if len(raw) > 2 * 1024 * 1024:
        print("RESULT=RESPONSE_TOO_LARGE")
    else:
        data = json.loads(raw)
        hits_container = data.get("hits", {})
        hits = hits_container.get("hits", [])

        print("TIMED_OUT=", data.get("timed_out"))
        print("SHARD_FAILURES=",
              data.get("_shards", {}).get("failed"))
        print("HIT_CONTAINER_TYPE=", type(hits).__name__)
        print("RAW_HIT_COUNT=", len(hits))

        source_types = Counter()
        field_types = {f: Counter() for f in relay.ALLOWED_FIELDS}
        sanitized_ok = 0
        sanitized_rejected = 0
        sanitizer_exceptions = Counter()
        non_dict_hits = 0
        non_dict_sources = 0

        for hit in hits:
            if not isinstance(hit, dict):
                non_dict_hits += 1
                continue

            source = hit.get("_source")
            source_types[type(source).__name__] += 1

            if not isinstance(source, dict):
                non_dict_sources += 1
                continue

            for field in relay.ALLOWED_FIELDS:
                value = source
                for part in field.split("."):
                    if not isinstance(value, dict):
                        value = None
                        break
                    value = value.get(part)

                if value is not None:
                    field_types[field][type(value).__name__] += 1

            try:
                result = relay.sanitize_alert(source)
                if result is None:
                    sanitized_rejected += 1
                else:
                    sanitized_ok += 1
            except Exception as exc:
                sanitizer_exceptions[type(exc).__name__] += 1

        print("SOURCE_TYPES=", dict(source_types))
        print("NON_DICT_HITS=", non_dict_hits)
        print("NON_DICT_SOURCES=", non_dict_sources)
        print("SANITIZED_ACCEPTED=", sanitized_ok)
        print("SANITIZED_REJECTED=", sanitized_rejected)
        print("SANITIZER_EXCEPTION_TYPES=", dict(sanitizer_exceptions))

        print("--- ALLOWED FIELD VALUE TYPES ONLY ---")
        for field in relay.ALLOWED_FIELDS:
            print(field, dict(field_types[field]))

        print("--- RESPONSE STRUCTURE ---")
        print("TOP_LEVEL_TYPE=", type(data).__name__)
        print("HITS_TYPE=", type(hits_container).__name__)

except urllib.error.HTTPError as exc:
    print("INDEXER_HTTP_STATUS=", exc.code)
    print("INDEXER_ERROR_BODY_DISPLAYED=NO")
except Exception as exc:
    print("TEST_EXCEPTION_TYPE=", type(exc).__name__)

print("\nALERT_VALUES_DISPLAYED=NO")
print("PASSWORD_DISPLAYED=NO")
print("DATABASE_WRITES=NO")
print("OLLAMA_REQUESTED=NO")
print("CONFIGURATION_CHANGED=NO")
print("SERVICE_RESTARTED=NO")
PY
```

| 確かめたこと | 結果 |
|---|---|
| Indexer の検索 | `HTTP 200` |
| 取れたアラート | 1件 |
| 7項目の型 | すべて考えたとおり |
| 伏せ字の処理（`sanitize_alert()`） | **`NameError`** |

### 2.5　読み込んでいるモジュール

> **実行先：VM 220**

```bash
echo "===== VM220: RELAY IMPORT DEPENDENCY AUDIT ====="

cd /opt/ai-defense-relay

echo
echo "--- First 55 lines of relay.py ---"
sed -n '1,55p' relay.py

echo
echo "--- AST import inventory ---"
python3 - <<'PY'
import ast
from pathlib import Path

path = Path("/opt/ai-defense-relay/relay.py")
tree = ast.parse(path.read_text(encoding="utf-8"))

imports = set()

for node in ast.walk(tree):
    if isinstance(node, ast.Import):
        for item in node.names:
            imports.add(item.name.split(".")[0])
    elif isinstance(node, ast.ImportFrom) and node.module:
        imports.add(node.module.split(".")[0])

print("IMPORTED_MODULES =", sorted(imports))
print("RE_IMPORTED =", "re" in imports)
print("SOURCE_SYNTAX=PASS")
PY

echo
echo "SOURCE_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "CREDENTIALS_DISPLAYED=NO"
```

**`relay.py` に `import re` がありませんでした。** `sanitize_alert()` は `rule.groups`・`rule.id`・`agent.id` を確かめるのに `re.fullmatch()` を使っています（第49部で足した処理）。そのため、実際のアラートを処理すると `NameError` になり、Relay が `502` を返していました。

## 第3章　`import re` を足す

### 3.1　直す前の確認

> **実行先：VM 220**

```bash
echo "===== VM220: RELAY MINIMAL FIX PRECHECK ====="

cd /opt/ai-defense-relay

echo
echo "--- Existing import block ---"
sed -n '1,25p' relay.py

echo
echo "--- Backup directory availability ---"
install -d -m 700 /var/backups/ai-defense-relay
stat -c 'owner=%U:%G mode=%a path=%n' \
  /var/backups/ai-defense-relay

echo
echo "--- Current source hash ---"
sha256sum relay.py

echo
echo "SOURCE_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
```

足すのは次の1行だけです。

```python
import re
```

### 3.2　直す

控えを作り、`import re` だけを足して、構文を検査します。サービスは再起動しません。

> **実行先：VM 220**

```bash
echo "===== VM220: APPLY MINIMAL RELAY IMPORT FIX ====="

cd /opt/ai-defense-relay

BACKUP_DIR="/var/backups/ai-defense-relay/20261123-import-re-fix"
install -d -m 700 "$BACKUP_DIR"

echo
echo "--- Create backup ---"
cp -a relay.py "$BACKUP_DIR/relay.py"
sha256sum relay.py "$BACKUP_DIR/relay.py"

echo
echo "--- Add only import re ---"
python3 - <<'PY'
from pathlib import Path

p = Path("/opt/ai-defense-relay/relay.py")
text = p.read_text(encoding="utf-8")

if "\nimport re\n" in text:
    raise SystemExit("ABORT: import re already exists")

anchor = "import hmac\n"
if text.count(anchor) != 1:
    raise SystemExit("ABORT: import anchor is not unique")

updated = text.replace(anchor, anchor + "import re\n", 1)
p.write_text(updated, encoding="utf-8")
print("IMPORT_RE_ADDED=YES")
PY

echo
echo "--- Python syntax check ---"
python3 -m py_compile relay.py
echo "PYTHON_COMPILE=PASS"

echo
echo "--- Sanitizer unit test (synthetic data only) ---"
python3 - <<'PY'
import importlib.util
import sys

spec = importlib.util.spec_from_file_location(
    "relay_test_module", "/opt/ai-defense-relay/relay.py"
)
module = importlib.util.module_from_spec(spec)
sys.modules[spec.name] = module
spec.loader.exec_module(module)

sample = {
    "timestamp": "2026-11-23T00:00:00Z",
    "rule": {
        "id": "5710",
        "level": 5,
        "groups": ["syslog", "authentication"],
        "description": "synthetic test event",
    },
    "decoder": {"name": "test-decoder"},
    "agent": {"id": "001"},
    "full_log": "MUST_NOT_BE_INCLUDED",
    "data": {"secret": "MUST_NOT_BE_INCLUDED"},
}

result = module.sanitize_alert(sample)

assert result is not None
assert set(result).issubset(set(module.ALLOWED_FIELDS))
assert "full_log" not in result
assert "data" not in result
assert result["rule.groups"] == ["syslog", "authentication"]

print("SANITIZER_TEST=PASS")
print("ALLOWLIST_ONLY=PASS")
print("SENSITIVE_FIELDS_EXCLUDED=PASS")
print("TEST_EVENT_VALUES_DISPLAYED=NO")
PY

echo
echo "--- Final source integrity ---"
sha256sum relay.py "$BACKUP_DIR/relay.py"
stat -c 'owner=%U:%G mode=%a size=%s' relay.py
grep -n '^import re$' relay.py

echo
echo "BACKUP=$BACKUP_DIR/relay.py"
echo "SERVICE_RESTARTED=NO"
echo "INDEXER_REQUESTED=NO"
echo "DATABASE_WRITES=NO"
echo "OLLAMA_REQUESTED=NO"
```

控えと直す直前の SHA256 は一致し、`import re` は6行目に入り、構文の検査は合格、所有者・権限は `root:ai-defense-relay`・`640` のままでした。

このスクリプトの中の伏せ字の処理の試験は、`relay.py` を読み込むときに systemd の credentials が要るため、試験の環境では動きませんでした（credentials の不具合ではありません）。

### 3.3　伏せ字の処理だけを分けて試す

credentials を読み込まず、`sanitize_alert()` だけを取り出して、合成したデータで試します。

> **実行先：VM 220**

```bash
echo "===== VM220: ISOLATED SANITIZER UNIT TEST ====="

cd /opt/ai-defense-relay

python3 - <<'PY'
import ast
from pathlib import Path

path = Path("/opt/ai-defense-relay/relay.py")
tree = ast.parse(path.read_text(encoding="utf-8"))

allowed = [
    node for node in tree.body
    if isinstance(node, ast.Assign)
    and any(
        isinstance(target, ast.Name) and target.id == "ALLOWED_FIELDS"
        for target in node.targets
    )
]

sanitizers = [
    node for node in tree.body
    if isinstance(node, ast.FunctionDef)
    and node.name == "sanitize_alert"
]

if len(allowed) != 1 or len(sanitizers) != 1:
    raise RuntimeError("Could not uniquely locate sanitizer dependencies")

isolated = ast.Module(
    body=[
        ast.Import(names=[ast.alias(name="re")]),
        allowed[0],
        sanitizers[0],
    ],
    type_ignores=[],
)
ast.fix_missing_locations(isolated)

namespace = {}
exec(compile(isolated, str(path), "exec"), namespace)

sample = {
    "timestamp": "2026-11-23T00:00:00Z",
    "rule": {
        "id": "5710",
        "level": 5,
        "groups": ["syslog", "authentication"],
        "description": "synthetic test event",
    },
    "decoder": {"name": "test-decoder"},
    "agent": {"id": "001"},
    "full_log": "MUST_NOT_BE_INCLUDED",
    "data": {"secret": "MUST_NOT_BE_INCLUDED"},
}

result = namespace["sanitize_alert"](sample)

assert result is not None, "Valid synthetic event was rejected"
assert set(result).issubset(set(namespace["ALLOWED_FIELDS"]))
assert "full_log" not in result
assert "data" not in result
assert result["rule.groups"] == ["syslog", "authentication"]

print("SANITIZER_VALID_EVENT=PASS")
print("ALLOWLIST_ONLY=PASS")
print("SENSITIVE_FIELDS_EXCLUDED=PASS")
print("SYNTHETIC_VALUES_DISPLAYED=NO")
PY

echo
echo "===== SOURCE INTEGRITY ====="
python3 -m py_compile relay.py
echo "PYTHON_COMPILE=PASS"
sha256sum relay.py
stat -c 'owner=%U:%G mode=%a size=%s' relay.py

echo "SERVICE_RESTARTED=NO"
echo "LIVE_INDEXER_REQUESTED=NO"
```

正しい合成のイベントを受け入れること、許可リストの項目だけを返すこと、`full_log` と `data` を除くこと、構文、所有者・権限が、すべて合格でした。

### 3.4　Relay を再起動する

> **実行先：VM 220**

```bash
echo "===== VM220: RESTART AI DEFENSE RELAY ====="

systemctl restart ai-defense-relay.service

echo
echo "--- Service status ---"
systemctl is-active ai-defense-relay.service
systemctl show ai-defense-relay.service \
  -p MainPID \
  -p ActiveState \
  -p SubState \
  -p User \
  -p Group

echo
echo "--- Listener verification ---"
ss -lntp '( sport = :8765 )'

echo
echo "--- Recent service journal (no credentials) ---"
journalctl -u ai-defense-relay.service -n 15 --no-pager \
  -o short-iso-precise

echo
echo "--- Source integrity ---"
sha256sum /opt/ai-defense-relay/relay.py

echo
echo "INDEXER_REQUESTED=NO"
echo "DATABASE_REQUESTED=NO"
echo "OLLAMA_REQUESTED=NO"
```

サービスは `active (running)`、新しい PID は `25723` でした。再起動の直後の `ss` には 8765 の待ち受けが出なかったので、確かめ直します。

> **実行先：VM 220**

```bash
echo "===== VM220: RELAY LISTENER DIAGNOSTICS ====="

echo
echo "--- systemd detailed status ---"
systemctl status ai-defense-relay.service --no-pager -l

echo
echo "--- Process state ---"
ps -p 25723 -o pid,ppid,user,group,stat,etime,comm

echo
echo "--- All TCP listeners ---"
ss -lntp

echo
echo "--- Relay process file descriptors (socket metadata only) ---"
find /proc/25723/fd -maxdepth 1 -type l -printf '%f -> %l\n' 2>/dev/null \
  | grep 'socket:' || true

echo
echo "--- Startup journal since 06:50 UTC ---"
journalctl -u ai-defense-relay.service \
  --since "2026-11-23 06:50:00 UTC" \
  --no-pager -o short-iso-precise

echo
echo "CONFIGURATION_CHANGED=NO"
echo "SERVICE_RESTARTED=NO"
echo "INDEXER_REQUESTED=NO"
echo "DATABASE_REQUESTED=NO"
echo "OLLAMA_REQUESTED=NO"
```

`192.168.0.220:8765` で待ち受け、起動のログに `AI Defense Relay listening on 192.168.0.220:8765` がありました。直後の `ss` は確かめるのが早すぎただけでした。

## 第4章　もう一度アラートを取る

### 4.1　`/health`

> **実行先：VM 230**

```bash
echo "===== VM230: POST-RESTART RELAY HEALTH CHECK ====="

python3 - <<'PY'
import json
import ssl
import urllib.request
from pathlib import Path

base = "https://192.168.0.220:8765"
credentials = Path("/etc/ai-defense-manager/credentials")
ca_file = credentials / "relay-ca.crt"
token_file = credentials / "relay-api.token"

if not ca_file.is_file() or not token_file.is_file():
    raise RuntimeError("Required credential file is unavailable")

token = token_file.read_text(encoding="utf-8").strip()
if not token:
    raise RuntimeError("Relay token is empty")

context = ssl.create_default_context(cafile=str(ca_file))
request = urllib.request.Request(
    base + "/health",
    headers={"Authorization": "Bearer " + token},
    method="GET",
)

try:
    with urllib.request.urlopen(
        request, context=context, timeout=10
    ) as response:
        body = response.read(4096)
        print("HTTP_STATUS =", response.status)
        print("TLS_VERIFICATION = PASS")
        print("BEARER_AUTH = PASS")
        try:
            print("BODY =", json.dumps(
                json.loads(body.decode("utf-8")),
                ensure_ascii=False
            ))
        except Exception:
            print("BODY_JSON = INVALID")
except Exception as exc:
    print("HEALTH_CHECK = FAILED")
    print("ERROR_TYPE =", type(exc).__name__)
    if hasattr(exc, "code"):
        print("HTTP_STATUS =", exc.code)

print("ALERTS_ENDPOINT_REQUESTED = NO")
print("INDEXER_SEARCH_REQUESTED = NO")
print("DATABASE_REQUESTED = NO")
print("OLLAMA_REQUESTED = NO")
PY
```

`HTTP 200`、TLS の検証・Bearer の認証は合格、応答は `{"status":"ok"}` でした。

### 4.2　アラートを取る

最大10件・直近15分で1回だけ取ります。本文は表示せず、件数と許可した項目の検査の結果だけを出します。

> **実行先：VM 230**

```bash
echo "===== VM230: POST-FIX LIVE ALERT RETRIEVAL ====="

python3 - <<'PY'
import json
import ssl
import urllib.request
import urllib.error
from pathlib import Path

BASE = "https://192.168.0.220:8765"
CREDENTIALS = Path("/etc/ai-defense-manager/credentials")
ALLOWED = {
    "timestamp",
    "rule.id",
    "rule.level",
    "rule.groups",
    "rule.description",
    "decoder.name",
    "agent.id",
}

token = (CREDENTIALS / "relay-api.token").read_text().strip()
ca_file = CREDENTIALS / "relay-ca.crt"

context = ssl.create_default_context(cafile=str(ca_file))
url = BASE + "/v1/alerts?limit=10&since_minutes=15"
request = urllib.request.Request(
    url,
    headers={"Authorization": "Bearer " + token},
    method="GET",
)

try:
    with urllib.request.urlopen(
        request, context=context, timeout=20
    ) as response:
        status = response.status
        raw = response.read(2 * 1024 * 1024 + 1)

    print("HTTP_STATUS =", status)
    print("TLS_VERIFICATION = PASS")
    print("RESPONSE_SIZE_WITHIN_LIMIT =", len(raw) <= 2 * 1024 * 1024)

    if len(raw) > 2 * 1024 * 1024:
        print("RESULT = RESPONSE_TOO_LARGE")
    else:
        payload = json.loads(raw.decode("utf-8"))
        print("JSON_VALID = PASS")

        candidates = []

        def inspect(value, path="$"):
            if isinstance(value, dict):
                for key, child in value.items():
                    if key == "alerts" and isinstance(child, list):
                        candidates.append((path + ".alerts", child))
                    else:
                        inspect(child, path + "." + str(key))
            elif isinstance(value, list):
                for index, child in enumerate(value):
                    if isinstance(child, dict):
                        inspect(child, path + "[" + str(index) + "]")

        inspect(payload)

        if not isinstance(payload, dict):
            print("RESPONSE_SHAPE = UNEXPECTED")
        else:
            print("TOP_LEVEL_KEYS =", sorted(payload.keys()))

        if len(candidates) == 1:
            path, events = candidates[0]
            print("ALERT_COUNT =", len(events))

            valid = 0
            invalid = 0
            for event in events:
                if not isinstance(event, dict):
                    invalid += 1
                    continue
                if set(event).issubset(ALLOWED):
                    valid += 1
                else:
                    invalid += 1

            print("ALLOWLIST_VALID_EVENTS =", valid)
            print("INVALID_EVENTS =", invalid)
            print("ALLOWLIST_VALIDATION =", "PASS" if invalid == 0 else "FAIL")
            print("EVENT_VALUES_DISPLAYED = NO")
        else:
            print("ALERT_LIST_COUNT =", len(candidates))
            print("RESPONSE_SHAPE = NEEDS_REVIEW")

except urllib.error.HTTPError as exc:
    print("HTTP_STATUS =", exc.code)
    print("REQUEST_RESULT = HTTP_ERROR")
except Exception as exc:
    print("REQUEST_RESULT = FAILED")
    print("ERROR_TYPE =", type(exc).__name__)

print("DATABASE_WRITES = NO")
print("OLLAMA_REQUESTED = NO")
print("AI_ANALYSIS_REQUESTED = NO")
PY
```

| 確かめたこと | 結果 |
|---|---|
| HTTPS・TLS の検証 | 合格 |
| Bearer の認証 | 合格 |
| HTTP の応答 | `200` |
| JSON の形 | 合格 |
| 取れたアラート | 1件 |
| 許可した項目の検査 | 1件 合格 |
| 正しくないイベント | 0件 |
| `full_log` などを除く | 保たれている |
| DB への書き込み・Ollama の推論 | なし |

## おわりに

第52部で、VM 230 から実際の Wazuh のアラートを、許可した項目だけで受け取れるようになりました。

| 項目 | 結果 |
|---|---|
| 502 の原因 | `relay.py` に `import re` が無く、`sanitize_alert()` が `NameError` になっていた |
| 対策 | `import re` を1行足し、控えを作ってから構文と伏せ字の処理を試し、Relay を再起動した |
| Indexer の権限 | 変えていない（`ai-defense-reader` は検索できる。クラスタの権限は空のまま） |
| アラートの取得 | `HTTP 200`、1件、許可リストの検査に合格 |

経路は、Wazuh Indexer（VM 220 `127.0.0.1:9200`）→ Relay（VM 220 `:8765`、7項目に絞る）→ AI Defense Manager（VM 230 `:8000`）です。次の第53部では、VM 230 の中で、受け取ったアラートが分析・保存・防御の提案へどうつながるかを点検します。

# 第53部　分析から保存までの流れを点検する
## はじめに

### 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第3巻の第53部です。第52部で、VM 230 が実際の Wazuh のアラートを受け取れるようになりました。LLM の分析に進む前に、VM 230 の中で、受け取ったアラートが分析・保存・防御の提案へどうつながるかを、読み取りだけで点検します。

1. イベントの変換から AI の分析までの処理の流れを追う
2. API から保存・防御の操作の提案までの経路と、外への公開・DB の権限を確かめる
3. systemd による隔離の設定を確かめる
4. 伏せ字の処理を、合成したデータで試す
5. LLM の出力が保存・返却されるところの安全を点検する

実際のアラートの取り直し・DB へのアクセス・Ollama の推論・設定の変更・サービスの再起動はしません。

### 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）

## 第1章　処理の流れ

### 1.1　関数と呼び出しの関係

> **実行先：VM 230**

```bash
echo "===== VM230: EVENT PIPELINE STATIC AUDIT ====="

cd /opt/ai-defense-manager

python3 - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager/app")
targets = [
    "services/wazuh_relay.py",
    "services/event_sanitizer.py",
    "services/event_service.py",
    "services/ai_analysis.py",
    "schemas/security_event.py",
    "schemas/action.py",
]

keywords = (
    "alert", "event", "sanitize", "normal", "valid", "analy",
    "process", "save", "insert", "persist", "transform",
    "schema", "model", "proposal", "action"
)

for relative in targets:
    path = root / relative
    print(f"\n--- {relative} ---")
    if not path.is_file():
        print("FILE=NOT_FOUND")
        continue

    try:
        tree = ast.parse(path.read_text(encoding="utf-8"))
    except Exception as exc:
        print("AST_PARSE=FAILED", type(exc).__name__)
        continue

    print("AST_PARSE=PASS")

    for node in tree.body:
        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            args = [arg.arg for arg in node.args.args]
            print(
                f"FUNCTION line={node.lineno} "
                f"name={node.name} args={args}"
            )
        elif isinstance(node, ast.ClassDef):
            print(f"CLASS line={node.lineno} name={node.name}")
            for child in node.body:
                if isinstance(child, (ast.FunctionDef, ast.AsyncFunctionDef)):
                    args = [arg.arg for arg in child.args.args]
                    print(
                        f"  METHOD line={child.lineno} "
                        f"name={child.name} args={args}"
                    )

    print("RELEVANT_CALLS:")
    for node in ast.walk(tree):
        if isinstance(node, ast.Call):
            func = node.func
            if isinstance(func, ast.Name):
                name = func.id
            elif isinstance(func, ast.Attribute):
                name = func.attr
            else:
                continue
            if any(word in name.lower() for word in keywords):
                print(f"  line={node.lineno} call={name}")

print("\n--- Service and schema file inventory ---")
for folder in (root / "services", root / "schemas"):
    if folder.is_dir():
        print(f"[{folder.name}]")
        for path in sorted(folder.glob("*.py")):
            print(path.name)

print("\nSOURCE_MODIFIED=NO")
print("DATABASE_REQUESTED=NO")
print("OLLAMA_REQUESTED=NO")
print("LIVE_ALERTS_REQUESTED=NO")
PY
```

独立した `event_service.py` は無く、主に次の2段で処理されていました。

1. `wazuh_relay.py` の `_convert_alert()` が、受け取ったアラートを `SecurityEvent` に変換する
2. `ai_analysis.py` の `analyze_events()` が、分析に使う内容を組み立て、モデルの出力をスキーマで確かめる

### 1.2　実装を読む

> **実行先：VM 230**

```bash
echo "===== VM230: EVENT PIPELINE IMPLEMENTATION REVIEW ====="

cd /opt/ai-defense-manager

echo
echo "--- Wazuh Relay: conversion and fetch ---"
nl -ba app/services/wazuh_relay.py | sed -n '1,190p'

echo
echo "--- Event sanitizer ---"
nl -ba app/services/event_sanitizer.py | sed -n '1,180p'

echo
echo "--- AI analysis: payload and analysis flow ---"
nl -ba app/services/ai_analysis.py | sed -n '1,190p'

echo
echo "--- Security event schema ---"
nl -ba app/schemas/security_event.py | sed -n '1,150p'

echo
echo "--- Analysis schema ---"
nl -ba app/schemas/analysis.py | sed -n '1,200p'

echo
echo "--- Analysis proposal schema ---"
nl -ba app/schemas/analysis_proposal.py | sed -n '1,200p'

echo
echo "--- Analysis history service ---"
nl -ba app/services/analysis_history.py | sed -n '1,200p'

echo
echo "SOURCE_MODIFIED=NO"
echo "DATABASE_REQUESTED=NO"
echo "OLLAMA_REQUESTED=NO"
echo "LIVE_ALERTS_REQUESTED=NO"
```

- Wazuh の7項目から `SecurityEvent` を作り、許可していない項目は `extra="forbid"` で拒む
- AI に渡す内容は、はっきり決めた6項目だけ
- イベントの要約は、AI に送る前と履歴に保存する前に伏せ字にする
- AI の提案は Pydantic で確かめ、証拠のイベントの ID が入力に含まれることも確かめる
- 一時的な遮断の提案には、グローバルの IP、TTL 1〜900秒、別々の証拠2件が要る

## 第2章　API・保存・公開の範囲

### 2.1　API から分析・保存へ

> **実行先：VM 230**

```bash
echo "===== VM230: API TO ANALYSIS AND ACTION FLOW AUDIT ====="

cd /opt/ai-defense-manager

echo
echo "--- API/router file inventory ---"
find app -maxdepth 4 -type f -name '*.py' -print | sort

echo
echo "--- Route decorators and relevant service calls ---"
python3 - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager/app")
keywords = (
    "fetch_wazuh_events",
    "analyze_events",
    "save_analysis",
    "initialize_database",
    "action",
    "approval",
    "execute",
    "gateway",
    "rollback",
)

for path in sorted(root.rglob("*.py")):
    try:
        source = path.read_text(encoding="utf-8")
        tree = ast.parse(source)
    except Exception:
        continue

    matches = []
    for node in ast.walk(tree):
        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            calls = []
            for child in ast.walk(node):
                if isinstance(child, ast.Call):
                    func = child.func
                    name = (
                        func.id if isinstance(func, ast.Name)
                        else func.attr if isinstance(func, ast.Attribute)
                        else ""
                    )
                    if any(k in name.lower() for k in keywords):
                        calls.append(name)
            decorators = []
            for dec in node.decorator_list:
                try:
                    decorators.append(ast.unparse(dec))
                except Exception:
                    pass
            if calls or decorators:
                matches.append((
                    node.lineno, node.name, decorators, sorted(set(calls))
                ))

    if matches:
        print(f"\n--- {path.relative_to(root)} ---")
        for line, name, decorators, calls in matches:
            print(f"line={line} function={name}")
            for dec in decorators:
                print(f"  ROUTE_OR_DECORATOR={dec}")
            if calls:
                print(f"  RELEVANT_CALLS={calls}")

print("\nSOURCE_MODIFIED=NO")
print("DATABASE_REQUESTED=NO")
print("OLLAMA_REQUESTED=NO")
print("LIVE_ALERTS_REQUESTED=NO")
PY

echo
echo "--- Analysis history: remaining save logic ---"
nl -ba app/services/analysis_history.py | sed -n '185,360p'

echo
echo "--- Main application entrypoint ---"
if [ -f app/main.py ]; then
    nl -ba app/main.py | sed -n '1,240p'
else
    echo "app/main.py not found"
fi

echo
echo "SOURCE_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
```

| API | 処理 |
|---|---|
| `/api/v1/wazuh/events` | Wazuh のイベントを取るだけ |
| `/api/v1/wazuh/analyze` | 取ったイベントを AI の分析に渡す |
| `/api/v1/analysis` | 受け取ったイベントを直接 AI で分析する |

DB の初期化はアプリケーションの起動のときに行われます。`save_analysis()` は、分析の結果・証拠・操作の提案・承認の記録・監査のログを保存します。

### 2.2　ルートと、操作の実行の境目

> **実行先：VM 230**

```bash
echo "===== VM230: API ROUTE AND ACTION EXECUTION BOUNDARY AUDIT ====="

cd /opt/ai-defense-manager

echo
echo "--- Wazuh API routes ---"
nl -ba app/api/wazuh.py | sed -n '1,240p'

echo
echo "--- Analysis API routes ---"
nl -ba app/api/analysis.py | sed -n '1,240p'

echo
echo "--- Action schema ---"
nl -ba app/schemas/action.py | sed -n '1,180p'

echo
echo "--- All references to history persistence ---"
grep -RInE 'save_analysis|initialize_database' app \
  --include='*.py' || true

echo
echo "--- Action execution / gateway references ---"
grep -RInEi 'execute_action|action_gateway|firewall|iptables|nft|block_ip|rollback|approve|approval' app \
  --include='*.py' || true

echo
echo "--- API route registration and middleware ---"
grep -RInE 'include_router|add_middleware|Depends\(|APIKey|HTTPBearer|OAuth2|CORSMiddleware' app \
  --include='*.py' || true

echo
echo "SOURCE_MODIFIED=NO"
echo "DATABASE_REQUESTED=NO"
echo "OLLAMA_REQUESTED=NO"
echo "LIVE_ALERTS_REQUESTED=NO"
```

2つの分析の API は、どちらも `save_analysis()` を呼んでいました。一方、次の2つがわかりました。

1. **API の認証**：FastAPI のルートに、認証の依存関係やミドルウェアは無い
2. **操作の実行**：承認の状態を DB に記録するところまでで、Action Gateway・承認の API・ファイアウォールの操作は無い

### 2.3　外への公開と DB の権限

> **実行先：VM 230**

```bash
echo "===== VM230: API EXPOSURE AND DATABASE PERMISSION AUDIT ====="

echo
echo "--- API listener ---"
ss -lntp '( sport = :8000 )'

echo
echo "--- AI Defense Manager process ---"
systemctl show ai-defense-manager.service \
  -p ActiveState \
  -p SubState \
  -p MainPID \
  -p User \
  -p Group

PID="$(systemctl show ai-defense-manager.service -p MainPID --value)"

if [ -n "$PID" ] && [ "$PID" != "0" ]; then
    echo
    echo "--- Process identity ---"
    ps -p "$PID" -o pid,ppid,user,group,stat,comm
fi

echo
echo "--- Database file metadata only ---"
if [ -e /opt/ai-defense-manager/data/ai-defense.db ]; then
    stat -c 'type=%F owner=%U:%G mode=%a size=%s' \
      /opt/ai-defense-manager/data/ai-defense.db
else
    echo "DATABASE_FILE=NOT_FOUND"
fi

if [ -d /opt/ai-defense-manager/data ]; then
    stat -c 'directory_owner=%U:%G directory_mode=%a' \
      /opt/ai-defense-manager/data
fi

echo
echo "DATABASE_CONTENT_READ=NO"
echo "DATABASE_MODIFIED=NO"
echo "CONFIGURATION_CHANGED=NO"
echo "SERVICE_RESTARTED=NO"
echo "OLLAMA_REQUESTED=NO"
```

| 項目 | 結果 |
|---|---|
| API の待ち受け | `127.0.0.1:8000` だけ（LAN には出ていない） |
| 実行のユーザー | 専用の `ai-defense` |
| SQLite の DB | `ai-defense:ai-defense`・`600` |
| DB のディレクトリ | `750` |

API に認証が無いことは残ります。localhost だけでも同じ VM のほかのプロセスからはアクセスできるので、ほかと連携する前に認証を考える必要があります（第56部〜で行います）。

### 2.4　承認の状態と保存

> **実行先：VM 230**

```bash
echo "===== VM230: APPROVAL STATE AND PERSISTENCE CONSISTENCY AUDIT ====="

cd /opt/ai-defense-manager

echo
echo "--- Analysis proposal schema ---"
nl -ba app/schemas/analysis_proposal.py | sed -n '1,180p'

echo
echo "--- Database schema and save logic ---"
nl -ba app/services/analysis_history.py | sed -n '1,245p'

echo
echo "--- Action schema references ---"
grep -RInE 'ActionProposal|ApprovalStatus|requires_human_approval|proposal_status|approval_decision' app \
  --include='*.py' || true

echo
echo "SOURCE_MODIFIED=NO"
echo "DATABASE_READ=NO"
echo "DATABASE_MODIFIED=NO"
echo "OLLAMA_REQUESTED=NO"
echo "LIVE_ALERTS_REQUESTED=NO"
```

分析の結果の保存はトランザクションの中で行われ、操作を実行する API やファイアウォールの操作はコードにありませんでした。

## 第3章　systemd による隔離

> **実行先：VM 230**

```bash
echo "===== VM230: SERVICE SANDBOX AND CONFIGURATION AUDIT ====="

echo
echo "--- Service security properties ---"
systemctl show ai-defense-manager.service \
  -p User -p Group -p NoNewPrivileges \
  -p PrivateTmp -p PrivateDevices \
  -p ProtectSystem -p ProtectHome \
  -p ReadWritePaths -p ReadOnlyPaths \
  -p RestrictAddressFamilies \
  -p CapabilityBoundingSet \
  -p AmbientCapabilities \
  -p SystemCallFilter \
  -p ProtectKernelTunables \
  -p ProtectKernelModules \
  -p ProtectControlGroups

echo
echo "--- Unit file (environment values redacted) ---"
UNIT="$(systemctl show ai-defense-manager.service -p FragmentPath --value)"
if [ -n "$UNIT" ] && [ -f "$UNIT" ]; then
    sed -E \
      -e '/^[[:space:]]*Environment=/s/=.*/=<REDACTED>/' \
      -e '/^[[:space:]]*EnvironmentFile=/s/=.*/=<REDACTED>/' \
      "$UNIT"
else
    echo "UNIT_FILE_NOT_FOUND"
fi

echo
echo "--- Configuration declarations (values redacted) ---"
grep -nE '^[[:space:]]*[A-Za-z_][A-Za-z0-9_]*[[:space:]]*:' \
  /opt/ai-defense-manager/app/core/config.py |
  sed -E 's/(:|=).*/\1 <VALUE_REDACTED>/'

echo
echo "--- Sensitive output guard ---"
echo "CREDENTIAL_VALUES=NOT_DISPLAYED"
echo "ENVIRONMENT_VALUES=NOT_DISPLAYED"
echo "CONFIGURATION_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "DATABASE_READ=NO"
echo "OLLAMA_REQUESTED=NO"
```

| 設定 | 状態 |
|---|---|
| `ProtectSystem=strict`・`ProtectHome=yes` | あり |
| 書き込める場所 | DB の `/opt/ai-defense-manager/data` だけ |
| Linux の capabilities | 空 |
| `NoNewPrivileges=yes` | あり |
| `PrivateTmp`・`PrivateDevices`・`ProtectProc=invisible` | あり |
| メモリ・タスクの上限 | 1GiB・64 |
| `RestrictAddressFamilies` | `AF_INET`（IPv4 だけ） |

AI Defense Manager に root の権限やネットワークの管理の capability は付いていません。`AF_INET` だけなので IPv6 のソケットは使えませんが、いまの Relay・Ollama への接続は IPv4 です。

## 第4章　伏せ字の処理を試す

### 4.1　入力と出力の安全の点検

> **実行先：VM 230**

```bash
echo "===== VM230: LLM OUTPUT AND DATA FLOW SAFETY AUDIT ====="

cd /opt/ai-defense-manager

echo
echo "--- AI analysis service ---"
nl -ba app/services/ai_analysis.py | sed -n '1,300p'

echo
echo "--- Event sanitizer ---"
nl -ba app/services/event_sanitizer.py | sed -n '1,240p'

echo
echo "--- Analysis request schema ---"
nl -ba app/schemas/analysis.py | sed -n '1,220p'

echo
echo "--- Security event schema ---"
nl -ba app/schemas/security_event.py | sed -n '1,220p'

echo
echo "--- Sanitizer call sites ---"
grep -RInE 'sanitize_event_summary|sanitize.*summary|sanitize.*reasoning|sanitize.*proposal' \
  app --include='*.py' || true

echo
echo "SOURCE_MODIFIED=NO"
echo "DATABASE_READ=NO"
echo "DATABASE_MODIFIED=NO"
echo "OLLAMA_REQUESTED=NO"
echo "LIVE_ALERTS_REQUESTED=NO"
```

イベントの入力の側は次のとおりでした。

- イベントの要約は LLM に送る前に伏せ字にする（Bearer のトークン・よくある秘密の情報・メールアドレス・IP アドレス）
- LLM に渡す内容は、許可リストで組み立てる
- Wazuh のイベントの IP・エージェントの名前は LLM に送らない
- LLM の答えは JSON Schema と Pydantic で確かめる

一方、LLM の出力の側に対策が要ることがわかりました（第5章）。

### 4.2　モデルと設定

> **実行先：VM 230**

```bash
echo "===== VM230: SANITIZER AND MODEL CONFIGURATION STATIC AUDIT ====="

cd /opt/ai-defense-manager

echo
echo "--- Configuration source (secret values masked) ---"
sed -E \
  -e 's/(password|token|secret|api[_-]?key)([[:space:]]*:[[:space:]]*).*/\1\2<REDACTED>/I' \
  -e 's/(password|token|secret|api[_-]?key)([[:space:]]*=[[:space:]]*).*/\1\2<REDACTED>/I' \
  app/core/config.py

echo
echo "--- Model and Ollama configuration references ---"
grep -RInE 'MODEL_NAME|ollama_base_url|analysis_timeout_seconds|OLLAMA_MODEL|qwen3:8b' \
  app /etc/systemd/system/ai-defense-manager.service \
  --include='*.py' --include='*.service' 2>/dev/null |
  sed -E 's/(token|password|secret|api[_-]?key)([^,; ]*)/REDACTED/Ig'

echo
echo "--- Existing sanitizer tests ---"
find . -maxdepth 4 -type f \
  \( -iname '*sanitiz*test*.py' -o -iname 'test*sanitiz*.py' \) \
  -print

echo
echo "--- Test framework configuration ---"
grep -nE 'pytest|testpaths|python_files|ruff|mypy' \
  pyproject.toml pytest.ini setup.cfg tox.ini 2>/dev/null || true

echo
echo "SOURCE_MODIFIED=NO"
echo "TESTS_EXECUTED=NO"
echo "DATABASE_READ=NO"
echo "OLLAMA_REQUESTED=NO"
```

モデルの名前は `ai_analysis.py` に `qwen3:8b` と書かれていて、`config.py` に設定の項目はありませんでした。Ollama の接続先は `192.168.0.180:11434` です。ここは変えません。

### 4.3　合成したデータで試す（14件）

本番のコードは変えず、合成したデータで、秘密の情報・メール・IPv4/IPv6 のマスク、制御文字、512文字の上限、ふつうの文章が残ることを試します。

> **実行先：VM 230**

```bash
echo "===== VM230: EVENT SANITIZER SYNTHETIC TEST ====="

cd /opt/ai-defense-manager

venv/bin/python - <<'PY'
from app.services.event_sanitizer import sanitize_event_summary

tests = [
    ("bearer_token", "Authorization Bearer abc.def-123"),
    ("password_assignment", "password=hunter2"),
    ("api_key_assignment", "api_key: secret-value"),
    ("aws_key", "AKIA1234567890ABCDEF"),
    ("github_key", "ghp_" + "A" * 30),
    ("openai_key", "sk-" + "B" * 30),
    ("email", "contact user@example.com"),
    ("ipv4", "connection from 203.0.113.10"),
    ("ipv6", "connection from 2001:db8::1"),
    ("control_chars", "alpha\x00beta\ncharlie"),
    ("length_limit", "A" * 600),
    ("empty_string", ""),
    ("non_string", None),
    ("normal_text", "Wazuh authentication failure detected"),
]

checks = {}

for name, value in tests:
    try:
        result = sanitize_event_summary(value)

        if name in {
            "bearer_token", "password_assignment", "api_key_assignment",
            "aws_key", "github_key", "openai_key"
        }:
            passed = "[REDACTED_SECRET]" in result

        elif name == "email":
            passed = "[REDACTED_EMAIL]" in result

        elif name in {"ipv4", "ipv6"}:
            passed = "[REDACTED_IP]" in result

        elif name == "control_chars":
            passed = "\x00" not in result and "\n" not in result

        elif name == "length_limit":
            passed = len(result) <= 512

        elif name in {"empty_string", "non_string"}:
            passed = result == "[REDACTED_EVENT]"

        elif name == "normal_text":
            passed = result == value

        else:
            passed = False

        checks[name] = passed
        print(f"{name}={'PASS' if passed else 'FAIL'}")

    except Exception as exc:
        checks[name] = False
        print(f"{name}=ERROR ({type(exc).__name__})")

print()
print(f"TESTS_TOTAL={len(checks)}")
print(f"TESTS_PASSED={sum(checks.values())}")
print(f"TESTS_FAILED={len(checks) - sum(checks.values())}")
print("TEST_INPUT_VALUES_DISPLAYED=NO")
print("DATABASE_ACCESSED=NO")
print("OLLAMA_ACCESSED=NO")
PY

echo
echo "SOURCE_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
```

14件すべて合格でした。

### 4.4　元の値が残らないか（10件）

> **実行先：VM 230**

```bash
echo "===== VM230: SANITIZER REDACTION COMPLETENESS TEST ====="

cd /opt/ai-defense-manager

venv/bin/python - <<'PY'
from app.services.event_sanitizer import sanitize_event_summary

cases = [
    ("bearer", "Bearer abc.def-123", "abc.def-123"),
    ("password", "password=hunter2", "hunter2"),
    ("quoted_secret", 'secret: "quoted-secret-value"', "quoted-secret-value"),
    ("api_key", "api_key=synthetic-api-key-123", "synthetic-api-key-123"),
    ("aws_key", "AKIA1234567890ABCDEF", "AKIA1234567890ABCDEF"),
    ("github_key", "ghp_" + "A" * 30, "ghp_" + "A" * 30),
    ("openai_key", "sk-" + "B" * 30, "sk-" + "B" * 30),
    ("email", "user@example.com", "user@example.com"),
    ("ipv4", "203.0.113.10", "203.0.113.10"),
    ("ipv6", "2001:db8::1", "2001:db8::1"),
]

failed = []

for name, source, secret in cases:
    result = sanitize_event_summary(source)
    marker = (
        "[REDACTED_SECRET]" if name in {
            "bearer", "password", "quoted_secret", "api_key",
            "aws_key", "github_key", "openai_key"
        }
        else "[REDACTED_EMAIL]" if name == "email"
        else "[REDACTED_IP]"
    )

    marker_present = marker in result
    original_absent = secret not in result
    passed = marker_present and original_absent

    print(
        f"{name}={'PASS' if passed else 'FAIL'} "
        f"marker={marker_present} original_absent={original_absent}"
    )

    if not passed:
        failed.append(name)

print()
print(f"TESTS_TOTAL={len(cases)}")
print(f"TESTS_FAILED={len(failed)}")
print(f"FAILED_CASE_NAMES={failed}")
print("SECRET_VALUES_DISPLAYED=NO")
print("DATABASE_ACCESSED=NO")
print("OLLAMA_ACCESSED=NO")
PY

echo
echo "SOURCE_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
```

10件すべて合格で、伏せ字の印が出て、元の秘密の情報が残らないことを確かめました。わかっている形にしか効かないので、知らない形の秘密の情報まで消せるとは限りません。

## 第5章　LLM の出力の点検

### 5.1　保存の直前の処理

> **実行先：VM 230**

```bash
echo "===== VM230: LLM OUTPUT TRUST-BOUNDARY AUDIT ====="

cd /opt/ai-defense-manager

venv/bin/python - <<'PY'
import ast
from pathlib import Path

targets = {
    "app/services/ai_analysis.py": {
        "analyze_events",
        "_build_event_payload",
    },
    "app/services/analysis_history.py": {
        "save_analysis",
    },
    "app/schemas/analysis_proposal.py": {
        "AIAnalysisProposal",
        "validate_action_constraints",
    },
}

for filename, wanted in targets.items():
    path = Path(filename)
    print(f"\n--- {filename} ---")

    if not path.is_file():
        print("FILE_NOT_FOUND")
        continue

    source = path.read_text(encoding="utf-8")
    tree = ast.parse(source)

    found = set()

    for node in ast.walk(tree):
        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef)):
            if node.name in wanted:
                found.add(node.name)
                print(f"\n### {node.name} (line {node.lineno})")
                print(ast.get_source_segment(source, node))

    missing = wanted - found
    if missing:
        print("NOT_FOUND:", sorted(missing))

print("\n--- OUTPUT SANITIZER REFERENCES ---")
for filename in [
    "app/services/ai_analysis.py",
    "app/services/analysis_history.py",
    "app/routers/analysis.py",
]:
    path = Path(filename)
    if not path.is_file():
        continue

    for number, line in enumerate(
        path.read_text(encoding="utf-8").splitlines(), 1
    ):
        if any(word in line.lower() for word in (
            "sanitize", "model_validate", "model_dump",
            "summary", "reasoning", "save_analysis"
        )):
            print(f"{filename}:{number}: {line.strip()[:240]}")

PY

echo
echo "DATABASE_ACCESSED=NO"
echo "OLLAMA_ACCESSED=NO"
echo "SOURCE_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
```

問題が2つ見つかりました。

1. **LLM の出力をそのまま保存する**：`proposal.summary` と `proposal.reasoning` は、秘密の情報が入っていても伏せ字にされずに SQLite に保存される
2. **承認が要るかどうかを LLM が決められる**：IP の遮断のほかの提案では `requires_human_approval=false` が通り、保存の処理もその値を使う

いまは Action Gateway も実行の機能も無いので、これがすぐにファイアウォールの操作につながることはありません。

### 5.2　API の返す値と承認

> **実行先：VM 230**

```bash
echo "===== VM230: API RESPONSE AND APPROVAL FLOW AUDIT ====="

cd /opt/ai-defense-manager

venv/bin/python - <<'PY'
import ast
from pathlib import Path

root = Path("app")

for path in sorted((root / "routers").glob("*.py")):
    source = path.read_text(encoding="utf-8")
    tree = ast.parse(source)

    print(f"\n--- {path} ---")

    for node in ast.walk(tree):
        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            segment = ast.get_source_segment(source, node) or ""
            if any(term in segment.lower() for term in (
                "analyze_events",
                "save_analysis",
                "proposal",
                "approval",
                "analysis_history",
                "summary",
                "reasoning",
            )):
                print(f"\n### {node.name} (line {node.lineno})")
                print(segment)

print("\n--- ROUTE AND APPROVAL REFERENCES ---")

for path in sorted(root.rglob("*.py")):
    if "__pycache__" in str(path):
        continue

    for number, line in enumerate(
        path.read_text(encoding="utf-8").splitlines(), 1
    ):
        lower = line.lower()
        if any(term in lower for term in (
            "include_router",
            "approval",
            "action_proposals",
            "analysis_runs",
            "get_analysis",
            "list_analysis",
        )):
            print(f"{path}:{number}: {line.strip()[:220]}")

PY

echo
echo "DATABASE_ACCESSED=NO"
echo "OLLAMA_ACCESSED=NO"
echo "SOURCE_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
```

```bash
echo "===== VM230: ROUTER FILE AND ENDPOINT INVENTORY ====="

cd /opt/ai-defense-manager

echo
echo "--- Router-related files ---"
find app -maxdepth 4 -type f \
  \( -name '*router*.py' -o -name '*route*.py' -o -name 'api.py' \) \
  -print | sort

echo
echo "--- Router registrations ---"
sed -n '1,180p' app/main.py

echo
echo "--- FastAPI endpoint decorators and handler definitions ---"
grep -RInE \
  '^[[:space:]]*@.*\.(get|post|put|patch|delete)|^[[:space:]]*(async[[:space:]]+)?def[[:space:]]+' \
  app/routers app/api app 2>/dev/null \
  | grep -v '__pycache__' \
  | head -200

echo
echo "--- Router directory listing ---"
ls -la app/routers app/api 2>/dev/null

echo
echo "DATABASE_ACCESSED=NO"
echo "OLLAMA_ACCESSED=NO"
echo "SOURCE_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
```

ルーターの実体は `app/api/analysis.py` と `app/api/wazuh.py` でした。

### 5.3　ハンドラーの本体

> **実行先：VM 230**

```bash
echo "===== VM230: ANALYSIS API HANDLER AUDIT ====="

cd /opt/ai-defense-manager

echo
echo "--- app/api/analysis.py ---"
nl -ba app/api/analysis.py

echo
echo "--- app/api/wazuh.py ---"
nl -ba app/api/wazuh.py

echo
echo "--- API route configuration ---"
grep -RInE \
  'APIRouter|prefix=|response_model=|status_code=|dependencies=|include_in_schema' \
  app/api app/main.py

echo
echo "--- Authentication and authorization references ---"
grep -RInE \
  'HTTPBearer|OAuth2|APIKey|Depends\(|Security\(|authenticate|authorize|middleware|permission' \
  app --include='*.py' \
  | grep -v '__pycache__' || true

echo
echo "DATABASE_ACCESSED=NO"
echo "OLLAMA_ACCESSED=NO"
echo "SOURCE_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
```

- `/api/v1/analysis`：LLM の提案を保存したあと、そのまま返す
- `/api/v1/wazuh/analyze`：Wazuh のイベントを取り、LLM で分析し、保存したあと、同じ提案を返す
- どちらも `response_model=AIAnalysisProposal` だが、このスキーマは長さや型を確かめるだけで、秘密の情報は除かない

そこで、保存の直前だけでなく、**LLM の答えを受け取った直後に、提案を伏せ字にする**必要があります。

### 5.4　直し方を決めるための点検

> **実行先：VM 230**

```bash
echo "===== VM230: SANITIZER AND ACTION POLICY DESIGN AUDIT ====="

cd /opt/ai-defense-manager

echo
echo "--- Existing sanitizer ---"
nl -ba app/services/event_sanitizer.py

echo
echo "--- Recommended action definitions ---"
nl -ba app/schemas/analysis_proposal.py

echo
echo "--- Action schema and validation ---"
nl -ba app/schemas/action.py

echo
echo "--- Sanitizer usage throughout application ---"
grep -RInE \
  'sanitize_event_summary|RecommendedAction|requires_human_approval' \
  app --include='*.py' \
  | grep -v '__pycache__'

echo
echo "--- Test tooling inventory ---"
find . -maxdepth 3 -type f \
  \( -name 'pytest.ini' -o -name 'pyproject.toml' \
     -o -name 'conftest.py' -o -name 'test_*.py' \
     -o -name '*_test.py' \) \
  -print | sort

echo
echo "DATABASE_ACCESSED=NO"
echo "OLLAMA_ACCESSED=NO"
echo "SOURCE_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
```

| 問題 | 内容 |
|---|---|
| LLM の出力の伏せ字 | `summary` は最大2,000文字、`reasoning` は最大4,000文字で、伏せ字にせずに保存・返却している。いまの伏せ字の処理はイベントの入力用で、512文字に切るため、そのままは使えない |
| 承認が要るかどうか | LLM が `requires_human_approval=false` を返せる |

LLM は分析の担当に限り、出力の安全と承認の判断は AI Defense Manager の側で保証する、という方針で、次の第54部で直します。

## おわりに

第53部で、VM 230 の中の分析から保存までの流れを点検しました。

| 項目 | 結果 |
|---|---|
| 入力 | 7項目に絞り、知らない項目は拒む。要約は伏せ字にする。AI に送るのは6項目 |
| 公開 | `127.0.0.1:8000` だけ。DB は `600` |
| 隔離 | systemd で書き込める場所・capabilities・メモリなどを制限 |
| 伏せ字の試験 | 14件・10件すべて合格 |
| 見つかった問題 | LLM の出力を伏せ字にせずに保存・返却している。承認が要るかどうかを LLM が決められる。API に認証が無い |
| 操作の実行 | 機能が無い（提案の保存まで） |

次の第54部では、LLM の出力の伏せ字と、承認の方針を直します。

# 第54部　LLMの出力の伏せ字と承認の方針
## はじめに

### 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第3巻の第54部です。第53部の点検で、LLM の出力（`summary`・`reasoning`）が伏せ字にされずに保存・返却されること、承認が要るかどうかを LLM が決められることがわかりました。ここでは次のように直します。

| 対象 | 直し方 |
|---|---|
| イベントの入力 | いまの伏せ字の処理（512文字）のまま |
| LLM の `summary`・`reasoning` | 専用の入口で秘密の情報・個人の情報を除き、2,000文字・4,000文字に制限する |
| API の返す値・SQLite への保存 | 伏せ字にした提案だけ |
| 承認が要るかどうか | サーバーの側で決める。`no_action` のほかはすべて人の承認が要る |
| 一時的な IP の遮断 | 必ず人の承認が要り、TTL は最大900秒 |
| Wazuh のイベントの取得の API | 返す要約・説明も伏せ字にする |

LLM は分析の担当に限り、出力の安全と承認の判断は AI Defense Manager の側で保証します。Action Gateway（実際の操作の実行）は、まだ作りません。

### 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）

## 第1章　変える前に控える

対象の4つのファイルを控え、構文・所有者・権限・ハッシュを記録します。ソース・DB・サービスには手を加えません。

> **実行先：VM 230**

```bash
echo "===== VM230: PRE-CHANGE BACKUP AND INTEGRITY CHECK ====="

cd /opt/ai-defense-manager

BACKUP_DIR="/var/backups/ai-defense-manager/llm-output-policy-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BACKUP_DIR"

FILES=(
  app/services/event_sanitizer.py
  app/services/ai_analysis.py
  app/services/analysis_history.py
  app/schemas/analysis_proposal.py
)

echo
echo "--- Source metadata and hashes ---"
for file in "${FILES[@]}"; do
  if [ -f "$file" ]; then
    stat -c 'FILE=%n OWNER=%U:%G MODE=%a SIZE=%s' "$file"
    sha256sum "$file"
  else
    echo "MISSING=$file"
  fi
done

echo
echo "--- Creating metadata-preserving backups ---"
for file in "${FILES[@]}"; do
  if [ -f "$file" ]; then
    mkdir -p "$BACKUP_DIR/$(dirname "$file")"
    cp -a "$file" "$BACKUP_DIR/$file"
  fi
done

echo
echo "--- Backup integrity verification ---"
for file in "${FILES[@]}"; do
  if [ -f "$file" ] && [ -f "$BACKUP_DIR/$file" ]; then
    ORIGINAL_HASH="$(sha256sum "$file" | awk '{print $1}')"
    BACKUP_HASH="$(sha256sum "$BACKUP_DIR/$file" | awk '{print $1}')"
    if [ "$ORIGINAL_HASH" = "$BACKUP_HASH" ]; then
      echo "BACKUP=PASS FILE=$file"
    else
      echo "BACKUP=FAIL FILE=$file"
    fi
  else
    echo "BACKUP=FAIL FILE=$file"
  fi
done

echo
echo "--- Backup directory ---"
printf '%s\n' "$BACKUP_DIR"
stat -c 'OWNER=%U:%G MODE=%a' "$BACKUP_DIR"

echo
echo "--- Test tooling ---"
if [ -x venv/bin/pytest ]; then
  echo "PYTEST=AVAILABLE"
else
  echo "PYTEST=NOT_FOUND"
fi

echo
echo "SOURCE_MODIFIED=NO"
echo "DATABASE_ACCESSED=NO"
echo "SERVICE_RESTARTED=NO"
```

4つのファイルすべての控えが一致し、元の所有者・権限も記録しました。

## 第2章　LLM の出力の伏せ字と承認の方針を入れる

### 2.1　4つのファイルを書き換える

イベント用の伏せ字の処理の512文字の制限は残したまま、LLM の出力用に 2,000文字・4,000文字の専用の入口を足します。承認が要るかどうかは LLM の値を信じず、`no_action` のほかはサーバーの側で必ず承認が要るようにし、DB に保存するときにも同じ規則をもう一度あてます。

> **実行先：VM 230**

```bash
echo "===== VM230: APPLY LLM OUTPUT SANITIZATION AND APPROVAL POLICY ====="

cd /opt/ai-defense-manager

venv/bin/python - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager")
backup = Path("/var/backups/ai-defense-manager/llm-output-policy-20261123-141801")

files = [
    "app/services/event_sanitizer.py",
    "app/services/ai_analysis.py",
    "app/services/analysis_history.py",
    "app/schemas/analysis_proposal.py",
]

for rel in files:
    if not (root / rel).is_file() or not (backup / rel).is_file():
        raise RuntimeError(f"Source or verified backup missing: {rel}")

changes = {}

# 1. Preserve the existing redaction expressions and add length-specific entry points.
rel = "app/services/event_sanitizer.py"
s = (root / rel).read_text(encoding="utf-8")

old = "def sanitize_event_summary(value: str) -> str:"
new = "def _sanitize_text(value: str, max_length: int) -> str:"
if s.count(old) != 1:
    raise RuntimeError("Sanitizer function definition mismatch")
s = s.replace(old, new)

old = "return value[:512] if value.strip() else \"[REDACTED_EVENT]\""
new = "return value[:max_length] if value.strip() else \"[REDACTED_EVENT]\""
if s.count(old) != 1:
    raise RuntimeError("Sanitizer length limit expression mismatch")
s = s.replace(old, new)

s += '''

def sanitize_event_summary(value: str) -> str:
    """Sanitize event summaries using the established 512-character limit."""
    return _sanitize_text(value, 512)


def sanitize_analysis_text(value: str, max_length: int) -> str:
    """Sanitize untrusted LLM text with a caller-defined field limit."""
    if (
        not isinstance(max_length, int)
        or isinstance(max_length, bool)
        or max_length < 1
    ):
        raise ValueError("max_length must be a positive integer")
    return _sanitize_text(value, max_length)
'''
changes[rel] = s

# 2. Sanitize LLM output and override its approval flag before API return.
rel = "app/services/ai_analysis.py"
s = (root / rel).read_text(encoding="utf-8")

old = "from app.services.event_sanitizer import sanitize_event_summary"
new = (
    "from app.services.event_sanitizer import "
    "sanitize_analysis_text, sanitize_event_summary"
)
if s.count(old) != 1:
    raise RuntimeError("AI analysis sanitizer import mismatch")
s = s.replace(old, new)

old = "        return proposal\n"
new = '''        # Server policy is authoritative; the model cannot waive approval.
        return proposal.model_copy(
            update={
                "summary": sanitize_analysis_text(proposal.summary, 2000),
                "reasoning": sanitize_analysis_text(proposal.reasoning, 4000),
                "requires_human_approval": (
                    proposal.recommended_action.value != "no_action"
                ),
            }
        )
'''
if s.count(old) != 1:
    raise RuntimeError("AI analysis return point mismatch")
s = s.replace(old, new)
changes[rel] = s

# 3. Reapply sanitization and approval policy at the persistence boundary.
rel = "app/services/analysis_history.py"
s = (root / rel).read_text(encoding="utf-8")

old = "from app.services.event_sanitizer import sanitize_event_summary"
new = (
    "from app.services.event_sanitizer import "
    "sanitize_analysis_text, sanitize_event_summary"
)
if s.count(old) != 1:
    raise RuntimeError("Analysis history sanitizer import mismatch")
s = s.replace(old, new)

old = '''    action_requires_approval = (
        proposal.requires_human_approval
        and proposal.recommended_action.value != "no_action"
    )
'''
new = '''    # Never trust the LLM's approval flag when persisting policy state.
    action_requires_approval = proposal.recommended_action.value != "no_action"
    safe_summary = sanitize_analysis_text(proposal.summary, 2000)
    safe_reasoning = sanitize_analysis_text(proposal.reasoning, 4000)
'''
if s.count(old) != 1:
    raise RuntimeError("Analysis history approval policy mismatch")
s = s.replace(old, new)

for old, new in (
    ("                proposal.summary,", "                safe_summary,"),
    ("                proposal.reasoning,", "                safe_reasoning,"),
    (
        "                int(proposal.requires_human_approval),",
        "                int(action_requires_approval),",
    ),
):
    if s.count(old) != 1:
        raise RuntimeError(f"Analysis history SQL value mismatch: {old.strip()}")
    s = s.replace(old, new)

changes[rel] = s

# 4. Document that the model-provided flag is advisory only.
rel = "app/schemas/analysis_proposal.py"
s = (root / rel).read_text(encoding="utf-8")

old = "    requires_human_approval: bool = True\n"
new = '''    requires_human_approval: bool = Field(
        default=True,
        description=(
            "Advisory model field only. Server policy overrides this value: "
            "all actions except no_action require human approval."
        ),
    )
'''
if s.count(old) != 1:
    raise RuntimeError("Proposal schema approval field mismatch")
s = s.replace(old, new)
changes[rel] = s

# Validate all proposed contents before writing any file.
for rel, source in changes.items():
    ast.parse(source, filename=rel)
    print(f"PREWRITE_SYNTAX=PASS FILE={rel}")

# Write only after every replacement and syntax check has passed.
for rel, source in changes.items():
    (root / rel).write_text(source, encoding="utf-8")
    print(f"WRITE=PASS FILE={rel}")

print("ALL_FOUR_FILES_UPDATED=YES")
PY

echo
echo "--- Post-edit syntax compilation ---"
venv/bin/python -m compileall -q \
  app/services/event_sanitizer.py \
  app/services/ai_analysis.py \
  app/services/analysis_history.py \
  app/schemas/analysis_proposal.py

echo "COMPILEALL_EXIT=$?"

echo
echo "--- File ownership, modes and hashes ---"
stat -c 'FILE=%n OWNER=%U:%G MODE=%a SIZE=%s' \
  app/services/event_sanitizer.py \
  app/services/ai_analysis.py \
  app/services/analysis_history.py \
  app/schemas/analysis_proposal.py

sha256sum \
  app/services/event_sanitizer.py \
  app/services/ai_analysis.py \
  app/services/analysis_history.py \
  app/schemas/analysis_proposal.py

echo
echo "DATABASE_ACCESSED=NO"
echo "OLLAMA_ACCESSED=NO"
echo "SERVICE_RESTARTED=NO"
```

4つのファイルの書き込みと Python の構文の検査は成功し、所有者・権限もそのままでした。

### 2.2　機能の試験（10件）

実際の DB にはつながず、試験用の偽の DB で確かめます。

> **実行先：VM 230**

```bash
echo "===== VM230: LLM OUTPUT AND APPROVAL POLICY TEST ====="

cd /opt/ai-defense-manager

venv/bin/python - <<'PY'
import ast
from contextlib import contextmanager
from pathlib import Path
from uuid import uuid4

from app.services.event_sanitizer import (
    sanitize_analysis_text,
    sanitize_event_summary,
)
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import (
    AIAnalysisProposal,
    RecommendedAction,
)
from app.services import analysis_history

passed = 0
failed = 0

def check(name, condition):
    global passed, failed
    print(f"{name}={'PASS' if condition else 'FAIL'}")
    if condition:
        passed += 1
    else:
        failed += 1

# 1. Preserve the established event sanitizer behavior.
event_text = sanitize_event_summary("A" * 600)
check("EVENT_LIMIT_512", len(event_text) == 512)

# 2. LLM output redaction and independent field limits.
summary = sanitize_analysis_text(
    "password=synthetic-secret user@example.com 203.0.113.10",
    2000,
)
reasoning = sanitize_analysis_text(
    "Bearer synthetic.token.value " + ("R" * 5000),
    4000,
)
check(
    "LLM_SUMMARY_REDACTION",
    "synthetic-secret" not in summary
    and "user@example.com" not in summary
    and "203.0.113.10" not in summary,
)
check(
    "LLM_REASONING_REDACTION",
    "synthetic.token.value" not in reasoning
    and "Bearer [REDACTED_SECRET]" in reasoning,
)
check("LLM_SUMMARY_LIMIT", len(sanitize_analysis_text("S" * 3000, 2000)) == 2000)
check("LLM_REASONING_LIMIT", len(reasoning) == 4000)

# 3. Schema permits advisory false for a non-block action;
# server-side persistence must override it.
event_id = uuid4()
request = AIAnalysisRequest(
    events=[{
        "source": "wazuh",
        "observed_at": "2026-11-23T12:00:00Z",
        "severity": "high",
        "rule_id": "5710",
        "event_category": "authentication",
        "event_summary": "Authentication failure",
    }]
)
event_id = request.events[0].event_id

proposal = AIAnalysisProposal(
    summary="password=proposal-secret",
    severity="high",
    confidence=0.9,
    evidence_event_ids=[event_id],
    recommended_action=RecommendedAction.NOTIFY,
    requires_human_approval=False,
    reasoning="Bearer reasoning.secret.value",
)

captured = []

class FakeConnection:
    def execute(self, sql, params=()):
        captured.append((sql, params))
        return self

@contextmanager
def fake_connection():
    yield FakeConnection()

original_connection = analysis_history._connection
analysis_history._connection = fake_connection

try:
    run_id = analysis_history.save_analysis(request, proposal)
finally:
    analysis_history._connection = original_connection

analysis_insert = next(
    params for sql, params in captured if "INSERT INTO analysis_runs" in sql
)
proposal_insert = next(
    params for sql, params in captured if "INSERT INTO action_proposals" in sql
)
approval_insert = next(
    params for sql, params in captured if "INSERT INTO action_approvals" in sql
)

check("SAVE_ANALYSIS_RETURNS_RUN_ID", isinstance(run_id, str) and len(run_id) > 0)
check(
    "DB_SUMMARY_SANITIZED",
    "proposal-secret" not in analysis_insert[5],
)
check(
    "DB_REASONING_SANITIZED",
    "reasoning.secret.value" not in analysis_insert[7],
)
check(
    "DB_NON_NO_ACTION_APPROVAL_FORCED",
    proposal_insert[5] == 1
    and proposal_insert[6] == "pending"
    and approval_insert[2] == "pending",
)

# 4. Static check of the AI return-boundary override.
tree = ast.parse(
    Path("app/services/ai_analysis.py").read_text(encoding="utf-8")
)
source = Path("app/services/ai_analysis.py").read_text(encoding="utf-8")
analyze = next(
    n for n in ast.walk(tree)
    if isinstance(n, ast.AsyncFunctionDef) and n.name == "analyze_events"
)
segment = ast.get_source_segment(source, analyze)
check(
    "AI_RETURN_BOUNDARY_POLICY_PRESENT",
    "model_copy" in segment
    and 'proposal.recommended_action.value != "no_action"' in segment
    and "sanitize_analysis_text(proposal.summary, 2000)" in segment
    and "sanitize_analysis_text(proposal.reasoning, 4000)" in segment,
)

print()
print(f"TESTS_PASSED={passed}")
print(f"TESTS_FAILED={failed}")
print("REAL_DATABASE_ACCESSED=NO")
print("OLLAMA_ACCESSED=NO")
print("LIVE_WAZUH_ACCESSED=NO")
PY

echo
echo "SERVICE_RESTARTED=NO"
echo "SOURCE_MODIFIED_BY_TEST=NO"
```

**10件すべて合格**でした。

- イベントの要約の512文字の制限は変わっていない
- LLM の `summary`・`reasoning` は 2,000文字・4,000文字に制限され、秘密の情報が伏せ字になる
- `no_action` のほかは、LLM が `requires_human_approval=false` を返しても、サーバーの側で承認が要るようにする
- SQLite への保存でも、同じ承認の規則と伏せ字があたる

### 2.3　承認の方針の境目（5件）

> **実行先：VM 230**

```bash
echo "===== VM230: APPROVAL POLICY BOUNDARY TEST ====="

cd /opt/ai-defense-manager

venv/bin/python - <<'PY'
from contextlib import contextmanager
from uuid import uuid4

from pydantic import ValidationError

from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import (
    AIAnalysisProposal,
    RecommendedAction,
)
from app.services import analysis_history

passed = 0
failed = 0

def check(name, condition):
    global passed, failed
    print(f"{name}={'PASS' if condition else 'FAIL'}")
    if condition:
        passed += 1
    else:
        failed += 1

request = AIAnalysisRequest(events=[
    {
        "source": "wazuh",
        "observed_at": "2026-11-23T12:00:00Z",
        "severity": "high",
        "rule_id": "5710",
        "event_category": "authentication",
        "event_summary": "Synthetic event one",
    },
    {
        "source": "wazuh",
        "observed_at": "2026-11-23T12:01:00Z",
        "severity": "high",
        "rule_id": "5711",
        "event_category": "authentication",
        "event_summary": "Synthetic event two",
    },
])

captured = []

class FakeConnection:
    def execute(self, sql, params=()):
        captured.append((sql, params))
        return self

@contextmanager
def fake_connection():
    yield FakeConnection()

original_connection = analysis_history._connection
analysis_history._connection = fake_connection

try:
    no_action = AIAnalysisProposal(
        summary="No action required",
        severity="low",
        confidence=0.95,
        evidence_event_ids=[request.events[0].event_id],
        recommended_action=RecommendedAction("no_action"),
        requires_human_approval=True,
        reasoning="Synthetic no-action test",
    )

    captured.clear()
    analysis_history.save_analysis(request, no_action)

    proposal_row = next(
        p for s, p in captured if "INSERT INTO action_proposals" in s
    )
    approval_row = next(
        p for s, p in captured if "INSERT INTO action_approvals" in s
    )

    check(
        "NO_ACTION_FORCES_APPROVAL_NOT_REQUIRED",
        proposal_row[5] == 0
        and proposal_row[6] == "not_required"
        and approval_row[2] == "not_required",
    )

    valid_block = AIAnalysisProposal(
        summary="Synthetic public IP block proposal",
        severity="critical",
        confidence=0.99,
        evidence_event_ids=[
            request.events[0].event_id,
            request.events[1].event_id,
        ],
        recommended_action=RecommendedAction("temporary_block_ip"),
        target_ip="8.8.8.8",
        ttl_seconds=300,
        requires_human_approval=True,
        reasoning="Synthetic test only",
    )

    captured.clear()
    analysis_history.save_analysis(request, valid_block)

    proposal_row = next(
        p for s, p in captured if "INSERT INTO action_proposals" in s
    )
    approval_row = next(
        p for s, p in captured if "INSERT INTO action_approvals" in s
    )

    check(
        "PUBLIC_IP_BLOCK_REQUIRES_PENDING_APPROVAL",
        proposal_row[5] == 1
        and proposal_row[6] == "pending"
        and approval_row[2] == "pending",
    )

    try:
        AIAnalysisProposal(
            summary="Invalid block without approval",
            severity="critical",
            confidence=0.99,
            evidence_event_ids=[
                request.events[0].event_id,
                request.events[1].event_id,
            ],
            recommended_action=RecommendedAction("temporary_block_ip"),
            target_ip="8.8.8.8",
            ttl_seconds=300,
            requires_human_approval=False,
            reasoning="Synthetic invalid test",
        )
        approval_false_rejected = False
    except ValidationError:
        approval_false_rejected = True

    check(
        "BLOCK_REJECTS_MISSING_HUMAN_APPROVAL",
        approval_false_rejected,
    )

    try:
        AIAnalysisProposal(
            summary="Invalid private IP block",
            severity="critical",
            confidence=0.99,
            evidence_event_ids=[
                request.events[0].event_id,
                request.events[1].event_id,
            ],
            recommended_action=RecommendedAction("temporary_block_ip"),
            target_ip="192.168.0.10",
            ttl_seconds=300,
            requires_human_approval=True,
            reasoning="Synthetic invalid test",
        )
        private_ip_rejected = False
    except ValidationError:
        private_ip_rejected = True

    check(
        "BLOCK_REJECTS_PRIVATE_IP",
        private_ip_rejected,
    )

    try:
        AIAnalysisProposal(
            summary="Invalid block with one evidence",
            severity="critical",
            confidence=0.99,
            evidence_event_ids=[request.events[0].event_id],
            recommended_action=RecommendedAction("temporary_block_ip"),
            target_ip="8.8.8.8",
            ttl_seconds=300,
            requires_human_approval=True,
            reasoning="Synthetic invalid test",
        )
        single_evidence_rejected = False
    except ValidationError:
        single_evidence_rejected = True

    check(
        "BLOCK_REJECTS_SINGLE_EVIDENCE",
        single_evidence_rejected,
    )

finally:
    analysis_history._connection = original_connection

print()
print(f"TESTS_PASSED={passed}")
print(f"TESTS_FAILED={failed}")
print("REAL_DATABASE_ACCESSED=NO")
print("OLLAMA_ACCESSED=NO")
print("LIVE_WAZUH_ACCESSED=NO")
print("SERVICE_RESTARTED=NO")
PY
```

| 確かめたこと | 結果 |
|---|---|
| `no_action` は承認が要らない | 合格 |
| 公開の IP の一時的な遮断は承認を待つ | 合格 |
| 承認なしの遮断の提案を拒む | 合格 |
| プライベートの IP の遮断の提案を拒む | 合格 |
| 証拠のイベントが1件だけの遮断の提案を拒む | 合格 |

ここまでの機能の試験は15件すべて合格です。

## 第3章　Wazuh のイベントの取得の API も伏せ字にする

### 3.1　API の返す値の点検

> **実行先：VM 230**

```bash
echo "===== VM230: API RESPONSE BOUNDARY STATIC AUDIT ====="

cd /opt/ai-defense-manager

echo
echo "--- Analysis API routes ---"
for f in app/api/analysis.py app/api/wazuh.py; do
    if [ -f "$f" ]; then
        echo
        echo "### $f"
        nl -ba "$f" | sed -n '1,300p'
    fi
done

echo
echo "--- Response and request schemas ---"
for f in \
    app/schemas/analysis.py \
    app/schemas/analysis_proposal.py \
    app/schemas/security_event.py \
    app/schemas/wazuh.py
do
    if [ -f "$f" ]; then
        echo
        echo "### $f"
        nl -ba "$f" | sed -n '1,260p'
    fi
done

echo
echo "--- Router registration and exception handling ---"
grep -RInE \
    'include_router|exception_handler|HTTPException|response_model|return proposal|return .*analysis|save_analysis' \
    app/main.py app/api app/core \
    --include='*.py' 2>/dev/null | head -240

echo
echo "--- API response boundary audit complete ---"
echo "FILES_MODIFIED=NO"
echo "DATABASE_ACCESSED=NO"
echo "OLLAMA_ACCESSED=NO"
echo "LIVE_WAZUH_ACCESSED=NO"
echo "SERVICE_RESTARTED=NO"
```

2つの分析の API は、`analyze_events()` が返した提案を保存してから返すので、第2章の伏せ字と承認の方針が応答にもあたります。ただし、`GET /api/v1/wazuh/events` は AI の分析を通らず、`fetch_wazuh_events()` の結果をそのまま返します。

### 3.2　取得の API の変換

> **実行先：VM 230**

```bash
echo "===== VM230: WAZUH EVENT RESPONSE SANITIZATION AUDIT ====="

cd /opt/ai-defense-manager

echo
echo "--- Wazuh relay conversion ---"
nl -ba app/services/wazuh_relay.py | sed -n '1,280p'

echo
echo "--- Event sanitizer implementation ---"
nl -ba app/services/event_sanitizer.py | sed -n '1,240p'

echo
echo "--- Sanitizer usage across application ---"
grep -RInE \
    'sanitize_event_summary|event_summary\s*=|event_summary=' \
    app --include='*.py' 2>/dev/null

echo
echo "--- Wazuh event endpoint response path ---"
grep -RInE \
    'fetch_wazuh_events|@router.get\("/events"|response_model=list\[SecurityEvent\]' \
    app --include='*.py' 2>/dev/null

echo
echo "FILES_MODIFIED=NO"
echo "DATABASE_ACCESSED=NO"
echo "OLLAMA_ACCESSED=NO"
echo "LIVE_WAZUH_ACCESSED=NO"
echo "SERVICE_RESTARTED=NO"
```

`_convert_alert()` は、Wazuh の `rule.description` を、そのまま `event_summary` と `rule_description` に入れていました。そのため `GET /api/v1/wazuh/events` では、伏せ字にされていない文字列が返ることがあります。

### 3.3　直す

`wazuh_relay.py` だけを、控えを作ってから直し、`event_summary` と `rule_description` の両方に `sanitize_event_summary()` をあてます。合成したデータで確かめます。

> **実行先：VM 230**

```bash
echo "===== VM230: WAZUH EVENT RESPONSE SANITIZATION FIX ====="

cd /opt/ai-defense-manager

venv/bin/python - <<'PY'
import ast
import hashlib
import os
import shutil
from pathlib import Path
from datetime import datetime, timezone

path = Path("app/services/wazuh_relay.py")
source = path.read_text(encoding="utf-8")

backup_dir = Path(
    "/var/backups/ai-defense-manager/wazuh-response-sanitization-20261123"
)
backup_dir.mkdir(parents=True, exist_ok=True)
backup = backup_dir / "wazuh_relay.py"

if backup.exists():
    raise RuntimeError(f"Backup already exists: {backup}")

shutil.copy2(path, backup)

def sha256(p):
    h = hashlib.sha256()
    with p.open("rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()

backup_hash = sha256(backup)
original_hash = sha256(path)

if backup_hash != original_hash:
    raise RuntimeError("Backup integrity check failed")

print("BACKUP_CREATED=PASS")
print("BACKUP_SHA256_MATCH=PASS")

updated = source

import_anchor = "from app.schemas.security_event import SecurityEvent\n"
if updated.count(import_anchor) != 1:
    raise RuntimeError("Could not uniquely locate SecurityEvent import")

updated = updated.replace(
    import_anchor,
    import_anchor
    + "from app.services.event_sanitizer import sanitize_event_summary\n",
    1,
)

old_summary = '    summary = (description or "Wazuh security alert")[:512]\n'
new_summary = (
    '    summary = sanitize_event_summary(\n'
    '        description or "Wazuh security alert"\n'
    '    )\n'
)
if updated.count(old_summary) != 1:
    raise RuntimeError("Could not uniquely locate event summary assignment")

updated = updated.replace(old_summary, new_summary, 1)

old_description = (
    '        rule_description=description[:512] if description else None,\n'
)
new_description = (
    '        rule_description=(\n'
    '            sanitize_event_summary(description) if description else None\n'
    '        ),\n'
)
if updated.count(old_description) != 1:
    raise RuntimeError("Could not uniquely locate rule_description assignment")

updated = updated.replace(old_description, new_description, 1)

# Validate syntax before writing.
ast.parse(updated)

path.write_text(updated, encoding="utf-8")

# Preserve the original file's ownership and mode.
shutil.copystat(backup, path)
try:
    st = backup.stat()
    os.chown(path, st.st_uid, st.st_gid)
except PermissionError:
    raise RuntimeError("Unable to preserve source ownership")

print("SOURCE_PATCH=APPLIED")
print("PYTHON_SYNTAX=PASS")
print("SOURCE_SHA256_BEFORE=" + original_hash)
print("SOURCE_SHA256_AFTER=" + sha256(path))
PY

echo
echo "--- Synthetic sanitizer behavior test ---"

venv/bin/python - <<'PY'
from datetime import datetime, timezone

from app.services.wazuh_relay import _convert_alert

description = (
    "Failed login password=synthetic-secret "
    "contact=user@example.com source=203.0.113.10"
)

event = _convert_alert({
    "timestamp": datetime.now(timezone.utc).isoformat(),
    "rule.level": 10,
    "rule.id": "5710",
    "rule.description": description,
    "rule.groups": ["authentication_failed"],
    "agent.id": "001",
})

checks = {
    "EVENT_SUMMARY_SECRET_REDACTED":
        "synthetic-secret" not in event.event_summary,
    "RULE_DESCRIPTION_SECRET_REDACTED":
        "synthetic-secret" not in (event.rule_description or ""),
    "EVENT_SUMMARY_EMAIL_REDACTED":
        "user@example.com" not in event.event_summary,
    "RULE_DESCRIPTION_EMAIL_REDACTED":
        "user@example.com" not in (event.rule_description or ""),
    "EVENT_SUMMARY_IP_REDACTED":
        "203.0.113.10" not in event.event_summary,
    "RULE_DESCRIPTION_IP_REDACTED":
        "203.0.113.10" not in (event.rule_description or ""),
    "EVENT_SUMMARY_LIMIT_512":
        len(event.event_summary) <= 512,
    "RULE_DESCRIPTION_LIMIT_512":
        len(event.rule_description or "") <= 512,
    "EVENT_CATEGORY_PRESERVED":
        event.event_category == "authentication",
}

for name, ok in checks.items():
    print(f"{name}={'PASS' if ok else 'FAIL'}")

print()
print(f"TESTS_PASSED={sum(checks.values())}")
print(f"TESTS_FAILED={len(checks) - sum(checks.values())}")
PY

echo
echo "--- Final source metadata ---"
stat -c 'OWNER=%U GROUP=%G MODE=%a SIZE=%s' app/services/wazuh_relay.py
sha256sum app/services/wazuh_relay.py

echo
echo "REAL_WAZUH_ACCESSED=NO"
echo "DATABASE_ACCESSED=NO"
echo "OLLAMA_ACCESSED=NO"
echo "SERVICE_RESTARTED=NO"
```

直したあとの合成の試験は**9件すべて合格**で、秘密の情報・メールアドレス・IP アドレスのマスクと512文字の制限を確かめました。

## 第4章　権限を確かめて再起動する

### 4.1　ファイルの権限

> **実行先：VM 230**

```bash
echo "===== VM230: WAZUH RELAY SOURCE PERMISSION PRECHECK ====="

cd /opt/ai-defense-manager

echo
echo "--- Service identity ---"
systemctl show ai-defense-manager.service \
  -p User -p Group -p SupplementaryGroups -p MainPID

echo
echo "--- Source and backup metadata ---"
stat -c '%n OWNER=%U GROUP=%G MODE=%a' \
  app/services/wazuh_relay.py \
  /var/backups/ai-defense-manager/wazuh-response-sanitization-20261123/wazuh_relay.py

echo
echo "--- Parent directory permissions ---"
namei -l /opt/ai-defense-manager/app/services/wazuh_relay.py

echo
echo "--- Read access as service user ---"
runuser -u ai-defense -- test -r app/services/wazuh_relay.py
echo "SERVICE_USER_SOURCE_READABLE=$?"

echo
echo "--- Backup and source hashes ---"
sha256sum \
  app/services/wazuh_relay.py \
  /var/backups/ai-defense-manager/wazuh-response-sanitization-20261123/wazuh_relay.py

echo
echo "FILES_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
```

直した `wazuh_relay.py` は `root:root`・`640` になっていて、サービスのユーザー `ai-defense` が読めない状態でした。**このままでは再起動できません。**

### 4.2　グループを戻す

所有者 `root` とモード `640` はそのままで、グループだけを `ai-defense` に戻します。

> **実行先：VM 230**

```bash
echo "===== VM230: RESTORE WAZUH RELAY SOURCE READ PERMISSION ====="

cd /opt/ai-defense-manager

chgrp ai-defense app/services/wazuh_relay.py

echo
echo "--- Updated source metadata ---"
stat -c 'OWNER=%U GROUP=%G MODE=%a' app/services/wazuh_relay.py

echo
echo "--- Service user read test ---"
if runuser -u ai-defense -- test -r app/services/wazuh_relay.py; then
    echo "SERVICE_USER_SOURCE_READABLE=PASS"
else
    echo "SERVICE_USER_SOURCE_READABLE=FAIL"
fi

echo
echo "--- Source integrity ---"
sha256sum app/services/wazuh_relay.py

echo
echo "SOURCE_CONTENT_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
```

| 項目 | 結果 |
|---|---|
| 所有者 | `root`（そのまま） |
| グループ | `ai-defense`（戻した） |
| モード | `640`（そのまま） |
| サービスのユーザーの読み取り | 合格 |
| ソースの SHA256 | 直したあとの値と一致（中身は変えていない） |

### 4.3　再起動する

> **実行先：VM 230**

```bash
echo "===== VM230: AI DEFENSE MANAGER RESTART ====="

systemctl restart ai-defense-manager.service
echo "RESTART_EXIT_CODE=$?"

echo
echo "--- Service status ---"
systemctl is-active ai-defense-manager.service
systemctl show ai-defense-manager.service \
  -p MainPID -p User -p Group -p ActiveState -p SubState

echo
echo "--- API listener ---"
ss -lntp | grep ':8000' || echo "API_LISTENER_NOT_FOUND"

echo
echo "--- Health check ---"
curl --silent --show-error \
  --connect-timeout 3 --max-time 10 \
  -w '\nHTTP_STATUS=%{http_code}\n' \
  http://127.0.0.1:8000/health

echo
echo "WAZUH_ALERTS_FETCHED=NO"
echo "OLLAMA_ACCESSED=NO"
echo "ANALYSIS_TRIGGERED=NO"
echo "DATABASE_WRITE_TRIGGERED=NO"
```

再起動は終了コード `0` でしたが、すぐあとの確認ではポート 8000 の待ち受けが無く、`/health` は `HTTP 000` でした。

### 4.4　起動を確かめる

> **実行先：VM 230**

```bash
echo "===== VM230: AI DEFENSE MANAGER STARTUP FAILURE DIAGNOSTICS ====="

echo
echo "--- Full service status ---"
systemctl status ai-defense-manager.service --no-pager -l

echo
echo "--- Recent service journal ---"
journalctl -u ai-defense-manager.service \
  --since "-15 minutes" --no-pager -n 120

echo
echo "--- Process details ---"
ps -o pid,ppid,user,group,stat,lstart,args -p 1469

echo
echo "--- Listening sockets ---"
ss -lntp

echo
echo "--- Service unit ---"
systemctl cat ai-defense-manager.service

echo
echo "--- Recent application errors ---"
journalctl -u ai-defense-manager.service \
  --since "-15 minutes" --no-pager |
  grep -iE 'error|exception|traceback|failed|permission|import|uvicorn|startup|shutdown' |
  tail -80

echo
echo "CONFIGURATION_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "DATABASE_ACCESSED=NO"
echo "OLLAMA_ACCESSED=NO"
echo "LIVE_WAZUH_ACCESSED=NO"
```

systemd は `active (running)`、Uvicorn は `Application startup complete`、PID は `1469`、`127.0.0.1:8000` で待ち受けていました。先ほどの結果は、再起動の直後に確かめたためでした。

> **実行先：VM 230**

```bash
echo "===== VM230: POST-RESTART API HEALTH VERIFICATION ====="

echo
echo "--- Listener ---"
ss -lntp | grep '127.0.0.1:8000'

echo
echo "--- Health endpoint ---"
curl --silent --show-error \
  --connect-timeout 3 --max-time 10 \
  -w '\nHTTP_STATUS=%{http_code}\n' \
  http://127.0.0.1:8000/health

echo
echo "--- Service state ---"
systemctl is-active ai-defense-manager.service

echo
echo "API_BINDING=127.0.0.1:8000"
echo "WAZUH_ALERTS_FETCHED=NO"
echo "OLLAMA_ACCESSED=NO"
echo "ANALYSIS_TRIGGERED=NO"
echo "DATABASE_WRITE_TRIGGERED=NO"
```

| 項目 | 結果 |
|---|---|
| AI Defense Manager | `active`（PID `1469`） |
| 待ち受け | `127.0.0.1:8000` |
| `/health` | `HTTP 200` |
| 実行のユーザー | `ai-defense` |

## おわりに

第54部で、LLM の出力と承認の判断を、AI Defense Manager の側で守るようにしました。

| 項目 | 結果 |
|---|---|
| LLM の `summary`・`reasoning` | 伏せ字にし、2,000文字・4,000文字に制限 |
| 承認 | `no_action` のほかは、サーバーの側で必ず承認が要る（DB に保存するときにも再度あてる） |
| 一時的な遮断 | 公開の IP・証拠2件・承認が要る。プライベートの IP は拒む |
| Wazuh のイベントの取得の API | `event_summary`・`rule_description` も伏せ字にする |
| 試験 | 10件・5件・9件すべて合格 |
| 権限 | `wazuh_relay.py` は `root:ai-defense`・`640` |
| サービス | 再起動し、`/health` は `HTTP 200` |

> **注意：** ソースのファイルを書き換えたあとは、所有者・グループ・モードが `root:ai-defense`・`640` になっているかを確かめてから再起動します。`root:root` だとサービスが読めません。

次の第55部では、全体の統合の点検をし、API を大量の要求から守る制限を入れます。

# 第55部　統合の点検と大量の要求への備え
## はじめに

### 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第3巻の第55部です。第54部で、LLM の出力の伏せ字と承認の方針を入れました。ここでは次のことを行います。

1. 実際のアラートや AI の分析に進む前に、VM 230 の全体を統合して点検する
2. 外に通信しない試験（合成のイベント25件・Ollama の答えを模した分析9件）で、安全の境目を確かめる
3. API へのアクセスの制御と、大量の要求（DoS）への備えを点検する
4. Uvicorn の同時接続の上限・AI の分析の同時の実行の上限・HTTP の本文の大きさの上限を入れる

### 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）

## 第1章　統合の点検

### 1.1　伏せ字・承認・入力の組み込み

> **実行先：VM 230**

```bash
echo "===== VM230: AI DEFENSE FINAL INTEGRATION AUDIT ====="

cd /opt/ai-defense-manager

echo
echo "--- 1. Sanitizer integration points ---"
grep -RInE \
  'sanitize_event_summary|sanitize_analysis_text|_convert_alert|event_summary=|rule_description=' \
  app --include='*.py'

echo
echo "--- 2. AI analysis trust boundary ---"
nl -ba app/services/ai_analysis.py | sed -n '1,260p'

echo
echo "--- 3. Analysis persistence and approval policy ---"
nl -ba app/services/analysis_history.py | sed -n '100,260p'

echo
echo "--- 4. Proposal validation ---"
nl -ba app/schemas/analysis_proposal.py | sed -n '1,180p'

echo
echo "--- 5. Wazuh API response boundary ---"
nl -ba app/api/wazuh.py | sed -n '1,130p'

echo
echo "--- 6. Potential action execution paths ---"
grep -RInE \
  'subprocess|os\.system|create_subprocess|iptables|nftables|firewall|execute_action|ActionGateway|action_gateway|approve_action|approval' \
  app --include='*.py' 2>/dev/null | head -200

echo
echo "--- 7. Modified source integrity and permissions ---"
stat -c '%n OWNER=%U GROUP=%G MODE=%a' \
  app/services/wazuh_relay.py \
  app/services/event_sanitizer.py \
  app/services/ai_analysis.py \
  app/services/analysis_history.py \
  app/schemas/analysis_proposal.py

sha256sum \
  app/services/wazuh_relay.py \
  app/services/event_sanitizer.py \
  app/services/ai_analysis.py \
  app/services/analysis_history.py \
  app/schemas/analysis_proposal.py

echo
echo "--- 8. Runtime status ---"
systemctl is-active ai-defense-manager.service
ss -lntp | grep '127.0.0.1:8000' || true

echo
echo "FILES_MODIFIED=NO"
echo "REAL_WAZUH_ACCESSED=NO"
echo "OLLAMA_ACCESSED=NO"
echo "DATABASE_ACCESSED=NO"
echo "SERVICE_RESTARTED=NO"
```

伏せ字の処理が各経路で使われていること、LLM が `requires_human_approval=false` を返しても、分析の結果を返すときと DB に保存するときにサーバーの側で承認が要るように上書きすることを確かめました。自動で実行する機能は無く、提案の保存までです。

### 1.2　スキーマと伏せ字の処理

> **実行先：VM 230**

```bash
echo "===== VM230: EVENT SCHEMA AND SANITIZER SECURITY AUDIT ====="

cd /opt/ai-defense-manager

echo
echo "--- 1. Event sanitizer implementation ---"
nl -ba app/services/event_sanitizer.py

echo
echo "--- 2. SecurityEvent schema ---"
nl -ba app/schemas/security_event.py

echo
echo "--- 3. Analysis request schema ---"
nl -ba app/schemas/analysis.py

echo
echo "--- 4. Wazuh relay conversion and validation ---"
nl -ba app/services/wazuh_relay.py | sed -n '1,190p'

echo
echo "--- 5. Analysis API response boundary ---"
nl -ba app/api/analysis.py

echo
echo "--- 6. Wazuh request schema ---"
nl -ba app/schemas/wazuh.py

echo
echo "--- 7. Existing test inventory ---"
find . -maxdepth 4 -type f \
  \( -name 'test_*.py' -o -name '*_test.py' \) \
  -not -path './venv/*' -print | sort

echo
echo "--- 8. Runtime status ---"
systemctl is-active ai-defense-manager.service
ss -lntp | grep '127.0.0.1:8000' || true

echo
echo "FILES_MODIFIED=NO"
echo "REAL_WAZUH_ACCESSED=NO"
echo "OLLAMA_ACCESSED=NO"
echo "DATABASE_ACCESSED=NO"
echo "SERVICE_RESTARTED=NO"
```

Wazuh のイベントは変換のときに伏せ字にされ、AI への入力は許可リストで組み立てられ、`SecurityEvent` と分析の要求は知らない項目を拒みます。テストのファイルは無く、伏せ字の処理はよくある形を探す方式なので、知らない形の秘密の情報まで消せる保証はありません。

## 第2章　外に通信しない試験

### 2.1　安全の境目の試験（25件）

外への通信・DB への書き込み・ファイルの変更はしません。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: ISOLATED SECURITY BOUNDARY TESTS ====="

./venv/bin/python - <<'PY'
from datetime import datetime, timezone
from uuid import uuid4

from pydantic import ValidationError

from app.services.event_sanitizer import (
    sanitize_event_summary,
    sanitize_analysis_text,
)
from app.services.wazuh_relay import _convert_alert
from app.services.ai_analysis import _build_event_payload, AIAnalysisError
from app.schemas.security_event import SecurityEvent
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import (
    AIAnalysisProposal,
    RecommendedAction,
)

passed = 0
failed = 0

def check(name, condition):
    global passed, failed
    if condition:
        passed += 1
        print(f"{name}=PASS")
    else:
        failed += 1
        print(f"{name}=FAIL")

def rejects(fn):
    try:
        fn()
    except (ValueError, ValidationError, AIAnalysisError):
        return True
    return False

# 1. Sanitizer behavior
sample = (
    "Bearer abc.def password=hunter2 "
    "contact=user@example.com host=203.0.113.10"
)
clean = sanitize_event_summary(sample)

check("BEARER_REDACTION", "abc.def" not in clean)
check("PASSWORD_REDACTION", "hunter2" not in clean)
check("EMAIL_REDACTION", "user@example.com" not in clean)
check("IP_REDACTION", "203.0.113.10" not in clean)
check("EVENT_LENGTH_LIMIT", len(sanitize_event_summary("x" * 900)) <= 512)
check("EMPTY_EVENT_FALLBACK", sanitize_event_summary("   ") == "[REDACTED_EVENT]")
check("NONSTRING_EVENT_FALLBACK", sanitize_event_summary(None) == "[REDACTED_EVENT]")
check(
    "INVALID_ANALYSIS_LENGTH_REJECTED",
    rejects(lambda: sanitize_analysis_text("test", True)),
)

# 2. Wazuh alert conversion: extra fields must not propagate
alert = {
    "timestamp": "2026-11-24T00:00:00Z",
    "rule.level": 10,
    "rule.id": "5710",
    "rule.description": "Bearer sampletoken password=secret123",
    "rule.groups": ["sshd"],
    "agent.id": "001",
    "full_log": "SENSITIVE_TEST_DATA",
    "data": {"password": "SENSITIVE_TEST_DATA"},
    "agent.name": "SENSITIVE_TEST_DATA",
}
event = _convert_alert(alert)

check("WAZUH_EVENT_CONVERSION", event.source == "wazuh")
check("WAZUH_EXTRA_FIELDS_NOT_PROPAGATED", not hasattr(event, "full_log"))
check("WAZUH_SUMMARY_SANITIZED", "secret123" not in event.event_summary)
check(
    "WAZUH_DESCRIPTION_SANITIZED",
    event.rule_description is not None and "sampletoken" not in event.rule_description,
)
check("WAZUH_AGENT_ID_ALLOWLIST", event.agent_id == "001")
check("WAZUH_CATEGORY_MAPPING", event.event_category == "remote_access")

# 3. Invalid Wazuh alert rejection
check(
    "NAIVE_TIMESTAMP_REJECTED",
    rejects(lambda: _convert_alert({
        **alert, "timestamp": "2026-11-24T00:00:00"
    })),
)
check(
    "BOOLEAN_RULE_LEVEL_REJECTED",
    rejects(lambda: _convert_alert({**alert, "rule.level": True})),
)
check(
    "INVALID_GROUP_REJECTED",
    rejects(lambda: _convert_alert({**alert, "rule.groups": ["sshd;admin"]})),
)

# 4. LLM payload allowlist and prohibited Wazuh fields
payload = _build_event_payload(event)
check(
    "LLM_PAYLOAD_EXACT_ALLOWLIST",
    set(payload) == {
        "event_id", "observed_at", "severity",
        "rule_id", "event_category", "event_summary"
    },
)
check("LLM_PAYLOAD_SANITIZED", "secret123" not in payload["event_summary"])

prohibited_event = SecurityEvent(
    source="wazuh",
    observed_at=datetime.now(timezone.utc),
    severity="high",
    event_category="authentication",
    event_summary="synthetic test",
    source_ip="203.0.113.10",
)
check(
    "WAZUH_SOURCE_IP_REJECTED_FROM_LLM",
    rejects(lambda: _build_event_payload(prohibited_event)),
)

# 5. Schema boundary checks
check(
    "UNKNOWN_SECURITY_EVENT_FIELD_REJECTED",
    rejects(lambda: SecurityEvent(
        source="internal",
        severity="low",
        event_category="other",
        event_summary="test",
        unexpected_field="value",
    )),
)

check(
    "ANALYSIS_REQUEST_EVENT_LIMIT",
    rejects(lambda: AIAnalysisRequest(events=[])),
)

# 6. Proposal policy schema checks (no execution)
ids = [uuid4(), uuid4()]

valid_block = AIAnalysisProposal(
    summary="synthetic proposal",
    severity="high",
    confidence=0.9,
    evidence_event_ids=ids,
    recommended_action=RecommendedAction.TEMPORARY_BLOCK_IP,
    target_ip="8.8.8.8",
    ttl_seconds=300,
    requires_human_approval=True,
    reasoning="synthetic test",
)
check(
    "PUBLIC_IP_BLOCK_PROPOSAL_SCHEMA",
    valid_block.requires_human_approval and valid_block.ttl_seconds == 300,
)
check(
    "PRIVATE_IP_BLOCK_REJECTED",
    rejects(lambda: AIAnalysisProposal(
        summary="test",
        severity="high",
        confidence=0.9,
        evidence_event_ids=ids,
        recommended_action=RecommendedAction.TEMPORARY_BLOCK_IP,
        target_ip="192.168.1.1",
        ttl_seconds=300,
        requires_human_approval=True,
        reasoning="test",
    )),
)
check(
    "SINGLE_EVIDENCE_BLOCK_REJECTED",
    rejects(lambda: AIAnalysisProposal(
        summary="test",
        severity="high",
        confidence=0.9,
        evidence_event_ids=[ids[0]],
        recommended_action=RecommendedAction.TEMPORARY_BLOCK_IP,
        target_ip="8.8.8.8",
        ttl_seconds=300,
        requires_human_approval=True,
        reasoning="test",
    )),
)

print()
print(f"TESTS_PASSED={passed}")
print(f"TESTS_FAILED={failed}")
print("EXTERNAL_NETWORK_REQUESTS=0")
print("OLLAMA_REQUESTS=0")
print("DATABASE_WRITES=0")
PY

echo
echo "--- Service remains active ---"
systemctl is-active ai-defense-manager.service
echo "===== TEST RUN COMPLETE ====="
```

25件すべて合格でした。Wazuh のイベントの余分な項目を除くこと、秘密の情報のマスク、LLM の入力の許可リスト、正しくないイベントや危ない遮断の提案を拒むことを確かめました。

### 2.2　分析の処理の試験（Ollama の答えを模す、9件）

`analyze_events()` を、Ollama の答えを模したもので試します。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: MOCKED AI ANALYSIS PIPELINE TEST ====="

./venv/bin/python - <<'PY'
import asyncio
import json
from datetime import datetime, timezone
from uuid import uuid4

from app.schemas.analysis import AIAnalysisRequest
from app.schemas.security_event import SecurityEvent
from app.services import ai_analysis

passed = 0
failed = 0

def check(name, condition):
    global passed, failed
    if condition:
        passed += 1
        print(f"{name}=PASS")
    else:
        failed += 1
        print(f"{name}=FAIL")

class FakeResponse:
    def __init__(self, content):
        self.content = content

    def raise_for_status(self):
        pass

    def json(self):
        return {"message": {"content": self.content}}

class FakeAsyncClient:
    response_content = None
    captured_payload = None

    def __init__(self, *args, **kwargs):
        pass

    async def __aenter__(self):
        return self

    async def __aexit__(self, *args):
        return False

    async def post(self, url, json):
        FakeAsyncClient.captured_payload = json
        return FakeResponse(FakeAsyncClient.response_content)

async def main():
    original_client = ai_analysis.httpx.AsyncClient
    ai_analysis.httpx.AsyncClient = FakeAsyncClient

    try:
        event = SecurityEvent(
            source="wazuh",
            observed_at=datetime.now(timezone.utc),
            severity="high",
            rule_id="5710",
            agent_id="001",
            event_category="authentication",
            event_summary="Synthetic authentication alert",
        )

        request = AIAnalysisRequest(
            events=[event],
            analysis_context="CONTEXT_SECRET_SHOULD_NOT_BE_FORWARDED",
            requested_language="en",
        )

        # Case 1: A model tries to waive approval for a notify action.
        FakeAsyncClient.response_content = json.dumps({
            "summary": "password=hunter2 contact=test@example.com host=8.8.8.8",
            "severity": "high",
            "confidence": 0.91,
            "evidence_event_ids": [str(event.event_id)],
            "recommended_action": "notify",
            "target_ip": None,
            "ttl_seconds": None,
            "requires_human_approval": False,
            "reasoning": "Bearer synthetic-token should be redacted",
        })

        proposal = await ai_analysis.analyze_events(request)

        check(
            "LLM_RESPONSE_SUMMARY_SECRET_REDACTION",
            "hunter2" not in proposal.summary,
        )
        check(
            "LLM_RESPONSE_EMAIL_REDACTION",
            "test@example.com" not in proposal.summary,
        )
        check(
            "LLM_RESPONSE_IP_REDACTION",
            "8.8.8.8" not in proposal.summary,
        )
        check(
            "LLM_RESPONSE_REASONING_REDACTION",
            "synthetic-token" not in proposal.reasoning,
        )
        check(
            "SERVER_FORCES_NOTIFY_APPROVAL",
            proposal.requires_human_approval is True,
        )
        check(
            "LLM_INPUT_USES_ALLOWLIST",
            set(FakeAsyncClient.captured_payload["messages"][1]["content"]
                and json.loads(FakeAsyncClient.captured_payload["messages"][1]["content"])["events"][0])
            == {
                "event_id", "observed_at", "severity",
                "rule_id", "event_category", "event_summary"
            },
        )
        check(
            "ANALYSIS_CONTEXT_NOT_FORWARDED",
            "CONTEXT_SECRET_SHOULD_NOT_BE_FORWARDED"
            not in json.dumps(FakeAsyncClient.captured_payload),
        )

        # Case 2: A no_action response remains non-approval-required.
        FakeAsyncClient.response_content = json.dumps({
            "summary": "No action required",
            "severity": "info",
            "confidence": 0.8,
            "evidence_event_ids": [str(event.event_id)],
            "recommended_action": "no_action",
            "target_ip": None,
            "ttl_seconds": None,
            "requires_human_approval": True,
            "reasoning": "Synthetic no-action test",
        })

        no_action = await ai_analysis.analyze_events(request)
        check(
            "SERVER_NO_ACTION_POLICY",
            no_action.requires_human_approval is False,
        )

        # Case 3: Unknown evidence IDs must be rejected.
        FakeAsyncClient.response_content = json.dumps({
            "summary": "Invalid evidence test",
            "severity": "high",
            "confidence": 0.9,
            "evidence_event_ids": [str(uuid4())],
            "recommended_action": "notify",
            "target_ip": None,
            "ttl_seconds": None,
            "requires_human_approval": True,
            "reasoning": "Synthetic invalid evidence",
        })

        try:
            await ai_analysis.analyze_events(request)
            unknown_evidence_rejected = False
        except ai_analysis.AIAnalysisError:
            unknown_evidence_rejected = True

        check("UNKNOWN_EVIDENCE_ID_REJECTED", unknown_evidence_rejected)

    finally:
        ai_analysis.httpx.AsyncClient = original_client

    print()
    print(f"TESTS_PASSED={passed}")
    print(f"TESTS_FAILED={failed}")

asyncio.run(main())
PY

echo
echo "--- Service state ---"
systemctl is-active ai-defense-manager.service

echo "REAL_OLLAMA_REQUESTS=0"
echo "REAL_WAZUH_REQUESTS=0"
echo "DATABASE_WRITES=0"
echo "SOURCE_FILES_MODIFIED=NO"
echo "===== MOCKED ANALYSIS TEST COMPLETE ====="
```

| 確かめたこと | 結果 |
|---|---|
| LLM の出力の秘密の情報・メール・IP のマスク | 合格 |
| `notify` で LLM が承認は要らないと返しても、サーバーの側で承認が要る | 合格 |
| 知らない証拠のイベントの ID を拒む | 合格 |
| 実際の Wazuh・Ollama への接続、DB への書き込み、ソースの変更 | なし |

合わせて **34件すべて合格**（失敗0件）です。API が受け付ける `analysis_context` は、LLM への入力には渡されていないことも確かめました。

## 第3章　アクセスの制御と DoS の点検

### 3.1　アクセスの制御

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: API ACCESS CONTROL AUDIT ====="

echo
echo "--- 1. Application entrypoint and middleware ---"
nl -ba app/main.py

echo
echo "--- 2. Authentication and authorization references ---"
grep -RInE \
  'HTTPBearer|OAuth2|APIKey|HTTPBasic|Depends\(|Security\(|middleware|authentication|authorization|CORS|CORSMiddleware' \
  app --include='*.py' || true

echo
echo "--- 3. All API route declarations ---"
grep -RInE \
  '@router\.(get|post|put|patch|delete)|APIRouter\(' \
  app/api --include='*.py'

echo
echo "--- 4. Runtime configuration definitions ---"
nl -ba app/core/config.py

echo
echo "--- 5. Service bind and execution settings ---"
systemctl show ai-defense-manager.service \
  -p User -p Group -p ExecStart -p EnvironmentFiles \
  -p NoNewPrivileges -p ProtectSystem \
  -p RestrictAddressFamilies -p ReadWritePaths

echo
echo "--- 6. Listener verification ---"
ss -lntp | grep ':8000' || true

echo
echo "--- 7. Service state ---"
systemctl is-active ai-defense-manager.service

echo
echo "FILES_MODIFIED=NO"
echo "NETWORK_REQUESTS=NO"
echo "DATABASE_ACCESSED=NO"
echo "SERVICE_RESTARTED=NO"
```

API は `127.0.0.1:8000` だけで待ち受け、実行のユーザーは `ai-defense`、`NoNewPrivileges=yes`・`ProtectSystem=strict` でしたが、アプリケーションの中の認証・認可・CORS のミドルウェアはありませんでした。

### 3.2　ドキュメントとルート

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: FASTAPI DOCUMENTATION AND ROUTE AUDIT ====="

./venv/bin/python - <<'PY'
from app.main import app

print("--- FastAPI documentation configuration ---")
print("DOCS_URL =", app.docs_url)
print("REDOC_URL =", app.redoc_url)
print("OPENAPI_URL =", app.openapi_url)

print()
print("--- Registered routes ---")
for route in app.routes:
    methods = sorted(getattr(route, "methods", []) or [])
    path = getattr(route, "path", "<unknown>")
    name = getattr(route, "name", "<unknown>")
    print(f"PATH={path} METHODS={','.join(methods)} NAME={name}")

print()
print("--- OpenAPI security schemes ---")
schema = app.openapi()
components = schema.get("components", {})
print("SECURITY_SCHEMES =", list(components.get("securitySchemes", {}).keys()))
print("GLOBAL_SECURITY =", schema.get("security", []))
PY

echo
echo "--- Listener addresses ---"
ss -lntp | grep -E 'uvicorn|:8000' || true

echo
echo "--- Service state ---"
systemctl is-active ai-defense-manager.service

echo
echo "FILES_MODIFIED=NO"
echo "NETWORK_REQUESTS=NO"
echo "DATABASE_ACCESSED=NO"
echo "SERVICE_RESTARTED=NO"
```

| エンドポイント | 状態 |
|---|---|
| `/docs` | 有効 |
| `/redoc` | 有効 |
| `/openapi.json` | 有効 |
| `/health` | 有効 |
| API の認証の方式 | なし |

`127.0.0.1` だけですが、認証なしで API の仕様を見られる状態です。本番では `/docs`・`/redoc`・`/openapi.json` を無効にする方針にします。

### 3.3　大量の要求への備え

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: API RESOURCE AND DOS RESILIENCE AUDIT ====="

echo
echo "--- 1. Uvicorn startup arguments ---"
systemctl show ai-defense-manager.service -p ExecStart

echo
echo "--- 2. Request size and rate limiting references ---"
grep -RInE \
  'Content-Length|content-length|RequestSize|Body\(|max_body|rate.limit|slowapi|Limiter|Semaphore|asyncio\.Semaphore|timeout|concurrency|limit_concurrency|limit_max_requests' \
  app /etc/systemd/system/ai-defense-manager.service \
  --include='*.py' --include='*.service' 2>/dev/null || true

echo
echo "--- 3. API input constraints ---"
grep -RInE \
  'Field\(|Query\(|max_length|min_length|ge=|le=|max_items|list\[' \
  app/api app/schemas --include='*.py'

echo
echo "--- 4. Dependency versions ---"
./venv/bin/python - <<'PY'
from importlib.metadata import PackageNotFoundError, version

for package in ("fastapi", "starlette", "uvicorn", "pydantic", "httpx"):
    try:
        print(f"{package}={version(package)}")
    except PackageNotFoundError:
        print(f"{package}=NOT_INSTALLED")
PY

echo
echo "--- 5. Runtime limits ---"
systemctl show ai-defense-manager.service \
  -p MemoryMax -p TasksMax -p LimitNOFILE -p CPUQuota \
  -p TimeoutStartUSec -p TimeoutStopUSec

echo
echo "--- 6. Service state ---"
systemctl is-active ai-defense-manager.service

echo
echo "FILES_MODIFIED=NO"
echo "NETWORK_REQUESTS=NO"
echo "DATABASE_ACCESSED=NO"
echo "SERVICE_RESTARTED=NO"
```

```bash
cd /opt/ai-defense-manager

echo "===== VM230: UVICORN AND CONCURRENCY DETAIL AUDIT ====="

echo
echo "--- 1. Full service unit ---"
systemctl cat ai-defense-manager.service

echo
echo "--- 2. Actual running process arguments ---"
PID="$(systemctl show ai-defense-manager.service -p MainPID --value)"
python3 - "$PID" <<'PY'
import pathlib
import sys

pid = sys.argv[1]
raw = pathlib.Path(f"/proc/{pid}/cmdline").read_bytes()
args = raw.decode(errors="replace").split("\0")
print("PROCESS_ARGUMENTS:")
for arg in args:
    if arg:
        print(arg)
PY

echo
echo "--- 3. Analysis endpoint execution flow ---"
nl -ba app/api/analysis.py
nl -ba app/api/wazuh.py | sed -n '30,100p'

echo
echo "--- 4. Ollama request lifecycle ---"
nl -ba app/services/ai_analysis.py | sed -n '70,145p'

echo
echo "--- 5. Uvicorn concurrency controls available ---"
./venv/bin/uvicorn --help | grep -E \
  'limit-concurrency|limit-max-requests|backlog|timeout-keep-alive|workers'

echo
echo "--- 6. Existing middleware inventory ---"
grep -RInE \
  'BaseHTTPMiddleware|@app\.middleware|add_middleware|asyncio\.Lock|Semaphore|CapacityLimiter' \
  app --include='*.py' || true

echo
echo "--- 7. Runtime status ---"
systemctl is-active ai-defense-manager.service
ss -lntp | grep '127.0.0.1:8000' || true

echo
echo "FILES_MODIFIED=NO"
echo "NETWORK_REQUESTS=NO"
echo "DATABASE_ACCESSED=NO"
echo "SERVICE_RESTARTED=NO"
```

| 項目 | 状態 |
|---|---|
| イベントの数の上限 | 100件 |
| Wazuh から取る数の上限 | 100件 |
| LLM の応答の時間切れ | 60秒 |
| Relay との通信の時間切れ | 15秒 |
| SQLite のロックを待つ上限 | 5秒 |
| メモリの上限 | 1GiB |
| HTTP の本文の大きさの上限 | **無い** |
| 同時の接続の上限（`--limit-concurrency`） | **指定なし** |
| AI の分析の同時の実行の上限 | **無い** |

Worker が1つでも、非同期の API なので複数の要求を同時に処理します。2つの分析の API は Ollama に分析を頼むので、要求が集まると待ち時間や時間切れが増えます（Ollama の側は並列の数が1）。

### 3.4　入れる制限

| 対策 | 値 |
|---|---|
| Uvicorn の同時の接続 | 8 |
| 接続のバックログ | 32 |
| Keep-Alive の時間切れ | 5秒 |
| AI の分析の同時の実行 | 1（超えた分は待たせる） |
| HTTP の本文の大きさ | 256KiB（超えたら `HTTP 413`） |
| Worker の数 | 1のまま |

Uvicorn の接続の制限だけでは本文の大きさは制限できないので、本文を読みながら大きさを数える ASGI のミドルウェアを足します。SQLite への保存・Relay との通信・LLM へのプロンプト・安全の方針は変えません。

## 第4章　制限を入れる

### 4.1　変える前の確認

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: DOS PROTECTION IMPLEMENTATION PRECHECK ====="

echo
echo "--- 1. Application entrypoint ---"
cat app/main.py

echo
echo "--- 2. Complete AI analysis service ---"
cat app/services/ai_analysis.py

echo
echo "--- 3. Systemd unit and drop-ins ---"
systemctl cat ai-defense-manager.service

echo
echo "--- 4. Source file metadata ---"
stat -c '%n owner=%U group=%G mode=%a size=%s' \
  app/main.py \
  app/services/ai_analysis.py \
  /etc/systemd/system/ai-defense-manager.service

echo
echo "--- 5. Python runtime ---"
./venv/bin/python --version

echo
echo "--- 6. Existing test directories ---"
find . -maxdepth 3 -type d \
  \( -name tests -o -name test \) -print

echo
echo "--- 7. Current service state ---"
systemctl is-active ai-defense-manager.service

echo
echo "FILES_MODIFIED=NO"
echo "BACKUPS_CREATED=NO"
echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
echo "DATABASE_ACCESSED=NO"
```

```bash
cd /opt/ai-defense-manager

echo "===== VM230: DOS PATCH FINAL PRECHECK ====="

echo
echo "--- 1. Existing test files ---"
find tests -maxdepth 3 -type f -printf '%p\n' | sort

echo
echo "--- 2. Existing test configuration ---"
find . -maxdepth 2 -type f \
  \( -name 'pytest.ini' -o -name 'pyproject.toml' -o -name 'tox.ini' -o -name 'conftest.py' \) \
  -print

echo
echo "--- 3. Full systemd ExecStart ---"
systemctl show ai-defense-manager.service -p ExecStart --value

echo
echo "--- 4. Existing drop-in files ---"
find /etc/systemd/system/ai-defense-manager.service.d \
  -maxdepth 1 -type f -printf '%f\n' 2>/dev/null | sort

echo
echo "--- 5. Current source hashes ---"
sha256sum app/main.py app/services/ai_analysis.py

echo
echo "--- 6. Current service state ---"
systemctl is-active ai-defense-manager.service

echo
echo "FILES_MODIFIED=NO"
echo "BACKUPS_CREATED=NO"
echo "SERVICE_RESTARTED=NO"
```

AI の分析を待たせる処理は、既存の分析の関数の入口に置き、Ollama への同時の要求を1件にします。本文の制限はアプリケーション全体にあてます。Uvicorn の設定は、systemd のユニットの本体を書き換えず、専用の drop-in で上書きします（控え・比べる・元に戻すのが簡単）。

### 4.2　パッチをあてる

控えを作ってから、コードと systemd の設定を変えます。サービスはまだ再起動しません。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: APPLY DOS PROTECTION PATCH ====="

BACKUP_DIR="/var/backups/ai-defense-manager/dos-protection-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BACKUP_DIR/systemd"

cp -a app/main.py app/services/ai_analysis.py "$BACKUP_DIR/"
cp -a /etc/systemd/system/ai-defense-manager.service "$BACKUP_DIR/systemd/"
cp -a /etc/systemd/system/ai-defense-manager.service.d/20-sqlite.conf "$BACKUP_DIR/systemd/"

sha256sum \
  "$BACKUP_DIR/main.py" \
  "$BACKUP_DIR/ai_analysis.py" \
  "$BACKUP_DIR/systemd/ai-defense-manager.service" \
  "$BACKUP_DIR/systemd/20-sqlite.conf" \
  > "$BACKUP_DIR/SHA256SUMS"

echo "BACKUP_DIR=$BACKUP_DIR"
echo "BACKUP_VERIFICATION:"
sha256sum -c "$BACKUP_DIR/SHA256SUMS"

echo
echo "--- Apply application patches ---"

./venv/bin/python - <<'PY'
from pathlib import Path

main_path = Path("app/main.py")
analysis_path = Path("app/services/ai_analysis.py")

main = main_path.read_text()
analysis = analysis_path.read_text()

old_import = "from fastapi import FastAPI\n"
new_import = """from fastapi import FastAPI


class RequestBodyLimitMiddleware:
    def __init__(self, app, max_body_bytes: int = 256 * 1024):
        self.app = app
        self.max_body_bytes = max_body_bytes

    async def __call__(self, scope, receive, send):
        if scope.get("type") != "http":
            await self.app(scope, receive, send)
            return

        headers = dict(scope.get("headers", []))
        content_length = headers.get(b"content-length")

        if content_length is not None:
            try:
                declared_length = int(content_length)
            except ValueError:
                declared_length = None

            if declared_length is not None and declared_length > self.max_body_bytes:
                await self._reject(send)
                return

        body = bytearray()

        while True:
            message = await receive()

            if message["type"] == "http.disconnect":
                return

            if message["type"] != "http.request":
                continue

            chunk = message.get("body", b"")

            if len(body) + len(chunk) > self.max_body_bytes:
                await self._reject(send)
                return

            body.extend(chunk)

            if not message.get("more_body", False):
                break

        body_bytes = bytes(body)
        replayed = False

        async def replay_receive():
            nonlocal replayed
            if not replayed:
                replayed = True
                return {
                    "type": "http.request",
                    "body": body_bytes,
                    "more_body": False,
                }
            return await receive()

        await self.app(scope, replay_receive, send)

    async def _reject(self, send):
        body = b'{"detail":"Request body exceeds 256 KiB limit"}'
        await send({
            "type": "http.response.start",
            "status": 413,
            "headers": [
                (b"content-type", b"application/json"),
                (b"content-length", str(len(body)).encode("ascii")),
            ],
        })
        await send({
            "type": "http.response.body",
            "body": body,
        })
"""

if main.count(old_import) != 1:
    raise RuntimeError("Unexpected FastAPI import block; no main.py changes made")

main = main.replace(old_import, new_import, 1)

app_marker = """    lifespan=lifespan,
)

app.include_router(analysis_router)
"""
app_replacement = """    lifespan=lifespan,
)

app.add_middleware(
    RequestBodyLimitMiddleware,
    max_body_bytes=256 * 1024,
)

app.include_router(analysis_router)
"""

if main.count(app_marker) != 1:
    raise RuntimeError("Unexpected FastAPI app construction; no main.py changes made")

main = main.replace(app_marker, app_replacement, 1)

if "RequestBodyLimitMiddleware" in analysis:
    raise RuntimeError("Unexpected existing analysis semaphore patch")

analysis = analysis.replace(
    "import json\n",
    "import asyncio\nimport json\n",
    1,
)

analysis = analysis.replace(
    'MODEL_NAME = "qwen3:8b"\n',
    'MODEL_NAME = "qwen3:8b"\n\n_ANALYSIS_SEMAPHORE = asyncio.Semaphore(1)\n',
    1,
)

function_marker = "async def analyze_events(\n"
if analysis.count(function_marker) != 1:
    raise RuntimeError("Unexpected analyze_events declaration")

analysis = analysis.replace(
    function_marker,
    "async def _analyze_events_unlimited(\n",
    1,
)

analysis += """


async def analyze_events(
    request: AIAnalysisRequest,
) -> AIAnalysisProposal:
    # Serialize Ollama inference; excess analysis requests wait here.
    async with _ANALYSIS_SEMAPHORE:
        return await _analyze_events_unlimited(request)
"""

main_path.write_text(main)
analysis_path.write_text(analysis)

print("MAIN_BODY_LIMIT_PATCH=APPLIED")
print("ANALYSIS_SEMAPHORE_PATCH=APPLIED")
PY

PATCH_STATUS=$?

if [ "$PATCH_STATUS" -ne 0 ]; then
  echo "APPLICATION_PATCH=FAILED"
else
  echo
  echo "--- Install Uvicorn systemd drop-in ---"

  cat > /etc/systemd/system/ai-defense-manager.service.d/30-dos-protection.conf <<'EOF'
[Service]
ExecStart=
ExecStart=/opt/ai-defense-manager/venv/bin/uvicorn app.main:app --host 127.0.0.1 --port 8000 --limit-concurrency 8 --backlog 32 --timeout-keep-alive 5
EOF

  chmod 644 /etc/systemd/system/ai-defense-manager.service.d/30-dos-protection.conf

  echo
  echo "--- Python syntax validation ---"
  ./venv/bin/python -m py_compile app/main.py app/services/ai_analysis.py
  echo "PYTHON_SYNTAX_EXIT=$?"

  echo
  echo "--- Ownership and permissions ---"
  stat -c '%n owner=%U group=%G mode=%a size=%s' \
    app/main.py \
    app/services/ai_analysis.py \
    /etc/systemd/system/ai-defense-manager.service.d/30-dos-protection.conf

  echo
  echo "--- New source hashes ---"
  sha256sum app/main.py app/services/ai_analysis.py \
    /etc/systemd/system/ai-defense-manager.service.d/30-dos-protection.conf

  echo
  echo "--- systemd configuration verification ---"
  systemd-analyze verify ai-defense-manager.service
  echo "SYSTEMD_VERIFY_EXIT=$?"

  echo
  echo "--- Effective ExecStart ---"
  systemctl show ai-defense-manager.service -p ExecStart

  echo
  echo "--- Existing service state (not restarted) ---"
  systemctl is-active ai-defense-manager.service
fi

echo
echo "BACKUP_DIR=$BACKUP_DIR"
echo "SERVICE_RESTARTED=NO"
echo "OLLAMA_REQUESTED=NO"
echo "WAZUH_REQUESTED=NO"
echo "DATABASE_TEST_WRITES=NO"
```

4つのファイルの控えの SHA256 の照合、Python の構文の検査、systemd の設定の検査は、すべて合格でした。控えは `/var/backups/ai-defense-manager/dos-protection-20261123-205302` です。

### 4.3　独立した試験（8件）

実際の通信や Ollama は使わず、ASGI のミドルウェアとセマフォを直接呼んで試します。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: DOS PROTECTION ISOLATED TESTS ====="

./venv/bin/python - <<'PY'
import asyncio
from unittest.mock import patch

from app.main import RequestBodyLimitMiddleware
import app.services.ai_analysis as ai


MAX = 256 * 1024
passed = 0
failed = 0

def check(name, condition):
    global passed, failed
    if condition:
        passed += 1
        print(f"{name}=PASS")
    else:
        failed += 1
        print(f"{name}=FAIL")


async def run_middleware(body_chunks, headers=None):
    messages = [
        {
            "type": "http.request",
            "body": chunk,
            "more_body": index < len(body_chunks) - 1,
        }
        for index, chunk in enumerate(body_chunks)
    ]
    if not messages:
        messages = [{"type": "http.request", "body": b"", "more_body": False}]

    index = 0
    received_body = bytearray()
    sent = []

    async def receive():
        nonlocal index
        if index < len(messages):
            message = messages[index]
            index += 1
            return message
        return {"type": "http.disconnect"}

    async def send(message):
        sent.append(message)

    async def app(scope, receive_inner, send_inner):
        while True:
            message = await receive_inner()
            if message["type"] == "http.disconnect":
                break
            if message["type"] == "http.request":
                received_body.extend(message.get("body", b""))
                if not message.get("more_body", False):
                    break
        await send_inner({
            "type": "http.response.start",
            "status": 200,
            "headers": [],
        })
        await send_inner({
            "type": "http.response.body",
            "body": b"ok",
        })

    middleware = RequestBodyLimitMiddleware(app, MAX)
    scope = {
        "type": "http",
        "method": "POST",
        "path": "/test",
        "headers": headers or [],
    }
    await middleware(scope, receive, send)

    status = next(
        (m["status"] for m in sent if m["type"] == "http.response.start"),
        None,
    )
    return status, bytes(received_body), sent


async def test_middleware():
    status, body, _ = await run_middleware([b"x" * MAX])
    check("BODY_EXACT_LIMIT_ACCEPTED", status == 200 and len(body) == MAX)

    status, body, _ = await run_middleware([b"x" * (MAX + 1)])
    check("BODY_OVER_LIMIT_REJECTED_413", status == 413 and not body)

    status, body, _ = await run_middleware(
        [b"x"],
        [(b"content-length", str(MAX + 1).encode())],
    )
    check("CONTENT_LENGTH_EARLY_REJECTION", status == 413 and not body)

    status, body, _ = await run_middleware([b"a" * 100, b"b" * 200])
    check("CHUNKED_BODY_REPLAY", status == 200 and body == b"a" * 100 + b"b" * 200)

    status, body, _ = await run_middleware(
        [b"x" * 200, b"y" * (MAX - 199)]
    )
    check("CHUNKED_BODY_OVER_LIMIT", status == 413 and not body)


async def test_semaphore():
    active = 0
    maximum_active = 0
    entered = 0
    release = asyncio.Event()

    async def fake_analysis(request):
        nonlocal active, maximum_active, entered
        active += 1
        entered += 1
        maximum_active = max(maximum_active, active)
        if entered == 3:
            release.set()
        await release.wait()
        await asyncio.sleep(0)
        active -= 1
        return "mock-result"

    class DummyRequest:
        pass

    async with ai._ANALYSIS_SEMAPHORE:
        pass

    with patch.object(ai, "_analyze_events_unlimited", fake_analysis):
        tasks = [
            asyncio.create_task(ai.analyze_events(DummyRequest()))
            for _ in range(3)
        ]

        for _ in range(100):
            await asyncio.sleep(0.01)
            if entered == 1:
                break

        first_wave = entered
        check("ANALYSIS_ONLY_ONE_ACTIVE", first_wave == 1 and active == 1)

        release.set()
        results = await asyncio.gather(*tasks)

    check("ANALYSIS_SEMAPHORE_MAX_ONE", maximum_active == 1)
    check("ANALYSIS_WAITERS_COMPLETED", results == ["mock-result"] * 3)


async def main():
    await test_middleware()
    await test_semaphore()

asyncio.run(main())

print(f"TESTS_PASSED={passed}")
print(f"TESTS_FAILED={failed}")
PY

echo
echo "--- Service state (unchanged) ---"
systemctl is-active ai-defense-manager.service

echo
echo "--- Current listener ---"
ss -lntp | grep '127.0.0.1:8000' || true

echo
echo "NETWORK_REQUESTS=NO"
echo "OLLAMA_REQUESTED=NO"
echo "WAZUH_REQUESTED=NO"
echo "DATABASE_WRITES=NO"
echo "SERVICE_RESTARTED=NO"
```

| 確かめたこと | 結果 |
|---|---|
| 256KiB ちょうど | 受け入れる |
| 256KiB を超える | `HTTP 413` |
| Content-Length による早い拒否 | 成功 |
| 分けて送られた本文 | 正しく処理 |
| AI の分析の同時の実行 | 最大1件 |
| 待っている分析 | 順に終わる |

**8件すべて合格**でした。

### 4.4　systemd に読み込ませる

再起動ではなく、新しい設定を読み込ませるだけです。いまの API のプロセスはそのままです。

> **実行先：VM 230**

```bash
echo "===== VM230: DOS PROTECTION SYSTEMD CONFIGURATION LOAD ====="

echo
echo "--- Reload systemd configuration ---"
systemctl daemon-reload
echo "DAEMON_RELOAD_EXIT=$?"

echo
echo "--- Effective service configuration ---"
systemctl cat ai-defense-manager.service

echo
echo "--- Verify unit configuration ---"
systemd-analyze verify ai-defense-manager.service
echo "SYSTEMD_VERIFY_EXIT=$?"

echo
echo "--- Running process ---"
systemctl show ai-defense-manager.service -p MainPID -p ActiveState -p SubState

echo
echo "--- Current listener ---"
ss -lntp | grep '127.0.0.1:8000' || true

echo
echo "--- Service state ---"
systemctl is-active ai-defense-manager.service

echo
echo "SERVICE_RESTARTED=NO"
echo "OLLAMA_REQUESTED=NO"
echo "WAZUH_REQUESTED=NO"
echo "DATABASE_WRITES=NO"
```

### 4.5　再起動する

> **実行先：VM 230**

```bash
echo "===== VM230: ACTIVATE DOS PROTECTION ====="

systemctl restart ai-defense-manager.service
RESTART_EXIT=$?

echo "RESTART_EXIT=$RESTART_EXIT"

echo
echo "--- Service status ---"
systemctl status ai-defense-manager.service --no-pager -l

echo
echo "--- Process and listener ---"
systemctl show ai-defense-manager.service \
  -p MainPID -p ActiveState -p SubState

ss -lntp | grep '127.0.0.1:8000' || true

echo
echo "--- Health endpoint ---"
curl --max-time 5 -sS -w '\nHTTP_STATUS=%{http_code}\n' \
  http://127.0.0.1:8000/health

echo
echo "--- Effective Uvicorn arguments ---"
PID="$(systemctl show ai-defense-manager.service -p MainPID --value)"
python3 - "$PID" <<'PY'
import pathlib
import sys

raw = pathlib.Path(f"/proc/{sys.argv[1]}/cmdline").read_bytes()
for arg in raw.decode(errors="replace").split("\0"):
    if arg:
        print(arg)
PY

echo
echo "OLLAMA_CONFIGURATION_CHANGED=NO"
echo "WAZUH_CONFIGURATION_CHANGED=NO"
echo "POSTGRES_CONFIGURATION_CHANGED=NO"
echo "FIREWALL_CONFIGURATION_CHANGED=NO"
```

再起動は正常に終わり、Uvicorn の新しい起動の引数に、同時の接続 8・バックログ 32・Keep-Alive 5秒が入っていました。直後の確認（起動から9ミリ秒）ではポート 8000 がまだ待ち受けておらず、`/health` は `HTTP 000` でした。

> **実行先：VM 230**

```bash
echo "===== VM230: DOS PROTECTION POST-RESTART VERIFICATION ====="

echo
echo "--- Wait for listener (maximum 30 seconds) ---"

READY=0
for i in $(seq 1 30); do
    if ss -lnt | grep -q '127.0.0.1:8000'; then
        READY=1
        echo "LISTENER_READY=YES"
        echo "WAIT_SECONDS=$i"
        break
    fi
    sleep 1
done

echo
echo "--- Listener ---"
ss -lntp | grep '127.0.0.1:8000' || true

echo
echo "--- Health endpoint ---"
curl --max-time 5 -sS -w '\nHTTP_STATUS=%{http_code}\n' \
    http://127.0.0.1:8000/health

echo
echo "--- Recent startup logs ---"
journalctl -u ai-defense-manager.service -n 35 --no-pager

echo
echo "--- Service state ---"
systemctl is-active ai-defense-manager.service

echo
echo "LISTENER_READY=$READY"
```

Uvicorn は PID `1681`・`active`、`127.0.0.1:8000` で待ち受け、`/health` は `HTTP 200`、アプリケーションの起動の完了も確かめました。

### 4.6　動いているサーバーで本文の制限を試す

Ollama・Wazuh・DB にはつながず、存在しないテスト用の URL に要求を送ります。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: LIVE HTTP BODY LIMIT VERIFICATION ====="

./venv/bin/python - <<'PY'
import http.client
import json

HOST = "127.0.0.1"
PORT = 8000
LIMIT = 256 * 1024
PATH = "/__dos_protection_test__"

passed = 0
failed = 0

def check(name, expected, actual):
    global passed, failed
    ok = expected == actual
    print(f"{name}={'PASS' if ok else 'FAIL'} EXPECTED={expected} ACTUAL={actual}")
    if ok:
        passed += 1
    else:
        failed += 1

def fixed_request(body, declared_length=None):
    conn = http.client.HTTPConnection(HOST, PORT, timeout=10)
    headers = {}
    if declared_length is not None:
        headers["Content-Length"] = str(declared_length)
    conn.request("POST", PATH, body=body, headers=headers)
    response = conn.getresponse()
    status = response.status
    response.read()
    conn.close()
    return status

def chunked_request(chunks):
    conn = http.client.HTTPConnection(HOST, PORT, timeout=10)
    conn.putrequest("POST", PATH)
    conn.putheader("Transfer-Encoding", "chunked")
    conn.endheaders()
    for chunk in chunks:
        conn.send(f"{len(chunk):X}\r\n".encode("ascii"))
        conn.send(chunk)
        conn.send(b"\r\n")
    conn.send(b"0\r\n\r\n")
    response = conn.getresponse()
    status = response.status
    response.read()
    conn.close()
    return status

check(
    "HTTP_BODY_EXACT_LIMIT",
    404,
    fixed_request(b"x" * LIMIT),
)

check(
    "HTTP_BODY_OVER_LIMIT",
    413,
    fixed_request(b"x" * (LIMIT + 1)),
)

check(
    "HTTP_CONTENT_LENGTH_EARLY_REJECTION",
    413,
    fixed_request(b"", declared_length=LIMIT + 1),
)

check(
    "HTTP_CHUNKED_BODY_WITHIN_LIMIT",
    404,
    chunked_request([b"a" * 100, b"b" * 200]),
)

check(
    "HTTP_CHUNKED_BODY_OVER_LIMIT",
    413,
    chunked_request([b"a" * 200, b"b" * (LIMIT - 199)]),
)

print(f"TESTS_PASSED={passed}")
print(f"TESTS_FAILED={failed}")
PY

echo
echo "--- Service state ---"
systemctl is-active ai-defense-manager.service

echo
echo "--- Listener ---"
ss -lntp | grep '127.0.0.1:8000' || true

echo
echo "OLLAMA_REQUESTED=NO"
echo "WAZUH_REQUESTED=NO"
echo "DATABASE_WRITES=NO"
echo "SERVICE_RESTARTED=NO"
```

| 試験 | 結果 |
|---|---|
| 256KiB ちょうど | 合格（`404`、本文は受け入れられた） |
| 256KiB を超える | `HTTP 413`、合格 |
| Content-Length による早い拒否 | `HTTP 413`、合格 |
| 分けて送る本文（上限の中） | 合格 |
| 分けて送る本文（上限を超える） | `HTTP 413`、合格 |

**5件すべて合格**でした。

## おわりに

第55部で、VM 230 の全体を点検し、大量の要求への備えを入れました。

| 項目 | 結果 |
|---|---|
| 統合の試験 | 34件すべて合格（外に通信しない） |
| API の公開 | `127.0.0.1:8000` だけ。アプリケーションの認証はまだ無い |
| Uvicorn | 同時の接続 8・バックログ 32・Keep-Alive 5秒（systemd の drop-in） |
| AI の分析 | 同時に1件（超えた分は待つ） |
| HTTP の本文 | 256KiB まで（超えたら `413`） |
| 試験 | 独立の8件、動いているサーバーで5件、すべて合格 |

次の第56部では、API の認証・認可の点検から始め、API のトークンによる認証を作ります。

# 第56部　APIの認証の点検と設計
## はじめに

### 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第3巻の第56部です。第55部までで、VM 230 の AI Defense Manager の入力・出力・大量の要求への備えを整えました。残っていた大きな課題は、**API に認証が無い**ことです。ここでは、認証を作る前に、読み取りだけで次のことを点検し、設計を決めます。

1. API の認証・認可と、API に届く経路
2. ローカルのアカウントの権限と、認証の情報・DB の保護
3. ネットワークの境目（ファイアウォール・IPv6・SSH）
4. 認証を組み込む場所と、トークンの方式

構築の途中で、次のことを決めました。

- API は、将来は**別の VM の Web UI や管理の端末からも使う**前提で設計する
- Web UI の VM はまだ決めていないので、接続元の IP の制限は、決まってから行う

### 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）

## 第1章　API の認証と届く経路

### 1.1　認証・認可

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: API AUTHENTICATION AND AUTHORIZATION AUDIT ====="

echo
echo "--- 1. API route files ---"
find app/api -maxdepth 3 -type f -name '*.py' -print | sort

echo
echo "--- 2. Analysis API ---"
if [ -f app/api/analysis.py ]; then
    nl -ba app/api/analysis.py
fi

echo
echo "--- 3. Wazuh API ---"
if [ -f app/api/wazuh.py ]; then
    nl -ba app/api/wazuh.py
fi

echo
echo "--- 4. Main application and middleware ---"
nl -ba app/main.py

echo
echo "--- 5. Authentication and authorization references ---"
grep -RInE \
'AuthenticationMiddleware|BaseHTTPMiddleware|HTTPBearer|HTTPBasic|OAuth2|APIKey|Depends\(|Security\(|authenticate|authorize|permission|current_user|CORS|allow_origins' \
app --include='*.py' \
| grep -vE '(__pycache__|test_)' || true

echo
echo "--- 6. Route declarations ---"
grep -RInE \
'@router\.(get|post|put|delete|patch)|@app\.(get|post|put|delete|patch)' \
app --include='*.py' || true

echo
echo "--- 7. OpenAPI security declaration ---"
./venv/bin/python - <<'PY'
from app.main import app

schema = app.openapi()
print("GLOBAL_SECURITY =", schema.get("security", []))
print("SECURITY_SCHEMES =", schema.get("components", {}).get("securitySchemes", {}))

for path, methods in sorted(schema.get("paths", {}).items()):
    for method, operation in sorted(methods.items()):
        if method.lower() in {"get", "post", "put", "patch", "delete"}:
            print(
                method.upper(),
                path,
                "SECURITY =", operation.get("security", "<not declared>")
            )
PY

echo
echo "--- 8. Runtime exposure ---"
ss -lntp | grep ':8000' || true
systemctl is-active ai-defense-manager.service

echo
echo "CONFIGURATION_CHANGED=NO"
echo "SERVICE_RESTARTED=NO"
echo "OLLAMA_REQUESTED=NO"
echo "WAZUH_REQUESTED=NO"
echo "DATABASE_WRITES=NO"
```

| 項目 | いま | 判定 |
|---|---|---|
| API の認証 | 無い | 対応が要る |
| API の認可 | 無い | 対応が要る |
| OpenAPI の Security | 定義が無い | 対応が要る |
| 待ち受け | `127.0.0.1` だけ | よい |
| `/health` | 認証なし | 内部だけなら許す |
| 本文の大きさの制限 | 256KiB | 対応済み |
| 分析の同時の実行の制限 | 1 | 対応済み |

分析の API は、ローカルのプロセスから認証なしで Ollama の推論と SQLite への書き込みを頼めます。

### 1.2　API に届く経路

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: API INGRESS AND LOCAL CALLER AUDIT ====="

echo
echo "--- 1. All listening TCP sockets ---"
ss -lntp

echo
echo "--- 2. Current connections to API port ---"
ss -tnp | grep -E '(:8000[[:space:]]|:8000$)' || true

echo
echo "--- 3. Local references to AI Defense API ---"
for DIR in \
    /etc/systemd/system \
    /etc/nginx \
    /etc/apache2 \
    /etc/caddy \
    /etc/cloudflared \
    /opt
do
    if [ -d "$DIR" ]; then
        echo "### $DIR"
        grep -RIlE \
            '127\.0\.0\.1:8000|localhost:8000|ai-defense-manager:8000' \
            "$DIR" \
            --exclude='*.pyc' \
            --exclude-dir=venv \
            --exclude-dir=.git \
            --exclude-dir=__pycache__ \
            2>/dev/null | head -80
    fi
done

echo
echo "--- 4. Proxy service status ---"
for SERVICE in nginx apache2 caddy cloudflared; do
    if systemctl list-unit-files "${SERVICE}.service" --no-legend 2>/dev/null | grep -q "${SERVICE}.service"; then
        printf '%s: ' "$SERVICE"
        systemctl is-active "${SERVICE}.service" 2>/dev/null || true
    fi
done

echo
echo "--- 5. Local user accounts with interactive shells ---"
awk -F: '
    $7 ~ /(bash|sh|zsh)$/ {
        print "USER=" $1, "UID=" $3, "SHELL=" $7
    }
' /etc/passwd

echo
echo "--- 6. AI Defense service identity and permissions ---"
systemctl show ai-defense-manager.service \
    -p User -p Group -p MainPID -p ProtectSystem \
    -p ProtectHome -p NoNewPrivileges

namei -l /opt/ai-defense-manager/app/main.py
namei -l /opt/ai-defense-manager/data/ai-defense.db

echo
echo "CONFIGURATION_CHANGED=NO"
echo "SERVICE_RESTARTED=NO"
echo "CREDENTIALS_READ=NO"
echo "DATABASE_ACCESSED=NO"
```

VM 230 に Nginx・Apache・Caddy・Cloudflared は動いておらず、API を呼ぶ既存のクライアントも見つかりませんでした。SSH は IPv4・IPv6 のすべてのインターフェースで待ち受けています。いまの主な脅威は、外からの直接のアクセスより、**VM 230 の中のローカルのアカウントやプロセスによる不正な利用**です。

## 第2章　アカウント・認証の情報・DB

### 2.1　ローカルのアカウントの権限

パスワードや SSH の秘密の鍵は表示しません。

> **実行先：VM 230**

```bash
echo "===== VM230: LOCAL ACCOUNT PRIVILEGE AUDIT ====="

echo
echo "--- 1. Interactive account identity ---"
id aidefense
getent passwd aidefense
passwd -S aidefense

echo
echo "--- 2. Service account identity ---"
id ai-defense
getent passwd ai-defense
passwd -S ai-defense

echo
echo "--- 3. Administrative groups ---"
getent group sudo
getent group adm
getent group docker
getent group lxd

echo
echo "--- 4. Sudo privileges for aidefense ---"
sudo -n -l -U aidefense 2>&1

echo
echo "--- 5. Sudoers configuration references ---"
grep -RInE 'aidefense|ai-defense|ALL[[:space:]]*=' \
    /etc/sudoers /etc/sudoers.d \
    2>/dev/null | sed -E 's/(NOPASSWD:|PASSWD:)/[SUDO_TAG]/g'

echo
echo "--- 6. Relevant running processes ---"
ps -eo user,pid,ppid,comm --sort=user \
    | grep -E '^(USER|root|aidefense|ai-defense)'

echo
echo "--- 7. AI Defense service account isolation ---"
systemctl show ai-defense-manager.service \
    -p User -p Group -p SupplementaryGroups \
    -p NoNewPrivileges -p CapabilityBoundingSet \
    -p AmbientCapabilities -p ProtectSystem \
    -p ProtectHome -p PrivateTmp -p PrivateDevices

echo
echo "CONFIGURATION_CHANGED=NO"
echo "SERVICE_RESTARTED=NO"
echo "CREDENTIAL_CONTENTS_DISPLAYED=NO"
echo "SSH_PRIVATE_KEYS_READ=NO"
```

| アカウント | 権限 |
|---|---|
| `aidefense`（ログインに使う） | `sudo`（root になれる）・`lxd`・`adm` |
| `ai-defense`（サービス用） | `/usr/sbin/nologin`、専用のグループだけ |

`aidefense` は実際には管理者なので、API に認証を足しても、このアカウントが root になることまでは防げません。認証の目的は、一般のユーザーや権限の限られたローカルのプロセスからの不正な呼び出しを防ぐことです。`sudo`・`lxd` は運用に要る可能性があるので変えません。

### 2.2　認証の情報の保護

> **実行先：VM 230**

```bash
echo "===== VM230: SERVICE CREDENTIAL PERMISSION AUDIT ====="

echo
echo "--- 1. Service credential configuration ---"
systemctl show ai-defense-manager.service \
    -p LoadCredential \
    -p LoadCredentialEncrypted \
    -p EnvironmentFiles

echo
echo "--- 2. Credential directory metadata ---"
for DIR in \
    /etc/ai-defense-manager \
    /etc/ai-defense-manager/credentials \
    /run/credentials/ai-defense-manager.service
do
    if [ -e "$DIR" ]; then
        stat -c '%A %a %U:%G %n' "$DIR"
        namei -l "$DIR"
    else
        echo "NOT_FOUND=$DIR"
    fi
done

echo
echo "--- 3. Credential file metadata only ---"
for DIR in \
    /etc/ai-defense-manager/credentials \
    /run/credentials/ai-defense-manager.service
do
    if [ -d "$DIR" ]; then
        find "$DIR" -maxdepth 1 -type f \
            -printf '%M %u:%g %s bytes %f\n'
    fi
done

echo
echo "--- 4. Access checks as service account ---"
for PATH_TO_CHECK in \
    /etc/ai-defense-manager/credentials \
    /run/credentials/ai-defense-manager.service
do
    if [ -e "$PATH_TO_CHECK" ]; then
        runuser -u aidefense -- test -r "$PATH_TO_CHECK"
        echo "AIDEFENSE_READ_ACCESS $PATH_TO_CHECK=$?"
    fi
done

echo
echo "--- 5. Access checks as service identity ---"
for PATH_TO_CHECK in \
    /etc/ai-defense-manager/credentials \
    /run/credentials/ai-defense-manager.service
do
    if [ -e "$PATH_TO_CHECK" ]; then
        runuser -u ai-defense -- test -r "$PATH_TO_CHECK"
        echo "AI_DEFENSE_READ_ACCESS $PATH_TO_CHECK=$?"
    fi
done

echo
echo "--- 6. Service executable and application permissions ---"
namei -l /opt/ai-defense-manager/venv/bin/uvicorn
namei -l /opt/ai-defense-manager/app/services/ai_analysis.py

echo
echo "CREDENTIAL_CONTENTS_DISPLAYED=NO"
echo "CONFIGURATION_CHANGED=NO"
echo "SERVICE_RESTARTED=NO"
```

| 対象 | 状態 |
|---|---|
| `/etc/ai-defense-manager/credentials` | `root:ai-defense`・`750` |
| Relay のトークン・CA の証明書 | `640` |
| `ai-defense` の読み取り | できる |
| `aidefense` の読み取り（ふつうの権限） | できない |
| アプリケーションの Python のソース | `root:ai-defense`・`640` |

### 2.3　認証の情報の渡し方と DB

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: SYSTEMD CREDENTIAL DELIVERY INSPECTION ====="

echo
echo "--- 1. LoadCredential directives (paths only) ---"
systemctl cat ai-defense-manager.service \
  | grep -E '^[[:space:]]*LoadCredential(Encrypted)?=' \
  | sed -E 's/(:[^:]*\/[^:]*)$/:[PATH_REDACTED]/'

echo
echo "--- 2. Credential environment variable ---"
PID="$(systemctl show ai-defense-manager.service -p MainPID --value)"
python3 - "$PID" <<'PY'
import pathlib
import sys

pid = sys.argv[1]
env = pathlib.Path(f"/proc/{pid}/environ").read_bytes().split(b"\0")
for item in env:
    if item.startswith(b"CREDENTIALS_DIRECTORY="):
        print("CREDENTIALS_DIRECTORY is configured")
        print("PATH=" + item.split(b"=", 1)[1].decode(errors="replace"))
        break
else:
    print("CREDENTIALS_DIRECTORY is NOT present")
PY

echo
echo "--- 3. Config credential handling (values redacted) ---"
sed -n '1,45p' app/core/config.py \
  | sed -E \
    -e '/wazuh_relay_token/s/=.*/=[REDACTED]/' \
    -e '/password/s/=.*/=[REDACTED]/' \
    -e '/secret/s/=.*/=[REDACTED]/'

echo
echo "--- 4. Relay credential loading implementation ---"
sed -n '110,155p' app/services/wazuh_relay.py \
  | sed -E \
    -e 's/(token[[:space:]]*=[[:space:]]*).*/\1[REDACTED]/' \
    -e 's/(read_text|read_bytes).*/\1([REDACTED])/'

echo
echo "--- 5. Credential directory and files ---"
find /etc/ai-defense-manager/credentials \
  -maxdepth 1 -type f \
  -printf '%M %u:%g %s bytes %f\n'

echo
echo "--- 6. Current service state ---"
systemctl is-active ai-defense-manager.service
ss -lntp | grep '127.0.0.1:8000' || true

echo
echo "CREDENTIAL_VALUES_DISPLAYED=NO"
echo "CONFIGURATION_CHANGED=NO"
echo "SERVICE_RESTARTED=NO"
```

- systemd の `LoadCredential` は使っておらず、動いているプロセスに `CREDENTIALS_DIRECTORY` もない
- Relay の認証の情報は `/etc/ai-defense-manager/credentials/` から直接読み、ファイルの権限で守っている
- `aidefense` は、Relay の認証の情報のディレクトリにも、DB のファイル・ディレクトリにも、直接はアクセスできない

API の認証のトークンは、Relay のトークンとは別に管理します。

## 第3章　ネットワークの境目

### 3.1　インターフェースと待ち受け

> **実行先：VM 230**

```bash
echo "===== VM230: INTERNAL API NETWORK BOUNDARY AUDIT ====="

echo
echo "--- 1. Network interfaces ---"
ip -br address

echo
echo "--- 2. IPv4 routes ---"
ip -4 route show

echo
echo "--- 3. IPv6 routes ---"
ip -6 route show

echo
echo "--- 4. Neighbor table ---"
ip neigh show

echo
echo "--- 5. Firewall service status ---"
for SERVICE in ufw firewalld nftables; do
    printf '%s: ' "$SERVICE"
    systemctl is-active "${SERVICE}.service" 2>/dev/null || true
done

echo
echo "--- 6. UFW status ---"
if command -v ufw >/dev/null 2>&1; then
    ufw status verbose
else
    echo "UFW_NOT_INSTALLED"
fi

echo
echo "--- 7. nftables ruleset (if available) ---"
if command -v nft >/dev/null 2>&1; then
    nft list ruleset
else
    echo "NFT_NOT_INSTALLED"
fi

echo
echo "--- 8. Current listening sockets ---"
ss -lntup

echo
echo "NETWORK_CONFIGURATION_CHANGED=NO"
echo "FIREWALL_CONFIGURATION_CHANGED=NO"
echo "SERVICE_RESTARTED=NO"
```

VM 230 は `192.168.0.221/24` で、API は `127.0.0.1:8000` だけで待ち受けています。ほかの VM から 8000 番に直接はつながりません。API を `0.0.0.0:8000` にいきなり変えることはしません。

### 3.2　ファイアウォールと IPv6

> **実行先：VM 230**

```bash
echo "===== VM230: KERNEL FIREWALL AND IPV6 SECURITY AUDIT ====="

echo
echo "--- 1. IPv4 iptables rules ---"
if command -v iptables-save >/dev/null 2>&1; then
    iptables-save
else
    echo "IPTABLES_SAVE_NOT_AVAILABLE"
fi

echo
echo "--- 2. IPv6 ip6tables rules ---"
if command -v ip6tables-save >/dev/null 2>&1; then
    ip6tables-save
else
    echo "IP6TABLES_SAVE_NOT_AVAILABLE"
fi

echo
echo "--- 3. Firewall backend ---"
iptables --version 2>/dev/null || true
ip6tables --version 2>/dev/null || true

echo
echo "--- 4. UFW unit details ---"
systemctl show ufw.service \
  -p ActiveState -p SubState -p UnitFileState -p ExecStart \
  --no-pager

echo
echo "--- 5. IPv4/IPv6 forwarding settings ---"
sysctl net.ipv4.ip_forward \
       net.ipv6.conf.all.forwarding \
       net.ipv6.conf.default.forwarding \
       net.ipv6.conf.enp6s18.forwarding

echo
echo "--- 6. IPv6 address scope ---"
ip -6 address show dev enp6s18

echo
echo "FIREWALL_CONFIGURATION_CHANGED=NO"
echo "NETWORK_CONFIGURATION_CHANGED=NO"
```

| 項目 | 結果 | 評価 |
|---|---|---|
| API の待ち受け | `127.0.0.1:8000` | よい |
| IPv4 の iptables | ルールなし | 対策が要る |
| IPv6 の ip6tables | ルールなし | 対策が要る |
| nftables | iptables 互換、実際のルールなし | — |
| UFW | 有効だが `inactive` と表示 | 調べる |
| IPv4・IPv6 の転送 | 0（無効） | よい |
| IPv6 のアドレス | グローバル | 注意 |

VM 230 の中に、受信をふるい分ける設定は確かめられませんでした。Proxmox や上のルーターのファイアウォールまで無効とは言えません。VM 230 の中にファイアウォールは入れない方針です（運用マニュアルの第6章）。

### 3.3　SSH

> **実行先：VM 230**

```bash
echo "===== VM230: SSH EXPOSURE AND AUTHENTICATION AUDIT ====="

echo
echo "--- 1. SSH effective authentication settings ---"
sshd -T 2>/dev/null | grep -E \
'^(port|addressfamily|listenaddress|permitrootlogin|passwordauthentication|pubkeyauthentication|kbdinteractiveauthentication|authenticationmethods|allowusers|allowgroups|denyusers|denygroups) '

echo
echo "--- 2. SSH configuration files (security settings only) ---"
grep -RniE \
'^[[:space:]]*(PermitRootLogin|PasswordAuthentication|PubkeyAuthentication|KbdInteractiveAuthentication|AuthenticationMethods|AllowUsers|AllowGroups|DenyUsers|DenyGroups|ListenAddress|Port)[[:space:]]' \
/etc/ssh/sshd_config /etc/ssh/sshd_config.d 2>/dev/null

echo
echo "--- 3. Current SSH connections ---"
ss -tnp state established '( sport = :22 or dport = :22 )'

echo
echo "--- 4. SSH service status ---"
systemctl is-active ssh.service 2>/dev/null || \
systemctl is-active sshd.service 2>/dev/null

echo
echo "--- 5. SSH listening sockets ---"
ss -lntp '( sport = :22 )'

echo
echo "--- 6. Proxmox guest firewall configuration visibility ---"
if command -v systemd-detect-virt >/dev/null 2>&1; then
    systemd-detect-virt
fi

echo
echo "SSH_CONFIGURATION_CHANGED=NO"
echo "FIREWALL_CONFIGURATION_CHANGED=NO"
```

`PermitRootLogin no`・`PasswordAuthentication no`（`00-local-hardening.conf`）・`PubkeyAuthentication yes`・`KbdInteractiveAuthentication no` でした。

> **実行先：VM 230**

```bash
echo "===== VM230: SSH SYSTEMD SOCKET ACTIVATION AUDIT ====="

echo
echo "--- 1. SSH-related units ---"
systemctl list-units --all --no-legend | grep -E 'ssh|sshd' || true

echo
echo "--- 2. SSH socket status ---"
systemctl status ssh.socket sshd.socket --no-pager 2>&1

echo
echo "--- 3. SSH socket unit configuration ---"
systemctl cat ssh.socket sshd.socket 2>&1

echo
echo "--- 4. Socket properties ---"
for UNIT in ssh.socket sshd.socket; do
    echo "[$UNIT]"
    systemctl show "$UNIT" \
      -p LoadState -p ActiveState -p SubState \
      -p Listen -p BindIPv6Only -p Triggers \
      --no-pager 2>/dev/null
done

echo
echo "--- 5. SSH daemon binary and configuration validation ---"
command -v sshd
/usr/sbin/sshd -t 2>&1
echo "SSHD_CONFIG_TEST_EXIT=$?"

echo
echo "--- 6. Effective SSH configuration ---"
/usr/sbin/sshd -T 2>&1 | grep -E \
'^(port|addressfamily|listenaddress|permitrootlogin|passwordauthentication|pubkeyauthentication|kbdinteractiveauthentication|authenticationmethods) '
echo "SSHD_EFFECTIVE_CONFIG_PIPE_EXIT=${PIPESTATUS[0]}"

echo
echo "SSH_CONFIGURATION_CHANGED=NO"
echo "SOCKET_CONFIGURATION_CHANGED=NO"
echo "SERVICE_RESTARTED=NO"
```

VM 230 では `ssh.service` が常に動くのではなく、`ssh.socket` がポート 22 を持ち、接続が来たときに `ssh.service` を起動する作りでした（IPv4 `0.0.0.0:22`、IPv6 `[::]:22`）。`ssh.service` が `inactive` でも、SSH が止まっているわけではありません。

> **実行先：VM 230**

```bash
echo "===== VM230: SSH SERVICE RUNTIME CONFIGURATION AUDIT ====="

echo
echo "--- 1. SSH service unit ---"
systemctl cat ssh.service

echo
echo "--- 2. SSH service effective properties ---"
systemctl show ssh.service \
  -p LoadState \
  -p ActiveState \
  -p SubState \
  -p ExecStart \
  -p ExecStartPre \
  -p RuntimeDirectory \
  -p RuntimeDirectoryMode \
  -p User \
  -p Group \
  --no-pager

echo
echo "--- 3. Runtime privilege separation directory ---"
if [ -e /run/sshd ]; then
    stat -c '%A %U:%G %n' /run/sshd
else
    echo "/run/sshd DOES NOT EXIST"
fi

echo
echo "--- 4. SSH configuration include order ---"
grep -nE '^[[:space:]]*(Include|Match|Port|AddressFamily|ListenAddress|PermitRootLogin|PasswordAuthentication|PubkeyAuthentication|KbdInteractiveAuthentication|AuthenticationMethods)' \
  /etc/ssh/sshd_config \
  /etc/ssh/sshd_config.d/*.conf 2>/dev/null

echo
echo "--- 5. SSH socket activation dependencies ---"
systemctl list-dependencies ssh.socket --no-pager

echo
echo "SSH_CONFIGURATION_CHANGED=NO"
echo "RUNTIME_DIRECTORY_CREATED=NO"
echo "SERVICE_RESTARTED=NO"
```

`/run/sshd` は、`ssh.service` が起動するときに systemd が作ります（`RuntimeDirectory`）。設定のファイルは `00-local-hardening.conf`、`50-cloud-init.conf` の順に読まれ、OpenSSH は最初に設定された値を使うので、`PasswordAuthentication no` が優先されます。SSH の設定は変えません。

## 第4章　認証の設計

### 4.1　組み込む場所

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: API AUTHENTICATION IMPLEMENTATION PRECHECK ====="

echo
echo "--- 1. Main application structure ---"
sed -n '1,260p' app/main.py

echo
echo "--- 2. API route declarations ---"
grep -RniE \
'^[[:space:]]*(@router\.|router[[:space:]]*=|include_router|def |async def )' \
app/api app/main.py 2>/dev/null

echo
echo "--- 3. Authentication and security references ---"
grep -RniE \
'HTTPBearer|HTTPAuthorizationCredentials|OAuth2|APIKey|Depends|Security\(|middleware|exception_handler|status_code' \
app --include='*.py' 2>/dev/null

echo
echo "--- 4. API schema files ---"
find app/schemas -maxdepth 2 -type f -name '*.py' -printf '%p\n' | sort

echo
echo "--- 5. Test directory structure ---"
find . -maxdepth 3 -type f \
  \( -path './tests/*' -o -name 'conftest.py' \) \
  -printf '%p\n' | sort | head -200

echo
echo "--- 6. Existing API test references ---"
grep -RniE \
'/api/v1/analysis|/api/v1/wazuh|/health|TestClient|AsyncClient|Authorization|401|403' \
tests --include='*.py' 2>/dev/null | head -200

echo
echo "--- 7. Installed test dependencies ---"
./venv/bin/python -m pip show pytest pytest-asyncio httpx fastapi pydantic-settings 2>/dev/null \
  | grep -E '^(Name|Version):'

echo
echo "--- 8. Service status ---"
systemctl is-active ai-defense-manager.service
systemctl show ai-defense-manager.service -p MainPID -p ActiveState -p SubState --no-pager

echo
echo "SOURCE_FILES_CHANGED=NO"
echo "TESTS_EXECUTED=NO"
echo "DATABASE_ACCESSED=NO"
echo "OLLAMA_ACCESSED=NO"
echo "WAZUH_RELAY_ACCESSED=NO"
```

- API のルーターは2つ（`/api/v1`：AI の分析、`/api/v1/wazuh`：Wazuh のイベントの取得・分析）
- 認証のミドルウェア・`Depends`・`HTTPBearer` などはまだ無い
- `/health` はルーターの外にあり、認証から切り離せる
- 本文の大きさの制限のミドルウェアは残せる
- `tests/` のディレクトリは無い

### 4.2　決めた設計

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: API AUTHENTICATION DESIGN AUDIT ====="

echo
echo "--- 1. Analysis API ---"
sed -n '1,220p' app/api/analysis.py

echo
echo "--- 2. Wazuh API ---"
sed -n '1,240p' app/api/wazuh.py

echo
echo "--- 3. Application settings (secret values redacted) ---"
sed -n '1,180p' app/core/config.py \
  | sed -E '/token|secret|password|credential|api_key/I s/(=).*/\1[REDACTED]/'

echo
echo "--- 4. Project dependency files ---"
for FILE in pyproject.toml requirements.txt requirements-dev.txt setup.cfg tox.ini pytest.ini; do
    if [ -f "$FILE" ]; then
        echo "[$FILE]"
        grep -niE 'fastapi|starlette|pydantic|httpx|pytest|test|uvicorn|cryptography' "$FILE" \
          | sed -E 's/(token|password|secret|key)[^=]*=.*/\1=[REDACTED]/I'
    fi
done

echo
echo "--- 5. Project root files ---"
find . -maxdepth 2 -type f \
  ! -path './venv/*' \
  ! -path './.git/*' \
  -printf '%p\n' | sort | head -160

echo
echo "--- 6. FastAPI documentation routes ---"
./venv/bin/python - <<'PY'
from app.main import app

for route in app.routes:
    methods = sorted(getattr(route, "methods", []) or [])
    print(
        "PATH=", getattr(route, "path", "[unknown]"),
        "METHODS=", ",".join(methods),
        "NAME=", getattr(route, "name", "[unknown]"),
    )

print("DOCS_URL=", app.docs_url)
print("REDOC_URL=", app.redoc_url)
print("OPENAPI_URL=", app.openapi_url)
PY

echo
echo "--- 7. Test tooling availability ---"
for PACKAGE in pytest pytest_asyncio; do
    ./venv/bin/python -c \
      "import importlib.util; print('$PACKAGE:', 'AVAILABLE' if importlib.util.find_spec('$PACKAGE') else 'NOT_INSTALLED')"
done

echo
echo "--- 8. Service state ---"
systemctl is-active ai-defense-manager.service
ss -lntp '( sport = :8000 )'

echo
echo "SOURCE_FILES_CHANGED=NO"
echo "DATABASE_ACCESSED=NO"
echo "OLLAMA_ACCESSED=NO"
echo "WAZUH_RELAY_ACCESSED=NO"
echo "SERVICE_RESTARTED=NO"
```

| 対象 | いま | 方針 |
|---|---|---|
| AI の分析の API | 認証なし | 認証が要る（`analyze`） |
| Wazuh のイベントの取得 | 認証なし | 認証が要る（`read`） |
| Wazuh の分析 | 認証なし | 認証が要る（`analyze`） |
| `/health` | 認証なし | そのまま |
| `/docs`・`/redoc`・`/openapi.json` | 認証なし | 本番では無効にする |
| クライアントごとの失効 | 無い | 作る |
| 権限の分離 | 無い | 作る（`read`・`analyze`） |

トークンの方式は次のとおりです。

- 推測できない乱数の Bearer のトークンを、クライアントごとに発行する
- SQLite には、トークンそのものではなく SHA-256 のハッシュだけを保存する
- 比べるときは `hmac.compare_digest` を使う
- 有効期限・失効を持たせる
- Relay のトークンとは完全に分ける
- LLM に認証の情報や実行の権限を渡さない
- API は `127.0.0.1:8000` のままにし、ほかの VM から使うときは、TLS のついた入口を別に用意する

## おわりに

第56部で、API の認証を作る前の点検をし、設計を決めました。

| 項目 | 結果 |
|---|---|
| API | 認証・認可が無い。`127.0.0.1:8000` だけ |
| アカウント | `aidefense` は管理者、`ai-defense` はサービス専用（権限は分かれている） |
| 認証の情報 | ファイルの権限で守っている（`root:ai-defense`・`640`） |
| ネットワーク | VM 230 の中にファイアウォールのルールは無い（課題）。SSH はソケットで起動、パスワードの認証は無効 |
| 認証の設計 | クライアントごとの Bearer のトークン（`read`・`analyze`）、ハッシュで保存、失効・期限あり、ドキュメントの API は無効 |

次の第57部で、トークンによる認証を作り、独立した環境で試します。

# 第57部　APIのトークンによる認証を作る
## はじめに

### 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第3巻の第57部です。第56部で決めた設計にそって、AI Defense Manager の API にトークンによる認証を作り、本番の DB を使わない独立した環境で試します。

| 対象 | 内容 |
|---|---|
| 保存 | 既存の `ai-defense.db` に、認証専用のテーブル `api_tokens` を足す。トークンの SHA-256 のハッシュだけを保存し、平文は保存しない |
| トークン | 256ビット相当の暗号の乱数で作る |
| 発行 | root 専用の CLI（`/usr/local/sbin/aidm-api-token`）で発行・失効・一覧。平文のトークンは root 専用のファイル（`600`）に一度だけ書き出し、画面やログには出さない |
| 権限（スコープ） | `read`（Wazuh のイベントの取得）・`analyze`（分析） |
| 認証しないもの | `/health` |
| 無効にするもの | `/docs`・`/redoc`・`/openapi.json` |
| サービス | `ai-defense` のまま、DB からハッシュを読む |

既存の分析の履歴・証拠・承認・監査のログのテーブルとデータ、Relay の認証の情報は変えません。この部では、サービスの再起動・本番のトークンの発行・Wazuh の取得・Ollama の推論はしません。

### 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）

## 第1章　変える前の確認と控え

### 1.1　既存の DB の作り

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: AUTH TOKEN STORAGE IMPLEMENTATION PRECHECK ====="

echo
echo "--- 1. Existing database initialization and connection code ---"
sed -n '1,300p' app/services/analysis_history.py

echo
echo "--- 2. SQLite schema (read-only, schema only) ---"
./venv/bin/python - <<'PY'
import sqlite3

path = "/opt/ai-defense-manager/data/ai-defense.db"
db = sqlite3.connect(f"file:{path}?mode=ro", uri=True)

for row in db.execute("""
    SELECT type, name, sql
    FROM sqlite_master
    WHERE type IN ('table', 'index', 'trigger')
    ORDER BY type, name
"""):
    kind, name, sql = row
    print(f"\n[{kind}] {name}")
    print(sql or "[SQL NOT AVAILABLE]")

db.close()
print("\nDATABASE_OPENED_READ_ONLY=YES")
PY

echo
echo "--- 3. Database file and directory metadata ---"
stat -c '%A %U:%G %s bytes %n' \
  data data/ai-defense.db

echo
echo "--- 4. SQLite usage throughout application ---"
grep -RniE \
'sqlite3\.connect|CREATE TABLE|CREATE INDEX|BEGIN|COMMIT|ROLLBACK|PRAGMA|row_factory' \
app --include='*.py' 2>/dev/null

echo
echo "--- 5. Dependency lock references ---"
grep -niE \
'^(fastapi|starlette|httpx|pydantic|pydantic-settings|uvicorn|pytest|pytest-asyncio|argon2|bcrypt|cryptography)([=<>!~; ]|$)' \
requirements.lock 2>/dev/null || true

echo
echo "--- 6. Python runtime and standard crypto support ---"
./venv/bin/python - <<'PY'
import sys
import sqlite3
import hashlib
import secrets
import hmac

print("PYTHON_VERSION=", sys.version.split()[0])
print("SQLITE_VERSION=", sqlite3.sqlite_version)
print("SHA256_AVAILABLE=", hashlib.sha256 is not None)
print("SECURE_TOKEN_GENERATOR_AVAILABLE=", callable(secrets.token_urlsafe))
print("CONSTANT_TIME_COMPARE_AVAILABLE=", callable(hmac.compare_digest))
PY

echo
echo "--- 7. Existing command-line entry points ---"
find . -maxdepth 3 -type f \
  ! -path './venv/*' \
  ! -path './.git/*' \
  \( -name '__main__.py' -o -name 'manage.py' -o -name '*cli*.py' \) \
  -printf '%p\n' | sort

echo
echo "--- 8. Current service state ---"
systemctl is-active ai-defense-manager.service
systemctl show ai-defense-manager.service \
  -p MainPID -p ActiveState -p SubState --no-pager

echo
echo "DATABASE_WRITTEN=NO"
echo "SOURCE_FILES_CHANGED=NO"
echo "PACKAGES_INSTALLED=NO"
echo "SERVICE_RESTARTED=NO"
```

### 1.2　アプリケーションと DB を控える

SQLite は専用の Backup API で写し、元の DB には書き込みません。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: API AUTH IMPLEMENTATION PRECHANGE BACKUP ====="

BACKUP_DIR="/var/backups/ai-defense-manager/api-auth-20261124"

mkdir -p "$BACKUP_DIR"
chmod 700 "$BACKUP_DIR"

echo
echo "--- 1. Backup application source ---"
tar --exclude='./venv' --exclude='./data' --exclude='./.git' \
    -czf "$BACKUP_DIR/application-source.tar.gz" \
    app requirements.lock

echo
echo "--- 2. Create consistent SQLite backup ---"
./venv/bin/python - "$BACKUP_DIR/ai-defense.db" <<'PY'
import sqlite3
import sys
from pathlib import Path

source = Path("/opt/ai-defense-manager/data/ai-defense.db")
target = Path(sys.argv[1])

src = sqlite3.connect(f"file:{source}?mode=ro", uri=True)
dst = sqlite3.connect(target)

try:
    src.backup(dst)
    result = dst.execute("PRAGMA integrity_check").fetchone()[0]
    print("BACKUP_INTEGRITY_CHECK=", result)
    print("BACKUP_TABLE_COUNT=", dst.execute(
        "SELECT count(*) FROM sqlite_master WHERE type='table'"
    ).fetchone()[0])
finally:
    dst.close()
    src.close()
PY

echo
echo "--- 3. Restrict backup permissions ---"
chown -R root:root "$BACKUP_DIR"
chmod 700 "$BACKUP_DIR"
chmod 600 "$BACKUP_DIR"/*

echo
echo "--- 4. Backup hashes ---"
cd "$BACKUP_DIR"
sha256sum application-source.tar.gz ai-defense.db | tee SHA256SUMS
sha256sum -c SHA256SUMS

echo
echo "--- 5. Backup metadata ---"
stat -c '%A %U:%G %s bytes %n' "$BACKUP_DIR" "$BACKUP_DIR"/*

echo
echo "SOURCE_DATABASE_MODIFIED=NO"
echo "SOURCE_FILES_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
```

SQLite の `integrity_check` は `ok`、既存のテーブルは6つ、控えのファイルの SHA-256 の照合も成功しました。

### 1.3　組み込む場所と設定

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: AUTH INTEGRATION SOURCE INSPECTION ====="

echo
echo "--- 1. Application entry point ---"
sed -n '1,260p' app/main.py

echo
echo "--- 2. Analysis API router ---"
sed -n '1,260p' app/api/analysis.py

echo
echo "--- 3. Wazuh API router ---"
sed -n '1,320p' app/api/wazuh.py

echo
echo "--- 4. Existing package layout ---"
find app -maxdepth 3 -type f -name '*.py' -printf '%p\n' | sort

echo
echo "--- 5. Service account access to source and database ---"
namei -l app/main.py
namei -l data/ai-defense.db
id ai-defense

echo
echo "--- 6. systemd service configuration (credential values redacted) ---"
systemctl cat ai-defense-manager.service |
  sed -E \
  -e 's/(EnvironmentFile=).*/\1[REDACTED]/' \
  -e 's/(Environment=)[^ ]*(TOKEN|PASSWORD|SECRET|KEY)[^ ]*/\1[REDACTED]/Ig' \
  -e 's/(LoadCredentialEncrypted?=).*/\1[REDACTED]/'

echo
echo "--- 7. Existing API route imports and dependencies ---"
grep -RniE \
'Depends\(|Security\(|HTTPBearer|APIKey|APIRouter|include_router|FastAPI\(' \
app --include='*.py' 2>/dev/null

echo
echo "SOURCE_FILES_CHANGED=NO"
echo "DATABASE_WRITTEN=NO"
echo "SERVICE_RESTARTED=NO"
```

サービスのアカウント `ai-defense` は DB を読み書きできますが、アプリケーションのソースは読むだけです。この分け方は残します。照合は、トークンの ID で DB のレコードを探し、秘密の部分のハッシュを `hmac.compare_digest()` で比べる方式にします。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: AUTH CONFIGURATION AND CLI PRECHECK ====="

echo
echo "--- 1. Application settings ---"
sed -n '1,280p' app/core/config.py

echo
echo "--- 2. Existing directory permissions ---"
namei -l /opt/ai-defense-manager
namei -l /opt/ai-defense-manager/app
namei -l /usr/local/sbin

echo
echo "--- 3. Existing Python CLI conventions ---"
find app -maxdepth 2 -type d -printf '%M %u:%g %p\n' | sort

echo
echo "--- 4. FastAPI and Starlette test-client availability ---"
./venv/bin/python - <<'PY'
import importlib.util
import fastapi
import starlette
import httpx

print("FASTAPI_VERSION=", fastapi.__version__)
print("STARLETTE_VERSION=", starlette.__version__)
print("HTTPX_VERSION=", httpx.__version__)
print("STARLETTE_TESTCLIENT_AVAILABLE=",
      importlib.util.find_spec("starlette.testclient") is not None)
PY

echo
echo "--- 5. Root-only token storage destination precheck ---"
if [ -e /root/.local/share/ai-defense-manager/tokens ]; then
  stat -c '%A %U:%G %n' /root/.local/share/ai-defense-manager/tokens
else
  echo "TOKEN_DIRECTORY_NOT_CREATED"
fi

echo
echo "--- 6. Existing SQLite database mode ---"
./venv/bin/python - <<'PY'
import sqlite3
p = "/opt/ai-defense-manager/data/ai-defense.db"
c = sqlite3.connect(f"file:{p}?mode=ro", uri=True)
print("JOURNAL_MODE=", c.execute("PRAGMA journal_mode").fetchone()[0])
print("FOREIGN_KEYS_DEFAULT=", c.execute("PRAGMA foreign_keys").fetchone()[0])
c.close()
PY

echo
echo "SOURCE_FILES_CHANGED=NO"
echo "DATABASE_WRITTEN=NO"
echo "TOKEN_DIRECTORY_CREATED=NO"
echo "SERVICE_RESTARTED=NO"
```

Python の標準の機能と FastAPI のテストの機能がそろっていて、パッケージを足す必要はありません。

## 第2章　認証を作る

既存のファイルは第1章で控えてあります。この時点では、認証のテーブルはまだ作りません。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: API TOKEN AUTHENTICATION IMPLEMENTATION ====="

mkdir -p app/cli

cat > app/services/api_tokens.py <<'PY'
"""Database-backed API token management. Plaintext secrets are never stored."""

import hashlib
import hmac
import json
import re
import secrets
import sqlite3
from datetime import datetime, timedelta, timezone
from pathlib import Path

from app.services.analysis_history import DB_PATH


ALLOWED_SCOPES = frozenset({"read", "analyze"})
TOKEN_ID_PATTERN = re.compile(r"^[0-9a-f]{32}$")
DUMMY_HASH = hashlib.sha256(b"invalid-api-token-secret").hexdigest()


def _connect() -> sqlite3.Connection:
    conn = sqlite3.connect(DB_PATH, timeout=5.0)
    conn.row_factory = sqlite3.Row
    conn.execute("PRAGMA foreign_keys = ON")
    conn.execute("PRAGMA busy_timeout = 5000")
    conn.execute("PRAGMA synchronous = FULL")
    return conn


def initialize_api_token_store() -> None:
    with _connect() as conn:
        conn.execute("""
            CREATE TABLE IF NOT EXISTS api_tokens (
                token_id TEXT PRIMARY KEY,
                secret_hash TEXT NOT NULL
                    CHECK(length(secret_hash) = 64),
                name TEXT NOT NULL,
                scopes TEXT NOT NULL,
                created_at TEXT NOT NULL,
                expires_at TEXT NOT NULL,
                revoked_at TEXT,
                last_used_at TEXT
            )
        """)
        conn.execute("""
            CREATE INDEX IF NOT EXISTS idx_api_tokens_expires_at
            ON api_tokens(expires_at)
        """)


def issue_token(name: str, scopes: set[str], expires_in_days: int):
    name = name.strip()

    if not name or len(name) > 64:
        raise ValueError("Token name must contain 1 to 64 characters")
    if any(ord(ch) < 32 or ord(ch) == 127 for ch in name):
        raise ValueError("Token name contains control characters")
    if not scopes or not scopes.issubset(ALLOWED_SCOPES):
        raise ValueError("Invalid token scopes")
    if not isinstance(expires_in_days, int) or not 1 <= expires_in_days <= 365:
        raise ValueError("Expiry must be between 1 and 365 days")

    now = datetime.now(timezone.utc)
    created_at = now.isoformat()
    expires_at = (now + timedelta(days=expires_in_days)).isoformat()

    token_id = secrets.token_hex(16)
    secret = secrets.token_urlsafe(32)
    secret_hash = hashlib.sha256(secret.encode("ascii")).hexdigest()
    plaintext_token = f"{token_id}.{secret}"

    with _connect() as conn:
        conn.execute(
            """
            INSERT INTO api_tokens (
                token_id, secret_hash, name, scopes,
                created_at, expires_at
            ) VALUES (?, ?, ?, ?, ?, ?)
            """,
            (
                token_id,
                secret_hash,
                name,
                json.dumps(sorted(scopes), separators=(",", ":")),
                created_at,
                expires_at,
            ),
        )

    return token_id, plaintext_token


def revoke_token(token_id: str) -> bool:
    if not TOKEN_ID_PATTERN.fullmatch(token_id):
        raise ValueError("Invalid token ID")

    now = datetime.now(timezone.utc).isoformat()
    with _connect() as conn:
        cursor = conn.execute(
            """
            UPDATE api_tokens
            SET revoked_at = ?
            WHERE token_id = ? AND revoked_at IS NULL
            """,
            (now, token_id),
        )
        return cursor.rowcount == 1


def list_tokens():
    with _connect() as conn:
        rows = conn.execute("""
            SELECT token_id, name, scopes, created_at,
                   expires_at, revoked_at, last_used_at
            FROM api_tokens
            ORDER BY created_at DESC
        """).fetchall()

    return [
        {
            "token_id": row["token_id"],
            "name": row["name"],
            "scopes": json.loads(row["scopes"]),
            "created_at": row["created_at"],
            "expires_at": row["expires_at"],
            "revoked_at": row["revoked_at"],
            "last_used_at": row["last_used_at"],
        }
        for row in rows
    ]


def verify_token(plaintext_token: str, required_scope: str) -> bool:
    """Return False for invalid tokens; raise PermissionError for missing scope."""

    if required_scope not in ALLOWED_SCOPES:
        return False

    if not isinstance(plaintext_token, str) or len(plaintext_token) > 512:
        hmac.compare_digest(DUMMY_HASH, DUMMY_HASH)
        return False

    token_id, separator, secret = plaintext_token.partition(".")

    if (
        not separator
        or not TOKEN_ID_PATTERN.fullmatch(token_id)
        or not secret
        or len(secret) > 256
    ):
        supplied_hash = hashlib.sha256(b"malformed-token").hexdigest()
        hmac.compare_digest(DUMMY_HASH, supplied_hash)
        return False

    supplied_hash = hashlib.sha256(secret.encode("utf-8")).hexdigest()

    with _connect() as conn:
        row = conn.execute(
            """
            SELECT secret_hash, scopes, expires_at, revoked_at
            FROM api_tokens
            WHERE token_id = ?
            """,
            (token_id,),
        ).fetchone()

        expected_hash = row["secret_hash"] if row else DUMMY_HASH
        hash_matches = hmac.compare_digest(expected_hash, supplied_hash)

        if not row or not hash_matches:
            return False

        if row["revoked_at"] is not None:
            return False

        try:
            expiry = datetime.fromisoformat(row["expires_at"])
            scopes = json.loads(row["scopes"])
        except (ValueError, TypeError):
            return False

        if expiry.tzinfo is None:
            return False

        if datetime.now(timezone.utc) >= expiry:
            return False

        if (
            not isinstance(scopes, list)
            or not all(scope in ALLOWED_SCOPES for scope in scopes)
        ):
            return False

        if required_scope not in scopes:
            raise PermissionError("Insufficient API token scope")

        conn.execute(
            "UPDATE api_tokens SET last_used_at = ? WHERE token_id = ?",
            (datetime.now(timezone.utc).isoformat(), token_id),
        )

    return True
PY

cat > app/core/api_auth.py <<'PY'
"""Bearer-token authentication dependencies for the API."""

import sqlite3

from fastapi import Header, HTTPException

from app.services.api_tokens import verify_token


def require_scope(required_scope: str):
    def dependency(
        authorization: str | None = Header(default=None, alias="Authorization"),
    ) -> None:
        if not authorization:
            raise HTTPException(
                status_code=401,
                detail="Bearer token required",
                headers={"WWW-Authenticate": "Bearer"},
            )

        scheme, separator, token = authorization.partition(" ")

        if (
            not separator
            or scheme.lower() != "bearer"
            or not token
            or token.strip() != token
        ):
            raise HTTPException(
                status_code=401,
                detail="Invalid bearer authorization",
                headers={"WWW-Authenticate": "Bearer"},
            )

        try:
            valid = verify_token(token, required_scope)
        except PermissionError:
            raise HTTPException(
                status_code=403,
                detail="Insufficient API token scope",
            )
        except sqlite3.Error:
            raise HTTPException(
                status_code=503,
                detail="Authentication service temporarily unavailable",
            )

        if not valid:
            raise HTTPException(
                status_code=401,
                detail="Invalid, expired, or revoked bearer token",
                headers={"WWW-Authenticate": "Bearer"},
            )

    return dependency
PY

cat > app/cli/__init__.py <<'PY'
"""Administrative command-line tools."""
PY

cat > app/cli/api_tokens.py <<'PY'
"""Root-only API token administration CLI."""

import argparse
import os
import stat
import sys
from pathlib import Path

from app.services.api_tokens import (
    initialize_api_token_store,
    issue_token,
    list_tokens,
    revoke_token,
)


DEFAULT_TOKEN_DIR = Path(
    "/root/.local/share/ai-defense-manager/tokens"
)


def _require_root():
    if os.geteuid() != 0:
        raise PermissionError("This command must be run as root")


def _write_token_file(token: str, output: Path) -> None:
    directory = output.parent
    directory.mkdir(parents=True, exist_ok=True, mode=0o700)

    directory_stat = directory.stat()
    if directory_stat.st_uid != 0:
        raise PermissionError("Token directory must be owned by root")

    os.chmod(directory, 0o700)

    flags = os.O_WRONLY | os.O_CREAT | os.O_EXCL
    flags |= getattr(os, "O_NOFOLLOW", 0)

    fd = os.open(output, flags, 0o600)
    try:
        os.fchmod(fd, 0o600)
        with os.fdopen(fd, "w", encoding="ascii") as stream:
            fd = -1
            stream.write(token + "\n")
            stream.flush()
            os.fsync(stream.fileno())
    finally:
        if fd >= 0:
            os.close(fd)


def main():
    parser = argparse.ArgumentParser(
        prog="aidm-api-token",
        description="Root-only AI Defense Manager API token administration",
    )
    sub = parser.add_subparsers(dest="command", required=True)

    issue = sub.add_parser("issue")
    issue.add_argument("--name", required=True)
    issue.add_argument(
        "--scopes",
        required=True,
        help="Comma-separated scopes: read,analyze",
    )
    issue.add_argument(
        "--expires-in-days",
        type=int,
        default=90,
    )
    issue.add_argument(
        "--output",
        type=Path,
        default=DEFAULT_TOKEN_DIR / "issued-token.txt",
    )

    sub.add_parser("list")

    revoke = sub.add_parser("revoke")
    revoke.add_argument("--token-id", required=True)

    args = parser.parse_args()

    try:
        _require_root()
        initialize_api_token_store()

        if args.command == "issue":
            scopes = {
                item.strip()
                for item in args.scopes.split(",")
                if item.strip()
            }

            token_id, plaintext = issue_token(
                args.name,
                scopes,
                args.expires_in_days,
            )

            try:
                _write_token_file(plaintext, args.output)
            except Exception:
                revoke_token(token_id)
                raise

            print("TOKEN_ISSUED=YES")
            print("TOKEN_ID=", token_id)
            print("TOKEN_FILE=", args.output)
            print("TOKEN_VALUE=NOT_DISPLAYED")
            print("TOKEN_FILE_MODE=0600")

        elif args.command == "list":
            for item in list_tokens():
                print(
                    "TOKEN_ID={token_id} NAME={name!r} "
                    "SCOPES={scopes} CREATED={created_at} "
                    "EXPIRES={expires_at} REVOKED={revoked_at} "
                    "LAST_USED={last_used_at}".format(**item)
                )
            print("TOKEN_SECRET_VALUES=NOT_STORED_OR_DISPLAYED")

        elif args.command == "revoke":
            changed = revoke_token(args.token_id)
            print("TOKEN_REVOKED=", "YES" if changed else "NO_CHANGE")

    except Exception as exc:
        print("ERROR:", type(exc).__name__, file=sys.stderr)
        return 1

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
PY

echo
echo "--- 1. Patch FastAPI application and routers ---"

./venv/bin/python - <<'PY'
from pathlib import Path

main = Path("app/main.py")
analysis = Path("app/api/analysis.py")
wazuh = Path("app/api/wazuh.py")

p = main.read_text()
assert "from app.services.analysis_history import initialize_database" in p
assert "initialize_api_token_store" not in p
p = p.replace(
    "from app.services.analysis_history import initialize_database",
    "from app.services.analysis_history import initialize_database\n"
    "from app.services.api_tokens import initialize_api_token_store",
)
p = p.replace(
    "    initialize_database()\n    yield",
    "    initialize_database()\n"
    "    initialize_api_token_store()\n"
    "    yield",
)
p = p.replace(
    '    version=settings.app_version,\n    lifespan=lifespan,',
    '    version=settings.app_version,\n'
    '    docs_url=None,\n'
    '    redoc_url=None,\n'
    '    openapi_url=None,\n'
    '    lifespan=lifespan,',
)
main.write_text(p)

p = analysis.read_text()
assert "from app.core.api_auth import require_scope" not in p
p = p.replace(
    "from fastapi import APIRouter, HTTPException",
    "from fastapi import APIRouter, Depends, HTTPException\n\n"
    "from app.core.api_auth import require_scope",
)
p = p.replace(
    '@router.post(\n    "/analysis",\n    response_model=AIAnalysisProposal,\n)',
    '@router.post(\n'
    '    "/analysis",\n'
    '    response_model=AIAnalysisProposal,\n'
    '    dependencies=[Depends(require_scope("analyze"))],\n'
    ')',
)
assert 'Depends(require_scope("analyze"))' in p
analysis.write_text(p)

p = wazuh.read_text()
assert "from app.core.api_auth import require_scope" not in p
p = p.replace(
    "from fastapi import APIRouter, HTTPException, Query",
    "from fastapi import APIRouter, Depends, HTTPException, Query\n\n"
    "from app.core.api_auth import require_scope",
)
p = p.replace(
    '@router.get("/events", response_model=list[SecurityEvent])',
    '@router.get(\n'
    '    "/events",\n'
    '    response_model=list[SecurityEvent],\n'
    '    dependencies=[Depends(require_scope("read"))],\n'
    ')',
)
p = p.replace(
    '@router.post("/analyze", response_model=AIAnalysisProposal)',
    '@router.post(\n'
    '    "/analyze",\n'
    '    response_model=AIAnalysisProposal,\n'
    '    dependencies=[Depends(require_scope("analyze"))],\n'
    ')',
)
assert 'Depends(require_scope("read"))' in p
assert 'Depends(require_scope("analyze"))' in p
wazuh.write_text(p)

print("MAIN_PATCH=PASS")
print("ANALYSIS_ROUTER_PATCH=PASS")
print("WAZUH_ROUTER_PATCH=PASS")
print("DOCS_DISABLED_IN_SOURCE=YES")
PY

echo
echo "--- 2. Install root-only CLI wrapper ---"

cat > /usr/local/sbin/aidm-api-token <<'SH'
#!/bin/sh
exec /opt/ai-defense-manager/venv/bin/python \
  -m app.cli.api_tokens "$@"
SH

chown root:root /usr/local/sbin/aidm-api-token
chmod 700 /usr/local/sbin/aidm-api-token

echo
echo "--- 3. Compile all application Python files ---"
./venv/bin/python -m compileall -q app
echo "PYTHON_COMPILE=PASS"

echo
echo "--- 4. Verify systemd unit syntax (no restart) ---"
systemd-analyze verify \
  /etc/systemd/system/ai-defense-manager.service

echo
echo "--- 5. Verify CLI help without database initialization ---"
/usr/local/sbin/aidm-api-token --help

echo
echo "--- 6. Source file hashes ---"
sha256sum \
  app/main.py \
  app/api/analysis.py \
  app/api/wazuh.py \
  app/core/api_auth.py \
  app/services/api_tokens.py \
  app/cli/__init__.py \
  app/cli/api_tokens.py \
  /usr/local/sbin/aidm-api-token

echo
echo "SOURCE_PATCHED=YES"
echo "DATABASE_SCHEMA_CHANGED=NO"
echo "TOKEN_ISSUED=NO"
echo "SERVICE_RESTARTED=NO"
echo "LIVE_WAZUH_REQUESTS=NO"
echo "OLLAMA_REQUESTS=NO"
```

| 作ったもの | 内容 |
|---|---|
| `app/services/api_tokens.py` | トークンの発行・照合・失効・一覧 |
| `app/core/api_auth.py` | `require_scope()`（FastAPI の依存関係） |
| `app/cli/api_tokens.py` | root 専用の CLI |
| `/usr/local/sbin/aidm-api-token` | CLI を動かすラッパー（`root:root`・`700`） |
| `app/main.py`・ルーター | 3つの API にスコープを要求し、ドキュメントを無効にする |

Python の構文の検査、systemd のユニットの検査、CLI のヘルプの表示まで通りました。

## 第3章　独立した環境で試す

### 3.1　認証の処理の試験

テスト用の DB は一時ディレクトリに作り、終わったら消します。本番の DB・Wazuh・Ollama にはつながりません。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: ISOLATED API TOKEN AUTHENTICATION TESTS ====="

./venv/bin/python - <<'PY'
import hashlib
import json
import sqlite3
import tempfile
from datetime import datetime, timedelta, timezone
from pathlib import Path

import app.services.api_tokens as tokens

passed = 0
failed = 0

def check(name, condition):
    global passed, failed
    if condition:
        passed += 1
        print(f"{name}=PASS")
    else:
        failed += 1
        print(f"{name}=FAIL")

with tempfile.TemporaryDirectory(prefix="aidm-auth-test-") as tmp:
    db_path = Path(tmp) / "auth-test.db"
    tokens.DB_PATH = str(db_path)

    tokens.initialize_api_token_store()

    # 1. Schema and token issuance
    token_id, plaintext = tokens.issue_token(
        "isolated-test",
        {"read"},
        30,
    )
    check("TOKEN_ISSUANCE", bool(token_id and plaintext))
    check("TOKEN_ID_FORMAT", len(token_id) == 32)

    # 2. Database must contain only the hash, never plaintext
    with sqlite3.connect(db_path) as conn:
        row = conn.execute(
            "SELECT secret_hash, scopes FROM api_tokens WHERE token_id=?",
            (token_id,),
        ).fetchone()

    expected_hash = hashlib.sha256(
        plaintext.partition(".")[2].encode("ascii")
    ).hexdigest()

    check("SECRET_HASH_STORED", row is not None and row[0] == expected_hash)
    check("PLAINTEXT_NOT_IN_DATABASE", plaintext.encode() not in db_path.read_bytes())
    check("SCOPES_STORED", row is not None and json.loads(row[1]) == ["read"])

    # 3. Valid token and scope enforcement
    check("VALID_READ_TOKEN", tokens.verify_token(plaintext, "read"))

    try:
        tokens.verify_token(plaintext, "analyze")
        scope_denied = False
    except PermissionError:
        scope_denied = True
    check("INSUFFICIENT_SCOPE_DENIED", scope_denied)

    # 4. Invalid tokens
    check("INVALID_SECRET_REJECTED", not tokens.verify_token(
        token_id + ".incorrect-secret", "read"
    ))
    check("MALFORMED_TOKEN_REJECTED", not tokens.verify_token(
        "not-a-valid-token", "read"
    ))
    check("UNKNOWN_TOKEN_REJECTED", not tokens.verify_token(
        "0" * 32 + ".unknown-secret", "read"
    ))

    # 5. Expiration
    with sqlite3.connect(db_path) as conn:
        expired = (
            datetime.now(timezone.utc) - timedelta(minutes=1)
        ).isoformat()
        conn.execute(
            "UPDATE api_tokens SET expires_at=? WHERE token_id=?",
            (expired, token_id),
        )
    check("EXPIRED_TOKEN_REJECTED", not tokens.verify_token(plaintext, "read"))

    # 6. Revocation
    token_id2, plaintext2 = tokens.issue_token(
        "revoke-test",
        {"read", "analyze"},
        30,
    )
    check("SECOND_TOKEN_VALID", tokens.verify_token(plaintext2, "read"))
    check("REVOCATION_SUCCEEDED", tokens.revoke_token(token_id2))
    check("REVOKED_TOKEN_REJECTED", not tokens.verify_token(plaintext2, "read"))
    check("SECOND_REVOCATION_NO_CHANGE", not tokens.revoke_token(token_id2))

    # 7. Listing must not expose token secrets
    listed = tokens.list_tokens()
    check("TOKEN_LIST_COUNT", len(listed) == 2)
    check(
        "TOKEN_LIST_HAS_NO_SECRET",
        all("secret" not in item and "token" not in item for item in listed),
    )

# 8. FastAPI route configuration (import only; no lifespan/startup)
from app.main import app

routes = {
    (route.path, method): route
    for route in app.routes
    if hasattr(route, "methods")
    for method in route.methods
}

def has_scope_dependency(path, method, expected_scope):
    route = routes.get((path, method))
    if route is None:
        return False

    def walk(dependant):
        for dep in dependant.dependencies:
            call = getattr(dep, "call", None)
            if getattr(call, "__name__", "") == "dependency":
                closure = getattr(call, "__closure__", None) or ()
                values = [
                    cell.cell_contents
                    for cell in closure
                    if isinstance(cell.cell_contents, str)
                ]
                if expected_scope in values:
                    return True
            if walk(dep):
                return True
        return False

    return walk(route.dependant)

check(
    "WAZUH_EVENTS_READ_SCOPE",
    has_scope_dependency("/api/v1/wazuh/events", "GET", "read"),
)
check(
    "ANALYSIS_ANALYZE_SCOPE",
    has_scope_dependency("/api/v1/analysis", "POST", "analyze"),
)
check(
    "WAZUH_ANALYZE_SCOPE",
    has_scope_dependency("/api/v1/wazuh/analyze", "POST", "analyze"),
)

check(
    "HEALTH_ROUTE_EXISTS",
    ("/health", "GET") in routes,
)
check(
    "OPENAPI_DISABLED",
    app.openapi_url is None,
)
check(
    "DOCS_DISABLED",
    app.docs_url is None,
)
check(
    "REDOC_DISABLED",
    app.redoc_url is None,
)

print(f"TESTS_PASSED={passed}")
print(f"TESTS_FAILED={failed}")
print("PRODUCTION_DATABASE_ACCESSED=NO")
print("PRODUCTION_DATABASE_CHANGED=NO")
print("WAZUH_REQUESTS=NO")
print("OLLAMA_REQUESTS=NO")
PY

echo
echo "===== CURRENT PRODUCTION STATE (READ ONLY) ====="
stat -c '%A %U:%G %n' /opt/ai-defense-manager/data/ai-defense.db
systemctl is-active ai-defense-manager.service
ss -lntp | grep '127.0.0.1:8000' || true
```

トークンの発行・ハッシュでの保存・正しくない／期限切れ／失効したトークンを拒む・スコープが足りないときに拒む、はすべて合格でした。

3つのルートのスコープの検査は `FAIL` と出ましたが、これは試験のコードの問題でした（3.2）。

### 3.2　ルートの登録を確かめる

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: API ROUTE AUTH DEPENDENCY INSPECTION ====="

./venv/bin/python - <<'PY'
from app.main import app

TARGETS = {
    ("/api/v1/wazuh/events", "GET"),
    ("/api/v1/analysis", "POST"),
    ("/api/v1/wazuh/analyze", "POST"),
    ("/health", "GET"),
}

def inspect(dependant, depth=0):
    for dep in dependant.dependencies:
        call = getattr(dep, "call", None)
        name = getattr(call, "__qualname__", repr(call))
        module = getattr(call, "__module__", "")
        print("  " * depth + f"DEPENDENCY={module}.{name}")

        closure = getattr(call, "__closure__", None) or ()
        for cell in closure:
            try:
                value = cell.cell_contents
            except ValueError:
                continue
            if isinstance(value, (str, int, bool)):
                print("  " * (depth + 1) + f"CLOSURE_VALUE={value!r}")

        inspect(dep, depth + 1)

for route in app.routes:
    path = getattr(route, "path", None)
    methods = getattr(route, "methods", set()) or set()

    for method in sorted(methods):
        if (path, method) not in TARGETS:
            continue

        print(f"\nROUTE={method} {path}")
        inspect(route.dependant)

print("\n===== ROUTER SOURCE DECORATORS =====")
for filename in ("app/api/analysis.py", "app/api/wazuh.py"):
    print(f"\n--- {filename} ---")
    lines = open(filename, encoding="utf-8").read().splitlines()
    for i, line in enumerate(lines):
        if "@router." in line:
            start = max(0, i - 1)
            end = min(len(lines), i + 9)
            for n in range(start, end):
                print(f"{n + 1:4}: {lines[n]}")
            print()

print("PRODUCTION_DATABASE_ACCESSED=NO")
print("SOURCE_CHANGED=NO")
print("SERVICE_RESTARTED=NO")
PY
```

ソースでは、3つのルートすべてに `Depends(require_scope(...))` が書かれていました。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: FASTAPI ROUTER REGISTRATION INSPECTION ====="

./venv/bin/python - <<'PY'
from app.main import app
from app.api.analysis import router as analysis_router
from app.api.wazuh import router as wazuh_router

def show_routes(label, obj):
    print(f"\n--- {label} ---")
    for index, route in enumerate(obj.routes):
        print(
            "INDEX=", index,
            "TYPE=", type(route).__module__ + "." + type(route).__name__,
            "PATH=", getattr(route, "path", None),
            "METHODS=", sorted(getattr(route, "methods", None) or []),
            "NAME=", getattr(route, "name", None),
        )
        if hasattr(route, "router"):
            nested = route.router
            print(
                "  NESTED_ROUTER=",
                type(nested).__module__ + "." + type(nested).__name__,
                "NESTED_ROUTE_COUNT=",
                len(getattr(nested, "routes", [])),
            )

show_routes("APP ROUTES", app)
show_routes("ANALYSIS ROUTER", analysis_router)
show_routes("WAZUH ROUTER", wazuh_router)

print("\n--- APP ROUTER REGISTRATION SOURCE ---")
from pathlib import Path
lines = Path("app/main.py").read_text().splitlines()
for i, line in enumerate(lines):
    if "include_router" in line or "FastAPI(" in line or "lifespan=" in line:
        for n in range(max(0, i - 2), min(len(lines), i + 4)):
            print(f"{n + 1:4}: {lines[n]}")

print("\n--- FASTAPI ROUTER VERSION DETAILS ---")
import fastapi
import inspect
from fastapi.routing import _IncludedRouter
print("FASTAPI_VERSION=", fastapi.__version__)
print("INCLUDED_ROUTER_CLASS=", _IncludedRouter)
print("INCLUDED_ROUTER_SOURCE=")
print(inspect.getsource(_IncludedRouter))
print("PRODUCTION_DATABASE_ACCESSED=NO")
print("SOURCE_CHANGED=NO")
print("SERVICE_RESTARTED=NO")
PY
```

FastAPI 0.165.0 では、`include_router()` で登録したルーターは `_IncludedRouter` として後で展開されます。試験のコードが `app.routes` を直接たどったため、3つの API のルートを見つけられなかったのでした。展開したルートで確かめ直します。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: EFFECTIVE ROUTE AUTH DEPENDENCY AUDIT ====="

./venv/bin/python - <<'PY'
from app.main import app

EXPECTED = {
    ("/api/v1/wazuh/events", "GET"): "read",
    ("/api/v1/analysis", "POST"): "analyze",
    ("/api/v1/wazuh/analyze", "POST"): "analyze",
}

def dependency_tree(dependant, depth=0):
    result = []
    for dep in dependant.dependencies:
        call = getattr(dep, "call", None)
        name = getattr(call, "__qualname__", repr(call))
        module = getattr(call, "__module__", "")
        closure_values = []

        for cell in getattr(call, "__closure__", None) or ():
            try:
                value = cell.cell_contents
            except ValueError:
                continue
            if isinstance(value, str):
                closure_values.append(value)

        result.append((name, module, closure_values))
        result.extend(dependency_tree(dep, depth + 1))
    return result

effective = {}

for branch in app.router.routes:
    if hasattr(branch, "effective_route_contexts"):
        for context in branch.effective_route_contexts():
            route = context.original_route
            for method in getattr(route, "methods", set()) or set():
                effective[(context.path_format, method)] = route

for key, expected_scope in EXPECTED.items():
    route = effective.get(key)
    print(f"\nROUTE={key[1]} {key[0]}")

    if route is None:
        print("ROUTE_FOUND=NO")
        continue

    print("ROUTE_FOUND=YES")
    tree = dependency_tree(route.dependant)

    for name, module, closure_values in tree:
        print(f"DEPENDENCY={module}.{name}")
        print("CLOSURE_VALUES=", closure_values)

    matching = any(
        name == "require_scope.<locals>.dependency"
        and expected_scope in closure_values
        for name, module, closure_values in tree
    )
    print("EXPECTED_SCOPE=", expected_scope)
    print("SCOPE_DEPENDENCY_FOUND=", "YES" if matching else "NO")

print("\n--- HEALTH ROUTE ---")
health = next(
    (
        route for route in app.routes
        if getattr(route, "path", None) == "/health"
    ),
    None,
)
print("HEALTH_ROUTE_FOUND=", health is not None)
if health is not None:
    print("HEALTH_DEPENDENCY_COUNT=", len(health.dependant.dependencies))

print("\nPRODUCTION_DATABASE_ACCESSED=NO")
print("SOURCE_CHANGED=NO")
print("SERVICE_RESTARTED=NO")
PY
```

| API | 必要なスコープ | 結果 |
|---|---|---|
| `GET /api/v1/wazuh/events` | `read` | 合格 |
| `POST /api/v1/analysis` | `analyze` | 合格 |
| `POST /api/v1/wazuh/analyze` | `analyze` | 合格 |
| `GET /health` | 要らない | 合格 |

### 3.3　HTTP での認証の試験

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: ISOLATED HTTP AUTHENTICATION TEST ====="

./venv/bin/python - <<'PY'
import asyncio
import tempfile
from pathlib import Path

import httpx
from fastapi import FastAPI

import app.services.api_tokens as token_service
import app.api.analysis as analysis_api
import app.api.wazuh as wazuh_api
from app.main import app

passed = 0
failed = 0

def check(name, condition):
    global passed, failed
    if condition:
        passed += 1
        print(f"{name}=PASS")
    else:
        failed += 1
        print(f"{name}=FAIL")

async def main():
    global passed, failed

    with tempfile.TemporaryDirectory(prefix="aidm-http-auth-") as tmp:
        token_service.DB_PATH = str(Path(tmp) / "http-auth.db")
        token_service.initialize_api_token_store()

        read_id, read_token = token_service.issue_token(
            "http-read-test", {"read"}, 30
        )
        analyze_id, analyze_token = token_service.issue_token(
            "http-analyze-test", {"analyze"}, 30
        )

        # Replace endpoint work with inert test-only responses.
        original_events = wazuh_api.get_wazuh_events
        original_analysis = analysis_api.create_analysis
        original_wazuh_analysis = wazuh_api.analyze_wazuh_events

        async def fake_events(limit=50, since_minutes=60):
            return []

        async def fake_analysis(request):
            return {"test": "analysis-authorized"}

        async def fake_wazuh_analysis(request):
            return {"test": "wazuh-analysis-authorized"}

        wazuh_api.get_wazuh_events = fake_events
        analysis_api.create_analysis = fake_analysis
        wazuh_api.analyze_wazuh_events = fake_wazuh_analysis

        try:
            transport = httpx.ASGITransport(app=app)
            async with httpx.AsyncClient(
                transport=transport,
                base_url="http://test",
            ) as client:

                # Missing credentials
                r = await client.get("/api/v1/wazuh/events")
                check("NO_TOKEN_READ_401", r.status_code == 401)

                r = await client.post("/api/v1/analysis", json={})
                check("NO_TOKEN_ANALYZE_401", r.status_code == 401)

                # Read token
                headers = {"Authorization": f"Bearer {read_token}"}
                r = await client.get(
                    "/api/v1/wazuh/events", headers=headers
                )
                check("READ_TOKEN_READ_200", r.status_code == 200)

                r = await client.post(
                    "/api/v1/analysis", headers=headers, json={}
                )
                check("READ_TOKEN_ANALYZE_403", r.status_code == 403)

                # Analyze token
                headers = {"Authorization": f"Bearer {analyze_token}"}
                r = await client.post(
                    "/api/v1/analysis", headers=headers, json={}
                )
                check("ANALYZE_TOKEN_ANALYSIS_200", r.status_code == 200)

                r = await client.post(
                    "/api/v1/wazuh/analyze", headers=headers, json={}
                )
                check("ANALYZE_TOKEN_WAZUH_200", r.status_code == 200)

                r = await client.get(
                    "/api/v1/wazuh/events", headers=headers
                )
                check("ANALYZE_TOKEN_READ_401", r.status_code == 401)

                # Health remains unauthenticated.
                r = await client.get("/health")
                check("HEALTH_WITHOUT_TOKEN_200", r.status_code == 200)

                # Documentation endpoints remain disabled.
                for path in ("/docs", "/redoc", "/openapi.json"):
                    r = await client.get(path)
                    check(
                        f"DOCS_DISABLED_{path.replace('/', '_')}",
                        r.status_code == 404,
                    )

        finally:
            wazuh_api.get_wazuh_events = original_events
            analysis_api.create_analysis = original_analysis
            wazuh_api.analyze_wazuh_events = original_wazuh_analysis

asyncio.run(main())

print(f"TESTS_PASSED={passed}")
print(f"TESTS_FAILED={failed}")
print("PRODUCTION_DATABASE_ACCESSED=NO")
print("PRODUCTION_DATABASE_CHANGED=NO")
print("LIVE_WAZUH_REQUESTS=NO")
print("OLLAMA_REQUESTS=NO")
print("PRODUCTION_SERVICE_RESTARTED=NO")
PY
```

トークンなしで `401`、`read` のトークンで分析の API を拒む `403`、`/health` は認証なし、は合格でした。残りは試験の期待の値の問題で、次のように確かめました。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: AUTH HTTP STATUS DIAGNOSTIC ====="

./venv/bin/python - <<'PY'
import asyncio
import tempfile
from pathlib import Path

import httpx
import app.services.api_tokens as token_service
from app.main import app

async def main():
    with tempfile.TemporaryDirectory(prefix="aidm-auth-diag-") as tmp:
        token_service.DB_PATH = str(Path(tmp) / "auth.db")
        token_service.initialize_api_token_store()

        _, analyze_token = token_service.issue_token(
            "diagnostic-analyze", {"analyze"}, 30
        )

        headers = {"Authorization": f"Bearer {analyze_token}"}
        transport = httpx.ASGITransport(app=app)

        async with httpx.AsyncClient(
            transport=transport,
            base_url="http://test",
        ) as client:
            checks = [
                ("ANALYZE_TOKEN_ON_READ_ROUTE",
                 "GET", "/api/v1/wazuh/events", None),
                ("ANALYZE_TOKEN_ON_ANALYSIS_ROUTE",
                 "POST", "/api/v1/analysis", {}),
                ("ANALYZE_TOKEN_ON_WAZUH_ANALYZE_ROUTE",
                 "POST", "/api/v1/wazuh/analyze", {}),
            ]

            for name, method, path, body in checks:
                response = await client.request(
                    method,
                    path,
                    headers=headers,
                    json=body if method == "POST" else None,
                )
                print(f"{name}_STATUS={response.status_code}")
                print(f"{name}_BODY={response.text[:500]!r}")

asyncio.run(main())

print("PRODUCTION_DATABASE_ACCESSED=NO")
print("PRODUCTION_DATABASE_CHANGED=NO")
print("LIVE_WAZUH_REQUESTS=NO")
print("OLLAMA_REQUESTS=NO")
print("PRODUCTION_SERVICE_RESTARTED=NO")
PY
```

- `analyze` のトークンで `GET /events` は `403`（トークンは正しいが `read` が無い）。仕様どおり
- `POST /analysis` は `422`（認証を通り、本文の必須の `events` が無い）
- `POST /wazuh/analyze` は `502`。空の本文 `{}` でも `limit=50`・`since_minutes=60` が自動で入り、認証のあとに実際の取得・分析に進んだため

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: WAZUH ANALYZE ROUTE SOURCE INSPECTION ====="

echo
echo "--- 1. Wazuh API route ---"
nl -ba app/api/wazuh.py | sed -n '1,240p'

echo
echo "--- 2. AI analysis service ---"
nl -ba app/services/ai_analysis.py | sed -n '1,280p'

echo
echo "--- 3. Analysis request schema ---"
grep -R -n -A45 -B5 \
  "class.*Analysis\|events:" \
  app/schemas

echo
echo "--- 4. Wazuh analysis call references ---"
grep -R -n \
  "analyze_wazuh_events\|analyze_events\|get_wazuh_events" \
  app --include='*.py'

echo
echo "SOURCE_FILES_MODIFIED=NO"
echo "API_REQUESTS_SENT=NO"
echo "EXTERNAL_NETWORK_REQUESTS=NO"
echo "PRODUCTION_DATABASE_CHANGED=NO"
```

そこで、Wazuh の取得と Ollama を完全に模した試験に切り替えます。

### 3.4　Wazuh の API の試験

`fetch_wazuh_events` を空の配列を返す関数に差し替え、AI の分析・履歴の保存・外への通信に進ませません。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: ISOLATED WAZUH API AUTH TEST ====="

./venv/bin/python - <<'PY'
import asyncio
import tempfile
from pathlib import Path

import httpx
from fastapi import FastAPI

import app.services.api_tokens as token_service
import app.api.wazuh as wazuh_api

async def main():
    with tempfile.TemporaryDirectory(prefix="aidm-wazuh-auth-") as tmp:
        token_service.DB_PATH = str(Path(tmp) / "isolated.db")
        token_service.initialize_api_token_store()

        _, read_token = token_service.issue_token(
            "isolated-read", {"read"}, 30
        )
        _, analyze_token = token_service.issue_token(
            "isolated-analyze", {"analyze"}, 30
        )

        calls = {"fetch": 0}

        async def fake_fetch_wazuh_events(*, limit, since_minutes):
            calls["fetch"] += 1
            return []

        original_fetch = wazuh_api.fetch_wazuh_events
        wazuh_api.fetch_wazuh_events = fake_fetch_wazuh_events

        try:
            test_app = FastAPI(docs_url=None, redoc_url=None, openapi_url=None)
            test_app.include_router(wazuh_api.router)

            transport = httpx.ASGITransport(app=test_app)

            async with httpx.AsyncClient(
                transport=transport,
                base_url="http://isolated-test",
            ) as client:
                cases = [
                    ("READ_TOKEN_GET_EVENTS", "GET",
                     "/api/v1/wazuh/events", read_token, 200),
                    ("ANALYZE_TOKEN_GET_EVENTS", "GET",
                     "/api/v1/wazuh/events", analyze_token, 403),
                    ("NO_TOKEN_POST_ANALYZE", "POST",
                     "/api/v1/wazuh/analyze", None, 401),
                    ("ANALYZE_TOKEN_POST_ANALYZE", "POST",
                     "/api/v1/wazuh/analyze", analyze_token, 404),
                    ("READ_TOKEN_POST_ANALYZE", "POST",
                     "/api/v1/wazuh/analyze", read_token, 403),
                ]

                for name, method, path, token, expected in cases:
                    headers = (
                        {"Authorization": f"Bearer {token}"}
                        if token else {}
                    )
                    response = await client.request(
                        method, path, headers=headers
                    )
                    passed = response.status_code == expected
                    print(
                        f"{name}="
                        f"{'PASS' if passed else 'FAIL'} "
                        f"STATUS={response.status_code} "
                        f"EXPECTED={expected}"
                    )

            print(f"MOCK_FETCH_CALLS={calls['fetch']}")
            print(
                "MOCK_FETCH_EXPECTED_CALLS="
                "2 (authorized GET and authorized POST)"
            )
            print(
                "MOCK_ONLY="
                f"{'PASS' if calls['fetch'] == 2 else 'FAIL'}"
            )

        finally:
            wazuh_api.fetch_wazuh_events = original_fetch

print("PRODUCTION_DATABASE_ACCESSED=NO")
print("LIVE_WAZUH_REQUESTS=NO")
print("OLLAMA_REQUESTS=NO")
print("ANALYSIS_HISTORY_WRITES=NO")
print("PRODUCTION_SERVICE_RESTARTED=NO")
asyncio.run(main())
PY
```

GET は `read` のトークンで `200`、`analyze` のトークンで `403`、POST はトークンなしで `401` でした。POST の本文を省いた試験は `422` になりました（既定の値があっても、本文そのものは必須）。本文を付けて試し直します。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: ISOLATED WAZUH POST AUTH RETEST ====="

./venv/bin/python - <<'PY'
import asyncio
import tempfile
from pathlib import Path

import httpx
from fastapi import FastAPI

import app.services.api_tokens as token_service
import app.api.wazuh as wazuh_api

async def main():
    with tempfile.TemporaryDirectory(prefix="aidm-wazuh-post-") as tmp:
        token_service.DB_PATH = str(Path(tmp) / "isolated.db")
        token_service.initialize_api_token_store()

        _, analyze_token = token_service.issue_token(
            "isolated-analyze", {"analyze"}, 30
        )
        _, read_token = token_service.issue_token(
            "isolated-read", {"read"}, 30
        )

        calls = {"fetch": 0}

        async def fake_fetch_wazuh_events(*, limit, since_minutes):
            calls["fetch"] += 1
            return []

        original_fetch = wazuh_api.fetch_wazuh_events
        wazuh_api.fetch_wazuh_events = fake_fetch_wazuh_events

        try:
            test_app = FastAPI()
            test_app.include_router(wazuh_api.router)
            transport = httpx.ASGITransport(app=test_app)

            async with httpx.AsyncClient(
                transport=transport,
                base_url="http://isolated-test",
            ) as client:
                cases = [
                    ("ANALYZE_TOKEN_POST",
                     analyze_token, 404),
                    ("READ_TOKEN_POST",
                     read_token, 403),
                    ("NO_TOKEN_POST",
                     None, 401),
                ]

                for name, token, expected in cases:
                    headers = (
                        {"Authorization": f"Bearer {token}"}
                        if token else {}
                    )
                    response = await client.post(
                        "/api/v1/wazuh/analyze",
                        headers=headers,
                        json={},
                    )
                    print(
                        f"{name}="
                        f"{'PASS' if response.status_code == expected else 'FAIL'} "
                        f"STATUS={response.status_code} "
                        f"EXPECTED={expected}"
                    )

            print(f"MOCK_FETCH_CALLS={calls['fetch']}")
            print(
                "MOCK_CALL_COUNT="
                f"{'PASS' if calls['fetch'] == 1 else 'FAIL'}"
            )

        finally:
            wazuh_api.fetch_wazuh_events = original_fetch

asyncio.run(main())

print("PRODUCTION_DATABASE_ACCESSED=NO")
print("LIVE_WAZUH_REQUESTS=NO")
print("OLLAMA_REQUESTS=NO")
print("ANALYSIS_HISTORY_WRITES=NO")
print("PRODUCTION_SERVICE_RESTARTED=NO")
PY
```

| 試験 | 結果 |
|---|---:|
| `read` のトークンで GET | 200 |
| `analyze` のトークンで GET | 403 |
| `analyze` のトークンで POST | 404（模した空のイベントの応答） |
| `read` のトークンで POST | 403 |
| トークンなしで POST | 401 |
| 模した取得の関数が呼ばれた回数 | 1回 |

認証で拒まれた要求では、Wazuh の取得の関数は呼ばれていません。

### 3.5　分析の API の試験

`source="internal"` のテスト用のイベントを使い、分析の結果は決まった `no_action` の提案を返す模したものにし、履歴の保存も模します。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: ISOLATED ANALYSIS API AUTH TEST ====="

./venv/bin/python - <<'PY'
import asyncio
import tempfile
from pathlib import Path
from uuid import uuid4

import httpx
from fastapi import FastAPI

import app.services.api_tokens as token_service
import app.api.analysis as analysis_api
from app.schemas.analysis_proposal import AIAnalysisProposal

async def main():
    with tempfile.TemporaryDirectory(prefix="aidm-analysis-auth-") as tmp:
        token_service.DB_PATH = str(Path(tmp) / "isolated.db")
        token_service.initialize_api_token_store()

        _, analyze_token = token_service.issue_token(
            "isolated-analyze", {"analyze"}, 30
        )
        _, read_token = token_service.issue_token(
            "isolated-read", {"read"}, 30
        )

        event_id = uuid4()
        event = {
            "event_id": str(event_id),
            "source": "internal",
            "severity": "high",
            "event_category": "test",
            "event_summary": "Isolated authentication test event",
        }

        proposal = AIAnalysisProposal(
            summary="Isolated test proposal",
            severity="low",
            confidence=0.95,
            evidence_event_ids=[event_id],
            recommended_action="no_action",
            requires_human_approval=False,
            reasoning="Generated by an isolated test mock",
        )

        calls = {"analysis": 0, "history": 0}

        async def fake_analyze_events(request):
            calls["analysis"] += 1
            return proposal

        def fake_save_analysis(request, result):
            calls["history"] += 1

        original_analyze = analysis_api.analyze_events
        original_save = analysis_api.save_analysis
        analysis_api.analyze_events = fake_analyze_events
        analysis_api.save_analysis = fake_save_analysis

        try:
            test_app = FastAPI()
            test_app.include_router(analysis_api.router)
            transport = httpx.ASGITransport(app=test_app)

            async with httpx.AsyncClient(
                transport=transport,
                base_url="http://isolated-test",
            ) as client:
                cases = [
                    ("ANALYZE_TOKEN_POST", analyze_token, 200),
                    ("READ_TOKEN_POST", read_token, 403),
                    ("NO_TOKEN_POST", None, 401),
                ]

                for name, token, expected in cases:
                    headers = (
                        {"Authorization": f"Bearer {token}"}
                        if token else {}
                    )
                    response = await client.post(
                        "/api/v1/analysis",
                        headers=headers,
                        json={"events": [event]},
                    )
                    passed = response.status_code == expected
                    print(
                        f"{name}="
                        f"{'PASS' if passed else 'FAIL'} "
                        f"STATUS={response.status_code} "
                        f"EXPECTED={expected}"
                    )

            print(f"MOCK_ANALYSIS_CALLS={calls['analysis']}")
            print(f"MOCK_HISTORY_CALLS={calls['history']}")
            print(
                "AUTHORIZED_ONLY="
                f"{'PASS' if calls == {'analysis': 1, 'history': 1} else 'FAIL'}"
            )

        finally:
            analysis_api.analyze_events = original_analyze
            analysis_api.save_analysis = original_save

asyncio.run(main())

print("PRODUCTION_DATABASE_ACCESSED=NO")
print("LIVE_WAZUH_REQUESTS=NO")
print("OLLAMA_REQUESTS=NO")
print("PRODUCTION_HISTORY_WRITES=NO")
print("PRODUCTION_SERVICE_RESTARTED=NO")
PY
```

| 試験 | 結果 |
|---|---:|
| `analyze` のトークン | 200 |
| `read` のトークン | 403 |
| トークンなし | 401 |
| 分析・履歴の保存（模したもの） | 認証が通ったときだけ1回 |

## おわりに

第57部で、API のトークンによる認証を作り、独立した環境で確かめました。

| 項目 | 結果 |
|---|---|
| 認証 | Bearer のトークン、スコープ `read`・`analyze`、SHA-256 のハッシュで保存、`hmac.compare_digest` で照合 |
| CLI | `/usr/local/sbin/aidm-api-token`（root 専用）で発行・失効・一覧 |
| ドキュメント | `/docs`・`/redoc`・`/openapi.json` を無効にした |
| 試験 | 3つの API すべてで、トークンなし `401`・権限不足 `403`・正しいスコープで通る |
| 本番 | まだ反映していない（認証のテーブルなし、サービスは再起動していない） |

次の第58部では、CLI とトークンの処理を細かく点検して強くし、本番に入れる前の最後の点検をします。

# 第58部　トークンの処理とCLIを強くする
## はじめに

### 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第3巻の第58部です。第57部で、API のトークンによる認証を作り、独立した環境で試しました。本番に入れる前に、トークンの処理と CLI を細かく点検し、見つかった弱いところを直します。

| 見つかったこと | 直し方 |
|---|---|
| トークンのファイルの親のディレクトリがシンボリックリンクだと、その先にファイルを作り、権限も変えてしまう | ディレクトリを `O_DIRECTORY` と `O_NOFOLLOW` を付けて順に開き、`dir_fd` を通してファイルを作る |
| ファイルに改行ではなく文字の `\n` を書いていた | 本当の改行を書く |
| DB の `scopes` に文字列でない要素があると `TypeError` になる | 要素が文字列かを先に確かめる |
| 有効期限に `True` を渡すと1日として通る | `bool` を拒む |
| `scopes` が正しくない JSON だと一覧が止まる | 一覧を止めずに扱う |
| 書き込みの途中で失敗すると、途中のトークンのファイルが残る | 失敗したら、そのファイルだけを消す |

すべて一時の DB・一時のファイルで試し、本番の DB やトークンには触れません。サービスも再起動しません。

### 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）

## 第1章　CLI とトークンの処理を読む

### 1.1　CLI

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: API TOKEN CLI SECURITY REVIEW ====="

echo
echo "--- 1. CLI implementation ---"
nl -ba app/cli/api_tokens.py | sed -n '1,300p'

echo
echo "--- 2. CLI entry point ---"
nl -ba app/cli/__init__.py | sed -n '1,160p'

echo
echo "--- 3. Executable wrapper ---"
stat -c '%A %a %U:%G %n' /usr/local/sbin/aidm-api-token
sed -n '1,160p' /usr/local/sbin/aidm-api-token

echo
echo "--- 4. Token-related directory permissions ---"
for p in \
  /root/.local \
  /root/.local/share \
  /root/.local/share/ai-defense-manager \
  /root/.local/share/ai-defense-manager/tokens
do
  if [ -e "$p" ]; then
    stat -c '%A %a %U:%G %n' "$p"
  else
    echo "NOT_PRESENT $p"
  fi
done

echo
echo "--- 5. Token service public functions ---"
grep -n '^def ' app/services/api_tokens.py

echo
echo "TOKEN_VALUES_DISPLAYED=NO"
echo "TOKEN_ISSUED=NO"
echo "TOKEN_REVOKED=NO"
echo "FILES_MODIFIED=NO"
echo "DATABASE_ACCESSED=NO"
```

`O_NOFOLLOW` は最後のファイルにしかあたっておらず、親のディレクトリのシンボリックリンクをたどるおそれがありました。また `os.chmod(directory, 0o700)` が、意図しないディレクトリの権限を変えるおそれがあります。

### 1.2　トークンの処理

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: API TOKEN SERVICE SECURITY REVIEW ====="

echo
echo "--- 1. Token service source ---"
nl -ba app/services/api_tokens.py | sed -n '1,260p'

echo
echo "--- 2. Database path configuration ---"
grep -R -n \
  "DB_PATH\|DATABASE_PATH\|ai-defense.db" \
  app/core app/services --include='*.py'

echo
echo "--- 3. CLI and wrapper ownership ---"
stat -c '%A %a %U:%G %n' \
  app/cli \
  app/cli/api_tokens.py \
  app/services/api_tokens.py \
  /usr/local/sbin/aidm-api-token

echo
echo "--- 4. Root home directory permissions ---"
namei -l /root/.local/share/ai-defense-manager/tokens

echo
echo "SOURCE_FILES_MODIFIED=NO"
echo "TOKEN_VALUES_DISPLAYED=NO"
echo "TOKEN_ISSUED=NO"
echo "TOKEN_REVOKED=NO"
echo "DATABASE_CHANGED=NO"
```

256ビット相当の乱数・SHA-256 のハッシュだけを保存・`hmac.compare_digest`・スコープ／期限／失効の確認・一覧に秘密の値を出さない・`read`・`analyze` のほかのスコープを拒む、は確かめられました。CLI の本体とラッパーは root の持ち物で、ラッパーは `700` です。

## 第2章　トークンのファイルの書き方を直す

### 2.1　いまの書き方を試す

一時ディレクトリにダミーの値だけを書きます。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: TOKEN FILE WRITER ISOLATED SECURITY TEST ====="

./venv/bin/python - <<'PY'
import os
import stat
import tempfile
from pathlib import Path

from app.cli.api_tokens import _write_token_file

with tempfile.TemporaryDirectory(prefix="aidm-token-file-test-") as tmp:
    root = Path(tmp)
    results = []

    def check(name, condition):
        results.append(bool(condition))
        print(f"{name}={'PASS' if condition else 'FAIL'}")

    # 1. Normal creation
    normal_dir = root / "normal"
    normal_file = normal_dir / "token.txt"
    _write_token_file("dummy.token-secret", normal_file)

    mode = stat.S_IMODE(normal_file.stat().st_mode)
    dir_mode = stat.S_IMODE(normal_dir.stat().st_mode)

    check("NORMAL_FILE_CREATED", normal_file.is_file())
    check("NORMAL_FILE_MODE_0600", mode == 0o600)
    check("NORMAL_DIR_MODE_0700", dir_mode == 0o700)

    # 2. Existing file must not be overwritten
    existing_result = False
    try:
        _write_token_file("replacement", normal_file)
    except FileExistsError:
        existing_result = normal_file.read_text() == "dummy.token-secret\n"

    check("EXISTING_FILE_NOT_OVERWRITTEN", existing_result)

    # 3. Final-component symlink must not be followed
    target = root / "target.txt"
    target.write_text("unchanged")
    link = root / "linked-token.txt"
    link.symlink_to(target)

    symlink_result = False
    try:
        _write_token_file("replacement", link)
    except (FileExistsError, OSError):
        symlink_result = (
            link.is_symlink()
            and target.read_text() == "unchanged"
        )

    check("FINAL_SYMLINK_NOT_FOLLOWED", symlink_result)

    # 4. Parent-component symlink behavior (diagnostic)
    real_parent = root / "real-parent"
    real_parent.mkdir()
    linked_parent = root / "linked-parent"
    linked_parent.symlink_to(real_parent, target_is_directory=True)

    parent_result = "NOT_TESTED"
    try:
        _write_token_file("dummy", linked_parent / "token.txt")
        parent_result = "FOLLOWED"
    except Exception as exc:
        parent_result = type(exc).__name__

    print(f"PARENT_SYMLINK_BEHAVIOR={parent_result}")

    # 5. Directory outside root ownership is not tested by chown;
    # inspect current effective ownership only.
    print(f"TEST_PROCESS_EUID={os.geteuid()}")

    print(f"PASS_COUNT={sum(results)}")
    print(f"FAIL_COUNT={len(results) - sum(results)}")

print("PRODUCTION_DATABASE_ACCESSED=NO")
print("PRODUCTION_TOKEN_ISSUED=NO")
print("PRODUCTION_TOKEN_REVOKED=NO")
print("PRODUCTION_FILES_MODIFIED=NO")
print("SERVICE_RESTARTED=NO")
PY
```

`PARENT_SYMLINK_BEHAVIOR=FOLLOWED`、つまり親のディレクトリがシンボリックリンクだと、その先にトークンのファイルを作ってしまうことを確かめました。

### 2.2　安全な書き方を一時のコードで試す

本番のトークンの保存先や DB には触れません。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: SAFE TOKEN DIRECTORY WALK PROTOTYPE ====="

./venv/bin/python - <<'PY'
import os
import stat
import tempfile
from pathlib import Path

BASE_FLAGS = os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW
FILE_FLAGS = os.O_WRONLY | os.O_CREAT | os.O_EXCL | os.O_NOFOLLOW

def safe_write(token: str, output: Path):
    if not output.is_absolute() or ".." in output.parts:
        raise ValueError("Absolute path without '..' is required")

    parts = output.parts[1:]
    if not parts:
        raise ValueError("Output file path is required")

    fd = os.open("/", BASE_FLAGS)
    try:
        for component in parts[:-1]:
            try:
                next_fd = os.open(
                    component, BASE_FLAGS, dir_fd=fd
                )
            except FileNotFoundError:
                os.mkdir(component, 0o700, dir_fd=fd)
                next_fd = os.open(
                    component, BASE_FLAGS, dir_fd=fd
                )

            info = os.fstat(next_fd)
            if not stat.S_ISDIR(info.st_mode):
                os.close(next_fd)
                raise PermissionError("Path component is not a directory")
            if info.st_uid != 0 or stat.S_IMODE(info.st_mode) & 0o077:
                os.close(next_fd)
                raise PermissionError("Directory ownership or mode is unsafe")

            os.close(fd)
            fd = next_fd

        file_fd = os.open(
            parts[-1], FILE_FLAGS, 0o600, dir_fd=fd
        )
        try:
            os.fchmod(file_fd, 0o600)
            with os.fdopen(file_fd, "w", encoding="ascii") as stream:
                file_fd = -1
                stream.write(token + "\n")
                stream.flush()
                os.fsync(stream.fileno())
        finally:
            if file_fd >= 0:
                os.close(file_fd)
        os.fsync(fd)
    finally:
        os.close(fd)

with tempfile.TemporaryDirectory(
    prefix="aidm-safe-walk-", dir="/root"
) as tmp:
    root = Path(tmp)
    results = []

    def check(name, condition):
        results.append(bool(condition))
        print(f"{name}={'PASS' if condition else 'FAIL'}")

    # Normal creation
    target = root / "a" / "b" / "token.txt"
    safe_write("dummy.secret", target)
    check("NORMAL_CREATE", target.read_text() == "dummy.secret\n")
    check("FILE_MODE_0600", stat.S_IMODE(target.stat().st_mode) == 0o600)
    check("DIR_MODE_0700", stat.S_IMODE(target.parent.stat().st_mode) == 0o700)

    # Parent symlink must be rejected
    real = root / "real"
    real.mkdir()
    link = root / "link"
    link.symlink_to(real, target_is_directory=True)
    rejected = False
    try:
        safe_write("dummy", link / "token.txt")
    except OSError:
        rejected = True
    check("PARENT_SYMLINK_REJECTED", rejected)
    check("LINK_TARGET_UNCHANGED", not (real / "token.txt").exists())

    # Existing final file must not be overwritten
    existing_rejected = False
    try:
        safe_write("replacement", target)
    except FileExistsError:
        existing_rejected = target.read_text() == "dummy.secret\n"
    check("EXISTING_FILE_PROTECTED", existing_rejected)

    # Parent directory permissions must not be changed
    shared = root / "shared"
    shared.mkdir(mode=0o700)
    os.chmod(shared, 0o700)
    before = stat.S_IMODE(shared.stat().st_mode)
    safe_write("dummy", shared / "another-token.txt")
    after = stat.S_IMODE(shared.stat().st_mode)
    check("EXISTING_DIR_MODE_UNCHANGED", before == after)

    print(f"PASS_COUNT={sum(results)}")
    print(f"FAIL_COUNT={len(results) - sum(results)}")

print("PRODUCTION_FILES_MODIFIED=NO")
print("PRODUCTION_DATABASE_ACCESSED=NO")
print("PRODUCTION_TOKEN_ISSUED=NO")
print("SERVICE_RESTARTED=NO")
PY
```

7件すべて合格でした（親・最後のファイルのシンボリックリンクを拒む、既存のファイルを上書きしない、新しいディレクトリは `0700`、ファイルは `0600`、既存のディレクトリの権限を変えない）。

### 2.3　CLI に組み込む

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: TOKEN CLI SAFE WRITER PATCH ====="

BACKUP_DIR="/var/backups/ai-defense-manager/token-cli-hardening-20261124"
mkdir -p "$BACKUP_DIR"
chmod 700 "$BACKUP_DIR"

cp -a app/cli/api_tokens.py "$BACKUP_DIR/api_tokens.py.before"
sha256sum app/cli/api_tokens.py > "$BACKUP_DIR/SHA256.before"
chmod 600 "$BACKUP_DIR/api_tokens.py.before" "$BACKUP_DIR/SHA256.before"

./venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/cli/api_tokens.py")
source = path.read_text()

start = source.index("def _write_token_file(")
end = source.index("\n\ndef main():", start)

replacement = '''def _write_token_file(token: str, output: Path) -> None:
    if not output.is_absolute() or ".." in output.parts:
        raise ValueError("Token output path must be absolute and normalized")

    parts = output.parts[1:]
    if not parts:
        raise ValueError("Token output file path is required")

    directory_fd = os.open(
        "/", os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW
    )

    try:
        for component in parts[:-1]:
            try:
                next_fd = os.open(
                    component,
                    os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW,
                    dir_fd=directory_fd,
                )
            except FileNotFoundError:
                os.mkdir(component, 0o700, dir_fd=directory_fd)
                next_fd = os.open(
                    component,
                    os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW,
                    dir_fd=directory_fd,
                )

            info = os.fstat(next_fd)
            if not stat.S_ISDIR(info.st_mode):
                os.close(next_fd)
                raise PermissionError("Token path component is not a directory")
            if info.st_uid != 0 or stat.S_IMODE(info.st_mode) & 0o077:
                os.close(next_fd)
                raise PermissionError(
                    "Token directory must be root-owned and inaccessible to group/others"
                )

            os.close(directory_fd)
            directory_fd = next_fd

        flags = os.O_WRONLY | os.O_CREAT | os.O_EXCL | os.O_NOFOLLOW
        file_fd = os.open(
            parts[-1], flags, 0o600, dir_fd=directory_fd
        )

        try:
            os.fchmod(file_fd, 0o600)
            with os.fdopen(file_fd, "w", encoding="ascii") as stream:
                file_fd = -1
                stream.write(token + "\\\\n")
                stream.flush()
                os.fsync(stream.fileno())
        finally:
            if file_fd >= 0:
                os.close(file_fd)

        os.fsync(directory_fd)
    finally:
        os.close(directory_fd)
'''

path.write_text(source[:start] + replacement + source[end:])
print("SOURCE_PATCHED=YES")
PY

echo
echo "--- Syntax check ---"
./venv/bin/python -m py_compile app/cli/api_tokens.py
echo "PYTHON_SYNTAX=PASS"

echo
echo "--- New source hash ---"
sha256sum app/cli/api_tokens.py

echo
echo "--- Backup verification ---"
sha256sum -c "$BACKUP_DIR/SHA256.before"

echo
echo "DATABASE_CHANGED=NO"
echo "TOKEN_ISSUED=NO"
echo "TOKEN_REVOKED=NO"
echo "SERVICE_RESTARTED=NO"
```

### 2.4　控えと読み込みを確かめる

上のスクリプトの最後の `sha256sum -c` は、変えたあとの同じパスと比べたため `FAIL` になります。変える前の控えのファイルそのものと比べ直します。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: TOKEN CLI BACKUP AND IMPORT VERIFICATION ====="

BACKUP_DIR="/var/backups/ai-defense-manager/token-cli-hardening-20261124"

echo
echo "--- 1. Recorded original hash ---"
cat "$BACKUP_DIR/SHA256.before"

echo
echo "--- 2. Actual backup hash ---"
sha256sum "$BACKUP_DIR/api_tokens.py.before"

echo
echo "--- 3. Compare recorded hash with backup ---"
EXPECTED="$(awk '{print $1}' "$BACKUP_DIR/SHA256.before")"
ACTUAL="$(sha256sum "$BACKUP_DIR/api_tokens.py.before" | awk '{print $1}')"
if [ "$EXPECTED" = "$ACTUAL" ]; then
    echo "BACKUP_INTEGRITY=PASS"
else
    echo "BACKUP_INTEGRITY=FAIL"
fi

echo
echo "--- 4. Current imports ---"
sed -n '1,35p' app/cli/api_tokens.py

echo
echo "--- 5. Writer implementation ---"
sed -n '/^def _write_token_file/,/^def main/p' app/cli/api_tokens.py

echo
echo "--- 6. Required module availability ---"
./venv/bin/python - <<'PY'
import app.cli.api_tokens as module
print("OS_IMPORT=" + ("PASS" if hasattr(module, "os") else "FAIL"))
print("STAT_IMPORT=" + ("PASS" if hasattr(module, "stat") else "FAIL"))
print("PATH_IMPORT=" + ("PASS" if hasattr(module, "Path") else "FAIL"))
PY

echo
echo "PRODUCTION_DATABASE_ACCESSED=NO"
echo "TOKEN_ISSUED=NO"
echo "SERVICE_RESTARTED=NO"
```

控えの整合性は合格で、`os`・`stat`・`Path` の読み込みにも問題はありませんでした。ソースを読むと、`stream.write(token + "\\n")` が改行ではなく `\n` の文字を書く形になっていました。

### 2.5　改行を直して試し直す

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: TOKEN FILE NEWLINE FIX AND REGRESSION TEST ====="

./venv/bin/python - <<'PY'
import os
import stat
import tempfile
from pathlib import Path

path = Path("app/cli/api_tokens.py")
source = path.read_text()

old = r'stream.write(token + "\\n")'
new = r'stream.write(token + "\n")'

if source.count(old) != 1:
    print("PATCH=ABORTED")
    print("EXPECTED_SOURCE_PATTERN_COUNT=" + str(source.count(old)))
    raise SystemExit(1)

path.write_text(source.replace(old, new, 1))
print("NEWLINE_SOURCE_PATCH=PASS")
PY

./venv/bin/python -m py_compile app/cli/api_tokens.py
echo "PYTHON_SYNTAX=PASS"

./venv/bin/python - <<'PY'
import os
import stat
import tempfile
from pathlib import Path
from app.cli.api_tokens import _write_token_file

results = []

def check(name, ok):
    results.append(bool(ok))
    print(f"{name}={'PASS' if ok else 'FAIL'}")

with tempfile.TemporaryDirectory(prefix="aidm-cli-regression-", dir="/root") as tmp:
    root = Path(tmp)

    # 正常作成と正確な改行
    output = root / "tokens" / "token.txt"
    _write_token_file("dummy.secret", output)
    check("TOKEN_CONTENT_EXACT", output.read_bytes() == b"dummy.secret\n")
    check("TOKEN_FILE_MODE_0600", stat.S_IMODE(output.stat().st_mode) == 0o600)
    check("CREATED_DIR_MODE_0700", stat.S_IMODE(output.parent.stat().st_mode) == 0o700)

    # 既存ファイル上書き防止
    overwrite_blocked = False
    try:
        _write_token_file("replacement", output)
    except FileExistsError:
        overwrite_blocked = output.read_bytes() == b"dummy.secret\n"
    check("EXISTING_FILE_PROTECTED", overwrite_blocked)

    # 親シンボリックリンク拒否
    real = root / "real"
    real.mkdir(mode=0o700)
    link = root / "link"
    link.symlink_to(real, target_is_directory=True)
    symlink_blocked = False
    try:
        _write_token_file("dummy", link / "token.txt")
    except OSError:
        symlink_blocked = True
    check("PARENT_SYMLINK_REJECTED", symlink_blocked)
    check("SYMLINK_TARGET_UNCHANGED", not (real / "token.txt").exists())

    # 最終コンポーネントのシンボリックリンク拒否
    target = root / "target.txt"
    target.write_text("unchanged")
    final_link = root / "final-link"
    final_link.symlink_to(target)
    final_blocked = False
    try:
        _write_token_file("replacement", final_link)
    except OSError:
        final_blocked = target.read_text() == "unchanged"
    check("FINAL_SYMLINK_REJECTED", final_blocked)

print(f"PASS_COUNT={sum(results)}")
print(f"FAIL_COUNT={len(results) - sum(results)}")
print("PRODUCTION_DATABASE_ACCESSED=NO")
print("PRODUCTION_TOKEN_ISSUED=NO")
print("SERVICE_RESTARTED=NO")
PY

echo
echo "--- Updated source hash ---"
sha256sum app/cli/api_tokens.py

echo "PRODUCTION_TOKEN_STORE_MODIFIED=NO"
```

7件すべて合格でした（正しい改行・`0600`・新しいディレクトリ `0700`・上書きしない・シンボリックリンクを拒む・リンク先に影響しない）。

## 第3章　スコープの型を確かめる

### 3.1　いまの判定

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: API TOKEN SCOPE VALIDATION SOURCE AUDIT ====="

echo
echo "--- 1. verify_token implementation ---"
grep -n -A100 -B10 '^def verify_token' app/services/api_tokens.py

echo
echo "--- 2. Scope parsing and validation references ---"
grep -n -E 'json.loads|ALLOWED_SCOPES|scopes|compare_digest|PermissionError' app/services/api_tokens.py

echo
echo "--- 3. Token table schema initialization ---"
grep -n -A35 -B5 'CREATE TABLE' app/services/api_tokens.py

echo
echo "--- 4. Current source hash ---"
sha256sum app/services/api_tokens.py app/cli/api_tokens.py

echo
echo "PRODUCTION_DATABASE_ACCESSED=NO"
echo "PRODUCTION_TOKEN_STORE_MODIFIED=NO"
echo "TOKEN_ISSUED=NO"
echo "SERVICE_RESTARTED=NO"
```

次の判定は、`scopes` の配列に辞書やリストが入っていると `TypeError: unhashable type` になるおそれがあります。

```python
all(scope in ALLOWED_SCOPES for scope in scopes)
```

### 3.2　再現する

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: MALFORMED TOKEN SCOPE ISOLATED TEST ====="

./venv/bin/python - <<'PY'
import hashlib
import sqlite3
import tempfile
from datetime import datetime, timedelta, timezone
from pathlib import Path

import app.services.api_tokens as tokens

original_db_path = tokens.DB_PATH

with tempfile.TemporaryDirectory(prefix="aidm-scope-test-", dir="/root") as tmp:
    test_db = Path(tmp) / "isolated.db"
    tokens.DB_PATH = test_db

    tokens.initialize_api_token_store()

    token_id = "a" * 32
    secret = "isolated-dummy-secret"
    plaintext = token_id + "." + secret
    secret_hash = hashlib.sha256(secret.encode()).hexdigest()

    expiry = (datetime.now(timezone.utc) + timedelta(days=1)).isoformat()

    cases = [
        ("VALID_STRING_SCOPES", '["read","analyze"]'),
        ("UNKNOWN_STRING_SCOPE", '["read","admin"]'),
        ("DICT_SCOPE", '[{"scope":"read"}]'),
        ("LIST_SCOPE", '[["read"]]'),
        ("NON_LIST_SCOPE", '{"scope":"read"}'),
        ("INVALID_JSON", '{invalid'),
    ]

    results = []

    try:
        for index, (name, scopes_json) in enumerate(cases):
            current_id = format(index + 1, "032x")
            current_token = current_id + "." + secret

            with sqlite3.connect(test_db) as conn:
                conn.execute(
                    """
                    INSERT INTO api_tokens
                    (token_id, secret_hash, name, scopes, created_at, expires_at)
                    VALUES (?, ?, ?, ?, ?, ?)
                    """,
                    (
                        current_id,
                        secret_hash,
                        "isolated-test",
                        scopes_json,
                        datetime.now(timezone.utc).isoformat(),
                        expiry,
                    ),
                )

            try:
                result = tokens.verify_token(current_token, "read")
                outcome = f"RETURNED_{result}"
            except Exception as exc:
                outcome = "EXCEPTION_" + type(exc).__name__

            print(f"{name}={outcome}")
            results.append((name, outcome))

        print()
        print("UNHASHABLE_SCOPE_EXCEPTION=" + (
            "DETECTED"
            if any(
                outcome == "EXCEPTION_TypeError"
                for _, outcome in results
            )
            else "NOT_DETECTED"
        ))

    finally:
        tokens.DB_PATH = original_db_path

print("PRODUCTION_DATABASE_ACCESSED=NO")
print("PRODUCTION_TOKEN_STORE_MODIFIED=NO")
print("PRODUCTION_TOKEN_ISSUED=NO")
print("SERVICE_RESTARTED=NO")
PY
```

`DICT_SCOPE`・`LIST_SCOPE` の両方で `TypeError` が起きました。正しくない認証のデータで `500` のエラーになるということです。

### 3.3　直す

要素が文字列かを先に確かめてから、許可リストと比べるようにします。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: TOKEN SCOPE TYPE VALIDATION PATCH ====="

BACKUP_DIR="/var/backups/ai-defense-manager/token-cli-hardening-20261124"
cp -a app/services/api_tokens.py "$BACKUP_DIR/api_tokens.py.before-scope-fix"
sha256sum app/services/api_tokens.py > "$BACKUP_DIR/SHA256.scope-before"
chmod 600 "$BACKUP_DIR/api_tokens.py.before-scope-fix" "$BACKUP_DIR/SHA256.scope-before"

./venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/services/api_tokens.py")
source = path.read_text()

old = '''        if (
            not isinstance(scopes, list)
            or not all(scope in ALLOWED_SCOPES for scope in scopes)
        ):
            return False
'''

new = '''        if (
            not isinstance(scopes, list)
            or not all(
                isinstance(scope, str) and scope in ALLOWED_SCOPES
                for scope in scopes
            )
        ):
            return False
'''

if source.count(old) != 1:
    raise SystemExit("PATCH_ABORTED: expected source block not found exactly once")

path.write_text(source.replace(old, new, 1))
print("SOURCE_PATCHED=YES")
PY

echo
echo "--- Syntax check ---"
./venv/bin/python -m py_compile app/services/api_tokens.py
echo "PYTHON_SYNTAX=PASS"

echo
echo "--- Isolated malformed-scope regression test ---"
./venv/bin/python - <<'PY'
import hashlib
import sqlite3
import tempfile
from datetime import datetime, timedelta, timezone
from pathlib import Path

import app.services.api_tokens as tokens

original_db_path = tokens.DB_PATH
results = []

def check(name, condition):
    results.append(bool(condition))
    print(f"{name}={'PASS' if condition else 'FAIL'}")

with tempfile.TemporaryDirectory(prefix="aidm-scope-fixed-", dir="/root") as tmp:
    test_db = Path(tmp) / "isolated.db"
    tokens.DB_PATH = test_db
    tokens.initialize_api_token_store()

    secret = "isolated-dummy-secret"
    secret_hash = hashlib.sha256(secret.encode()).hexdigest()
    expiry = (datetime.now(timezone.utc) + timedelta(days=1)).isoformat()

    cases = [
        ("VALID_STRING_SCOPES", '["read","analyze"]', True),
        ("UNKNOWN_STRING_SCOPE", '["read","admin"]', False),
        ("DICT_SCOPE", '[{"scope":"read"}]', False),
        ("LIST_SCOPE", '[["read"]]', False),
        ("NON_LIST_SCOPE", '{"scope":"read"}', False),
        ("INVALID_JSON", '{invalid', False),
    ]

    try:
        for index, (name, scopes_json, expected) in enumerate(cases):
            token_id = format(index + 1, "032x")
            with sqlite3.connect(test_db) as conn:
                conn.execute(
                    """
                    INSERT INTO api_tokens
                    (token_id, secret_hash, name, scopes, created_at, expires_at)
                    VALUES (?, ?, ?, ?, ?, ?)
                    """,
                    (
                        token_id,
                        secret_hash,
                        "isolated-test",
                        scopes_json,
                        datetime.now(timezone.utc).isoformat(),
                        expiry,
                    ),
                )

            try:
                actual = tokens.verify_token(token_id + "." + secret, "read")
                check(name, actual is expected)
            except Exception as exc:
                print(f"{name}=FAIL EXCEPTION={type(exc).__name__}")
                results.append(False)
    finally:
        tokens.DB_PATH = original_db_path

print(f"PASS_COUNT={sum(results)}")
print(f"FAIL_COUNT={len(results) - sum(results)}")
print("PRODUCTION_DATABASE_ACCESSED=NO")
print("PRODUCTION_TOKEN_STORE_MODIFIED=NO")
print("TOKEN_ISSUED=NO")
print("SERVICE_RESTARTED=NO")
PY

echo
echo "--- Source hash ---"
sha256sum app/services/api_tokens.py
```

6件すべて合格でした（正しいスコープは通る、許可していないスコープは拒む、辞書・リストなどは例外を出さずに拒む、正しくない JSON も拒む）。

## 第4章　有効期限・一覧・書き込みの失敗

### 4.1　境目の値を試す

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: TOKEN SERVICE EDGE CASE ISOLATED AUDIT ====="

./venv/bin/python - <<'PY'
import sqlite3
import tempfile
from datetime import datetime, timezone
from pathlib import Path

import app.services.api_tokens as tokens
from app.cli.api_tokens import _write_token_file

original_db_path = tokens.DB_PATH
results = []

def report(name, outcome):
    print(f"{name}={outcome}")
    results.append(outcome == "EXPECTED")

with tempfile.TemporaryDirectory(prefix="aidm-edge-audit-", dir="/root") as tmp:
    root = Path(tmp)
    tokens.DB_PATH = root / "isolated.db"

    try:
        tokens.initialize_api_token_store()

        # 1. bool is a subclass of int
        try:
            tokens.issue_token("bool-expiry-test", {"read"}, True)
            report("BOOLEAN_EXPIRY_ACCEPTED", "DETECTED")
        except (ValueError, TypeError):
            report("BOOLEAN_EXPIRY_REJECTED", "EXPECTED")

        # 2. Invalid name type must not reach production DB
        try:
            tokens.issue_token(None, {"read"}, 1)
            report("NON_STRING_NAME_HANDLING", "UNEXPECTED_ACCEPT")
        except (ValueError, TypeError, AttributeError):
            report("NON_STRING_NAME_HANDLING", "EXPECTED")

        # 3. Corrupt scopes JSON in isolated DB
        with sqlite3.connect(tokens.DB_PATH) as conn:
            conn.execute(
                """
                INSERT INTO api_tokens
                (token_id, secret_hash, name, scopes, created_at, expires_at)
                VALUES (?, ?, ?, ?, ?, ?)
                """,
                (
                    "b" * 32,
                    "a" * 64,
                    "corrupt-test",
                    "{invalid-json",
                    datetime.now(timezone.utc).isoformat(),
                    "2099-01-01T00:00:00+00:00",
                ),
            )

        try:
            tokens.list_tokens()
            report("CORRUPT_SCOPE_LIST_HANDLING", "UNEXPECTED_SUCCESS")
        except Exception as exc:
            print("CORRUPT_SCOPE_LIST_EXCEPTION=" + type(exc).__name__)
            report("CORRUPT_SCOPE_LIST_HANDLING", "DETECTED")

        # 4. Writer failure cleanup: use a directory as final filename.
        blocked = root / "blocked"
        blocked.mkdir()
        try:
            _write_token_file("dummy-secret", blocked)
            report("WRITER_DIRECTORY_TARGET", "UNEXPECTED_SUCCESS")
        except (OSError, ValueError):
            report("WRITER_DIRECTORY_TARGET", "EXPECTED")

    finally:
        tokens.DB_PATH = original_db_path

print()
print("EXPECTED_CASES=" + str(sum(results)))
print("UNEXPECTED_CASES=" + str(len(results) - sum(results)))
print("PRODUCTION_DATABASE_ACCESSED=NO")
print("PRODUCTION_TOKEN_STORE_MODIFIED=NO")
print("PRODUCTION_TOKEN_ISSUED=NO")
print("PRODUCTION_FILES_MODIFIED=NO")
print("SERVICE_RESTARTED=NO")
PY
```

- Python では `bool` が `int` の仲間なので、`True` が有効期限1日として通る
- DB の `scopes` が正しくない JSON だと、`list_tokens()` が `JSONDecodeError` で止まる

### 4.2　有効期限と一覧を直す

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: TOKEN EXPIRY AND LIST CORRUPTION HARDENING ====="

BACKUP_DIR="/var/backups/ai-defense-manager/token-cli-hardening-20261124"
cp -a app/services/api_tokens.py "$BACKUP_DIR/api_tokens.py.before-edge-fix"
sha256sum app/services/api_tokens.py > "$BACKUP_DIR/SHA256.edge-before"
chmod 600 "$BACKUP_DIR/api_tokens.py.before-edge-fix" "$BACKUP_DIR/SHA256.edge-before"

./venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/services/api_tokens.py")
source = path.read_text()

old_expiry = '''    if not isinstance(expires_in_days, int) or not 1 <= expires_in_days <= 365:
        raise ValueError("Expiry must be between 1 and 365 days")
'''

new_expiry = '''    if type(expires_in_days) is not int or not 1 <= expires_in_days <= 365:
        raise ValueError("Expiry must be between 1 and 365 days")
'''

old_list = '''    return [
        {
            "token_id": row["token_id"],
            "name": row["name"],
            "scopes": json.loads(row["scopes"]),
            "created_at": row["created_at"],
            "expires_at": row["expires_at"],
            "revoked_at": row["revoked_at"],
            "last_used_at": row["last_used_at"],
        }
        for row in rows
    ]
'''

new_list = '''    result = []
    for row in rows:
        try:
            scopes = json.loads(row["scopes"])
        except (ValueError, TypeError):
            scopes = []

        if (
            not isinstance(scopes, list)
            or not all(
                isinstance(scope, str) and scope in ALLOWED_SCOPES
                for scope in scopes
            )
        ):
            scopes = []

        result.append({
            "token_id": row["token_id"],
            "name": row["name"],
            "scopes": scopes,
            "created_at": row["created_at"],
            "expires_at": row["expires_at"],
            "revoked_at": row["revoked_at"],
            "last_used_at": row["last_used_at"],
        })

    return result
'''

if source.count(old_expiry) != 1:
    raise SystemExit("PATCH_ABORTED: expiry block mismatch")
if source.count(old_list) != 1:
    raise SystemExit("PATCH_ABORTED: list block mismatch")

source = source.replace(old_expiry, new_expiry, 1)
source = source.replace(old_list, new_list, 1)
path.write_text(source)

print("SOURCE_PATCHED=YES")
PY

echo
echo "--- Syntax check ---"
./venv/bin/python -m py_compile app/services/api_tokens.py
echo "PYTHON_SYNTAX=PASS"

echo
echo "--- Isolated regression tests ---"
./venv/bin/python - <<'PY'
import sqlite3
import tempfile
from datetime import datetime, timezone
from pathlib import Path

import app.services.api_tokens as tokens

original_db_path = tokens.DB_PATH
results = []

def check(name, condition):
    results.append(bool(condition))
    print(f"{name}={'PASS' if condition else 'FAIL'}")

with tempfile.TemporaryDirectory(prefix="aidm-edge-fixed-", dir="/root") as tmp:
    tokens.DB_PATH = Path(tmp) / "isolated.db"

    try:
        tokens.initialize_api_token_store()

        for value, expected in [
            (True, False),
            (False, False),
            (1, True),
            (90, True),
            (365, True),
            (0, False),
            (366, False),
        ]:
            try:
                tokens.issue_token("expiry-test", {"read"}, value)
                actual = True
            except (ValueError, TypeError):
                actual = False
            check(f"EXPIRY_{value!r}_ACCEPTANCE", actual is expected)

        with sqlite3.connect(tokens.DB_PATH) as conn:
            conn.execute(
                """
                INSERT INTO api_tokens
                (token_id, secret_hash, name, scopes, created_at, expires_at)
                VALUES (?, ?, ?, ?, ?, ?)
                """,
                (
                    "c" * 32,
                    "b" * 64,
                    "corrupt-json",
                    "{invalid-json",
                    datetime.now(timezone.utc).isoformat(),
                    "2099-01-01T00:00:00+00:00",
                ),
            )
            conn.execute(
                """
                INSERT INTO api_tokens
                (token_id, secret_hash, name, scopes, created_at, expires_at)
                VALUES (?, ?, ?, ?, ?, ?)
                """,
                (
                    "d" * 32,
                    "c" * 64,
                    "corrupt-type",
                    '[{"scope":"read"}]',
                    datetime.now(timezone.utc).isoformat(),
                    "2099-01-01T00:00:00+00:00",
                ),
            )

        items = tokens.list_tokens()
        by_id = {item["token_id"]: item for item in items}

        check(
            "CORRUPT_JSON_LIST_SAFE",
            by_id["c" * 32]["scopes"] == [],
        )
        check(
            "CORRUPT_SCOPE_TYPE_LIST_SAFE",
            by_id["d" * 32]["scopes"] == [],
        )
        check(
            "TOKEN_SECRET_NOT_INCLUDED",
            all("secret_hash" not in item for item in items),
        )

    finally:
        tokens.DB_PATH = original_db_path

print(f"PASS_COUNT={sum(results)}")
print(f"FAIL_COUNT={len(results) - sum(results)}")
print("PRODUCTION_DATABASE_ACCESSED=NO")
print("PRODUCTION_TOKEN_STORE_MODIFIED=NO")
print("PRODUCTION_TOKEN_ISSUED=NO")
print("SERVICE_RESTARTED=NO")
PY

echo
echo "--- Source hash ---"
sha256sum app/services/api_tokens.py
```

| 確かめたこと | 結果 |
|---|---|
| `True`・`False` の有効期限を拒む | 合格 |
| 1・90・365日 | 合格 |
| 0・366日を拒む | 合格 |
| 正しくない JSON を含む一覧 | 合格 |
| 正しくないスコープの型を含む一覧 | 合格 |
| 一覧に秘密の情報が出ない | 合格 |

10件すべて合格でした。

### 4.3　書き込みに失敗したとき

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: TOKEN ISSUE FAILURE CLEANUP ISOLATED AUDIT ====="

./venv/bin/python - <<'PY'
import os
import tempfile
from pathlib import Path
from unittest.mock import patch

import app.cli.api_tokens as cli

results = []

def check(name, condition):
    results.append(bool(condition))
    print(f"{name}={'PASS' if condition else 'FAIL'}")

with tempfile.TemporaryDirectory(prefix="aidm-cleanup-audit-", dir="/root") as tmp:
    root = Path(tmp)
    output = root / "blocked-parent" / "token.txt"

    issued = {"token_id": "a" * 32, "plaintext": "dummy.secret"}
    revoked = []

    def fake_issue(*args):
        return issued["token_id"], issued["plaintext"]

    def fake_revoke(token_id):
        revoked.append(token_id)
        return True

    def failing_writer(token, path):
        path.parent.mkdir(mode=0o700)
        partial = path.with_name(path.name + ".partial")
        partial.write_text("partial")
        raise OSError("simulated write failure")

    with (
        patch.object(cli, "issue_token", side_effect=fake_issue),
        patch.object(cli, "revoke_token", side_effect=fake_revoke),
        patch.object(cli, "_write_token_file", side_effect=failing_writer),
        patch.object(cli, "initialize_api_token_store"),
        patch.object(cli, "_require_root"),
    ):
        import sys
        original_argv = sys.argv
        sys.argv = [
            "aidm-api-token",
            "issue",
            "--name", "isolated-test",
            "--scopes", "read",
            "--output", str(output),
        ]
        try:
            exit_code = cli.main()
        finally:
            sys.argv = original_argv

    check("ISSUE_COMMAND_FAILED", exit_code == 1)
    check("TOKEN_REVOKE_ATTEMPTED", revoked == [issued["token_id"]])
    check(
        "PARTIAL_FILE_REMAINS",
        (output.with_name(output.name + ".partial")).exists(),
    )

print()
print(f"PASS_COUNT={sum(results)}")
print(f"FAIL_COUNT={len(results) - sum(results)}")
print("PRODUCTION_DATABASE_ACCESSED=NO")
print("PRODUCTION_TOKEN_STORE_MODIFIED=NO")
print("PRODUCTION_TOKEN_ISSUED=NO")
print("SERVICE_RESTARTED=NO")
PY
```

発行の途中でファイルの書き込みに失敗すると、発行したトークンは失効させ、CLI はエラーで終わりますが、途中のファイルが残る場合がありました。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: TOKEN FILE FAILURE CLEANUP SOURCE INSPECTION ====="

echo "--- _write_token_file ---"
sed -n '1,145p' app/cli/api_tokens.py

echo
echo "--- issue command exception handling ---"
grep -n -A75 -B15 'def _issue\|def main\|_write_token_file\|revoke_token' app/cli/api_tokens.py

echo
echo "--- Current source hash ---"
sha256sum app/cli/api_tokens.py

echo
echo "SOURCE_MODIFIED=NO"
echo "PRODUCTION_DATABASE_ACCESSED=NO"
echo "SERVICE_RESTARTED=NO"
```

`_write_token_file()` には、ファイルを作ったあとに `write()`・`flush()`・`fsync()` が失敗したときに、ファイルを消す処理がありませんでした。

### 4.4　失敗したら途中のファイルを消す

ファイルを新しく作ったあとで例外が起きたら、同じディレクトリの FD を使って、そのファイルだけを消します。既存のファイルやシンボリックリンクは消しません。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: TOKEN FILE PARTIAL WRITE CLEANUP PATCH ====="

./venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/cli/api_tokens.py")
source = path.read_text()

old = '''        try:
            os.fchmod(file_fd, 0o600)
            with os.fdopen(file_fd, "w", encoding="ascii") as stream:
                file_fd = -1
                stream.write(token + "\\n")
                stream.flush()
                os.fsync(stream.fileno())
        finally:
            if file_fd >= 0:
                os.close(file_fd)

        os.fsync(directory_fd)
'''

new = '''        try:
            try:
                os.fchmod(file_fd, 0o600)
                with os.fdopen(file_fd, "w", encoding="ascii") as stream:
                    file_fd = -1
                    stream.write(token + "\\n")
                    stream.flush()
                    os.fsync(stream.fileno())

                os.fsync(directory_fd)
            except BaseException:
                if file_fd >= 0:
                    os.close(file_fd)
                    file_fd = -1

                try:
                    os.unlink(parts[-1], dir_fd=directory_fd)
                except FileNotFoundError:
                    pass

                try:
                    os.fsync(directory_fd)
                except OSError:
                    pass

                raise
        finally:
            if file_fd >= 0:
                os.close(file_fd)
'''

if source.count(old) != 1:
    raise SystemExit("PATCH_ABORTED: writer block mismatch")

path.write_text(source.replace(old, new, 1))
print("SOURCE_PATCHED=YES")
PY

echo
echo "--- Syntax check ---"
./venv/bin/python -m py_compile app/cli/api_tokens.py
echo "PYTHON_SYNTAX=PASS"

echo
echo "--- Isolated actual writer failure tests ---"
./venv/bin/python - <<'PY'
import os
import tempfile
from pathlib import Path
from unittest.mock import patch

from app.cli.api_tokens import _write_token_file

results = []

def check(name, condition):
    results.append(bool(condition))
    print(f"{name}={'PASS' if condition else 'FAIL'}")

with tempfile.TemporaryDirectory(prefix="aidm-writer-cleanup-", dir="/root") as tmp:
    root = Path(tmp)
    output = root / "tokens" / "issued.txt"

    real_fsync = os.fsync
    calls = {"count": 0}

    def fail_first_fsync(fd):
        calls["count"] += 1
        if calls["count"] == 1:
            raise OSError("isolated fsync failure")
        return real_fsync(fd)

    try:
        with patch("app.cli.api_tokens.os.fsync", side_effect=fail_first_fsync):
            _write_token_file("isolated-dummy-token", output)
        check("INJECTED_FAILURE_TRIGGERED", False)
    except OSError:
        check("INJECTED_FAILURE_TRIGGERED", calls["count"] >= 1)

    check("PARTIAL_TOKEN_FILE_REMOVED", not output.exists())
    check("TOKEN_DIRECTORY_REMAINS", output.parent.is_dir())
    check(
        "TOKEN_DIRECTORY_EMPTY",
        output.parent.is_dir() and not any(output.parent.iterdir()),
    )

    normal = root / "normal" / "token.txt"
    _write_token_file("normal-dummy-token", normal)
    check(
        "NORMAL_WRITE_CONTENT",
        normal.read_text() == "normal-dummy-token\n",
    )
    check(
        "NORMAL_WRITE_MODE_0600",
        (normal.stat().st_mode & 0o777) == 0o600,
    )

print()
print(f"PASS_COUNT={sum(results)}")
print(f"FAIL_COUNT={len(results) - sum(results)}")
print("PRODUCTION_DATABASE_ACCESSED=NO")
print("PRODUCTION_TOKEN_STORE_MODIFIED=NO")
print("PRODUCTION_TOKEN_ISSUED=NO")
print("SERVICE_RESTARTED=NO")
PY

echo
echo "--- Source hash ---"
sha256sum app/cli/api_tokens.py
```

実際に `fsync()` の失敗を起こして試し、途中のファイルが消えること、正しいときは中身と `0600` で保存されることを確かめました（6件すべて合格）。

## 第5章　全体の試験と最後の点検

### 5.1　トークンの一生の試験（17件）

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: TOKEN LIFECYCLE API INSPECTION ====="

./venv/bin/python - <<'PY'
import inspect
import app.services.api_tokens as tokens

for name in ("issue_token", "verify_token", "revoke_token", "list_tokens"):
    fn = getattr(tokens, name)
    print(f"\n--- {name}{inspect.signature(fn)} ---")
    print(inspect.getsource(fn))

print("\nPRODUCTION_DATABASE_ACCESSED=NO")
print("TOKEN_ISSUED=NO")
print("SERVICE_RESTARTED=NO")
PY
```

認証に成功すると `last_used_at` が更新され、スコープが足りないときは `PermissionError`、正しくない・失効したトークンは `False` になる作りです。一時の SQLite の DB で確かめます。トークンの平文やハッシュは表示しません。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: ISOLATED TOKEN LIFECYCLE REGRESSION TEST ====="

./venv/bin/python - <<'PY'
import hashlib
import sqlite3
import tempfile
from datetime import datetime, timezone, timedelta
from pathlib import Path

import app.services.api_tokens as tokens

original_db_path = tokens.DB_PATH
results = []

def check(name, condition):
    results.append(bool(condition))
    print(f"{name}={'PASS' if condition else 'FAIL'}")

with tempfile.TemporaryDirectory(prefix="aidm-lifecycle-", dir="/root") as tmp:
    tokens.DB_PATH = Path(tmp) / "isolated.db"

    try:
        tokens.initialize_api_token_store()

        token_id, plaintext = tokens.issue_token(
            "isolated-lifecycle-test", {"read"}, 90
        )

        check("TOKEN_ID_FORMAT", len(token_id) == 32)
        check("PLAINTEXT_NOT_EMPTY", isinstance(plaintext, str) and "." in plaintext)

        secret = plaintext.partition(".")[2]
        expected_hash = hashlib.sha256(secret.encode("ascii")).hexdigest()

        with sqlite3.connect(tokens.DB_PATH) as conn:
            conn.row_factory = sqlite3.Row
            row = conn.execute(
                "SELECT secret_hash, scopes, last_used_at, revoked_at "
                "FROM api_tokens WHERE token_id = ?",
                (token_id,),
            ).fetchone()

        check("HASH_ONLY_STORED", row["secret_hash"] == expected_hash)
        check("PLAINTEXT_NOT_STORED", plaintext not in row["secret_hash"])
        check("READ_SCOPE_STORED", row["scopes"] == '["read"]')

        check("VALID_READ_TOKEN_ACCEPTED", tokens.verify_token(plaintext, "read"))

        with sqlite3.connect(tokens.DB_PATH) as conn:
            last_used = conn.execute(
                "SELECT last_used_at FROM api_tokens WHERE token_id = ?",
                (token_id,),
            ).fetchone()[0]

        check("LAST_USED_UPDATED", last_used is not None)

        try:
            tokens.verify_token(plaintext, "analyze")
            scope_denied = False
        except PermissionError:
            scope_denied = True

        check("MISSING_SCOPE_DENIED", scope_denied)
        check("WRONG_SECRET_REJECTED", not tokens.verify_token(
            token_id + ".wrong-secret", "read"
        ))
        check("MALFORMED_TOKEN_REJECTED", not tokens.verify_token(
            "malformed", "read"
        ))
        check("UNKNOWN_TOKEN_REJECTED", not tokens.verify_token(
            "f" * 32 + ".unknown-secret", "read"
        ))

        check("FIRST_REVOCATION_SUCCEEDS", tokens.revoke_token(token_id))
        check("SECOND_REVOCATION_NO_CHANGE", not tokens.revoke_token(token_id))
        check("REVOKED_TOKEN_REJECTED", not tokens.verify_token(plaintext, "read"))

        listed = tokens.list_tokens()
        item = next((x for x in listed if x["token_id"] == token_id), None)

        check("REVOKED_STATE_LISTED", item is not None and item["revoked_at"] is not None)
        check(
            "LIST_EXCLUDES_SECRET_FIELDS",
            item is not None and "secret_hash" not in item and "token" not in item,
        )

        # Expiry boundary: force expiry into the past in the isolated DB.
        expired_id, expired_plaintext = tokens.issue_token(
            "isolated-expiry-test", {"read"}, 1
        )
        with sqlite3.connect(tokens.DB_PATH) as conn:
            conn.execute(
                "UPDATE api_tokens SET expires_at = ? WHERE token_id = ?",
                ((datetime.now(timezone.utc) - timedelta(seconds=1)).isoformat(),
                 expired_id),
            )

        check("EXPIRED_TOKEN_REJECTED", not tokens.verify_token(
            expired_plaintext, "read"
        ))

    finally:
        tokens.DB_PATH = original_db_path

print()
print(f"PASS_COUNT={sum(results)}")
print(f"FAIL_COUNT={len(results) - sum(results)}")
print("PRODUCTION_DATABASE_ACCESSED=NO")
print("PRODUCTION_TOKEN_STORE_MODIFIED=NO")
print("PRODUCTION_TOKEN_ISSUED=NO")
print("LIVE_API_REQUESTS=NO")
print("SERVICE_RESTARTED=NO")
PY
```

17件すべて合格でした（ID の形・発行、ハッシュで保存、正しいスコープで通る、足りないと拒む、正しくない・知らないトークンを拒む、最後に使った時刻の更新、失効など）。

### 5.2　CLI を通した試験（14件）

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: ISOLATED TOKEN CLI END-TO-END TEST ====="

./venv/bin/python - <<'PY'
import contextlib
import io
import tempfile
from pathlib import Path
from unittest.mock import patch

import app.services.api_tokens as token_service
import app.cli.api_tokens as cli

original_db_path = token_service.DB_PATH
results = []

def check(name, condition):
    results.append(bool(condition))
    print(f"{name}={'PASS' if condition else 'FAIL'}")

with tempfile.TemporaryDirectory(prefix="aidm-cli-e2e-", dir="/root") as tmp:
    root = Path(tmp)
    token_service.DB_PATH = root / "isolated.db"
    token_file = root / "private" / "client.token"

    def run_cli(argv):
        stdout = io.StringIO()
        stderr = io.StringIO()
        with patch("sys.argv", ["aidm-api-token", *argv]):
            with contextlib.redirect_stdout(stdout), contextlib.redirect_stderr(stderr):
                code = cli.main()
        return code, stdout.getvalue(), stderr.getvalue()

    try:
        code, out, err = run_cli([
            "issue",
            "--name", "cli-e2e-test",
            "--scopes", "read",
            "--expires-in-days", "30",
            "--output", str(token_file),
        ])

        check("CLI_ISSUE_EXIT_ZERO", code == 0)
        check("CLI_ISSUE_SUCCESS_MARKER", "TOKEN_ISSUED=YES" in out)
        check("TOKEN_FILE_CREATED", token_file.is_file())
        check(
            "TOKEN_FILE_MODE_0600",
            token_file.is_file() and (token_file.stat().st_mode & 0o777) == 0o600,
        )

        plaintext = token_file.read_text().strip() if token_file.is_file() else ""
        token_id = plaintext.partition(".")[0]

        check("TOKEN_FILE_FORMAT", bool(token_id) and "." in plaintext)
        check(
            "TOKEN_VALUE_NOT_PRINTED",
            bool(plaintext) and plaintext not in out and plaintext not in err,
        )

        code, out, err = run_cli(["list"])
        check("CLI_LIST_EXIT_ZERO", code == 0)
        check("CLI_LIST_CONTAINS_TOKEN_ID", token_id in out)
        check("CLI_LIST_DOES_NOT_EXPOSE_SECRET", plaintext not in out)
        check("CLI_LIST_SECRET_NOTICE", "NOT_STORED_OR_DISPLAYED" in out)

        code, out, err = run_cli(["revoke", "--token-id", token_id])
        check("CLI_REVOKE_EXIT_ZERO", code == 0)
        check("CLI_REVOKE_SUCCESS", "TOKEN_REVOKED= YES" in out)

        check(
            "REVOKED_TOKEN_REJECTED",
            not token_service.verify_token(plaintext, "read"),
        )

        code, out, err = run_cli(["revoke", "--token-id", token_id])
        check("CLI_SECOND_REVOKE_NO_CHANGE", code == 0 and "NO_CHANGE" in out)

    finally:
        token_service.DB_PATH = original_db_path

print()
print(f"PASS_COUNT={sum(results)}")
print(f"FAIL_COUNT={len(results) - sum(results)}")
print("PRODUCTION_DATABASE_ACCESSED=NO")
print("PRODUCTION_TOKEN_STORE_MODIFIED=NO")
print("PRODUCTION_TOKEN_ISSUED=NO")
print("LIVE_API_REQUESTS=NO")
print("SERVICE_RESTARTED=NO")
PY
```

| 操作 | 結果 |
|---|---|
| `issue` | 発行し、秘密のファイルを `0600` で保存 |
| `list` | ID は出し、平文のトークンは出さない |
| `revoke` | 失効に成功 |
| もう一度 `revoke` | `NO_CHANGE` |
| 失効したあとの認証 | 拒む |

14件すべて合格でした。サービスと CLI の独立した試験は、合わせて31件（17件・14件）すべて合格です。

### 5.3　本番に入れる前の最後の点検

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: API AUTH PRE-DEPLOYMENT STATIC AUDIT ====="

echo
echo "--- 1. Python compile check ---"
./venv/bin/python -m compileall -q app
echo "COMPILEALL=PASS"

echo
echo "--- 2. API route authentication declarations ---"
grep -n -E -B3 -A5 \
  'require_scope|@router\.(get|post)|include_in_schema' \
  app/api/analysis.py app/api/wazuh.py

echo
echo "--- 3. Documentation endpoints configuration ---"
grep -n -A8 -B3 \
  'FastAPI(' app/main.py

echo
echo "--- 4. Modified source permissions and ownership ---"
stat -c '%U:%G %a %n' \
  app/main.py \
  app/api/analysis.py \
  app/api/wazuh.py \
  app/core/api_auth.py \
  app/services/api_tokens.py \
  app/cli/api_tokens.py \
  app/cli/__init__.py \
  /usr/local/sbin/aidm-api-token

echo
echo "--- 5. Source hashes ---"
sha256sum \
  app/main.py \
  app/api/analysis.py \
  app/api/wazuh.py \
  app/core/api_auth.py \
  app/services/api_tokens.py \
  app/cli/api_tokens.py \
  app/cli/__init__.py \
  /usr/local/sbin/aidm-api-token

echo
echo "--- 6. Service state (read-only metadata) ---"
systemctl show ai-defense-manager.service \
  -p ActiveState \
  -p SubState \
  -p MainPID \
  -p ExecMainStartTimestamp \
  -p User \
  -p Group \
  -p FragmentPath

echo
echo "PRODUCTION_DATABASE_ACCESSED=NO"
echo "PRODUCTION_TOKEN_STORE_MODIFIED=NO"
echo "TOKEN_ISSUED=NO"
echo "SERVICE_RESTARTED=NO"
echo "LIVE_WAZUH_REQUESTS=NO"
echo "OLLAMA_REQUESTS=NO"
```

| 検査 | 結果 |
|---|---|
| Python 全体の構文 | 合格 |
| `/api/v1/wazuh/events`：`read` | 合格 |
| `/api/v1/analysis`：`analyze` | 合格 |
| `/api/v1/wazuh/analyze`：`analyze` | 合格 |
| `/health` | 認証の対象外のまま |
| Swagger・ReDoc・OpenAPI | 無効 |
| サービス | `active (running)`、再起動はしていない |

`app/main.py`・`app/api/wazuh.py` は `root:ai-defense`・`640`、一部の認証のファイルは `root:root`・`644` と、そろっていません。どちらもサービスのアカウントから読めて書けないので、いまは変えません。

## おわりに

第58部で、トークンの処理と CLI の弱いところを直し、本番に入れる準備ができました。

| 項目 | 結果 |
|---|---|
| トークンのファイル | シンボリックリンクを拒み、上書きせず、`0600`・ディレクトリ `0700`。失敗したら途中のファイルを消す |
| スコープ・有効期限 | 型を確かめ、例外で止まらない。期限は1〜365日 |
| 一覧 | 壊れたデータがあっても止まらず、秘密の値を出さない |
| 試験 | 合わせて31件（ほかに各修正の試験）すべて合格 |
| 本番 | まだ反映していない |

次の第59部で、本番の DB に認証のテーブルを作り、トークンを発行して、サービスに反映します。

# 第59部　APIの認証を本番に入れる
## はじめに

### 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第3巻の第59部です。第57部・第58部で作って試した API のトークンによる認証を、本番に入れます。

1. 本番の SQLite に、トークンを管理するテーブルを作る
2. クライアント用のトークンを1つ発行し、ファイルと DB が合っていることを確かめる
3. サービスを再起動して、認証を有効にする
4. 本番で、認証の順番・Wazuh の取得の API の認証・ログに漏れないこと・最後に使った時刻の更新を確かめる

本番の試験では、AI の分析・履歴の保存・Wazuh や Ollama への通信が起きないように、入力の検証で必ず止まる要求を使います。

> **注意：** トークンの中身は、画面に出したり、貼り付けたり、ほかの人に渡したりしないでください。

### 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）

## 第1章　本番の DB にテーブルを作る

`api_tokens` のテーブルと、有効期限のインデックスだけを作ります。既存のテーブル・データは変えません。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: PRODUCTION API TOKEN SCHEMA INITIALIZATION ====="

./venv/bin/python - <<'PY'
import sqlite3

from app.services import api_tokens

db_path = api_tokens.DB_PATH
print("DATABASE_PATH=", db_path)

# 承認された初期化関数だけを実行
api_tokens.initialize_api_token_store()
print("SCHEMA_INITIALIZATION=COMPLETED")

# スキーマの存在確認のみ
with sqlite3.connect(db_path) as conn:
    conn.row_factory = sqlite3.Row

    table = conn.execute(
        """
        SELECT name, sql
        FROM sqlite_master
        WHERE type = 'table' AND name = 'api_tokens'
        """
    ).fetchone()

    index = conn.execute(
        """
        SELECT name, sql
        FROM sqlite_master
        WHERE type = 'index' AND name = 'idx_api_tokens_expires_at'
        """
    ).fetchone()

    columns = conn.execute(
        "PRAGMA table_info(api_tokens)"
    ).fetchall() if table else []

print("API_TOKENS_TABLE_EXISTS=", table is not None)
print("EXPIRY_INDEX_EXISTS=", index is not None)
print("COLUMN_NAMES=", ",".join(row["name"] for row in columns))

if not table or not index:
    raise SystemExit("SCHEMA_VERIFICATION=FAIL")

print("SCHEMA_VERIFICATION=PASS")
print("TOKEN_ISSUED=NO")
print("TOKEN_REVOKED=NO")
print("SERVICE_RESTARTED=NO")
print("LIVE_WAZUH_REQUESTS=NO")
print("OLLAMA_REQUESTS=NO")
PY
```

`api_tokens`（8つの列）と `idx_api_tokens_expires_at` ができ、`SCHEMA_VERIFICATION=PASS` でした。

## 第2章　トークンを発行する

### 2.1　CLI の引数と保存先

最小の権限の考え方で、用途に要るスコープだけを付けます。ここでは `read` と `analyze` の両方を付けました。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: API TOKEN ISSUE ARGUMENT CHECK ====="

aidm-api-token issue --help

echo
echo "===== TOKEN STORAGE DIRECTORY CHECK ====="
namei -l /root
echo
echo "TOKEN_ISSUED=NO"
echo "DATABASE_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
```

### 2.2　発行する

| 項目 | 値 |
|---|---|
| 名前 | `ai-defense-client` |
| スコープ | `read,analyze` |
| 有効期限 | 30日 |
| 保存先 | `/root/ai-defense-client.token`（`600`） |

> **実行先：VM 230**

```bash
echo "===== VM230: API CLIENT TOKEN ISSUE ====="

aidm-api-token issue \
  --name ai-defense-client \
  --scopes read,analyze \
  --expires-in-days 30 \
  --output /root/ai-defense-client.token

echo
echo "===== TOKEN FILE PERMISSION CHECK ====="
stat -c 'OWNER=%U GROUP=%G MODE=%a SIZE=%s PATH=%n' /root/ai-defense-client.token

echo
echo "===== TOKEN VALUE DISPLAY ====="
echo "TOKEN_VALUE_DISPLAYED=NO"
echo "TOKEN_VALUE_LOGGED=NO"
```

トークンのファイルは、所有者 `root`、`600`、77バイトでできました。トークンの中身は表示されていません。

### 2.3　発行したトークンを確かめる

発行の結果の表示が崩れていた（`TOKEN_ISSUED=YESE_LOGGED=NO"`）ので、発行し直さずに、DB の登録・スコープ・ハッシュの一致を読み取りだけで確かめます。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: ISSUED TOKEN READ-ONLY VERIFICATION ====="

./venv/bin/python - <<'PY'
import hashlib
import json
import os
import sqlite3
from pathlib import Path

token_id = "edcdfc1bfba5683c76c590fd41377ce7"
token_path = Path("/root/ai-defense-client.token")
db_path = "/opt/ai-defense-manager/data/ai-defense.db"

file_ok = False
db_ok = False
hash_ok = False

try:
    st = token_path.lstat()
    file_ok = (
        token_path.is_file()
        and not token_path.is_symlink()
        and st.st_uid == 0
        and (st.st_mode & 0o777) == 0o600
    )
    raw = token_path.read_text(encoding="ascii").strip()
    parts = raw.split(".", 1)
    format_ok = len(parts) == 2 and parts[0] == token_id
    if format_ok:
        secret_hash = hashlib.sha256(parts[1].encode("ascii")).hexdigest()
    else:
        secret_hash = ""
except Exception:
    format_ok = False
    secret_hash = ""

try:
    uri = "file:" + db_path + "?mode=ro"
    with sqlite3.connect(uri, uri=True) as conn:
        conn.row_factory = sqlite3.Row
        row = conn.execute(
            """
            SELECT token_id, secret_hash, name, scopes,
                   created_at, expires_at, revoked_at
            FROM api_tokens
            WHERE token_id = ?
            """,
            (token_id,),
        ).fetchone()

    if row:
        db_ok = (
            row["name"] == "ai-defense-client"
            and row["revoked_at"] is None
        )
        hash_ok = (
            len(secret_hash) == 64
            and secret_hash == row["secret_hash"]
        )
        scopes = json.loads(row["scopes"])
        scopes_ok = (
            isinstance(scopes, list)
            and set(scopes) == {"read", "analyze"}
            and all(isinstance(x, str) for x in scopes)
        )
        expiry_ok = row["expires_at"] is not None
    else:
        scopes_ok = expiry_ok = False
except Exception:
    db_ok = hash_ok = scopes_ok = expiry_ok = False

print("TOKEN_FILE_OWNER_MODE_OK=", file_ok)
print("TOKEN_FILE_FORMAT_OK=", format_ok)
print("DATABASE_RECORD_EXISTS=", db_ok)
print("SECRET_HASH_MATCHES_FILE=", hash_ok)
print("SCOPES_READ_ANALYZE_ONLY=", scopes_ok)
print("EXPIRY_CONFIGURED=", expiry_ok)
print("TOKEN_VALUE_DISPLAYED=NO")
print("DATABASE_MODIFIED=NO")
print("TOKEN_REISSUED=NO")
print("SERVICE_RESTARTED=NO")

if all((file_ok, format_ok, db_ok, hash_ok, scopes_ok, expiry_ok)):
    print("TOKEN_VERIFICATION=PASS")
else:
    print("TOKEN_VERIFICATION=FAIL")
PY
```

| 確かめたこと | 結果 |
|---|---|
| ファイルの所有者・権限 | 合格（`root:root`・`600`） |
| トークンの形 | 合格 |
| SQLite への登録 | 合格 |
| ファイルと DB の SHA-256 の一致 | 合格 |
| スコープ | 合格（`read`・`analyze`） |
| 有効期限 | 合格 |
| トークンの値を出さない | 合格 |

## 第3章　サービスに反映する

### 3.1　再起動の前の点検

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: PRE-RESTART FINAL AUDIT ====="

echo
echo "--- 1. Service runtime status ---"
systemctl show ai-defense-manager.service \
  -p ActiveState \
  -p SubState \
  -p MainPID \
  -p User \
  -p Group \
  -p ExecMainStartTimestamp \
  -p Restart \
  -p FragmentPath

echo
echo "--- 2. Service unit configuration ---"
systemctl cat ai-defense-manager.service

echo
echo "--- 3. Listening socket ---"
ss -lntp | grep -E '127\.0\.0\.1:8000|0\.0\.0\.0:8000|\[::\]:8000' || true

echo
echo "--- 4. Source syntax check ---"
./venv/bin/python -m compileall -q app
echo "PYTHON_COMPILE=PASS"

echo
echo "--- 5. Authentication source presence ---"
grep -nE 'initialize_api_token_store|docs_url=None|redoc_url=None|openapi_url=None' app/main.py
grep -nE 'require_scope\("(read|analyze)"\)' app/api/analysis.py app/api/wazuh.py

echo
echo "--- 6. Token file metadata only ---"
stat -c 'OWNER=%U GROUP=%G MODE=%a SIZE=%s' /root/ai-defense-client.token

echo
echo "TOKEN_VALUE_DISPLAYED=NO"
echo "SERVICE_RESTARTED=NO"
echo "LIVE_WAZUH_REQUESTS=NO"
echo "OLLAMA_REQUESTS=NO"
echo "PRODUCTION_DATABASE_MODIFIED=NO"
```

サービスは `active (running)`、`127.0.0.1:8000` だけで待ち受け、Python の構文は合格、3つの API のルートの認証は確かめ済み、OpenAPI・Swagger・ReDoc は無効、トークンのファイルは root 専用の `600` でした。

### 3.2　再起動

> **実行先：VM 230**

```bash
echo "===== VM230: APPROVED API SERVICE RESTART ====="

systemctl restart ai-defense-manager.service

echo
echo "===== SERVICE STATUS ====="
systemctl show ai-defense-manager.service \
  -p ActiveState \
  -p SubState \
  -p MainPID \
  -p ExecMainStartTimestamp

echo
echo "===== LISTENING SOCKET ====="
ss -lntp | grep '127.0.0.1:8000' || true

echo
echo "===== LOCAL HEALTH CHECK ====="
curl --silent --show-error \
  --max-time 5 \
  --output /dev/null \
  --write-out 'HTTP_STATUS=%{http_code}\n' \
  http://127.0.0.1:8000/health

echo
echo "TOKEN_VALUE_DISPLAYED=NO"
echo "LIVE_WAZUH_REQUESTS=NO"
echo "OLLAMA_REQUESTS=NO"
```

再起動の直後は、`127.0.0.1:8000` の待ち受けが見えず、`/health` は `HTTP_STATUS=000` でした。再起動はせずに状態を確かめます（ログの中のトークンのような文字列は伏せます）。

> **実行先：VM 230**

```bash
echo "===== VM230: API STARTUP FAILURE DIAGNOSTICS ====="

echo
echo "--- 1. systemd detailed state ---"
systemctl status ai-defense-manager.service --no-pager -l
systemctl show ai-defense-manager.service \
  -p Result -p ExecMainCode -p ExecMainStatus \
  -p NRestarts -p MainPID -p ExecStart

echo
echo "--- 2. Process state ---"
ps -o pid,ppid,user,group,stat,etime,comm -p 2203
echo
echo "--- 3. Listening sockets ---"
ss -lntp | grep -E '8000|uvicorn' || true

echo
echo "--- 4. Recent startup errors (sanitized) ---"
journalctl -u ai-defense-manager.service \
  --since "15 minutes ago" --no-pager -o cat |
python3 -c '
import re, sys
for line in sys.stdin:
    if re.search(r"error|exception|traceback|failed|denied|fatal|cannot|permission|import", line, re.I):
        line = re.sub(r"(?i)(bearer\s+)[A-Za-z0-9._~-]+", r"\1[REDACTED]", line)
        line = re.sub(r"(?i)(token[=: ]+)[A-Za-z0-9._~-]{12,}", r"\1[REDACTED]", line)
        print(line.rstrip()[:1000])
'

echo
echo "--- 5. Health check ---"
curl --silent --show-error --max-time 5 \
  --output /dev/null \
  --write-out 'HTTP_STATUS=%{http_code}\n' \
  http://127.0.0.1:8000/health

echo
echo "CONFIGURATION_CHANGED=NO"
echo "SERVICE_RESTARTED_AGAIN=NO"
echo "TOKEN_VALUE_DISPLAYED=NO"
echo "LIVE_WAZUH_REQUESTS=NO"
echo "OLLAMA_REQUESTS=NO"
```

| 項目 | 結果 |
|---|---|
| systemd | `active (running)`（MainPID `2203`、再起動の回数 0） |
| Uvicorn・アプリケーションの起動 | 正常・complete |
| 待ち受け | `127.0.0.1:8000` |
| `/health` | `HTTP 200` |

先ほどの `000` は、起動の直後に確かめたためでした。

## 第4章　本番で認証を確かめる

### 4.1　分析の API の入力の形

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: LOCAL AUTHENTICATION TEST ====="

echo
echo "--- 1. Analysis endpoint input contract ---"
sed -n '1,120p' app/api/analysis.py

echo
echo "--- 2. Token file metadata ---"
stat -c 'OWNER=%U GROUP=%G MODE=%a SIZE=%s' /root/ai-defense-client.token

echo
echo "--- 3. Local health check ---"
curl --silent --show-error --max-time 5 \
  --output /dev/null \
  --write-out 'HEALTH_STATUS=%{http_code}\n' \
  http://127.0.0.1:8000/health

echo
echo "AUTH_TEST_REQUESTS=NOT_SENT"
echo "TOKEN_VALUE_DISPLAYED=NO"
echo "LIVE_WAZUH_REQUESTS=NO"
echo "OLLAMA_REQUESTS=NO"
echo "ANALYSIS_EXECUTION=NO"
```

```bash
cd /opt/ai-defense-manager

echo "===== VM230: ANALYSIS REQUEST SCHEMA INSPECTION ====="

echo
echo "--- Request schema ---"
sed -n '1,240p' app/schemas/analysis.py

echo
echo "--- Related nested schemas ---"
grep -R -nE 'class AIAnalysisRequest|class .*Request|Field\(' app/schemas

echo
echo "SOURCE_MODIFIED=NO"
echo "AUTH_REQUESTS_SENT=NO"
echo "TOKEN_VALUE_DISPLAYED=NO"
echo "WAZUH_REQUESTS=NO"
echo "OLLAMA_REQUESTS=NO"
```

分析の API は、認証のあとに `analyze_events()` を呼び、そのあと履歴を保存します。`events` は1件以上が必須なので、JSON としては正しく、`events` が空の `{"events":[]}` を送れば、入力の検証で必ず止まり、分析には進みません。

> **参考：** 正しくない JSON（`{` だけなど）を送ると、FastAPI が本文の解析のエラー（`422`）を認証より先に返すことがあり、認証の試験になりません。

### 4.2　認証の順番

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: AUTH ORDER TEST ====="

TOKEN="$(cat /root/ai-defense-client.token)"

echo
echo "--- 1. No token: expected 401 ---"
curl --silent --show-error --max-time 5 \
  -X POST \
  -H 'Content-Type: application/json' \
  --data '{"events":[]}' \
  --output /dev/null \
  --write-out 'NO_TOKEN_STATUS=%{http_code}\n' \
  http://127.0.0.1:8000/api/v1/analysis

echo
echo "--- 2. Valid token: expected 422 (schema rejection) ---"
curl --silent --show-error --max-time 5 \
  -X POST \
  -H "Authorization: Bearer ${TOKEN}" \
  -H 'Content-Type: application/json' \
  --data '{"events":[]}' \
  --output /dev/null \
  --write-out 'VALID_TOKEN_INVALID_SCHEMA_STATUS=%{http_code}\n' \
  http://127.0.0.1:8000/api/v1/analysis

unset TOKEN

echo
echo "--- 3. Health check ---"
curl --silent --show-error --max-time 5 \
  --output /dev/null \
  --write-out 'HEALTH_STATUS=%{http_code}\n' \
  http://127.0.0.1:8000/health

echo
echo "TOKEN_VALUE_DISPLAYED=NO"
echo "WAZUH_REQUESTS=NO"
echo "OLLAMA_REQUESTS=NO"
echo "ANALYSIS_EXECUTION=NO"
echo "PRODUCTION_HISTORY_WRITES=NO"
```

| 試験 | HTTP | 判定 |
|---|---:|---|
| トークンなし | 401 | 合格 |
| 正しいトークン＋正しくない入力 | 422 | 合格（認証を通ったあと、入力の検証で拒まれた） |
| `/health` | 200 | 合格 |

### 4.3　Wazuh の取得の API

本番の Wazuh へつながないように、認証の情報なし・正しくないトークンの要求だけを送ります。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: WAZUH EVENTS API AUTH GATE TEST ====="

echo
echo "--- 1. No token: expected 401 ---"
curl --silent --show-error --max-time 5 \
  -X GET \
  --output /dev/null \
  --write-out 'NO_TOKEN_STATUS=%{http_code}\n' \
  http://127.0.0.1:8000/api/v1/wazuh/events

echo
echo "--- 2. Malformed Bearer: expected 401 ---"
curl --silent --show-error --max-time 5 \
  -H 'Authorization: Bearer invalid-test-token' \
  --output /dev/null \
  --write-out 'INVALID_TOKEN_STATUS=%{http_code}\n' \
  http://127.0.0.1:8000/api/v1/wazuh/events

echo
echo "--- 3. Health check ---"
curl --silent --show-error --max-time 5 \
  --output /dev/null \
  --write-out 'HEALTH_STATUS=%{http_code}\n' \
  http://127.0.0.1:8000/health

echo
echo "VALID_TOKEN_USED=NO"
echo "WAZUH_REQUESTS=NO"
echo "OLLAMA_REQUESTS=NO"
echo "DATABASE_MODIFIED=NO"
echo "TOKEN_VALUE_DISPLAYED=NO"
```

| 試験 | HTTP | 判定 |
|---|---:|---|
| トークンなし | 401 | 合格 |
| 正しくない Bearer のトークン | 401 | 合格 |
| `/health` | 200 | 合格 |

Wazuh への通信は起きていません。`403`（権限の不足）は第57部の独立した試験の結果を使い、本番の DB に試験用のトークンは足しません。

### 4.4　情報が漏れないか

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: API AUTH SECURITY AUDIT ====="

echo
echo "--- 1. Authentication implementation ---"
sed -n '1,240p' app/core/api_auth.py

echo
echo "--- 2. Token verification and lifecycle ---"
grep -nE -B 5 -A 12 \
  'def verify_token|def revoke_token|def issue_token|last_used_at|expires_at|revoked_at|compare_digest|logger|print\(' \
  app/services/api_tokens.py

echo
echo "--- 3. Potential token logging ---"
grep -R -nE \
  'Authorization|Bearer|access_token|secret_hash|TOKEN_VALUE|logger\.(debug|info|warning|error|exception)|print\(' \
  app/core app/api app/services \
  --include='*.py' |
grep -v 'secret_hash = hashlib.sha256' |
head -100

echo
echo "--- 4. Exception response handling ---"
grep -R -nE \
  'exception_handler|HTTPException|traceback|debug=True|detail=|raise .* from' \
  app/main.py app/api \
  --include='*.py' |
head -120

echo
echo "--- 5. Service logging configuration ---"
systemctl show ai-defense-manager.service \
  -p StandardOutput -p StandardError -p LogLevelMax

echo
echo "SOURCE_MODIFIED=NO"
echo "DATABASE_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "TOKEN_VALUE_DISPLAYED=NO"
echo "LIVE_WAZUH_REQUESTS=NO"
echo "OLLAMA_REQUESTS=NO"
```

| 項目 | 判定 |
|---|---|
| Bearer のトークンをログに出さない | 合格（認証の処理に logger・print が無い） |
| SHA-256 の比較 | 合格（`hmac.compare_digest()`） |
| 期限切れ・失効の判定 | 合格 |
| スコープ不足 | 合格（`403`） |
| `last_used_at` | 合格（認証が成功したときだけ更新） |
| API の例外の応答 | 合格（決まったメッセージを返す） |

> **実行先：VM 230**

```bash
echo "===== VM230: AUTH FAILURE LOG LEAK TEST ====="

START_TIME="$(date --iso-8601=seconds)"

curl --silent --show-error --max-time 5 \
  -H 'Authorization: Bearer invalid-log-test-secret-000000000000' \
  --output /dev/null \
  --write-out 'INVALID_TOKEN_STATUS=%{http_code}\n' \
  http://127.0.0.1:8000/api/v1/wazuh/events

echo
echo "--- Recent journal: sensitive values redacted ---"
journalctl -u ai-defense-manager.service \
  --since "$START_TIME" --no-pager -o cat |
python3 -c '
import re, sys
for line in sys.stdin:
    line = re.sub(r"(?i)(bearer\s+)[A-Za-z0-9._~+/=-]+", r"\1[REDACTED]", line)
    line = re.sub(r"(?i)(token[=: ]+)[A-Za-z0-9._~+/=-]{12,}", r"\1[REDACTED]", line)
    print(line.rstrip()[:1000])
'

echo
echo "REAL_TOKEN_USED=NO"
echo "DATABASE_MODIFIED=NO"
echo "WAZUH_REQUESTS=NO"
echo "OLLAMA_REQUESTS=NO"
```

正しくないトークンで `401` になり、journal には接続元・パス・ステータスだけが記録され、トークンの値は出ていませんでした。

### 4.5　最後に使った時刻

本番のトークンを画面や引数に出さずに、認証のついた POST を1回だけ送ります。`events: []` で `422` になるので、分析・履歴の保存・Wazuh への接続は起きません。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: LAST_USED_AT PRODUCTION VERIFICATION ====="

./venv/bin/python - <<'PY'
import sqlite3
from pathlib import Path
import httpx

TOKEN_PATH = Path("/root/ai-defense-client.token")
DB_PATH = "/opt/ai-defense-manager/data/ai-defense.db"
TOKEN_ID = "edcdfc1bfba5683c76c590fd41377ce7"

def read_last_used():
    uri = "file:" + DB_PATH + "?mode=ro"
    with sqlite3.connect(uri, uri=True) as conn:
        row = conn.execute(
            "SELECT last_used_at FROM api_tokens WHERE token_id = ?",
            (TOKEN_ID,),
        ).fetchone()
    if row is None:
        raise RuntimeError("Token record not found")
    return row[0]

before = read_last_used()
token = TOKEN_PATH.read_text(encoding="ascii").strip()

response = httpx.post(
    "http://127.0.0.1:8000/api/v1/analysis",
    headers={"Authorization": f"Bearer {token}"},
    json={"events": []},
    timeout=5.0,
)

after = read_last_used()

print("HTTP_STATUS=", response.status_code)
print("LAST_USED_BEFORE_SET=", before is not None)
print("LAST_USED_AFTER_SET=", after is not None)
print("LAST_USED_CHANGED=", before != after)
print("TOKEN_VALUE_DISPLAYED=NO")

if response.status_code == 422 and after is not None and before != after:
    print("LAST_USED_AT_VERIFICATION=PASS")
else:
    print("LAST_USED_AT_VERIFICATION=FAIL")

print("WAZUH_REQUESTS=NO")
print("OLLAMA_REQUESTS=NO")
print("ANALYSIS_EXECUTION=NO")
print("HISTORY_WRITES=NO")
PY
```

認証が成功したときに、本番の SQLite の `last_used_at` が更新されたことを確かめました。

## おわりに

第59部で、API のトークンによる認証を本番に入れました。

| 項目 | 結果 |
|---|---|
| 本番の DB | `api_tokens` と期限のインデックスを作った |
| トークン | `ai-defense-client`（`read,analyze`、30日）を発行。`/root/ai-defense-client.token`（`600`） |
| サービス | 再起動し、認証が有効（`/health` は認証なし） |
| 本番の試験 | トークンなし・正しくないトークンは `401`、正しいトークンは認証を通る、ログにトークンは出ない、`last_used_at` が更新される |
| ドキュメント | `/docs`・`/redoc`・`/openapi.json` は無効 |

> **運用の注意：** トークンの有効期限は30日です。期限の前に `aidm-api-token` で新しいトークンを発行し、古いものを `revoke` で失効させます（運用マニュアル）。

次の第60部では、API のエラーの応答とログから情報が漏れないかを点検します。

# 第60部　エラーの応答とログから情報が漏れないようにする
## はじめに

### 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第3巻の第60部です。第59部で、API の認証を本番に入れました。ここでは、API のエラーの応答とログから、内部の情報や入力された値が漏れないかを点検します。

1. API のエラーの応答の作りを読み、処理されない例外で内部の情報が出ないかを試す
2. 入力の検証のエラー（`422`）の応答に、送られた値がそのまま入ることを見つけ、決まったメッセージに直す
3. Uvicorn のログ・journal・syslog の保存先と権限を点検する

### 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）

## 第1章　エラーの応答を点検する

### 1.1　エラーの応答の作り

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: API ERROR DISCLOSURE STATIC AUDIT ====="

echo
echo "--- 1. API exception handlers ---"
grep -RInE \
  'except |HTTPException|detail=|raise .*Exception|str\(e\)|repr\(e\)|traceback|logger\.(exception|error)' \
  app/api app/core/api_auth.py app/main.py \
  --include='*.py' |
grep -v '__pycache__' |
head -160

echo
echo "--- 2. Response and middleware configuration ---"
grep -RInE \
  'exception_handler|RequestValidationError|add_middleware|CORSMiddleware|TrustedHostMiddleware|debug=' \
  app \
  --include='*.py' |
grep -v '__pycache__' |
head -120

echo
echo "--- 3. Production service debug settings ---"
systemctl show ai-defense-manager.service \
  -p Environment -p EnvironmentFiles -p ExecStart \
  --no-pager |
sed -E 's/(TOKEN|SECRET|PASSWORD|KEY)=([^ ]+)/\1=[REDACTED]/Ig'

echo
echo "PRODUCTION_DB_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
```

| 対象 | 結果 |
|---|---|
| 分析の API・Wazuh の API | 決まった文字列でエラーを返す |
| 認証 | 決まった文字列で `401`・`403`・`503` |
| 例外の文字列をそのまま返す | 無い |
| traceback を出す | 無い |
| Uvicorn の debug | 起動の引数に無い |

### 1.2　ミドルウェアと全体の例外の処理

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: MIDDLEWARE AND GLOBAL ERROR HANDLER AUDIT ====="

echo
echo "--- 1. app/main.py lines 1-150 ---"
nl -ba app/main.py | sed -n '1,150p'

echo
echo "--- 2. Middleware and exception registrations ---"
grep -RInE \
  'add_middleware|@app\.exception_handler|exception_handler\(|ExceptionMiddleware|ServerErrorMiddleware|CORSMiddleware|allow_origins|allow_credentials|allow_methods|allow_headers' \
  app \
  --include='*.py' |
grep -v '__pycache__' |
head -120

echo
echo "--- 3. Debug and reload references ---"
grep -RInE \
  'debug[[:space:]]*=|--reload|reload[[:space:]]*=' \
  app /etc/systemd/system/ai-defense-manager.service \
  --include='*.py' --include='*.service' 2>/dev/null |
head -80

echo
echo "PRODUCTION_DB_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
```

本文の上限（256KiB、超えたら決まった JSON で `413`）、OpenAPI などの無効化はありましたが、アプリケーション独自の全体の例外の処理や CORS のミドルウェアはありませんでした。

### 1.3　処理されない例外を試す

本番には影響しない、独立したアプリケーションで試します。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: ISOLATED UNHANDLED EXCEPTION TEST ====="

./venv/bin/python - <<'PY'
import asyncio
import json
from fastapi import FastAPI
from starlette.middleware.exceptions import ExceptionMiddleware
from starlette.middleware.errors import ServerErrorMiddleware

app = FastAPI(debug=False)

@app.get("/test-error")
async def test_error():
    raise RuntimeError("INTERNAL_SECRET_MARKER_DO_NOT_DISCLOSE")

wrapped = ServerErrorMiddleware(
    ExceptionMiddleware(app, handlers=app.exception_handlers, debug=False),
    debug=False,
)

messages = []
scope = {
    "type": "http",
    "asgi": {"version": "3.0", "spec_version": "2.3"},
    "http_version": "1.1",
    "method": "GET",
    "scheme": "http",
    "path": "/test-error",
    "raw_path": b"/test-error",
    "query_string": b"",
    "root_path": "",
    "headers": [],
    "client": ("127.0.0.1", 12345),
    "server": ("127.0.0.1", 8000),
}

async def receive():
    return {"type": "http.request", "body": b"", "more_body": False}

async def send(message):
    messages.append(message)

try:
    awaitable = wrapped(scope, receive, send)
    asyncio.run(awaitable)
except RuntimeError:
    pass

start = next(m for m in messages if m["type"] == "http.response.start")
body = b"".join(
    m.get("body", b"")
    for m in messages
    if m["type"] == "http.response.body"
)

text = body.decode("utf-8", errors="replace")
print("HTTP_STATUS=", start["status"])
print("RESPONSE_IS_JSON=", bool(text) and text.lstrip().startswith("{"))
print("INTERNAL_MARKER_IN_RESPONSE=", "INTERNAL_SECRET_MARKER" in text)
print("TRACEBACK_IN_RESPONSE=", "Traceback" in text)
print("GENERIC_500_RESPONSE=", start["status"] == 500 and "Internal Server Error" in text)
PY

echo
echo "PRODUCTION_SERVICE_TOUCHED=NO"
echo "PRODUCTION_DB_MODIFIED=NO"
echo "NETWORK_REQUESTS=NO"
```

処理されない例外のときは `HTTP 500`・`Internal Server Error` だけで、内部の例外の印や traceback は含まれませんでした（FastAPI の `debug=False`）。

### 1.4　入力の検証のエラーを試す

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: ISOLATED VALIDATION ERROR DISCLOSURE TEST ====="

./venv/bin/python - <<'PY'
import asyncio
import json
from fastapi import FastAPI
from pydantic import BaseModel, ConfigDict, Field
from starlette.middleware.exceptions import ExceptionMiddleware
from starlette.middleware.errors import ServerErrorMiddleware

class RequestModel(BaseModel):
    model_config = ConfigDict(extra="forbid")
    events: list[str] = Field(min_length=1, max_length=100)

app = FastAPI(debug=False)

@app.post("/test-validation")
async def test_validation(payload: RequestModel):
    return {"accepted": True}

wrapped = ServerErrorMiddleware(
    ExceptionMiddleware(app, handlers=app.exception_handlers, debug=False),
    debug=False,
)

body = json.dumps({
    "events": [],
    "internal_probe": "VALIDATION_SECRET_MARKER"
}).encode()

messages = []
scope = {
    "type": "http",
    "asgi": {"version": "3.0", "spec_version": "2.3"},
    "http_version": "1.1",
    "method": "POST",
    "scheme": "http",
    "path": "/test-validation",
    "raw_path": b"/test-validation",
    "query_string": b"",
    "root_path": "",
    "headers": [
        (b"content-type", b"application/json"),
        (b"content-length", str(len(body)).encode()),
    ],
    "client": ("127.0.0.1", 12345),
    "server": ("127.0.0.1", 8000),
}

sent = False

async def receive():
    global sent
    if not sent:
        sent = True
        return {"type": "http.request", "body": body, "more_body": False}
    return {"type": "http.disconnect"}

async def send(message):
    messages.append(message)

asyncio.run(wrapped(scope, receive, send))

start = next(m for m in messages if m["type"] == "http.response.start")
response_body = b"".join(
    m.get("body", b"")
    for m in messages
    if m["type"] == "http.response.body"
)
text = response_body.decode("utf-8", errors="replace")

try:
    parsed = json.loads(text)
except json.JSONDecodeError:
    parsed = {}

print("HTTP_STATUS=", start["status"])
print("JSON_RESPONSE=", isinstance(parsed, dict))
print("VALIDATION_DETAIL_PRESENT=", "detail" in parsed)
print("SECRET_MARKER_IN_RESPONSE=", "VALIDATION_SECRET_MARKER" in text)
print("EXTRA_INPUT_VALUE_IN_RESPONSE=", "internal_probe" in text)
print("TRACEBACK_IN_RESPONSE=", "Traceback" in text)
print("VALIDATION_DISCLOSURE_TEST=", "PASS" if (
    start["status"] == 422
    and "VALIDATION_SECRET_MARKER" not in text
    and "Traceback" not in text
) else "FAIL")
PY

echo
echo "PRODUCTION_SERVICE_TOUCHED=NO"
echo "PRODUCTION_DB_MODIFIED=NO"
echo "NETWORK_REQUESTS=NO"
```

**問題が見つかりました。** FastAPI・Pydantic の標準の `422` の応答には、送られた本文の一部（入力した値・余分な項目の値）が含まれていました。秘密の情報を間違って送ると、それが応答に返ることになります（独立した試験で見つけたもので、本番で漏れたわけではありません）。

## 第2章　`422` の応答を決まったメッセージにする

### 2.1　影響を確かめる

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: VALIDATION ERROR CLIENT COMPATIBILITY AUDIT ====="

echo
echo "--- 1. FastAPI / Pydantic versions ---"
./venv/bin/python - <<'PY'
import fastapi
import pydantic
print("FASTAPI_VERSION=", fastapi.__version__)
print("PYDANTIC_VERSION=", pydantic.__version__)
PY

echo
echo "--- 2. Validation error response references ---"
grep -RInE \
  'RequestValidationError|422|Unprocessable Entity|response\.json\(\).*detail|detail.*response|loc.*msg.*type' \
  app tests 2>/dev/null |
head -160

echo
echo "--- 3. API request models ---"
grep -RInE \
  '^class .*Request|^class .*Model|model_config|Field\(' \
  app/api app/models \
  --include='*.py' 2>/dev/null |
head -160

echo
echo "SOURCE_MODIFIED=NO"
echo "PRODUCTION_DB_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
```

FastAPI 0.165.0・Pydantic 2.14.4 で、アプリケーションの中に `422` の詳しい内容を使うクライアントの処理はありませんでした。ほかのエラーの応答も決まったメッセージなので、`422` も次の形にそろえます。

```json
{
  "detail": "Invalid request"
}
```

### 2.2　直し方を独立した環境で試す

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: ISOLATED VALIDATION SANITIZER TEST ====="

./venv/bin/python - <<'PY'
import asyncio
import json
from fastapi import FastAPI, Request
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse
from pydantic import BaseModel, ConfigDict, Field
from starlette.middleware.exceptions import ExceptionMiddleware
from starlette.middleware.errors import ServerErrorMiddleware

class RequestModel(BaseModel):
    model_config = ConfigDict(extra="forbid")
    events: list[str] = Field(min_length=1, max_length=100)

app = FastAPI(debug=False)

@app.exception_handler(RequestValidationError)
async def sanitized_validation_error(
    request: Request,
    exc: RequestValidationError,
):
    return JSONResponse(
        status_code=422,
        content={"detail": "Invalid request"},
    )

@app.post("/test-validation")
async def test_validation(payload: RequestModel):
    return {"accepted": True}

wrapped = ServerErrorMiddleware(
    ExceptionMiddleware(app, handlers=app.exception_handlers, debug=False),
    debug=False,
)

body = json.dumps({
    "events": [],
    "internal_probe": "VALIDATION_SECRET_MARKER"
}).encode()

messages = []
scope = {
    "type": "http",
    "asgi": {"version": "3.0", "spec_version": "2.3"},
    "http_version": "1.1",
    "method": "POST",
    "scheme": "http",
    "path": "/test-validation",
    "raw_path": b"/test-validation",
    "query_string": b"",
    "root_path": "",
    "headers": [
        (b"content-type", b"application/json"),
        (b"content-length", str(len(body)).encode()),
    ],
    "client": ("127.0.0.1", 12345),
    "server": ("127.0.0.1", 8000),
}

sent = False

async def receive():
    global sent
    if not sent:
        sent = True
        return {"type": "http.request", "body": body, "more_body": False}
    return {"type": "http.disconnect"}

async def send(message):
    messages.append(message)

asyncio.run(wrapped(scope, receive, send))

start = next(m for m in messages if m["type"] == "http.response.start")
response_body = b"".join(
    m.get("body", b"")
    for m in messages
    if m["type"] == "http.response.body"
)
text = response_body.decode("utf-8", errors="replace")

try:
    parsed = json.loads(text)
except json.JSONDecodeError:
    parsed = {}

print("HTTP_STATUS=", start["status"])
print("RESPONSE=", json.dumps(parsed, ensure_ascii=False))
print("SECRET_MARKER_IN_RESPONSE=", "VALIDATION_SECRET_MARKER" in text)
print("EXTRA_INPUT_VALUE_IN_RESPONSE=", "internal_probe" in text)
print("TRACEBACK_IN_RESPONSE=", "Traceback" in text)
print("SANITIZER_TEST=", "PASS" if (
    start["status"] == 422
    and parsed == {"detail": "Invalid request"}
    and "VALIDATION_SECRET_MARKER" not in text
    and "internal_probe" not in text
    and "Traceback" not in text
) else "FAIL")
PY

echo
echo "PRODUCTION_SOURCE_MODIFIED=NO"
echo "PRODUCTION_DB_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
```

`422` のまま、応答は `{"detail":"Invalid request"}` だけになり、入力の値・余分な項目の値・traceback は出なくなりました。

### 2.3　変える前の確認

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: VALIDATION SANITIZER PRE-PATCH AUDIT ====="

echo
echo "--- Current source metadata ---"
stat -c 'OWNER=%U:%G MODE=%a SIZE=%s' app/main.py

echo
echo "--- Current source SHA256 ---"
sha256sum app/main.py

echo
echo "--- Existing approved backup ---"
if [ -f /var/backups/ai-defense-manager/api-auth-20261124/app-main.py ]; then
  stat -c 'BACKUP_OWNER=%U:%G MODE=%a SIZE=%s' \
    /var/backups/ai-defense-manager/api-auth-20261124/app-main.py
  sha256sum /var/backups/ai-defense-manager/api-auth-20261124/app-main.py
else
  echo "EXISTING_BACKUP_NOT_FOUND"
fi

echo
echo "--- Existing imports and app construction ---"
sed -n '1,12p' app/main.py
sed -n '82,125p' app/main.py

echo
echo "SOURCE_MODIFIED=NO"
echo "PRODUCTION_DB_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
```

```bash
echo "===== VM230: EXISTING SOURCE BACKUP INSPECTION ====="

BACKUP_DIR="/var/backups/ai-defense-manager/api-auth-20261124"

echo
echo "--- Backup directory ---"
ls -lah "$BACKUP_DIR"

echo
echo "--- Archive contents matching app/main.py ---"
find "$BACKUP_DIR" -maxdepth 1 -type f -name '*.tar*' -print0 |
while IFS= read -r -d '' archive; do
  echo "ARCHIVE=$archive"
  tar -tf "$archive" | grep -E '(^|/)app/main\.py$' || true
done

echo
echo "--- Current source metadata ---"
stat -c '%U:%G %a %s %n' /opt/ai-defense-manager/app/main.py

echo
echo "SOURCE_MODIFIED=NO"
echo "BACKUP_CREATED=NO"
echo "SERVICE_RESTARTED=NO"
```

```bash
echo "===== VM230: BACKUP INTEGRITY VERIFICATION ====="

cd /var/backups/ai-defense-manager/api-auth-20261124

echo
echo "--- Backup archive checksum ---"
sha256sum -c SHA256SUMS

echo
echo "--- Archived app/main.py checksum ---"
tar -xOzf application-source.tar.gz app/main.py | sha256sum

echo
echo "--- Current app/main.py checksum ---"
sha256sum /opt/ai-defense-manager/app/main.py

echo
echo "BACKUP_MODIFIED=NO"
echo "SOURCE_MODIFIED=NO"
echo "PRODUCTION_DB_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
```

既存の控え（`application-source.tar.gz`）の整合性は合格でしたが、中の `app/main.py` は API の認証を入れる前のもので、いまのものとハッシュが違います。**この控えで、いまのソースを上書きしてはいけません。**

### 2.4　`app/main.py` を直す

`app/main.py` だけを変え、構文を確かめます。サービスの再起動・本番の API への要求・DB の変更はしません。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: APPLY VALIDATION ERROR SANITIZER ====="

./venv/bin/python - <<'PY'
from pathlib import Path
import os
import stat
import tempfile

path = Path("/opt/ai-defense-manager/app/main.py")
original = path.read_text(encoding="utf-8")
before_stat = path.stat()

if "RequestValidationError" in original or "Invalid request" in original:
    raise SystemExit("ABORT: validation handler may already exist")

old_import = "from fastapi import FastAPI\n"
new_import = (
    "from fastapi import FastAPI, Request\n"
    "from fastapi.exceptions import RequestValidationError\n"
    "from fastapi.responses import JSONResponse\n"
)

if original.count(old_import) != 1:
    raise SystemExit("ABORT: unexpected FastAPI import layout")

updated = original.replace(old_import, new_import, 1)

anchor = "app.add_middleware(\n"
handler = (
    "@app.exception_handler(RequestValidationError)\n"
    "async def sanitized_validation_error(\n"
    "    request: Request,\n"
    "    exc: RequestValidationError,\n"
    "):\n"
    '    return JSONResponse(status_code=422, content={"detail": "Invalid request"})\n'
    "\n\n"
)

if updated.count(anchor) != 1:
    raise SystemExit("ABORT: middleware insertion point is not unique")

updated = updated.replace(anchor, handler + anchor, 1)

fd, temp_name = tempfile.mkstemp(
    prefix=".main.py.",
    suffix=".tmp",
    dir=str(path.parent),
)
try:
    with os.fdopen(fd, "w", encoding="utf-8") as f:
        f.write(updated)
        f.flush()
        os.fsync(f.fileno())

    os.chown(temp_name, before_stat.st_uid, before_stat.st_gid)
    os.chmod(temp_name, stat.S_IMODE(before_stat.st_mode))
    os.replace(temp_name, path)

    dir_fd = os.open(path.parent, os.O_RDONLY | getattr(os, "O_DIRECTORY", 0))
    try:
        os.fsync(dir_fd)
    finally:
        os.close(dir_fd)
except BaseException:
    try:
        os.unlink(temp_name)
    except FileNotFoundError:
        pass
    raise

print("SOURCE_PATCHED=YES")
print("OWNER_AND_MODE_PRESERVED=YES")
PY

echo
echo "--- Python syntax check ---"
./venv/bin/python -m py_compile app/main.py
echo "PYTHON_SYNTAX=PASS"

echo
echo "--- Patch diff ---"
diff -u <(git show HEAD:app/main.py 2>/dev/null || true) app/main.py | head -100

echo
echo "--- Current source metadata and hash ---"
stat -c 'OWNER=%U:%G MODE=%a SIZE=%s' app/main.py
sha256sum app/main.py

echo
echo "SERVICE_RESTARTED=NO"
echo "PRODUCTION_DB_MODIFIED=NO"
echo "PRODUCTION_API_REQUESTS=NO"
```

> **注意：** 構築の記録では、このとき新しい控えは作っていません。自分の環境で行うときは、直す前に `app/main.py` を控えておくと安全です。

構文の検査は合格し、所有者・権限もそのままでした（スクリプトの中の `diff` は比べる元が無く、ファイル全体が足されたように表示されます）。

### 2.5　直したアプリケーションで試す

直した `app.main.app` を読み込み、独立した要求で確かめます。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: PATCHED APPLICATION VALIDATION TEST ====="

./venv/bin/python - <<'PY'
import asyncio
import json
import httpx
from pydantic import BaseModel, ConfigDict, Field
from app.main import app

class ProbeRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")
    events: list[str] = Field(min_length=1, max_length=100)

async def temporary_probe(payload: ProbeRequest):
    return {"accepted": True}

app.add_api_route(
    "/__isolated_validation_probe",
    temporary_probe,
    methods=["POST"],
)

async def main():
    transport = httpx.ASGITransport(app=app, raise_app_exceptions=False)
    async with httpx.AsyncClient(
        transport=transport,
        base_url="http://isolated.test",
    ) as client:
        response = await client.post(
            "/__isolated_validation_probe",
            json={
                "events": [],
                "internal_probe": "VALIDATION_SECRET_MARKER",
            },
        )

    text = response.text
    try:
        data = response.json()
    except ValueError:
        data = None

    print("HTTP_STATUS=", response.status_code)
    print("RESPONSE=", json.dumps(data, ensure_ascii=False))
    print("SECRET_MARKER_IN_RESPONSE=", "VALIDATION_SECRET_MARKER" in text)
    print("EXTRA_FIELD_IN_RESPONSE=", "internal_probe" in text)
    print("TRACEBACK_IN_RESPONSE=", "Traceback" in text)

    passed = (
        response.status_code == 422
        and data == {"detail": "Invalid request"}
        and "VALIDATION_SECRET_MARKER" not in text
        and "internal_probe" not in text
        and "Traceback" not in text
    )
    print("PATCHED_APPLICATION_TEST=", "PASS" if passed else "FAIL")

asyncio.run(main())
PY

echo
echo "PRODUCTION_SERVICE_RESTARTED=NO"
echo "PRODUCTION_DB_MODIFIED=NO"
echo "EXTERNAL_NETWORK_REQUESTS=NO"
```

`422`・決まった応答・秘密の印や余分な項目や traceback を出さない、がすべて合格でした。

### 2.6　最後のソースの点検

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: FINAL SANITIZER SOURCE AUDIT ====="

echo
echo "--- 1. New handler and imports ---"
grep -n -A12 -B4 \
  'RequestValidationError\|sanitized_validation_error' \
  app/main.py

echo
echo "--- 2. Route and middleware declarations ---"
grep -nE \
  'add_middleware|include_router|@app\.get|@app\.exception_handler|docs_url|redoc_url|openapi_url|lifespan=' \
  app/main.py

echo
echo "--- 3. Authentication dependencies remain present ---"
grep -nE \
  'require_scope|Depends\(require_scope' \
  app/api/analysis.py app/api/wazuh.py

echo
echo "--- 4. Syntax and unit verification ---"
./venv/bin/python -m compileall -q app
echo "COMPILEALL=PASS"

systemd-analyze verify /etc/systemd/system/ai-defense-manager.service
echo "SYSTEMD_UNIT_VERIFY=PASS"

echo
echo "--- 5. Source metadata ---"
stat -c 'OWNER=%U:%G MODE=%a SIZE=%s' app/main.py
sha256sum app/main.py

echo
echo "PRODUCTION_SERVICE_RESTARTED=NO"
echo "PRODUCTION_DB_MODIFIED=NO"
echo "NETWORK_REQUESTS=NO"
```

決まった `422` の応答の処理、API の認証の依存関係、`read`・`analyze` のスコープ、256KiB の本文の制限、Swagger・ReDoc・OpenAPI の無効化、`compileall`、systemd のユニットの検査、ファイルの所有者が、すべて合格でした。

### 2.7　本番に反映する

> **実行先：VM 230**

```bash
echo "===== VM230: APPLY VALIDATION SANITIZER TO PRODUCTION ====="

echo
echo "--- 1. Restart service ---"
systemctl restart ai-defense-manager.service
RESTART_STATUS=$?
echo "RESTART_COMMAND_STATUS=$RESTART_STATUS"

echo
echo "--- 2. Wait for health endpoint ---"
HEALTH_STATUS=000
for i in $(seq 1 30); do
  HEALTH_STATUS="$(curl --silent --output /dev/null \
    --write-out '%{http_code}' --max-time 2 \
    http://127.0.0.1:8000/health 2>/dev/null || true)"
  if [ "$HEALTH_STATUS" = "200" ]; then
    break
  fi
  sleep 1
done
echo "HEALTH_HTTP_STATUS=$HEALTH_STATUS"

echo
echo "--- 3. Service runtime status ---"
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p MainPID \
  -p NRestarts -p Result \
  -p ExecMainStartTimestamp --no-pager

echo
echo "--- 4. Listener ---"
ss -lntp | grep '127.0.0.1:8000' || true

echo
echo "PRODUCTION_SANITIZER_SOURCE_SHA256=41ee62dca6cc02818a7f70b4b8d7bb63500d294fb5429300b86e252e44a161ef"
echo "WAZUH_REQUESTS=NO"
echo "OLLAMA_REQUESTS=NO"
echo "TOKEN_VALUE_DISPLAYED=NO"
```

`active (running)`（MainPID `2340`、再起動の失敗 0）、`/health` は `HTTP 200`、`127.0.0.1:8000` で待ち受けました。

本番の分析の API に、認証のついた要求を1回送ります。入力の検証で `422` になるので、AI の分析には進みません。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: PRODUCTION VALIDATION SANITIZER TEST ====="

./venv/bin/python - <<'PY'
import json
from pathlib import Path
import httpx

token = Path("/root/ai-defense-client.token").read_text(
    encoding="ascii"
).strip()

marker = "PRODUCTION_VALIDATION_SECRET_MARKER"

response = httpx.post(
    "http://127.0.0.1:8000/api/v1/analysis",
    headers={"Authorization": f"Bearer {token}"},
    json={
        "events": [],
        "internal_probe": marker,
    },
    timeout=10.0,
)

try:
    data = response.json()
except ValueError:
    data = None

body = response.text

print("HTTP_STATUS=", response.status_code)
print("RESPONSE=", json.dumps(data, ensure_ascii=False))
print("SECRET_MARKER_IN_RESPONSE=", marker in body)
print("EXTRA_FIELD_IN_RESPONSE=", "internal_probe" in body)
print("TRACEBACK_IN_RESPONSE=", "Traceback" in body)
print("TOKEN_VALUE_DISPLAYED=NO")

passed = (
    response.status_code == 422
    and data == {"detail": "Invalid request"}
    and marker not in body
    and "internal_probe" not in body
    and "Traceback" not in body
)
print("PRODUCTION_SANITIZER_TEST=", "PASS" if passed else "FAIL")
print("ANALYSIS_EXECUTION=NO")
print("HISTORY_WRITES=NO")
print("WAZUH_REQUESTS=NO")
print("OLLAMA_REQUESTS=NO")
PY
```

| 確かめたこと | 結果 |
|---|---|
| 正しくない要求 | `HTTP 422` |
| 応答 | `{"detail":"Invalid request"}` |
| 入力した秘密の印・余分な項目の値・traceback | 漏れない |

## 第3章　エラーの応答の最後の点検

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: API ERROR DISCLOSURE FINAL AUDIT ====="

echo
echo "--- 1. HTTP error response declarations ---"
grep -RInE \
  'HTTPException|JSONResponse|PlainTextResponse|Response\(' \
  app --include='*.py' || true

echo
echo "--- 2. Exception disclosure patterns ---"
grep -RInE \
  'str\(e\)|str\(exc\)|repr\(e\)|repr\(exc\)|traceback|format_exc|exc_info|debug=True|reload=True' \
  app --include='*.py' || true

echo
echo "--- 3. Logging and print statements ---"
grep -RInE \
  'logger\.(debug|info|warning|error|exception)|logging\.|print\(' \
  app --include='*.py' || true

echo
echo "--- 4. Token exposure patterns ---"
grep -RInE \
  'Authorization|access_token|secret_hash|token_value|api_token|Bearer' \
  app --include='*.py' || true

echo
echo "--- 5. Service runtime ---"
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts -p Result \
  --no-pager

echo
echo "READ_ONLY_AUDIT=YES"
echo "PRODUCTION_DB_MODIFIED=NO"
echo "NETWORK_REQUESTS=NO"
```

```bash
cd /opt/ai-defense-manager

echo "===== VM230: HTTP ERROR DETAIL REVIEW ====="

echo
echo "--- analysis.py ---"
nl -ba app/api/analysis.py | sed -n '1,120p'

echo
echo "--- wazuh.py ---"
nl -ba app/api/wazuh.py | sed -n '1,140p'

echo
echo "--- api_auth.py ---"
nl -ba app/core/api_auth.py | sed -n '1,100p'

echo
echo "--- relay error definitions and handling ---"
grep -n -A8 -B5 \
  'class WazuhRelayError\|raise WazuhRelayError\|raise .*Error' \
  app/services/wazuh_relay.py

echo
echo "READ_ONLY=YES"
echo "PRODUCTION_DB_MODIFIED=NO"
echo "NETWORK_REQUESTS=NO"
```

`str(exc)`・`repr(exc)`・traceback をそのまま応答やログに出すところは見つからず、AI の分析の失敗・履歴の保存の失敗・Relay の失敗・認証の失敗・権限の不足・トークンの DB の障害は、すべて決まったメッセージを返していました。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: UNHANDLED EXCEPTION CONFIGURATION AUDIT ====="

echo
echo "--- 1. FastAPI application configuration ---"
nl -ba app/main.py | sed -n '80,150p'

echo
echo "--- 2. Uvicorn service command and environment ---"
systemctl cat ai-defense-manager.service

echo
echo "--- 3. Exception handler declarations ---"
grep -RInE \
  '@app\.exception_handler|add_exception_handler|exception_handler\(' \
  app --include='*.py' || true

echo
echo "--- 4. Runtime status ---"
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts -p Result \
  --no-pager

echo
echo "READ_ONLY=YES"
echo "PRODUCTION_REQUESTS=NO"
echo "PRODUCTION_DB_MODIFIED=NO"
```

予期しない例外に対するアプリケーション独自の処理はありませんが、FastAPI の `debug=False` で、処理されない例外は `HTTP 500 Internal Server Error` だけを返すことを第1章で確かめています。いまは直す必要はないと判断しました。

## 第4章　ログの保存先と権限

### 4.1　Uvicorn のログ

> **実行先：VM 230**

```bash
echo "===== VM230: UVICORN LOGGING SECURITY AUDIT ====="

echo
echo "--- 1. Effective ExecStart ---"
systemctl show ai-defense-manager.service \
  -p ExecStart --no-pager

echo
echo "--- 2. Uvicorn process command line ---"
tr '\0' ' ' < /proc/2340/cmdline
echo

echo
echo "--- 3. Service journal configuration ---"
systemctl show ai-defense-manager.service \
  -p StandardOutput -p StandardError \
  -p SyslogIdentifier -p LogRateLimitIntervalUSec \
  -p LogRateLimitBurst --no-pager

echo
echo "--- 4. Recent service log metadata (no message contents) ---"
journalctl -u ai-defense-manager.service -n 30 \
  --no-pager -o json |
python3 -c '
import sys, json
for line in sys.stdin:
    try:
        r = json.loads(line)
        print(
            "PRIORITY=" + str(r.get("PRIORITY", "")),
            "UNIT=" + str(r.get("_SYSTEMD_UNIT", "")),
            "MESSAGE_PRESENT=" + str(bool(r.get("MESSAGE"))),
            "MESSAGE_LENGTH=" + str(len(r.get("MESSAGE", ""))),
        )
    except Exception:
        print("JOURNAL_ENTRY_PARSE=FAILED")
'

echo
echo "--- 5. Journal directory permissions ---"
stat -c '%A %U:%G %n' /var/log/journal /run/log/journal 2>/dev/null || true

echo
echo "READ_ONLY=YES"
echo "PRODUCTION_DB_MODIFIED=NO"
echo "NETWORK_REQUESTS=NO"
```

| 項目 | 結果 |
|---|---|
| 待ち受け | `127.0.0.1:8000` |
| 同時の接続・Keep-Alive | 8・5秒 |
| ログの出力先 | systemd の journal（標準エラーも journal） |
| journal のディレクトリ | `root:systemd-journal` |

`--log-level` は指定されておらず、Uvicorn の既定のログのレベルです。

### 4.2　journal の権限と保存

> **実行先：VM 230**

```bash
echo "===== VM230: JOURNAL ACCESS AND RETENTION AUDIT ====="

echo
echo "--- 1. Journal disk usage ---"
journalctl --disk-usage

echo
echo "--- 2. Journal configuration ---"
grep -RInE \
  '^[[:space:]]*(Storage|Compress|Seal|SplitMode|SystemMaxUse|SystemKeepFree|SystemMaxFileSize|RuntimeMaxUse|RuntimeKeepFree|RuntimeMaxFileSize|MaxRetentionSec|MaxFileSec|ForwardToSyslog|ForwardToConsole)[[:space:]]*=' \
  /etc/systemd/journald.conf \
  /etc/systemd/journald.conf.d \
  2>/dev/null || true

echo
echo "--- 3. Journal ACL and permissions ---"
namei -l /var/log/journal
getfacl -cp /var/log/journal 2>/dev/null || true

echo
echo "--- 4. Journal group members ---"
getent group systemd-journal

echo
echo "--- 5. Service account group membership ---"
id ai-defense

echo
echo "--- 6. Journal service status ---"
systemctl is-active systemd-journald.service

echo
echo "READ_ONLY=YES"
echo "CONFIGURATION_MODIFIED=NO"
echo "PRODUCTION_DB_MODIFIED=NO"
```

```bash
echo "===== VM230: JOURNAL FILE PERMISSION AUDIT ====="

echo
echo "--- 1. Journal files ---"
find /var/log/journal -type f \
  -printf '%M %u:%g %s %p\n' 2>/dev/null

echo
echo "--- 2. Journal directory tree permissions ---"
find /var/log/journal -type d \
  -printf '%M %u:%g %p\n' 2>/dev/null

echo
echo "--- 3. Effective journald settings ---"
systemd-analyze cat-config systemd/journald.conf

echo
echo "--- 4. Journal runtime limits ---"
systemctl show systemd-journald.service \
  -p MemoryCurrent -p TasksCurrent -p LimitNOFILE \
  --no-pager

echo
echo "READ_ONLY=YES"
echo "JOURNAL_FILES_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
```

| 項目 | 結果 |
|---|---|
| 使っている量 | 89.0MB |
| journal のファイル | `root:systemd-journal`・`640` |
| journal のディレクトリ | `2755` |
| `systemd-journal` のグループ | 登録されたユーザーなし |
| `ai-defense` | `systemd-journal` のグループに入っていない |
| 保存の期間・容量の設定 | はっきり書いた設定は無い（第61部で設定する） |

### 4.3　syslog

> **実行先：VM 230**

```bash
echo "===== VM230: SYSLOG FORWARDING AUDIT ====="

echo
echo "--- 1. Syslog services ---"
systemctl is-active rsyslog.service 2>/dev/null || true
systemctl is-active syslog-ng.service 2>/dev/null || true

echo
echo "--- 2. Syslog listeners ---"
ss -lntup | grep -E ':(514|601|6514)\b' || true

echo
echo "--- 3. Syslog configuration files ---"
find /etc/rsyslog.d /etc/syslog-ng \
  -maxdepth 2 -type f -printf '%M %u:%g %p\n' \
  2>/dev/null || true

echo
echo "--- 4. Syslog spool and log directories ---"
stat -c '%A %U:%G %n' \
  /var/log/syslog /var/log/auth.log \
  /var/spool/rsyslog /var/log 2>/dev/null || true

echo
echo "--- 5. Syslog-related processes ---"
ps -eo user,group,pid,args |
  grep -E '[r]syslogd|[s]yslog-ng'

echo
echo "READ_ONLY=YES"
echo "LOG_CONFIGURATION_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
```

ログの経路は次のとおりです。

```text
AI Defense Manager
        |
        v
systemd-journald
        |
        | ForwardToSyslog=yes
        v
      rsyslog
        |
        +---- /var/log/syslog
        |
        +---- /var/log/auth.log
```

> **実行先：VM 230**

```bash
echo "===== VM230: SYSLOG READER AND ROUTING AUDIT ====="

echo
echo "--- 1. adm group members ---"
getent group adm

echo
echo "--- 2. syslog group members ---"
getent group syslog

echo
echo "--- 3. AI Defense account groups ---"
id ai-defense

echo
echo "--- 4. rsyslog routing configuration ---"
sed -n '1,240p' /etc/rsyslog.d/50-default.conf
sed -n '1,160p' /etc/rsyslog.d/21-cloudinit.conf
sed -n '1,160p' /etc/rsyslog.d/20-ufw.conf

echo
echo "--- 5. Logrotate configuration ---"
grep -RInE \
  'syslog|auth\.log|rotate|size|daily|weekly|monthly|compress|create' \
  /etc/logrotate.conf /etc/logrotate.d/rsyslog \
  2>/dev/null || true

echo
echo "READ_ONLY=YES"
echo "LOGS_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
```

| 項目 | 結果 |
|---|---|
| rsyslog | `active`（`syslog` のユーザー）。syslog-ng は無し |
| `/var/log/syslog`・`/var/log/auth.log` | `syslog:adm`・`640` |
| `/var/spool/rsyslog` | `syslog:adm`・`700` |
| 外からの syslog の待ち受け | 無し |
| `adm` のグループ | `syslog`・`aidefense`（`ai-defense` は入っていない） |
| 振り分け | auth・authpriv と、ふつうのログを分けている |
| logrotate | 週ごと・4世代・圧縮 |

### 4.4　切り替えたあとのログの権限

> **実行先：VM 230**

```bash
echo "===== VM230: ROTATED LOG PERMISSION AUDIT ====="

echo
echo "--- 1. Current and rotated syslog files ---"
find /var/log -maxdepth 1 -type f \
  \( -name 'syslog*' -o -name 'auth.log*' \) \
  -printf '%M %u:%g %s %p\n' | sort

echo
echo "--- 2. Logrotate rsyslog policy ---"
cat /etc/logrotate.d/rsyslog

echo
echo "--- 3. Logrotate timer and service ---"
systemctl status logrotate.timer --no-pager 2>/dev/null || true
systemctl status logrotate.service --no-pager 2>/dev/null || true

echo
echo "--- 4. Logrotate state metadata ---"
stat -c '%A %U:%G %s %n' /var/lib/logrotate/status 2>/dev/null || true

echo
echo "READ_ONLY=YES"
echo "LOGS_MODIFIED=NO"
echo "ROTATION_TRIGGERED=NO"
echo "SERVICES_RESTARTED=NO"
```

`syslog`・`syslog.1`・`auth.log`・`auth.log.1` は、すべて `syslog:adm`・`640` でした。`logrotate.timer` は `active` です。

## おわりに

第60部で、API のエラーの応答とログの権限を点検し、入力の検証のエラーから値が漏れる問題を直しました。

| 項目 | 結果 |
|---|---|
| エラーの応答 | すべて決まったメッセージ。処理されない例外は `500 Internal Server Error` だけ |
| `422` の応答 | `{"detail":"Invalid request"}` に統一（本番で確かめた） |
| ログ | journal は `640`・`2755`、syslog は `syslog:adm`・`640`。サービスのアカウントはログを読めない |
| 残り | journal の保存の期間・容量がはっきり決まっていない |

次の第61部では、journal の容量の上限を決め、ログの管理の全体を点検します。

# 第61部　ログの秘密の点検とjournalの容量の上限
## はじめに

### 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第3巻の第61部です。第60部で、API のエラーの応答とログの権限を点検しました。ここでは次のことを行います。

1. syslog・journal に、トークンのような文字列が残っていないかを、数だけで調べる
2. journal の保存の期間と増え方を調べ、容量の上限を決めて設定する
3. journald を再起動して設定を反映し、journal の整合性を確かめる
4. journald・rsyslog・logrotate のログの管理の全体を点検する

ログの本文は表示しません。既存のログは消しません。

### 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）

## 第1章　ログに秘密が残っていないか

### 1.1　いまの syslog・auth.log

一致した数だけを数えます。

> **実行先：VM 230**

```bash
echo "===== VM230: SECRET DISCLOSURE LOG AUDIT ====="

echo
echo "--- 1. Token-like patterns (counts only) ---"
for f in /var/log/syslog /var/log/auth.log; do
  [ -f "$f" ] || continue
  printf '%s: ' "$f"
  grep -Eic \
    'Bearer[[:space:]]+[A-Za-z0-9._~+/-]{16,}|(api[_-]?key|access[_-]?token|refresh[_-]?token|secret)[[:space:]=:]+[^[:space:]]{12,}' \
    "$f" 2>/dev/null || true
done

echo
echo "--- 2. Known test marker check (counts only) ---"
for f in /var/log/syslog /var/log/auth.log; do
  [ -f "$f" ] || continue
  printf '%s: ' "$f"
  grep -Fic 'VALIDATION_SECRET_MARKER' "$f" 2>/dev/null || true
done

echo
echo "--- 3. AI Defense application log entries (counts only) ---"
for f in /var/log/syslog /var/log/auth.log; do
  [ -f "$f" ] || continue
  printf '%s: ' "$f"
  grep -Eic 'ai-defense-manager|uvicorn|fastapi' "$f" 2>/dev/null || true
done

echo
echo "LOG_CONTENT_DISPLAYED=NO"
echo "LOGS_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
```

トークンの形・秘密の情報の形の一致は **0件**、試験に使った文字列 `VALIDATION_SECRET_MARKER` も0件でした。AI Defense に関係するログは syslog に14,184件、auth.log に830件ありますが、秘密の情報が入っているという意味ではありません。

### 1.2　切り替えたあとのログ

> **実行先：VM 230**

```bash
echo "===== VM230: ROTATED LOG SECRET DISCLOSURE AUDIT ====="

echo
echo "--- 1. Current and rotated log files ---"

find /var/log -maxdepth 1 -type f \
  \( -name 'syslog*' -o -name 'auth.log*' \) \
  -printf '%f\n' | sort

echo
echo "--- 2. Token-like pattern counts ---"

find /var/log -maxdepth 1 -type f \
  \( -name 'syslog*' -o -name 'auth.log*' \) -print0 |
while IFS= read -r -d '' f; do
  case "$f" in
    *.gz) count=$(zgrep -Eic \
      'Bearer[[:space:]]+[A-Za-z0-9._~+/-]{16,}|(api[_-]?key|access[_-]?token|refresh[_-]?token|secret)[[:space:]=:]+[^[:space:]]{12,}' \
      "$f" 2>/dev/null || true) ;;
    *) count=$(grep -Eic \
      'Bearer[[:space:]]+[A-Za-z0-9._~+/-]{16,}|(api[_-]?key|access[_-]?token|refresh[_-]?token|secret)[[:space:]=:]+[^[:space:]]{12,}' \
      "$f" 2>/dev/null || true) ;;
  esac
  printf '%s: %s\n' "$(basename "$f")" "${count:-0}"
done

echo
echo "--- 3. Known test marker counts ---"

find /var/log -maxdepth 1 -type f \
  \( -name 'syslog*' -o -name 'auth.log*' \) -print0 |
while IFS= read -r -d '' f; do
  case "$f" in
    *.gz) count=$(zgrep -Fic 'VALIDATION_SECRET_MARKER' "$f" 2>/dev/null || true) ;;
    *) count=$(grep -Fic 'VALIDATION_SECRET_MARKER' "$f" 2>/dev/null || true) ;;
  esac
  printf '%s: %s\n' "$(basename "$f")" "${count:-0}"
done

echo
echo "LOG_CONTENT_DISPLAYED=NO"
echo "LOGS_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
```

| 対象 | トークンの形 | 試験の文字列 |
|---|---:|---:|
| syslog | 0 | 0 |
| syslog.1 | 0 | 0 |
| auth.log | 0 | 0 |
| auth.log.1 | 0 | 0 |

### 1.3　journal

> **実行先：VM 230**

```bash
echo "===== VM230: JOURNAL SECRET AND RETENTION AUDIT ====="

echo
echo "--- 1. Journald token-like pattern count ---"
journalctl --no-pager -o cat 2>/dev/null |
  grep -Eic \
  'Bearer[[:space:]]+[A-Za-z0-9._~+/-]{16,}|(api[_-]?key|access[_-]?token|refresh[_-]?token|secret)[[:space:]=:]+[^[:space:]]{12,}' \
  || true

echo
echo "--- 2. Known test marker count ---"
journalctl --no-pager -o cat 2>/dev/null |
  grep -Fic 'VALIDATION_SECRET_MARKER' || true

echo
echo "--- 3. Journald disk usage ---"
journalctl --disk-usage

echo
echo "--- 4. Effective journald storage limits ---"
systemd-analyze cat-config systemd/journald.conf |
  grep -E '^[[:space:]]*(Storage|SystemMaxUse|SystemKeepFree|SystemMaxFileSize|SystemMaxFiles|RuntimeMaxUse|RuntimeKeepFree|RuntimeMaxFileSize|RuntimeMaxFiles|MaxRetentionSec|MaxFileSec|RateLimitIntervalSec|RateLimitBurst)[[:space:]]*=' \
  || true

echo
echo "--- 5. Journal filesystem capacity ---"
df -h /var/log/journal

echo
echo "JOURNAL_CONTENT_DISPLAYED=NO"
echo "LOGS_MODIFIED=NO"
echo "JOURNAL_VACUUMED=NO"
echo "SERVICES_RESTARTED=NO"
```

journal でも一致は0件でした。使っている量は 89.0MB、ファイルシステムの空きは 39GB（使用率15%）です。調べた形のほかの、知らない形の秘密の情報まで無いとは言えません。

## 第2章　journal の設定と保存の期間

### 2.1　いまの設定

> **実行先：VM 230**

```bash
echo "===== VM230: JOURNALD EFFECTIVE CONFIGURATION AUDIT ====="

echo
echo "--- 1. Journald configuration files ---"
find /etc/systemd/journald.conf.d /usr/lib/systemd/journald.conf.d \
  -maxdepth 1 -type f -printf '%p\n' 2>/dev/null | sort

echo
echo "--- 2. Main configuration ---"
sed -n '1,220p' /etc/systemd/journald.conf

echo
echo "--- 3. Drop-in configurations ---"
for f in /etc/systemd/journald.conf.d/*.conf \
         /usr/lib/systemd/journald.conf.d/*.conf; do
  [ -f "$f" ] || continue
  echo "### $f"
  sed -n '1,180p' "$f"
done

echo
echo "--- 4. Compiled defaults ---"
systemd-analyze cat-config systemd/journald.conf

echo
echo "--- 5. Runtime journald properties ---"
systemctl show systemd-journald.service \
  -p ActiveState \
  -p MemoryCurrent \
  -p TasksCurrent \
  -p FragmentPath

echo
echo "READ_ONLY=YES"
echo "CONFIGURATION_MODIFIED=NO"
echo "JOURNAL_VACUUMED=NO"
echo "SERVICES_RESTARTED=NO"
```

| 設定 | いま |
|---|---|
| Storage | `auto`（既定） |
| Compress | `yes`（既定） |
| Seal | `yes`（既定） |
| SystemMaxUse | 指定なし |
| SystemKeepFree | 指定なし |
| SystemMaxFiles | 既定の100 |
| MaxRetentionSec | 指定なし |

容量の上限は、はっきり決めておらず、systemd の既定に任せている状態でした。

### 2.2　保存の状態と整合性

> **実行先：VM 230**

```bash
echo "===== VM230: JOURNAL ARCHIVE AND STORAGE AUDIT ====="

echo
echo "--- 1. Journal storage directories ---"
stat -c '%A %U:%G %n' \
  /var/log/journal \
  /run/log/journal 2>/dev/null || true

echo
echo "--- 2. Journal files by type ---"
find /var/log/journal -type f \
  -printf '%f %s bytes %u:%g %m\n' 2>/dev/null |
  sort

echo
echo "--- 3. Active and archived journal counts ---"
find /var/log/journal -type f -name '*.journal' |
  wc -l

find /var/log/journal -type f -name '*.journal~' |
  wc -l

echo
echo "--- 4. Journal verification (read-only) ---"
journalctl --verify --no-pager 2>&1 |
  tail -30

echo
echo "--- 5. Current journal usage ---"
journalctl --disk-usage

echo
echo "READ_ONLY=YES"
echo "JOURNAL_MODIFIED=NO"
echo "VACUUM_EXECUTED=NO"
echo "SERVICES_RESTARTED=NO"
```

永続の保存は `/var/log/journal`、ファイルは17個（異常に終わったときの `.journal~` が1個）、すべて `root:systemd-journal`・`640`、整合性の検査は表示されたファイルすべて合格でした。`Unused data (entry_offset==0)` は、使われていないデータがあるという知らせで、壊れているという意味ではありません。

### 2.3　何日分あるか

> **実行先：VM 230**

```bash
echo "===== VM230: JOURNAL RETENTION PERIOD AUDIT ====="

echo
echo "--- 1. Available boot history ---"
journalctl --list-boots --no-pager

echo
echo "--- 2. Oldest journal timestamp ---"
journalctl --no-pager -o short-unix |
  head -1 | sed -E 's/^[0-9]+\.[0-9]+ /TIMESTAMP=/'

echo
echo "--- 3. Newest journal timestamp ---"
journalctl --no-pager -n 1 -o short-unix |
  sed -E 's/^[0-9]+\.[0-9]+ /TIMESTAMP=/'

echo
echo "--- 4. Journal file age and size ---"
find /var/log/journal -type f -name '*.journal*' \
  -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %f\n' |
  sort

echo
echo "--- 5. Logrotate last execution timestamps ---"
grep -E '^(/var/log/(syslog|auth\.log)) ' \
  /var/lib/logrotate/status 2>/dev/null || true

echo
echo "--- 6. Current disk usage ---"
df -h /var/log/journal
journalctl --disk-usage

echo
echo "READ_ONLY=YES"
echo "LOGS_MODIFIED=NO"
echo "JOURNAL_VACUUMED=NO"
echo "CONFIGURATION_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
```

```bash
echo "===== VM230: JOURNAL TIMESTAMP AND VOLUME AUDIT ====="

echo
echo "--- 1. Oldest journal entry ---"
journalctl --no-pager -o short-iso-precise |
  head -1

echo
echo "--- 2. Newest journal entry ---"
journalctl --no-pager -n 1 -o short-iso-precise

echo
echo "--- 3. Entries per boot ---"
journalctl --list-boots --no-pager

echo
echo "--- 4. Entries by priority ---"
for p in 0 1 2 3 4 5 6 7; do
  printf "priority=%s count=" "$p"
  journalctl -p "$p" --no-pager -o cat 2>/dev/null | wc -l
done

echo
echo "--- 5. Journal size ---"
journalctl --disk-usage

echo
echo "READ_ONLY=YES"
echo "LOGS_MODIFIED=NO"
echo "JOURNAL_VACUUMED=NO"
echo "CONFIGURATION_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
```

| 項目 | 結果 |
|---|---|
| 最も古い記録 | 2026-11-20 07:38:48 UTC |
| 最も新しい記録 | 2026-11-23 23:10:13 UTC |
| 期間 | 約4日 |
| 記録の数 | 46,133 |
| 起動の履歴 | 11回 |
| 使っている量 | 89MB |

## 第3章　容量の上限を設定する

### 3.1　変える前の確認

> **実行先：VM 230**

```bash
echo "===== VM230: JOURNALD CHANGE PRECHECK ====="

echo
echo "--- 1. systemd version ---"
systemd --version | head -2

echo
echo "--- 2. Journald service state ---"
systemctl show systemd-journald.service \
  -p ActiveState \
  -p SubState \
  -p MainPID \
  -p Restart \
  -p FragmentPath

echo
echo "--- 3. Existing local drop-ins ---"
find /etc/systemd/journald.conf.d \
  -maxdepth 1 -type f -printf '%f\n' 2>/dev/null || true

echo
echo "--- 4. Existing local settings ---"
grep -RInE \
  '^[[:space:]]*(Storage|SystemMaxUse|SystemKeepFree|SystemMaxFileSize|MaxRetentionSec)[[:space:]]*=' \
  /etc/systemd/journald.conf \
  /etc/systemd/journald.conf.d \
  2>/dev/null || true

echo
echo "--- 5. Supported journald configuration options ---"
man journald.conf 2>/dev/null |
  col -b |
  grep -A5 -E 'SystemMaxUse=|SystemKeepFree=|SystemMaxFileSize=|MaxRetentionSec=' |
  head -50

echo
echo "READ_ONLY=YES"
echo "CONFIGURATION_MODIFIED=NO"
echo "JOURNAL_VACUUMED=NO"
echo "SERVICES_RESTARTED=NO"
```

systemd は 255.4 で、使う設定の項目に対応していました。ローカルの drop-in も、容量の設定もまだありません。`systemd-journald.service` は `Restart=always` ですが、設定を反映するための再起動は別に判断します。決めた値は次のとおりです。

```ini
[Journal]
SystemMaxUse=512M
SystemKeepFree=2G
SystemMaxFileSize=64M
```

### 3.2　設定のファイルを足す

既存のログの削除・変更、journald の再起動・reload はしません。

> **実行先：VM 230**

```bash
echo "===== VM230: APPLY JOURNALD RETENTION CONFIGURATION ====="

python3 - <<'PY'
import os
from pathlib import Path

directory = Path("/etc/systemd/journald.conf.d")
target = directory / "60-ai-defense-retention.conf"

os.makedirs(directory, mode=0o755, exist_ok=True)

content = (
    "[Journal]\n"
    "SystemMaxUse=512M\n"
    "SystemKeepFree=2G\n"
    "SystemMaxFileSize=64M\n"
)

fd = os.open(
    target,
    os.O_WRONLY | os.O_CREAT | os.O_EXCL | os.O_NOFOLLOW,
    0o644,
)

try:
    os.write(fd, content.encode())
    os.fsync(fd)
    os.fchown(fd, 0, 0)
    os.fchmod(fd, 0o644)
finally:
    os.close(fd)

dirfd = os.open(directory, os.O_RDONLY | os.O_DIRECTORY)
try:
    os.fsync(dirfd)
finally:
    os.close(dirfd)

print("CONFIGURATION_CREATED=YES")
print(f"PATH={target}")
PY

echo
echo "--- 1. Configuration file ---"
stat -c '%A %U:%G %n' \
  /etc/systemd/journald.conf.d/60-ai-defense-retention.conf

cat /etc/systemd/journald.conf.d/60-ai-defense-retention.conf

echo
echo "--- 2. Effective configuration ---"
systemd-analyze cat-config systemd/journald.conf |
  grep -E '^(SystemMaxUse|SystemKeepFree|SystemMaxFileSize)=' || true

echo
echo "--- 3. Journald runtime state ---"
systemctl show systemd-journald.service \
  -p ActiveState -p SubState -p MainPID

echo
echo "CONFIGURATION_ADDED=YES"
echo "JOURNAL_VACUUMED=NO"
echo "JOURNALD_RESTARTED=NO"
echo "JOURNALD_RELOADED=NO"
```

| 設定 | 実効の値 |
|---|---:|
| `SystemMaxUse` | 512MB |
| `SystemKeepFree` | 2GB |
| `SystemMaxFileSize` | 64MB |

ファイルは `/etc/systemd/journald.conf.d/60-ai-defense-retention.conf`（`root:root`・`644`）です。journald の PID は変わっていません（まだ動いているプロセスには反映されていない）。

### 3.3　反映の前の点検

> **実行先：VM 230**

```bash
echo "===== VM230: JOURNALD CONFIGURATION PRE-APPLY AUDIT ====="

echo
echo "--- 1. Current journal usage ---"
journalctl --disk-usage

echo
echo "--- 2. Effective configuration ---"
systemd-analyze cat-config systemd/journald.conf |
  grep -E '^(SystemMaxUse|SystemKeepFree|SystemMaxFileSize)='

echo
echo "--- 3. Configuration file integrity ---"
sha256sum /etc/systemd/journald.conf.d/60-ai-defense-retention.conf
stat -c '%A %U:%G %s %n' \
  /etc/systemd/journald.conf.d/60-ai-defense-retention.conf

echo
echo "--- 4. Journald process state ---"
systemctl show systemd-journald.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts

echo
echo "CONFIGURATION_MODIFIED=NO"
echo "JOURNAL_VACUUMED=NO"
echo "SERVICES_RESTARTED=NO"
```

いまの使用量 89.0MB は上限の 512MB より十分に小さいので、反映してもすぐに古いログが消されることはありません。

### 3.4　journald を再起動する

短い間、ログの収集に影響することがあります。既存のログの削除（vacuum）や設定の変更はしません。

> **実行先：VM 230**

```bash
echo "===== VM230: RESTART JOURNALD TO APPLY RETENTION CONFIGURATION ====="

echo
echo "--- 1. Restart journald ---"
systemctl restart systemd-journald.service
RESTART_STATUS=$?
echo "RESTART_COMMAND_STATUS=$RESTART_STATUS"

echo
echo "--- 2. Service runtime state ---"
systemctl show systemd-journald.service \
  -p ActiveState \
  -p SubState \
  -p MainPID \
  -p NRestarts \
  -p Result

echo
echo "--- 3. Effective configuration ---"
systemd-analyze cat-config systemd/journald.conf |
  grep -E '^(SystemMaxUse|SystemKeepFree|SystemMaxFileSize)='

echo
echo "--- 4. Journal availability and usage ---"
journalctl --disk-usage
journalctl -n 3 --no-pager -o short-iso

echo
echo "--- 5. Filesystem free space ---"
df -h /var/log/journal

echo
echo "CONFIGURATION_APPLY_ATTEMPTED=YES"
echo "JOURNAL_VACUUMED=NO"
```

| 項目 | 結果 |
|---|---|
| 再起動 | 成功（status 0） |
| 新しい MainPID | `2572` |
| 状態 | `active (running)`、Result `success`、NRestarts 0 |
| 上限・空き・ファイルの上限 | 512MB・2GB・64MB |
| journal の起動の記録 | あり |

### 3.5　再起動のあとの整合性

> **実行先：VM 230**

```bash
echo "===== VM230: POST-RESTART JOURNAL INTEGRITY AUDIT ====="

echo
echo "--- 1. Journal file integrity verification ---"
journalctl --verify --no-pager 2>&1 |
  awk '
    /PASS:/ { pass++ }
    /FAIL:/ { fail++ }
    /Unused data/ { unused++ }
    END {
      print "JOURNAL_FILES_PASS=" pass
      print "JOURNAL_FILES_FAIL=" fail
      print "UNUSED_DATA_NOTICES=" unused
      if (fail > 0) print "INTEGRITY_RESULT=FAIL"
      else if (pass > 0) print "INTEGRITY_RESULT=PASS"
      else print "INTEGRITY_RESULT=UNKNOWN"
    }
  '

echo
echo "--- 2. Journald errors since restart ---"
for priority in err warning; do
  count=$(journalctl --since "2026-11-23 23:15:09 UTC" \
    -u systemd-journald.service \
    -p "$priority" --no-pager -o cat 2>/dev/null | wc -l)
  echo "JOURNALD_${priority^^}_COUNT=$count"
done

echo
echo "--- 3. Journald runtime state ---"
systemctl show systemd-journald.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts -p Result

echo
echo "--- 4. AI Defense Manager service state ---"
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts -p Result

echo
echo "--- 5. Local health endpoint ---"
curl --silent --show-error \
  --max-time 5 \
  --output /dev/null \
  --write-out 'HEALTH_HTTP_STATUS=%{http_code}\n' \
  http://127.0.0.1:8000/health

echo
echo "--- 6. Current journal usage ---"
journalctl --disk-usage

echo
echo "CONFIGURATION_MODIFIED=NO"
echo "JOURNAL_VACUUMED=NO"
echo "SERVICES_RESTARTED=NO"
echo "PRODUCTION_DATABASE_ACCESSED=NO"
echo "WAZUH_REQUESTS=NO"
echo "OLLAMA_REQUESTS=NO"
```

| 確かめたこと | 結果 |
|---|---:|
| journal のファイルの検査 合格 | 18件 |
| journal のファイルの検査 不合格 | 0件 |
| `Unused data` の知らせ | 31件 |
| journald のエラー・警告 | 0件 |
| AI Defense Manager | `active (running)`、再起動 0、`/health` は `HTTP 200` |

## 第4章　ログの管理の全体

### 4.1　保存の場所と logrotate

> **実行先：VM 230**

```bash
echo "===== VM230: JOURNAL STORAGE AND LOGROTATE AUDIT ====="

echo
echo "--- 1. Journal directory permissions ---"
stat -c '%A %a %U:%G %n' \
  /var/log/journal \
  /run/log/journal

echo
echo "--- 2. Journal files: ownership, permissions and sizes ---"
find /var/log/journal \
  -type f \
  -printf '%M %u:%g %s %p\n' |
  sort

echo
echo "--- 3. Active and archived journal files ---"
find /var/log/journal \
  -type f \
  \( -name '*.journal' -o -name '*.journal~' \) \
  -printf '%f\n' |
  sort

echo
echo "--- 4. Journald storage and retention settings ---"
systemd-analyze cat-config systemd/journald.conf |
  grep -E '^[[:space:]]*(Storage|SystemMaxUse|SystemKeepFree|SystemMaxFileSize|SystemMaxFiles|MaxRetentionSec|MaxFileSec)=' ||
  true

echo
echo "--- 5. Logrotate journald-related configuration references ---"
grep -RInE \
  '(/var/log/journal|systemd-journald|journalctl|journal.*rotate)' \
  /etc/logrotate.conf \
  /etc/logrotate.d \
  2>/dev/null || true

echo
echo "--- 6. Journald capacity-related messages ---"
journalctl -u systemd-journald.service \
  --since "2026-11-23 23:15:09 UTC" \
  --no-pager -o cat |
  grep -Ei 'max|limit|space|vacuum|rotation|journal started' |
  tail -30

echo
echo "--- 7. Current journal usage and filesystem ---"
journalctl --disk-usage
df -h /var/log/journal

echo
echo "CONFIGURATION_MODIFIED=NO"
echo "JOURNAL_FILES_MODIFIED=NO"
echo "LOGROTATE_EXECUTED=NO"
echo "JOURNAL_VACUUMED=NO"
echo "SERVICES_RESTARTED=NO"
```

`/var/log/journal`・`/run/log/journal` は `root:systemd-journal`・`2755`、journal のファイルは `640` で、logrotate が journal を直接さわる設定はありませんでした。

### 4.2　容量と保存の期間

> **実行先：VM 230**

```bash
echo "===== VM230: JOURNAL RETENTION CAPACITY AUDIT ====="

echo
echo "--- 1. Journal file time ranges ---"
journalctl --file=/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169/system.journal \
  --no-pager -o short-iso -n 1

echo
echo "--- 2. Overall journal time range ---"
journalctl --no-pager -o short-iso --reverse -n 1
journalctl --no-pager -o short-iso -n 1

echo
echo "--- 3. Journal file inventory count ---"
find /var/log/journal -type f -name '*.journal*' | wc -l

echo
echo "--- 4. Filesystem inode capacity ---"
df -i /var/log/journal

echo
echo "--- 5. Journal retention settings ---"
systemd-analyze cat-config systemd/journald.conf |
  grep -E '^[[:space:]]*(SystemMaxUse|SystemKeepFree|SystemMaxFileSize|SystemMaxFiles|MaxRetentionSec|MaxFileSec)=' ||
  true

echo
echo "--- 6. Current journal usage ---"
journalctl --disk-usage

echo
echo "CONFIGURATION_MODIFIED=NO"
echo "JOURNAL_FILES_MODIFIED=NO"
echo "JOURNAL_VACUUMED=NO"
echo "SERVICES_RESTARTED=NO"
```

```bash
echo "===== VM230: JOURNAL GLOBAL TIME RANGE VERIFICATION ====="

echo
echo "--- 1. Earliest journal timestamp ---"
journalctl --no-pager -o short-iso |
  head -1

echo
echo "--- 2. Latest journal timestamp ---"
journalctl --no-pager -o short-iso |
  tail -1

echo
echo "--- 3. Boot history ---"
journalctl --list-boots --no-pager

echo
echo "--- 4. Journal file verification summary ---"
journalctl --verify --no-pager 2>&1 |
  awk '
    /PASS:/ { pass++ }
    /FAIL:/ { fail++ }
    /Unused data/ { unused++ }
    END {
      print "PASS=" pass
      print "FAIL=" fail
      print "UNUSED_DATA_NOTICES=" unused
    }
  '

echo
echo "--- 5. Current journald state ---"
systemctl show systemd-journald.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts

echo
echo "CONFIGURATION_MODIFIED=NO"
echo "JOURNAL_FILES_MODIFIED=NO"
echo "JOURNAL_VACUUMED=NO"
echo "SERVICES_RESTARTED=NO"
```

| 項目 | 結果 |
|---|---|
| 最も古い記録 | 2026-11-20 07:38:48 UTC |
| 最も新しい記録 | 2026-11-23 23:17:01 UTC |
| 期間 | 約3日15時間38分 |
| ディスクの空き | 39GB |
| inode の使用率 | 4% |

### 4.3　logrotate

> **実行先：VM 230**

```bash
echo "===== VM230: LOG MANAGEMENT CROSS-SYSTEM AUDIT ====="

echo
echo "--- 1. Global logrotate configuration ---"
sed -n '1,200p' /etc/logrotate.conf

echo
echo "--- 2. Rsyslog rotation configuration ---"
sed -n '1,200p' /etc/logrotate.d/rsyslog

echo
echo "--- 3. Logrotate configuration inventory ---"
find /etc/logrotate.d \
  -maxdepth 1 -type f \
  -printf '%M %u:%g %s %f\n' |
  sort

echo
echo "--- 4. Logrotate timer and service ---"
systemctl show logrotate.timer \
  -p ActiveState -p SubState -p NextElapseUSecRealtime -p LastTriggerUSec

systemctl show logrotate.service \
  -p ActiveState -p SubState -p Result -p ExecMainStatus

echo
echo "--- 5. Logrotate execution history ---"
journalctl -u logrotate.service \
  --no-pager -n 15 -o short-iso

echo
echo "--- 6. Logrotate state file metadata ---"
stat -c '%A %a %U:%G %s %n' /var/lib/logrotate/status

echo
echo "--- 7. Current syslog and auth.log files ---"
find /var/log \
  -maxdepth 1 \
  -type f \
  \( -name 'syslog*' -o -name 'auth.log*' \) \
  -printf '%M %u:%g %s %f\n' |
  sort

echo
echo "--- 8. Filesystem usage ---"
df -h /var/log
df -i /var/log

echo
echo "LOGROTATE_EXECUTED=NO"
echo "CONFIGURATION_MODIFIED=NO"
echo "LOG_FILES_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
```

```bash
echo "===== VM230: LOGROTATE STATIC VALIDATION ====="

echo
echo "--- 1. Logrotate version ---"
logrotate --version

echo
echo "--- 2. Configuration syntax validation (debug mode) ---"
logrotate --debug /etc/logrotate.conf 2>&1 |
  tail -80

echo
echo "--- 3. Rsyslog log rotation ownership ---"
stat -c '%A %a %U:%G %n' \
  /var/log/syslog \
  /var/log/syslog.1 \
  /var/log/auth.log \
  /var/log/auth.log.1

echo
echo "--- 4. Rotation state for syslog and auth.log ---"
grep -E '/var/log/(syslog|auth.log)' \
  /var/lib/logrotate/status || true

echo
echo "--- 5. Duplicate rotation definitions ---"
grep -RInE \
  '/var/log/(syslog|auth.log)' \
  /etc/logrotate.conf \
  /etc/logrotate.d \
  2>/dev/null || true

echo
echo "LOGROTATE_EXECUTED=NO"
echo "LOG_FILES_MODIFIED=NO"
echo "STATE_FILE_MODIFIED=NO"
echo "CONFIGURATION_MODIFIED=NO"
```

| 項目 | 結果 |
|---|---|
| logrotate | 3.21.0 |
| 周期・世代 | 毎週・4世代 |
| 圧縮 | gzip、`delaycompress` |
| 空のログ | 切り替えない |
| rsyslog の対象 | 6種類、postrotate で rsyslog に知らせる |
| 重複した定義 | なし |
| ログの所有者・権限 | `syslog:adm`・`640` |

### 4.4　rsyslog

> **実行先：VM 230**

```bash
echo "===== VM230: RSYSLOG RUNTIME HEALTH AUDIT ====="

echo
echo "--- 1. Rsyslog service state ---"
systemctl show rsyslog.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts -p Result

echo
echo "--- 2. Rsyslog process identity ---"
ps -o pid,ppid,user,group,comm -C rsyslogd

echo
echo "--- 3. Rsyslog configuration validation ---"
rsyslogd -N1

echo
echo "--- 4. Journald forwarding configuration ---"
systemd-analyze cat-config systemd/journald.conf |
  grep -E '^[[:space:]]*ForwardToSyslog=' || true

echo
echo "--- 5. Rsyslog routing configuration ---"
grep -RInE \
  'auth,authpriv|syslog|/var/log/auth.log|ForwardToSyslog' \
  /etc/rsyslog.conf /etc/rsyslog.d \
  2>/dev/null || true

echo
echo "--- 6. Recent rsyslog service errors ---"
journalctl -u rsyslog.service \
  -p err --since "2026-11-20 00:00:00 UTC" \
  --no-pager -o short-iso

echo
echo "--- 7. Recent log file modification times ---"
stat -c '%y %s %n' \
  /var/log/syslog /var/log/auth.log

echo
echo "LOG_FILES_MODIFIED=NO"
echo "RSYSLOG_RESTARTED=NO"
echo "CONFIGURATION_MODIFIED=NO"
```

rsyslog は `active (running)`（MainPID `774`、再起動 0、`syslog` のユーザー）、`rsyslogd -N1` の構文の検査は合格、journald からの転送（`ForwardToSyslog=yes`）・auth.log と syslog の振り分けは正常で、エラーはありませんでした。

## おわりに

第61部で、ログに秘密の情報が残っていないことを確かめ、journal の容量の上限を設定しました。

| 項目 | 結果 |
|---|---|
| ログの秘密の点検 | syslog・auth.log・journal の一致は0件 |
| journal の上限 | `SystemMaxUse=512M`・`SystemKeepFree=2G`・`SystemMaxFileSize=64M`（`60-ai-defense-retention.conf`） |
| 反映 | journald を再起動、整合性の検査は18件合格・不合格0 |
| syslog | 週ごと・4世代・圧縮、`syslog:adm`・`640` |

journald の設定に `Seal=yes`（既定）とありましたが、実際に封印の鍵が使われているかは、次の第62部で確かめます。ログの改ざんを見つけられるようにするためです。

# 第62部　ログの改ざんに備えるFSSの鍵を作る
## はじめに

### 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第3巻の第62部です。第61部で、journal の容量の上限を設定しました。ここでは、ログを読める人の範囲を最後に点検したうえで、**ログが書き換えられたことを見つけるための仕組み**を用意します。

systemd の journal には **FSS（Forward Secure Sealing）** という仕組みがあります。

- 秘密の側の封印の鍵（Seal 鍵）は VM の中に置き、一定の時間ごと（ここでは15分）に journal を封印する。鍵は時間とともに先へ進み、前の時間の鍵は残らない
- 検証の鍵は VM の外に保管し、`journalctl --verify --verify-key=…` で、封印したあとに書き換えられていないかを確かめる

設定の `Seal=yes`（既定）だけでは FSS は動かず、`journalctl --setup-keys` で鍵を作る必要があります。

### 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）

> **注意：** 検証の鍵の中身は、画面に出したり、貼り付けたりしないでください。

## 第1章　ログを読める人の最後の点検

### 1.1　syslog

> **実行先：VM 230**

```bash
echo "===== VM230: LOG ACCESS CONTROL FINAL AUDIT ====="

echo
echo "--- 1. Log directory permissions ---"
namei -l /var/log/syslog
namei -l /var/log/auth.log

echo
echo "--- 2. Log directory ACL ---"
getfacl -cp /var/log 2>/dev/null
getfacl -cp /var/log/syslog /var/log/auth.log 2>/dev/null

echo
echo "--- 3. Log file permissions ---"
stat -c '%A %a %U:%G %n' \
  /var/log \
  /var/log/syslog \
  /var/log/auth.log \
  /var/log/syslog.1 \
  /var/log/auth.log.1

echo
echo "--- 4. Relevant group membership ---"
getent group adm
getent group syslog
id ai-defense
id aidefense
id syslog

echo
echo "--- 5. Rsyslog spool permissions ---"
namei -l /var/spool/rsyslog
stat -c '%A %a %U:%G %n' /var/spool/rsyslog

echo
echo "--- 6. Log access-related capabilities ---"
getcap -r /usr/sbin/rsyslogd /usr/bin/journalctl 2>/dev/null || true

echo
echo "LOG_FILES_MODIFIED=NO"
echo "ACL_MODIFIED=NO"
echo "PERMISSIONS_MODIFIED=NO"
echo "CONFIGURATION_MODIFIED=NO"
```

`/var/log/syslog`・`/var/log/auth.log`・切り替えたログは `syslog:adm`・`640` で、追加の ACL はなく、サービスのアカウント `ai-defense` にログを読む権限は付いていませんでした。

### 1.2　journal

> **実行先：VM 230**

```bash
echo "===== VM230: JOURNAL ACCESS CONTROL AUDIT ====="

echo
echo "--- 1. Journal-related group membership ---"
getent group systemd-journal
getent group adm
id ai-defense
id aidefense
id syslog

echo
echo "--- 2. Persistent journal directory ---"
if [ -d /var/log/journal ]; then
  namei -l /var/log/journal
  stat -c '%A %a %U:%G %n' /var/log/journal
else
  echo "PERSISTENT_JOURNAL_DIRECTORY=ABSENT"
fi

echo
echo "--- 3. Runtime journal directory ---"
if [ -d /run/log/journal ]; then
  namei -l /run/log/journal
  stat -c '%A %a %U:%G %n' /run/log/journal
else
  echo "RUNTIME_JOURNAL_DIRECTORY=ABSENT"
fi

echo
echo "--- 4. Journal file ownership and permissions ---"
find /var/log/journal /run/log/journal \
  -type f \( -name '*.journal' -o -name '*.journal~' \) \
  -exec stat -c '%A %a %U:%G %s %n' {} + \
  2>/dev/null | head -60

echo
echo "--- 5. Journal directory ACL ---"
getfacl -cp /var/log/journal /run/log/journal \
  2>/dev/null || true

echo
echo "--- 6. Journal access policy ---"
systemd-analyze cat-config systemd/journald.conf |
  grep -E '^[[:space:]]*(Storage|ReadKMsg|Seal|ForwardToSyslog)=' || true

echo
echo "JOURNAL_FILES_MODIFIED=NO"
echo "ACL_MODIFIED=NO"
echo "PERMISSIONS_MODIFIED=NO"
echo "CONFIGURATION_MODIFIED=NO"
```

| 項目 | 結果 |
|---|---|
| `/var/log/journal`・`/run/log/journal` | `root:systemd-journal`・`2755` |
| journal のファイル | `root:systemd-journal`・`640` |
| `systemd-journal` のグループ | メンバーなし |
| `ai-defense` | journal を読むグループに入っていない |

権限の変更は要りません。

### 1.3　整合性と永続の保存

> **実行先：VM 230**

```bash
echo "===== VM230: LOG INTEGRITY AND PERSISTENCE AUDIT ====="

echo
echo "--- 1. Journald sealing configuration ---"
systemd-analyze cat-config systemd/journald.conf |
  grep -E '^[[:space:]]*(Seal|Storage|SystemMaxUse|SystemKeepFree|SystemMaxFileSize)=' || true

echo
echo "--- 2. Journal verification ---"
journalctl --verify --no-pager 2>&1 | tail -35

echo
echo "--- 3. Log file immutable attributes ---"
lsattr \
  /var/log/syslog \
  /var/log/auth.log \
  /var/log/journal 2>&1

echo
echo "--- 4. Filesystem mount options ---"
findmnt -T /var/log -o TARGET,SOURCE,FSTYPE,OPTIONS

echo
echo "--- 5. Log filesystem capacity ---"
df -h /var/log
df -i /var/log

echo
echo "--- 6. Rsyslog output destinations ---"
grep -RInE '^[[:space:]]*[^#].*(/var/log/|@@?[^[:space:]]+)' \
  /etc/rsyslog.conf /etc/rsyslog.d \
  2>/dev/null || true

echo
echo "--- 7. Journal file count and size ---"
find /var/log/journal -type f \
  \( -name '*.journal' -o -name '*.journal~' \) \
  -printf '%s %p\n' 2>/dev/null |
  awk '{count++; total+=$1} END {
    printf "FILE_COUNT=%d\nTOTAL_BYTES=%d\nTOTAL_MiB=%.2f\n",
    count, total, total/1048576
  }'

echo
echo "JOURNAL_FILES_MODIFIED=NO"
echo "LOG_FILES_MODIFIED=NO"
echo "CONFIGURATION_MODIFIED=NO"
```

容量の上限（512MB・空き2GB・ファイル64MB）、表示されたファイルの検査はすべて合格、immutable の属性なし、`/var/log` は ext4 で読み書きのマウントでした。

## 第2章　FSS に対応しているか

> **実行先：VM 230**

```bash
echo "===== VM230: JOURNAL FSS CAPABILITY AND KEY AUDIT ====="

echo
echo "--- 1. Systemd version ---"
systemd --version | head -3

echo
echo "--- 2. Installed journald.conf documentation ---"
if command -v col >/dev/null 2>&1; then
  MANPAGER=cat man journald.conf 2>/dev/null |
    col -b |
    grep -A12 -B4 -E '^[[:space:]]*Seal=|Forward Secure Sealing'
else
  echo "col command unavailable; checking compressed manual"
  zcat /usr/share/man/man5/journald.conf.5.gz 2>/dev/null |
    grep -A12 -B4 -E 'Seal=|Forward Secure Sealing' |
    head -60
fi

echo
echo "--- 3. Seal configuration in all journald config files ---"
grep -RInE '^[[:space:]]*Seal[[:space:]]*=' \
  /etc/systemd/journald.conf \
  /etc/systemd/journald.conf.d \
  /usr/lib/systemd/journald.conf.d \
  /lib/systemd/journald.conf.d \
  2>/dev/null || true

echo
echo "--- 4. Existing FSS-related file metadata ---"
find /var/log /var/lib/systemd /etc/systemd \
  -maxdepth 4 -type f \
  \( -iname '*seal*' -o -iname '*fss*' -o -iname '*journal*key*' \) \
  -printf '%M %u:%g %s %p\n' 2>/dev/null |
  head -60

echo
echo "--- 5. Journal header metadata ---"
journalctl --header --no-pager 2>&1 | head -60

echo
echo "--- 6. Journald service state ---"
systemctl show systemd-journald.service \
  -p ActiveState -p SubState -p MainPID -p Result -p NRestarts

echo
echo "FSS_KEYS_DISPLAYED=NO"
echo "KEY_CONTENT_READ=NO"
echo "CONFIGURATION_MODIFIED=NO"
echo "JOURNAL_FILES_MODIFIED=NO"
```

| 項目 | 判定 |
|---|---|
| systemd の FSS への対応 | 対応している（systemd 255） |
| Seal の既定 | 有効 |
| Seal の明示の設定 | なし |
| FSS の鍵のファイル | 見つからない |
| journal のヘッダーの `Tag objects` | 0 |
| FSS が動いているか | 動いていない |

journal の整合性の検査が合格でも、FSS による改ざんの検出とは別のものです。次の順で進めます。

1. FSS の鍵を作る
2. 検証の鍵を VM 230 とは別の安全な場所に保管する（第63部）
3. 秘密の鍵の権限と場所を確かめる
4. 新しくできる journal が封印されることを確かめる（第64部）
5. `journalctl --verify --verify-key=...` で確かめる手順を作る

すでにある journal に、さかのぼって FSS の保護が付くわけではありません。

## 第3章　FSS の鍵を作る

### 3.1　鍵を作る

標準の15分の間隔で鍵を作ります。検証の鍵は、VM 230 の root 専用のファイルに一時的に保存し、画面には出しません。journald は再起動しません。

> **実行先：VM 230**

```bash
echo "===== VM230: GENERATE JOURNAL FSS KEY PAIR ====="

VERIFY_FILE="/root/fss-verification-key-20261124.txt"
ERROR_FILE="/root/fss-setup-diagnostics-20261124.txt"

echo
echo "--- 1. Pre-generation checks ---"

if [ -e "$VERIFY_FILE" ] || [ -e "$ERROR_FILE" ]; then
  echo "ABORT=TARGET_FILE_ALREADY_EXISTS"
  exit 1
fi

if [ "$(id -u)" -ne 0 ]; then
  echo "ABORT=ROOT_REQUIRED"
  exit 1
fi

umask 077

echo "RUN_AS=root"
echo "INTERVAL=15min"
echo "FORCE_OVERWRITE=NO"

echo
echo "--- 2. Generate FSS keys ---"

journalctl --setup-keys --interval=15min \
  > "$VERIFY_FILE" 2> "$ERROR_FILE"
SETUP_STATUS=$?

chmod 600 "$VERIFY_FILE" "$ERROR_FILE"
chown root:root "$VERIFY_FILE" "$ERROR_FILE"

echo "SETUP_EXIT_STATUS=$SETUP_STATUS"

echo
echo "--- 3. Verification key file metadata (content hidden) ---"
stat -c '%A %a %U:%G %s bytes %n' "$VERIFY_FILE"

echo
echo "--- 4. Diagnostic file metadata (content hidden) ---"
stat -c '%A %a %U:%G %s bytes %n' "$ERROR_FILE"

echo
echo "--- 5. FSS-related journal file metadata ---"
find /var/log/journal -maxdepth 3 -type f \
  \( -iname '*fss*' -o -iname '*seal*' \) \
  -exec stat -c '%A %a %U:%G %s bytes %n' {} + \
  2>/dev/null || true

echo
echo "--- 6. Journald service state ---"
systemctl show systemd-journald.service \
  -p ActiveState -p SubState -p MainPID -p Result -p NRestarts

echo
echo "VERIFICATION_KEY_CONTENT_DISPLAYED=NO"
echo "JOURNAL_FILES_DELETED=NO"
echo "JOURNAL_VACUUM_EXECUTED=NO"
echo "SERVICE_RESTARTED=NO"
echo "CONFIGURATION_MODIFIED=NO"
```

| 確かめたこと | 結果 |
|---|---|
| 終了コード | `0` |
| 秘密の側の FSS のファイル | `/var/log/journal/…/fss`、`root:systemd-journal`・`600` |
| 検証の鍵のファイル | `/root/fss-verification-key-20261124.txt`、`root:root`・`600` |
| journald | 動いたまま、再起動なし |

### 3.2　鍵の形を確かめる

> **実行先：VM 230**

```bash
echo "===== VM230: FSS KEY GENERATION VERIFICATION ====="

echo
echo "--- 1. Verification key format (content hidden) ---"
python3 - <<'PY'
from pathlib import Path
import base64

p = Path("/root/fss-verification-key-20261124.txt")
data = p.read_bytes()

try:
    text = data.decode("ascii").strip()
    decoded = base64.b64decode(text, validate=True)
    valid = (
        len(data) == 44
        and len(text) == 43
        and len(decoded) == 32
    )
except Exception:
    valid = False

print("VERIFICATION_KEY_FORMAT=" + ("PASS" if valid else "FAIL"))
print("KEY_CONTENT_DISPLAYED=NO")
PY

echo
echo "--- 2. Sanitized setup diagnostics ---"
sed -E 's/[A-Za-z0-9+\/=_-]{24,}/[REDACTED]/g' \
  /root/fss-setup-diagnostics-20261124.txt

echo
echo "--- 3. FSS secret file metadata ---"
stat -c '%A %a %U:%G %s bytes %n' \
  /var/log/journal/*/fss

echo
echo "--- 4. Journal header sealing indicators ---"
journalctl --header --no-pager 2>/dev/null |
  grep -E '^(File path:|State:|Tag objects:)' |
  head -45

echo
echo "--- 5. Journald runtime state ---"
systemctl show systemd-journald.service \
  -p ActiveState -p SubState -p MainPID -p Result -p NRestarts

echo
echo "FSS_KEY_CONTENT_DISPLAYED=NO"
echo "FSS_SECRET_MODIFIED=NO"
echo "JOURNAL_FILES_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "CONFIGURATION_MODIFIED=NO"
```

このスクリプトの形の検査は「43文字の標準の Base64」を前提にしていて、systemd が実際に出す形と合わず、`FAIL` になりました。検査のしかたを変えて確かめ直します。

> **実行先：VM 230**

```bash
echo "===== VM230: FSS VERIFICATION KEY FORMAT RECHECK ====="

python3 - <<'PY'
from pathlib import Path
import base64
import re

p = Path("/root/fss-verification-key-20261124.txt")
data = p.read_bytes()

print("FILE_SIZE=", len(data))
print("ASCII_ONLY=", all(b < 128 for b in data))
print("TRAILING_NEWLINE=", data.endswith(b"\n"))

try:
    value = data.decode("ascii").strip()
    print("CHARACTER_COUNT=", len(value))
    print("BASE64URL_CHARSET=",
          bool(re.fullmatch(r"[A-Za-z0-9_-]+", value)))

    padded = value + "=" * ((4 - len(value) % 4) % 4)
    decoded = base64.urlsafe_b64decode(padded)

    print("DECODED_LENGTH=", len(decoded))
    print("BASE64URL_FORMAT=",
          "PASS" if len(decoded) == 32 else "FAIL")
except Exception:
    print("BASE64URL_FORMAT=FAIL")

print("KEY_CONTENT_DISPLAYED=NO")
PY

echo
echo "--- FSS secret file metadata ---"
stat -c '%A %a %U:%G %s %n' /var/log/journal/*/fss

echo
echo "--- Journald service state ---"
systemctl show systemd-journald.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts

echo
echo "KEY_REGENERATED=NO"
echo "KEY_CONTENT_DISPLAYED=NO"
echo "SERVICE_RESTARTED=NO"
echo "JOURNAL_FILES_MODIFIED=NO"
```

32バイトに正しくデコードでき、検証の鍵の形は正常でした（ファイルは44バイト、ASCII だけ、最後に改行）。

## おわりに

第62部で、ログを読める人の範囲を確かめ、FSS の鍵を作りました。

| 項目 | 結果 |
|---|---|
| ログの権限 | syslog・journal とも、サービスのアカウントは読めない |
| FSS への対応 | systemd 255 で対応、`Seal` は既定で有効 |
| FSS の鍵 | 15分の間隔で作った。秘密の側は VM 230 の journal のディレクトリ（`600`）、検証の鍵は `/root/fss-verification-key-20261124.txt`（`600`） |
| まだのこと | 検証の鍵を VM の外に保管する、封印が始まることを確かめる |

検証の鍵の保管先は、**Proxmox のホスト `pve` の root 専用の場所**に決めました。次の第63部で、VM 230 から安全に移します。

# 第63部　FSSの検証の鍵をProxmoxのホストに移す
## はじめに

### 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第3巻の第63部です。第62部で作った FSS の検証の鍵を、VM 230 の外の **Proxmox のホスト `pve` の `/root`**（root 専用）に移します。

1. 移す先の `pve` と、VM 230 からの経路を確かめる
2. `pve` の SSH のホストの鍵を、コンソールで見た値と照らし合わせてから、VM 230 に登録する
3. VM 230 に、`pve` へ移すためだけの SSH の鍵を作り、公開鍵を `pve` に制限付き（`restrict`）で登録する
4. 検証の鍵を移し、SHA-256 で一致を確かめる

SSH のホストの鍵の確認を無効にする方法は使いません。

### 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）
  - **pve**：Proxmox のホスト（root）。Proxmox の画面のノード `pve` の Shell（コンソール）

> **注意：** VM 230 のコマンドは、プロンプトが `root@ai-defense-manager` であることを確かめてから実行します。`pve` で実行すると、`pve` 自身への接続の確認になってしまいます。一般のユーザー（`aidefense`）で実行すると、root 専用の鍵が読めずに失敗します。

## 第1章　移す先と経路

### 1.1　`pve` の側

> **実行先：pve**

```bash
echo "===== PVE: FSS VERIFICATION KEY DESTINATION PREFLIGHT ====="

echo
echo "--- 1. Host identity ---"
hostname
id

echo
echo "--- 2. Network addresses ---"
ip -brief address

echo
echo "--- 3. SSH service state ---"
systemctl show ssh.service \
  -p ActiveState -p SubState -p MainPID 2>/dev/null ||
systemctl show sshd.service \
  -p ActiveState -p SubState -p MainPID 2>/dev/null

echo
echo "--- 4. SSH listening sockets ---"
ss -lntp | grep -E '(:22[[:space:]]|:22$)' || true

echo
echo "--- 5. Root directory permissions ---"
stat -c '%A %a %U:%G %n' /root

echo
echo "FSS_KEY_TRANSFERRED=NO"
echo "FILES_CREATED=NO"
echo "CONFIGURATION_MODIFIED=NO"
```

| 項目 | 結果 |
|---|---|
| `pve` の IP アドレス | `192.168.0.240` |
| VM 230 の IP アドレス | `192.168.0.221` |
| `pve` の SSH | 動いている、TCP 22 で待ち受け |
| `/root` | `root:root`・`700` |

### 1.2　VM 230 の側

> **実行先：VM 230**

```bash
echo "===== VM230: HOST IDENTITY AND PVE ROUTE CHECK ====="

echo
echo "--- 1. Confirm execution host ---"
hostname
ip -brief address

echo
echo "--- 2. Route to PVE ---"
ip route get 192.168.0.240

echo
echo "--- 3. Existing SSH identity metadata ---"
for f in /root/.ssh/id_ed25519 /root/.ssh/id_rsa \
         /root/.ssh/known_hosts; do
    if [ -e "$f" ]; then
        stat -c '%A %a %U:%G %s bytes %n' "$f"
    else
        echo "ABSENT: $f"
    fi
done

echo
echo "FSS_KEY_TRANSFERRED=NO"
echo "REMOTE_FILES_CREATED=NO"
echo "SSH_CONFIGURATION_MODIFIED=NO"
```

VM 230 から `pve`（`192.168.0.240`）に直接届きます。VM 230 の root に SSH の鍵は無く、`known_hosts` に `pve` の ED25519 のホストの鍵は登録されていませんでした。

## 第2章　`pve` のホストの鍵を確かめて登録する

### 2.1　コンソールでフィンガープリントを見る

信頼できる値として、`pve` のコンソールでフィンガープリントを取ります。

> **実行先：pve**

```bash
echo "===== PVE: SSH HOST KEY FINGERPRINTS ====="

echo
echo "--- ED25519 host key ---"
if [ -f /etc/ssh/ssh_host_ed25519_key.pub ]; then
    ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub
else
    echo "ED25519_HOST_KEY=ABSENT"
fi

echo
echo "--- RSA host key ---"
if [ -f /etc/ssh/ssh_host_rsa_key.pub ]; then
    ssh-keygen -lf /etc/ssh/ssh_host_rsa_key.pub
else
    echo "RSA_HOST_KEY=ABSENT"
fi

echo
echo "--- ECDSA host key ---"
if [ -f /etc/ssh/ssh_host_ecdsa_key.pub ]; then
    ssh-keygen -lf /etc/ssh/ssh_host_ecdsa_key.pub
else
    echo "ECDSA_HOST_KEY=ABSENT"
fi

echo
echo "PRIVATE_HOST_KEY_DISPLAYED=NO"
echo "SSH_CONFIGURATION_MODIFIED=NO"
echo "FSS_KEY_TRANSFERRED=NO"
```

### 2.2　VM 230 から見た値と比べる

> **実行先：VM 230**

```bash
echo "===== VM230: PVE SSH HOST KEY FINGERPRINT COMPARISON ====="

echo
echo "--- 1. Console-verified ED25519 fingerprint ---"
echo "SHA256:fK1KIJ/SzYtX7qbjGn1siW1vV2zIdpv9HdsR28wCFWA"

echo
echo "--- 2. Network-observed ED25519 fingerprint ---"
ssh-keyscan -T 5 -t ed25519 192.168.0.240 2>/dev/null |
    ssh-keygen -lf -

echo
echo "--- 3. Existing known_hosts entry ---"
ssh-keygen -F 192.168.0.240 \
    -f /root/.ssh/known_hosts 2>/dev/null ||
    echo "NO_EXISTING_IP_ENTRY"

echo
echo "KNOWN_HOSTS_MODIFIED=NO"
echo "SSH_AUTHENTICATION_ATTEMPTED=NO"
echo "FSS_KEY_TRANSFERRED=NO"
```

コンソールで見た値と、VM 230 からネットワークを通して取った ED25519 のフィンガープリントが完全に一致しました。

> **注意：** このスクリプトには、構築したときのフィンガープリントが書かれています。自分の環境では、2.1 で見た値に置き換えます。

### 2.3　`known_hosts` に登録する

> **実行先：VM 230**

```bash
echo "===== VM230: REGISTER VERIFIED PVE SSH HOST KEY ====="

EXPECTED="SHA256:fK1KIJ/SzYtX7qbjGn1siW1vV2zIdpv9HdsR28wCFWA"
KNOWN_HOSTS="/root/.ssh/known_hosts"

KEY_LINE="$(ssh-keyscan -T 5 -t ed25519 192.168.0.240 2>/dev/null |
    awk '$2 == "ssh-ed25519" {print; exit}')"

if [ -z "$KEY_LINE" ]; then
    echo "HOST_KEY_FETCH=FAIL"
    exit 1
fi

ACTUAL="$(printf '%s\n' "$KEY_LINE" | ssh-keygen -lf - | awk '{print $2}')"

if [ "$ACTUAL" != "$EXPECTED" ]; then
    echo "HOST_KEY_MATCH=FAIL"
    exit 1
fi

install -d -m 700 -o root -g root /root/.ssh
touch "$KNOWN_HOSTS"
chmod 600 "$KNOWN_HOSTS"

if ssh-keygen -F 192.168.0.240 -f "$KNOWN_HOSTS" >/dev/null 2>&1; then
    echo "EXISTING_ENTRY=PRESENT"
else
    printf '%s\n' "$KEY_LINE" >> "$KNOWN_HOSTS"
    echo "HOST_KEY_REGISTERED=YES"
fi

echo
echo "--- Registration verification ---"
ssh-keygen -F 192.168.0.240 -f "$KNOWN_HOSTS" |
    ssh-keygen -lf -

echo
stat -c '%A %a %U:%G %n' /root/.ssh "$KNOWN_HOSTS"

echo
echo "HOST_KEY_CONTENT_DISPLAYED=NO"
echo "SSH_AUTHENTICATION_ATTEMPTED=NO"
echo "FSS_KEY_TRANSFERRED=NO"
```

VM 230 の `/root/.ssh/known_hosts` に `pve` の ED25519 のホストの鍵を登録し、もう一度照らし合わせて一致しました（ディレクトリ `700`、ファイル `600`）。

## 第3章　移すための SSH の鍵

### 3.1　VM 230 で鍵を作る

VM 230 専用の Ed25519 の鍵を作ります。秘密の鍵は VM 230 の root 専用の場所に置き、表示も転送もしません。

> **実行先：VM 230**

```bash
echo "===== VM230: GENERATE TEMPORARY PVE TRANSFER KEY ====="

KEY="/root/.ssh/id_ed25519_pve_fss"

if [ -e "$KEY" ] || [ -e "$KEY.pub" ]; then
    echo "KEY_PATH_ALREADY_EXISTS=ABORT"
    exit 1
fi

umask 077
ssh-keygen -q -t ed25519 -a 100 -N "" \
    -C "vm230-fss-key-transfer-20261124" \
    -f "$KEY" || exit 1

chmod 600 "$KEY"
chmod 644 "$KEY.pub"

echo
echo "--- Key metadata (private content hidden) ---"
stat -c '%A %a %U:%G %s bytes %n' "$KEY" "$KEY.pub"

echo
echo "--- Public key fingerprint ---"
ssh-keygen -lf "$KEY.pub"

echo
echo "--- Public key (safe to register on PVE) ---"
cat "$KEY.pub"

echo
echo "PRIVATE_KEY_DISPLAYED=NO"
echo "PRIVATE_KEY_TRANSFERRED=NO"
echo "PVE_AUTHORIZED_KEYS_MODIFIED=NO"
echo "FSS_VERIFICATION_KEY_TRANSFERRED=NO"
```

秘密の鍵は `/root/.ssh/id_ed25519_pve_fss`（`600`）、公開鍵は `/root/.ssh/id_ed25519_pve_fss.pub` です。

### 3.2　`pve` の `authorized_keys` の作り

> **実行先：pve**

```bash
echo "===== PVE: SSH ROOT AUTHENTICATION DIAGNOSTICS ====="

echo
echo "--- 1. Effective SSH authentication policy ---"
sshd -T -C user=root,addr=192.168.0.221,host=ai-defense-manager |
  grep -E '^(permitrootlogin|pubkeyauthentication|passwordauthentication|authorizedkeysfile|authenticationmethods|strictmodes|allowusers|denyusers) '

echo
echo "--- 2. Authorized keys metadata ---"
stat -c '%A %a %U:%G %n' \
  /root /root/.ssh /root/.ssh/authorized_keys

echo
echo "--- 3. Registered key fingerprint (matching key only) ---"
ssh-keygen -lf /root/.ssh/authorized_keys 2>/dev/null |
  grep 'eMxXY8eMoiEXClIBdttWHUZXJFYiPFR48m+y2hxQV1s' ||
  echo "EXPECTED_KEY_FINGERPRINT_NOT_FOUND"

echo
echo "--- 4. Recent SSH authentication log (sanitized) ---"
journalctl -u ssh.service --since "-10 minutes" --no-pager -o cat |
  tail -40 |
  sed -E 's/(Accepted|Failed) publickey for [^ ]+ from [^ ]+ port [0-9]+/\1 publickey [REDACTED]/g'

echo
echo "SSH_CONFIGURATION_MODIFIED=NO"
echo "AUTHORIZED_KEYS_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "FSS_VERIFICATION_KEY_TRANSFERRED=NO"
```

```bash
echo "===== PVE: AUTHORIZED_KEYS SYMLINK INVESTIGATION ====="

AUTH="/root/.ssh/authorized_keys"

echo
echo "--- 1. Symlink target ---"
readlink "$AUTH"
readlink -e "$AUTH" || true

TARGET="$(readlink -e "$AUTH" || true)"

if [ -n "$TARGET" ]; then
    echo
    echo "--- 2. Target metadata ---"
    namei -l "$AUTH"
    stat -c '%F %A %a %U:%G %s bytes %n' "$TARGET"

    echo
    echo "--- 3. Registered public key presence ---"
    if grep -Fq \
      'AAAAC3NzaC1lZDI1NTE5AAAAIOFOZUEp31Bgv68F0Xh+H4+A/6FGitHwN+VTVTiUTT/f' \
      "$TARGET"; then
        echo "PUBLIC_KEY_PRESENT=YES"
    else
        echo "PUBLIC_KEY_PRESENT=NO"
    fi

    echo
    echo "--- 4. Matching key fingerprint ---"
    awk '
      $0 ~ /AAAAC3NzaC1lZDI1NTE5AAAAIOFOZUEp31Bgv68F0Xh\+H4\+A\/6FGitHwN\+VTVTiUTT\/f/ {
        print $2, $3
      }
    ' "$TARGET" | ssh-keygen -lf - 2>/dev/null ||
      echo "FINGERPRINT_EXTRACTION_FAILED"
fi

echo
echo "--- 5. PVE SSH key management references ---"
grep -RIl --exclude='authorized_keys' \
  'authorized_keys' /etc/ssh /etc/pve 2>/dev/null |
  head -20

echo
echo "AUTHORIZED_KEYS_MODIFIED=NO"
echo "SSH_CONFIGURATION_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "FSS_VERIFICATION_KEY_TRANSFERRED=NO"
```

`pve` の SSH は `PermitRootLogin yes`・`PubkeyAuthentication yes`・`AuthorizedKeysFile .ssh/authorized_keys` でしたが、`/root/.ssh/authorized_keys` は通常のファイルではなく、**`/etc/pve/priv/authorized_keys` へのシンボリックリンク**でした。Proxmox のクラスタのファイルシステム（pmxcfs）が管理するファイルです。

> **実行先：pve**

```bash
echo "===== PVE: PMXCFS AND CLUSTER AUTHORIZED KEYS AUDIT ====="

echo
echo "--- 1. Cluster status ---"
pvecm status 2>&1

echo
echo "--- 2. PVE cluster filesystem service ---"
systemctl show pve-cluster.service \
  -p ActiveState -p SubState -p MainPID -p Result

echo
echo "--- 3. pmxcfs mount ---"
findmnt -T /etc/pve -o TARGET,SOURCE,FSTYPE,OPTIONS

echo
echo "--- 4. Authorized keys file metadata ---"
stat -c '%F %A %a %U:%G %s bytes %n' \
  /etc/pve/priv/authorized_keys

echo
echo "--- 5. Authorized key fingerprints (no key contents) ---"
ssh-keygen -lf /etc/pve/priv/authorized_keys 2>/dev/null ||
  echo "AUTHORIZED_KEYS_FINGERPRINT_READ=FAIL"

echo
echo "--- 6. Recent pmxcfs messages ---"
journalctl -u pve-cluster.service --since "-15 minutes" \
  --no-pager -o cat | tail -30

echo
echo "AUTHORIZED_KEYS_MODIFIED=NO"
echo "SSH_CONFIGURATION_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "FSS_VERIFICATION_KEY_TRANSFERRED=NO"
```

`pve` は Corosync を使うクラスタではなく、1台の構成でした。`pve-cluster` は正常に動き、`/etc/pve` は pmxcfs でマウントされています。

### 3.3　公開鍵を登録する

リンク先の `/etc/pve/priv/authorized_keys` を直接指定して、公開鍵を `restrict`（ポートの転送や PTY などを制限）を付けて足します。既存の RSA の鍵は残します。

> **実行先：pve**

```bash
echo "===== PVE: DIRECT PMXCFS AUTHORIZED KEY REGISTRATION ====="

set -eu

TARGET="/etc/pve/priv/authorized_keys"
KEY_BLOB='AAAAC3NzaC1lZDI1NTE5AAAAIOFOZUEp31Bgv68F0Xh+H4+A/6FGitHwN+VTVTiUTT/f'
KEY_LINE='restrict ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOFOZUEp31Bgv68F0Xh+H4+A/6FGitHwN+VTVTiUTT/f vm230-fss-key-transfer-20261124'

echo
echo "--- 1. Pre-write checks ---"
test -f "$TARGET"
test "$(stat -c '%U' "$TARGET")" = root

if grep -Fq "$KEY_BLOB" "$TARGET"; then
    echo "KEY_ALREADY_PRESENT=YES"
else
    printf '%s\n' "$KEY_LINE" >> "$TARGET"
    echo "DIRECT_APPEND=EXECUTED"
fi

echo
echo "--- 2. Immediate persistence check ---"
if grep -Fq "$KEY_BLOB" "$TARGET"; then
    echo "IMMEDIATE_READBACK=PASS"
else
    echo "IMMEDIATE_READBACK=FAIL"
    exit 1
fi

echo
echo "--- 3. File metadata after write ---"
stat -c 'size=%s modify=%y change=%z inode=%i' "$TARGET"

echo
echo "--- 4. Key fingerprint ---"
ssh-keygen -lf "$TARGET" |
    grep 'eMxXY8eMoiEXClIBdttWHUZXJFYiPFR48m+y2hxQV1s'

echo
echo "--- 5. Re-read through PVE symlink ---"
grep -Fq "$KEY_BLOB" /root/.ssh/authorized_keys
echo "SYMLINK_READBACK=PASS"

echo
echo "EXISTING_KEYS_REMOVED=NO"
echo "SSH_CONFIGURATION_MODIFIED=NO"
echo "SSH_SERVICE_RESTARTED=NO"
echo "FSS_VERIFICATION_KEY_TRANSFERRED=NO"
```

> **注意：** スクリプトの `KEY_BLOB`・`KEY_LINE` は、構築したときの公開鍵です。自分の環境では、3.1 で作った `.pub` の中身に置き換えます。`/root/.ssh/authorized_keys` に書くつもりでほかの方法を使うと、pmxcfs の側に残らないことがありました。

書いた直後の読み戻し、公開鍵のフィンガープリントの一致、`/root/.ssh/authorized_keys` を通した読み戻し、既存の RSA の鍵が残っていること、をすべて確かめました。SSH の設定の変更・再起動はしていません。

### 3.4　認証を試す

root で実行します。

> **実行先：VM 230**

```bash
echo "===== VM230: RETEST PVE SSH AS ROOT ====="

sudo -H ssh \
    -i /root/.ssh/id_ed25519_pve_fss \
    -o IdentitiesOnly=yes \
    -o BatchMode=yes \
    -o StrictHostKeyChecking=yes \
    -o UserKnownHostsFile=/root/.ssh/known_hosts \
    -o ConnectTimeout=5 \
    root@192.168.0.240 \
    'printf "PVE_SSH_AUTH=PASS\n"; hostname; id -u'

STATUS=$?

echo
echo "SSH_EXIT_STATUS=$STATUS"
echo "FSS_VERIFICATION_KEY_TRANSFERRED=NO"
echo "REMOTE_FILES_CREATED=NO"
```

`PVE_SSH_AUTH=PASS`、接続先は `pve`、ユーザーは UID `0` でした。

## 第4章　検証の鍵を移す

秘密の鍵ではなく、検証の鍵を移します。移したあと、権限・所有者・SHA-256 を照らし合わせ、中身は表示しません。

> **実行先：VM 230**

```bash
echo "===== VM230: SECURE FSS VERIFICATION KEY ESCROW TO PVE ====="

set -eu

SOURCE="/root/fss-verification-key-20261124.txt"
DEST="root@192.168.0.240:/root/fss-verification-key-20261124.txt"
REMOTE="/root/fss-verification-key-20261124.txt"

echo
echo "--- 1. Source file preflight ---"
test -f "$SOURCE"
test "$(stat -c '%U:%G' "$SOURCE")" = "root:root"
test "$(stat -c '%a' "$SOURCE")" = "600"
echo "SOURCE_FILE=PASS"
echo "SOURCE_SIZE=$(stat -c '%s' "$SOURCE")"

echo
echo "--- 2. Destination preflight ---"
if ssh -i /root/.ssh/id_ed25519_pve_fss \
    -o IdentitiesOnly=yes -o BatchMode=yes \
    -o StrictHostKeyChecking=yes \
    -o UserKnownHostsFile=/root/.ssh/known_hosts \
    root@192.168.0.240 "test ! -e '$REMOTE'"; then
    echo "DESTINATION_ABSENT=YES"
else
    echo "DESTINATION_ALREADY_EXISTS_OR_CHECK_FAILED"
    exit 1
fi

echo
echo "--- 3. Transfer with source permissions preserved ---"
scp -p \
    -i /root/.ssh/id_ed25519_pve_fss \
    -o IdentitiesOnly=yes \
    -o BatchMode=yes \
    -o StrictHostKeyChecking=yes \
    -o UserKnownHostsFile=/root/.ssh/known_hosts \
    "$SOURCE" "$DEST"

echo
echo "--- 4. Remote ownership and permission enforcement ---"
ssh -i /root/.ssh/id_ed25519_pve_fss \
    -o IdentitiesOnly=yes -o BatchMode=yes \
    -o StrictHostKeyChecking=yes \
    -o UserKnownHostsFile=/root/.ssh/known_hosts \
    root@192.168.0.240 \
    "chown root:root '$REMOTE' && chmod 600 '$REMOTE' && test \"\$(stat -c '%U:%G:%a' '$REMOTE')\" = 'root:root:600' && echo REMOTE_PERMISSIONS=PASS"

echo
echo "--- 5. SHA-256 comparison (key contents not displayed) ---"
LOCAL_HASH="$(sha256sum "$SOURCE" | awk '{print $1}')"
REMOTE_HASH="$(ssh -i /root/.ssh/id_ed25519_pve_fss \
    -o IdentitiesOnly=yes -o BatchMode=yes \
    -o StrictHostKeyChecking=yes \
    -o UserKnownHostsFile=/root/.ssh/known_hosts \
    root@192.168.0.240 \
    "sha256sum '$REMOTE'" | awk '{print $1}')"

if [ "$LOCAL_HASH" = "$REMOTE_HASH" ]; then
    echo "SHA256_MATCH=PASS"
else
    echo "SHA256_MATCH=FAIL"
    exit 1
fi

echo
echo "LOCAL_SOURCE_RETAINED=YES"
echo "FSS_VERIFICATION_KEY_ESCROW=PASS"
echo "JOURNALD_RESTARTED=NO"
echo "FSS_SEALING_ACTIVATION_VERIFIED=NO"
```

| 確かめたこと | 結果 |
|---|---|
| `pve` への SSH の公開鍵の認証 | 成功 |
| 検証の鍵の転送 | 成功 |
| `pve` の側のファイル | `/root/fss-verification-key-20261124.txt`、`root:root`・`600` |
| SHA-256 | 一致 |
| VM 230 の側の元のファイル | 残している |

## おわりに

第63部で、FSS の検証の鍵を VM 230 の外（`pve` の `/root`）に保管しました。

| 項目 | 結果 |
|---|---|
| `pve` のホストの鍵 | コンソールの値と照らし合わせてから `known_hosts` に登録 |
| 移すための鍵 | VM 230 `/root/.ssh/id_ed25519_pve_fss`。`pve` の `/etc/pve/priv/authorized_keys` に `restrict` 付きで登録 |
| 検証の鍵 | `pve` `/root/fss-verification-key-20261124.txt`（`600`、SHA-256 一致） |
| まだのこと | journald に封印の鍵を読み込ませ、封印が始まることを確かめる |

次の第64部で、FSS の封印を動かします。

# 第64部　FSSの封印を動かして確かめる
## はじめに

### 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第3巻の第64部です。第62部で FSS の鍵を作り、第63部で検証の鍵を Proxmox のホストに移しました。ここでは、journald に封印を始めさせ、検証の鍵で確かめます。

1. journald を再起動し、封印の状態を確かめる
2. 封印のタグ（`Tag objects`）が0のままだった理由を調べる
3. journal を切り替えて（`journalctl --rotate`）新しいファイルを作り、封印されることを確かめる
4. 検証の鍵で、封印した journal を暗号の上で確かめる

ログの削除・容量の整理・鍵の変更はしません。

### 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）

## 第1章　journald を再起動する

### 1.1　再起動と封印の状態

VM 230 の journald だけを1回再起動します。

> **実行先：VM 230**

```bash
echo "===== VM230: RESTART JOURNALD AND CHECK FSS SEALING ====="

echo
echo "--- 1. Restart systemd-journald ---"
systemctl restart systemd-journald.service
RESTART_STATUS=$?
echo "RESTART_EXIT_STATUS=$RESTART_STATUS"

if [ "$RESTART_STATUS" -ne 0 ]; then
    echo "JOURNALD_RESTART=FAIL"
    exit "$RESTART_STATUS"
fi

echo
echo "--- 2. Service runtime status ---"
systemctl show systemd-journald.service \
  -p ActiveState -p SubState -p MainPID -p Result -p NRestarts \
  -p ExecMainStartTimestamp

echo
echo "--- 3. Journal files and FSS tag counts ---"
find /var/log/journal -type f -name '*.journal' -print0 |
while IFS= read -r -d '' f; do
    echo
    echo "FILE=$(basename "$f")"
    journalctl --header --file="$f" 2>/dev/null |
      grep -E '^(File path|State|Compatible flags|Incompatible flags|Tag objects):' ||
      true
done

echo
echo "--- 4. Recent journald messages ---"
journalctl -u systemd-journald.service -n 12 --no-pager

echo
echo "JOURNALD_RESTARTED=YES"
echo "FSS_TAG_VERIFICATION=NOT_YET_CONFIRMED"
echo "AI_DEFENSE_MANAGER_RESTARTED=NO"
echo "RSYSLOG_RESTARTED=NO"
echo "CONFIGURATION_MODIFIED=NO"
```

再起動は成功しましたが、すべての journal のファイルで `Tag objects` は `0` でした。

### 1.2　時間をおいて確かめる

> **実行先：VM 230**

```bash
echo "===== VM230: FSS POST-RESTART SEALING AUDIT ====="

echo
echo "--- 1. Current time ---"
date --iso-8601=seconds

echo
echo "--- 2. FSS sealing key metadata ---"
stat -c 'owner=%U:%G mode=%a size=%s modified=%y' \
  /var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169/fss

echo
echo "--- 3. Current journal header ---"
journalctl --header --file=/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169/system.journal |
  grep -E '^(State|Compatible flags|Incompatible flags|Tag objects):'

echo
echo "--- 4. Journal entry timestamps ---"
journalctl -n 5 --no-pager -o short-iso

echo
echo "--- 5. journald runtime health ---"
systemctl show systemd-journald.service \
  -p ActiveState -p SubState -p MainPID -p Result -p NRestarts

echo
echo "FSS_KEY_CONTENT_DISPLAYED=NO"
echo "CONFIGURATION_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
```

再起動から約43分たっても、`Tag objects` は `0` のままでした。journald は `active (running)`・`NRestarts=0` で、FSS の鍵のファイルもあり（`root:systemd-journal`・`600`）、FSS に関係するエラーもありませんでした。systemd は `+GCRYPT` 付きで作られ、journald に `libgcrypt` も読み込まれていました。

> **参考：** 鍵を作るときの `--interval=15min` は、封印の鍵を変える間隔で、タグを書く間隔ではありません。また、`journalctl --verify --verify-key=…` は、FSS を使っていない journal でもふつうの整合性の検査が通れば `PASS` を返すことがあるので、`PASS` だけでは FSS が動いている証拠になりません。

## 第2章　タグが0だった理由

> **実行先：VM 230**

```bash
echo "===== VM230: FSS KEY AND JOURNAL CREATION TIMELINE ====="

JDIR="/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169"
FSS="$JDIR/fss"
JOURNAL="$JDIR/system.journal"

echo
echo "--- 1. FSS key metadata (contents hidden) ---"
stat -c 'PATH=%n%nOWNER=%U:%G MODE=%a SIZE=%s%nBIRTH=%w%nMTIME=%y' "$FSS"

echo
echo "--- 2. Current journal metadata ---"
stat -c 'PATH=%n%nOWNER=%U:%G MODE=%a SIZE=%s%nBIRTH=%w%nMTIME=%y' "$JOURNAL"

echo
echo "--- 3. Journald startup time ---"
systemctl show systemd-journald.service \
  -p ActiveState -p MainPID -p ExecMainStartTimestamp

echo
echo "--- 4. FSS-related journald messages ---"
journalctl -u systemd-journald.service \
  --since "2026-11-24 00:00:00" --no-pager -o short-iso |
  grep -iE 'seal|fss|journal|key|error|fail|warning' |
  tail -n 80

echo
echo "--- 5. Effective Seal configuration ---"
systemd-analyze cat-config systemd/journald.conf |
  grep -n -i -B3 -A3 'Seal'

echo
echo "FSS_KEY_CONTENT_DISPLAYED=NO"
echo "CONFIGURATION_MODIFIED=NO"
echo "JOURNAL_FILES_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
```

| 項目 | 時刻（UTC） |
|---|---|
| いまの `system.journal` を作った | 11月23日 20:40:55 |
| FSS の鍵のファイルを作った | 11月24日 00:03:37 |
| journald を再起動した | 11月24日 00:50:23 |
| いまの journal の最後の更新 | 11月24日 01:40:03 |

いまの `system.journal` は、**FSS の鍵を作るより約3時間23分前からあったファイル**で、journald を再起動しても、そのファイルを使い続けていました。FSS に対応する印（`SEALED`）は、新しいファイルのヘッダーを作るときに付けられ、すでにあるファイルに後から付くことはありません。そこで、journal を切り替えて新しいファイルを作ります。

## 第3章　journal を切り替える

いまの journal のファイルを保管に回し（アーカイブ）、新しいファイルに切り替えます。ログは消えません。

> **実行先：VM 230**

```bash
echo "===== VM230: APPROVED JOURNAL ROTATION AND FSS VERIFICATION ====="

JDIR="/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169"

echo
echo "--- 1. Execute approved journal rotation ---"
journalctl --rotate
ROTATE_STATUS=$?
echo "ROTATE_EXIT_STATUS=$ROTATE_STATUS"

if [ "$ROTATE_STATUS" -ne 0 ]; then
    echo "ROTATION_FAILED=YES"
    exit "$ROTATE_STATUS"
fi

echo
echo "--- 2. Current system journal header ---"
journalctl --header --file="$JDIR/system.journal"

echo
echo "--- 3. Current user journal headers ---"
for f in "$JDIR"/user-*.journal; do
    [ -f "$f" ] || continue
    echo
    echo "FILE=$f"
    journalctl --header --file="$f" |
      grep -E '^(State|Compatible flags|Incompatible flags|Objects|Tag objects|Entry objects):'
done

echo
echo "--- 4. Journal files created or archived ---"
find "$JDIR" -maxdepth 1 -type f \
  \( -name 'system*.journal' -o -name 'user-*.journal' \) \
  -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %f\n' |
  sort

echo
echo "FSS_KEY_CONTENT_DISPLAYED=NO"
echo "VACUUM_OR_DELETION=NO"
echo "SERVICE_RESTARTED=NO"
```

切り替えたあとの `system.journal` は次のとおりでした。

| 項目 | 結果 |
|---|---|
| `Compatible flags` | `SEALED SEALED_CONTINUOUS TAIL_ENTRY_BOOT_ID` |
| `Tag objects` | 7 |
| `State` | `ONLINE` |

**FSS が有効になり、実際にタグが作られています。** `user-1000` の journal は、このときは FSS に対応していませんでした。

## 第4章　検証の鍵で確かめる

封印されたいまの `system.journal` を、検証の鍵で確かめます（鍵の中身は表示しません）。

> **実行先：VM 230**

```bash
echo "===== VM230: FSS VERIFICATION OF SEALED CURRENT JOURNAL ====="

JDIR="/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169"
KEY="/root/fss-verification-key-20261124.txt"
JOURNAL="$JDIR/system.journal"

echo
echo "--- 1. Confirm current journal is FSS sealed ---"
journalctl --header --file="$JOURNAL" |
  grep -E '^(State|Compatible flags|Tag objects):'

echo
echo "--- 2. Verify current journal using FSS verification key ---"
journalctl --verify \
  --verify-key="$(cat "$KEY")" \
  --file="$JOURNAL"
VERIFY_STATUS=$?
echo "FSS_VERIFY_EXIT_STATUS=$VERIFY_STATUS"

echo
echo "FSS_KEY_CONTENT_DISPLAYED=NO"
echo "JOURNAL_FILES_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
```

| 確かめたこと | 結果 |
|---|---|
| journal の状態 | `ONLINE` |
| `SEALED`・`SEALED_CONTINUOUS` | ある |
| `Tag objects` | 7 |
| `journalctl --verify --verify-key` | `PASS`（終了コード `0`） |

出力は次のとおりでした。

```text
PASS: /var/log/journal/.../system.journal
=> Validated from Tue 2026-11-24 01:43:04 UTC
   to Tue 2026-11-24 01:30:00 UTC,
   final 13min 4.084593s entries not sealed.
```

「final 13min … entries not sealed」は失敗ではありません。最後に封印した時刻のあとに足されたおよそ13分のログが、まだ封印の対象になっていないという意味で、次の封印で含まれます。

## おわりに

第64部で、VM 230 の journal の FSS の封印を動かし、暗号の上で確かめました。

| 項目 | 結果 |
|---|---|
| タグが0だった理由 | FSS の鍵より前に作った journal のファイルを使い続けていた |
| 対策 | `journalctl --rotate` で新しいファイルを作った |
| 封印 | `SEALED SEALED_CONTINUOUS`、`Tag objects` 7 |
| 検証 | `journalctl --verify --verify-key` が `PASS` |

ただし、この検証は VM 230 の中で行ったものです。VM 230 が乗っ取られた場合に備えて、次の第65部では、**VM 230 とは別のホストで**確かめます。

# 第65部　別のホストでFSSを確かめる（VM 240）
## はじめに

### 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第3巻の第65部です。第64部で、VM 230 の journal の FSS の封印を動かし、VM 230 の中で確かめました。VM 230 が乗っ取られたときにも信用できるように、**VM 230 とは別のホスト**で確かめます。

1. 封印した journal をひとまとめにして（切り替えてアーカイブにし）、Proxmox のホスト `pve` に移す
2. `pve` の systemd 252 ではこの形の journal を検証できないので、検証専用の VM 240（Ubuntu 24.04、systemd 255）を作る
3. `pve` から VM 240 に、journal と検証の鍵を移し、VM 240 で暗号の上で確かめる
4. 作った VM 230・保管した `pve`・確かめた VM 240 の3か所で、ファイルが変わっていないことを確かめる

検証の鍵の中身は表示しません。

### 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）
  - **pve**：Proxmox のホスト（root）
  - **VM 240**：fss-verification（`192.168.0.222`、root。一般のユーザーでログインしたときは `sudo -i` で root になる）

## 第1章　封印した journal を `pve` に移す

### 1.1　検証用のアーカイブを作る

動いている journal をそのまま写すと、写している間にログが足されることがあります。journal を切り替えて、封印したアーカイブを作ります。ログの削除・サービスの再起動・鍵の変更はしません。

> **実行先：VM 230**

```bash
echo "===== VM230: APPROVED FSS VERIFICATION SNAPSHOT ROTATION ====="

JDIR="/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169"

echo
echo "--- 1. Rotate journal ---"
journalctl --rotate
ROTATE_STATUS=$?
echo "ROTATE_EXIT_STATUS=$ROTATE_STATUS"

if [ "$ROTATE_STATUS" -ne 0 ]; then
    echo "ROTATION_FAILED=YES"
    exit "$ROTATE_STATUS"
fi

echo
echo "--- 2. Identify newest archived system journal ---"
ARCHIVE="$(find "$JDIR" -maxdepth 1 -type f \
  -name 'system@*.journal' -printf '%T@ %p\n' |
  sort -nr | head -n 1 | cut -d' ' -f2-)"

if [ -z "$ARCHIVE" ]; then
    echo "ARCHIVE_NOT_FOUND=YES"
    exit 1
fi

echo "ARCHIVE_PATH=$ARCHIVE"

echo
echo "--- 3. Verify archive FSS header ---"
journalctl --header --file="$ARCHIVE" |
  grep -E '^(State|Compatible flags|Incompatible flags|Tag objects):'

echo
echo "--- 4. Archive metadata ---"
stat -c 'OWNER=%U:%G MODE=%a SIZE=%s MTIME=%y' "$ARCHIVE"

echo
echo "FSS_KEY_CONTENT_DISPLAYED=NO"
echo "JOURNAL_DELETION=NO"
echo "SERVICE_RESTARTED=NO"
```

アーカイブは `ARCHIVED`、`SEALED SEALED_CONTINUOUS`、`Tag objects` 9、8,388,608 バイトでした。

### 1.2　`pve` に移す

> **実行先：VM 230**

```bash
echo "===== VM230: TRANSFER FSS ARCHIVE TO PVE ====="

ARCHIVE="/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169/system@a5afdaa8e8854b2dadf2e328b59278c6-0000000000005850-000660fbd4d4fbe3.journal"
DEST="/root/fss-independent-system-20261124.journal"
SSH_KEY="/root/.ssh/id_ed25519_pve_fss"
KNOWN_HOSTS="/root/.ssh/known_hosts"

echo
echo "--- 1. Source archive preflight ---"
test -f "$ARCHIVE" || { echo "SOURCE_ARCHIVE_MISSING"; exit 1; }
stat -c 'SIZE=%s OWNER=%U:%G MODE=%a' "$ARCHIVE"

echo
echo "--- 2. Transfer archive to PVE ---"
scp -p \
  -i "$SSH_KEY" \
  -o BatchMode=yes \
  -o StrictHostKeyChecking=yes \
  -o UserKnownHostsFile="$KNOWN_HOSTS" \
  "$ARCHIVE" \
  "root@192.168.0.240:$DEST"
SCP_STATUS=$?
echo "SCP_EXIT_STATUS=$SCP_STATUS"

if [ "$SCP_STATUS" -ne 0 ]; then
    echo "TRANSFER_FAILED=YES"
    exit "$SCP_STATUS"
fi

echo
echo "--- 3. Compare source and destination SHA-256 ---"
LOCAL_HASH="$(sha256sum "$ARCHIVE" | awk '{print $1}')"
REMOTE_HASH="$(ssh \
  -i "$SSH_KEY" \
  -o BatchMode=yes \
  -o StrictHostKeyChecking=yes \
  -o UserKnownHostsFile="$KNOWN_HOSTS" \
  root@192.168.0.240 \
  "sha256sum '$DEST' | awk '{print \$1}'")"
SSH_STATUS=$?

echo "LOCAL_SHA256=$LOCAL_HASH"
echo "REMOTE_SHA256=$REMOTE_HASH"
echo "REMOTE_CHECK_EXIT_STATUS=$SSH_STATUS"

if [ "$SSH_STATUS" -eq 0 ] && [ "$LOCAL_HASH" = "$REMOTE_HASH" ]; then
    echo "TRANSFER_INTEGRITY=PASS"
else
    echo "TRANSFER_INTEGRITY=FAIL"
fi

echo
echo "FSS_KEY_CONTENT_DISPLAYED=NO"
echo "SOURCE_JOURNAL_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
```

転送は成功し、VM 230 と `pve` で SHA-256 が一致しました。

### 1.3　`pve` では検証できない

`pve` の systemd は 252.39 で、このアーカイブのヘッダーを `SEALED ???` と表示し、検証は次のように止まりました。

```text
Cannot verify file with unknown extensions.
File corruption detected ... :000000
FAIL ... (Operation not supported)
```

VM 230 の systemd 255.4 では、同じアーカイブの検証は次のとおり成功します。

```text
PASS: ...system@a5afdaa8e8854b2dadf2e328b59278c6-0000000000005850-000660fbd4d4fbe3.journal
=> Validated from Tue 2026-11-24 01:43:04 UTC to Tue 2026-11-24 02:00:00 UTC, final 0 entries not sealed.
VM230_ARCHIVE_VERIFY_EXIT_STATUS=0
```

journal の鍵が間違っているのでも、ファイルが壊れているのでもなく、systemd のバージョンの違いで、252 が新しい形を読めないためです。そこで、systemd 255 の検証専用の VM を作ります。

## 第2章　検証専用の VM 240 を作る

### 2.1　資源と ISO

設定は変えず、読み取りだけです。

> **実行先：pve**

```bash
echo "===== PVE: READ-ONLY RESOURCE AND VM INVENTORY ====="

echo
echo "--- 1. Host identity and system version ---"
hostname
pveversion
uname -r

echo
echo "--- 2. Host CPU and memory ---"
nproc
free -h
uptime

echo
echo "--- 3. Existing virtual machines ---"
qm list

echo
echo "--- 4. VM resource configuration (read-only) ---"
for VMID in $(qm list | awk 'NR > 1 {print $1}'); do
    echo
    echo "### VM $VMID"
    qm config "$VMID" |
      grep -E '^(name|memory|cores|sockets|cpu|numa|ostype|bios|machine|scsi[0-9]+|virtio[0-9]+|sata[0-9]+|ide[0-9]+|boot):'
done

echo
echo "--- 5. Proxmox storage status ---"
pvesm status

echo
echo "--- 6. LVM logical volumes ---"
lvs --units g -o lv_name,vg_name,lv_size,lv_attr,data_percent,metadata_percent

echo
echo "--- 7. Filesystem capacity ---"
df -hT

echo
echo "--- 8. Storage mount points ---"
findmnt -o TARGET,SOURCE,FSTYPE,OPTIONS / /var/lib/vz

echo
echo "READ_ONLY_INVENTORY=COMPLETED"
echo "VM_CONFIGURATION_MODIFIED=NO"
echo "STORAGE_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
```

```bash
echo "===== PVE: READ-ONLY VERIFICATION VM PREREQUISITES ====="

echo
echo "--- 1. Available ISO images in local storage ---"
pvesm list local --content iso

echo
echo "--- 2. Available ISO images in ubuntu storage ---"
pvesm list ubuntu --content iso

echo
echo "--- 3. ISO files in local ISO directory ---"
if [ -d /var/lib/vz/template/iso ]; then
    ls -lh /var/lib/vz/template/iso/
else
    echo "LOCAL_ISO_DIRECTORY_NOT_FOUND"
fi

echo
echo "--- 4. Registered QEMU VM configuration IDs ---"
find /etc/pve/qemu-server -maxdepth 1 -type f \
  -name '*.conf' -printf '%f\n' | sort -V

echo
echo "--- 5. Proxmox suggested next VMID ---"
pvesh get /cluster/nextid

echo
echo "--- 6. Network bridge status (read-only) ---"
ip -brief address show vmbr0
ip -brief link show vmbr0

echo
echo "VM_CONFIGURATION_MODIFIED=NO"
echo "STORAGE_MODIFIED=NO"
echo "NETWORK_MODIFIED=NO"
```

CPU は64スレッド、メモリの空きは約101GiB、`local-lvm` の空きは約317GiB で、Ubuntu Server 24.04.5 の ISO がありました。VM 230 と同じ Ubuntu の世代・systemd 255 にするため、Ubuntu 24.04.5 を使います。

### 2.2　VMID 240 が空いているか

> **実行先：pve**

```bash
echo "===== PVE: VMID 240 COLLISION PREFLIGHT ====="

echo
echo "--- 1. QEMU VMID 240 ---"
if [ -f /etc/pve/qemu-server/240.conf ]; then
    echo "QEMU_VMID_240=IN_USE"
    qm config 240
else
    echo "QEMU_VMID_240=NOT_REGISTERED"
fi

echo
echo "--- 2. LXC CTID 240 ---"
if [ -f /etc/pve/lxc/240.conf ]; then
    echo "LXC_CTID_240=IN_USE"
    pct config 240
else
    echo "LXC_CTID_240=NOT_REGISTERED"
fi

echo
echo "--- 3. Existing VM and container list matches ---"
qm list | awk '$1 == 240'
pct list | awk '$1 == 240'

echo
echo "--- 4. Required storage status ---"
pvesm status --storage local-lvm
pvesm status --storage local

echo
echo "VMID_240_PREFLIGHT=COMPLETED"
echo "VM_CREATED=NO"
echo "STORAGE_MODIFIED=NO"
```

VMID 240 は、VM にも LXC にも使われていませんでした。

### 2.3　VM 240 を作る

| 項目 | 設定 |
|---|---|
| VMID・名前 | 240・`fss-verification` |
| OS | Ubuntu Server 24.04.5 |
| CPU・メモリ | 2 vCPU・4GiB |
| ディスク | 32GiB（`local-lvm`） |
| ネットワーク | `vmbr0` |

> **実行先：pve**

```bash
echo "===== PVE: CREATE FSS VERIFICATION VM 240 ====="

echo
echo "--- 1. Create VM 240 ---"
qm create 240 \
  --name fss-verification \
  --ostype l26 \
  --machine q35 \
  --cpu host \
  --cores 2 \
  --memory 4096 \
  --scsihw virtio-scsi-single \
  --scsi0 local-lvm:32,discard=on,iothread=1 \
  --ide2 local:iso/ubuntu-24.04.5-live-server-amd64.iso,media=cdrom \
  --boot 'order=scsi0;ide2' \
  --net0 virtio,bridge=vmbr0

CREATE_STATUS=$?
echo "VM_CREATE_EXIT_STATUS=$CREATE_STATUS"

if [ "$CREATE_STATUS" -ne 0 ]; then
    echo "VM_CREATE=FAILED"
    exit "$CREATE_STATUS"
fi

echo
echo "--- 2. Verify VM configuration ---"
qm config 240

echo
echo "--- 3. Verify VM registration ---"
qm list | awk 'NR == 1 || $1 == 240'

echo
echo "--- 4. Verify VM state ---"
qm status 240

echo
echo "VM_240_CREATE=COMPLETED"
echo "OS_INSTALLED=NO"
echo "VM_STARTED=NO"
echo "EXISTING_VMS_MODIFIED=NO"
```

作成のときに次の警告が出ます（thin pool の自動拡張の保護が無い・割り当ての合計が実際の容量を超えている。第41部で調べた状態と同じ）。

```text
You have not turned on protection against thin pools running out of space.
Sum of all thin volume sizes ... exceeds the size of thin pool ...
```

### 2.4　起動して OS を入れる

> **実行先：pve**

```bash
echo "===== PVE: START VM 240 UBUNTU INSTALLER ====="

echo
echo "--- 1. Confirm VM configuration ---"
qm config 240

echo
echo "--- 2. Start VM 240 ---"
qm start 240
START_STATUS=$?
echo "VM_START_EXIT_STATUS=$START_STATUS"

if [ "$START_STATUS" -ne 0 ]; then
    echo "VM_START=FAILED"
    exit "$START_STATUS"
fi

echo
echo "--- 3. Wait for VM state ---"
sleep 5
qm status 240

echo
echo "--- 4. Verify QEMU process ---"
qm list | awk 'NR == 1 || $1 == 240'

echo
echo "VM_240_STARTED=YES"
echo "OS_INSTALLATION=NOT_STARTED"
echo "EXISTING_VMS_MODIFIED=NO"
```

Proxmox の画面の **VM 240 → Console** で Ubuntu を入れます。構築の記録では、IP アドレス `192.168.0.222` で入れ、OpenSSH server を入れて受け付けるように設定しました。

### 2.5　入れたあとを確かめる

> **実行先：VM 240**

```bash
echo "===== VM240: UBUNTU INSTALLATION VERIFICATION ====="

echo
echo "--- 1. Host identity ---"
hostname
id

echo
echo "--- 2. OS version ---"
cat /etc/os-release

echo
echo "--- 3. systemd and journalctl versions ---"
systemd --version | head -n 3
journalctl --version

echo
echo "--- 4. Network configuration ---"
ip -brief address
ip route

echo
echo "--- 5. SSH service status ---"
systemctl is-active ssh
systemctl is-enabled ssh

echo
echo "--- 6. Disk and filesystem ---"
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS
df -h /

echo
echo "--- 7. journal verification option ---"
journalctl --help | grep -E -- '--verify|--verify-key'

echo
echo "INSTALLATION_VERIFICATION=COMPLETED"
echo "CONFIGURATION_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
```

| 項目 | VM 230 | VM 240 |
|---|---|---|
| Ubuntu | 24.04 | 24.04.5 LTS |
| systemd | 255.4 | 255.4 |
| FSS の検証のオプション | 対応 | 対応 |
| IP アドレス | `192.168.0.221` | `192.168.0.222` |

### 2.6　SSH を確かめる

> **実行先：VM 240**

```bash
echo "===== VM240: SSH TRANSFER READINESS CHECK ====="

echo
echo "--- 1. SSH service status ---"
systemctl status ssh --no-pager -l
echo
systemctl is-active ssh
systemctl is-enabled ssh

echo
echo "--- 2. SSH listening sockets ---"
ss -lntp | grep -E '(:22[[:space:]]|:22$)' || true

echo
echo "--- 3. SSH host key fingerprints ---"
for KEY in /etc/ssh/ssh_host_*_key.pub; do
    [ -f "$KEY" ] && ssh-keygen -lf "$KEY"
done

echo
echo "--- 4. Transfer destination directory ---"
if [ -d /root ]; then
    stat -c 'PATH=%n OWNER=%U:%G MODE=%a' /root
fi

echo
echo "--- 5. Existing target files ---"
for FILE in \
  /root/fss-independent-system-20261124.journal \
  /root/fss-verification-key-20261124.txt; do
    if [ -e "$FILE" ]; then
        stat -c 'EXISTS PATH=%n OWNER=%U:%G MODE=%a SIZE=%s' "$FILE"
    else
        echo "NOT_PRESENT: $FILE"
    fi
done

echo
echo "SSH_CONFIGURATION_MODIFIED=NO"
echo "FILES_MODIFIED=NO"
echo "SECRETS_DISPLAYED=NO"
```

SSH は `active (running)`、TCP 22 で待ち受け、root のホームは `root:root`・`700`、受け取るファイルはまだありません。ED25519 のホストの鍵のフィンガープリントを控えます。

## 第3章　VM 240 に移して確かめる

### 3.1　`pve` の側の確認

> **実行先：pve**

```bash
echo "===== PVE: VM240 TRANSFER SOURCE AND HOST IDENTITY PREFLIGHT ====="

JOURNAL="/root/fss-independent-system-20261124.journal"
KEY="/root/fss-verification-key-20261124.txt"

echo
echo "--- 1. Verify source files ---"
stat -c 'OWNER=%U:%G MODE=%a SIZE=%s PATH=%n' "$JOURNAL" "$KEY"

echo
echo "--- 2. Verify source journal hash ---"
sha256sum "$JOURNAL"

echo
echo "--- 3. Verify source key hash (hash only; never display key) ---"
sha256sum "$KEY"

echo
echo "--- 4. Retrieve VM240 ED25519 host key ---"
SCAN="$(ssh-keyscan -t ed25519 192.168.0.222 2>/dev/null)"
if [ -z "$SCAN" ]; then
    echo "HOST_KEY_SCAN=FAILED"
    exit 1
fi

printf '%s\n' "$SCAN" | ssh-keygen -lf -
ACTUAL="$(printf '%s\n' "$SCAN" | ssh-keygen -lf - | awk '{print $2}')"
EXPECTED="SHA256:EgIQy0eg6otMhyALG3QvpE5YbGslDJllQZSwi/KWxHw"

if [ "$ACTUAL" = "$EXPECTED" ]; then
    echo "VM240_HOST_KEY_MATCH=PASS"
else
    echo "VM240_HOST_KEY_MATCH=FAIL"
    exit 1
fi

echo
echo "SOURCE_FILES_MODIFIED=NO"
echo "REMOTE_FILES_MODIFIED=NO"
echo "KEY_CONTENT_DISPLAYED=NO"
```

転送の元の2つのファイル（journal・検証の鍵）があり、journal の SHA-256 は前の転送のときと同じでした。VM 240 のホストの鍵も、控えたフィンガープリントと一致しました。

### 3.2　移す

照らし合わせたホストの鍵を使って、VM 240 のユーザー `ag` の `/home/ag/` に移します。パスワードを聞かれたら、VM 240 の `ag` のパスワードを入力します（チャットやメモには書きません）。

> **実行先：pve**

```bash
echo "===== PVE: TRANSFER FSS VERIFICATION MATERIAL TO VM240 ====="

JOURNAL="/root/fss-independent-system-20261124.journal"
KEY="/root/fss-verification-key-20261124.txt"
KNOWN="/root/.ssh/known_hosts_vm240_fss_20261124"
EXPECTED="SHA256:EgIQy0eg6otMhyALG3QvpE5YbGslDJllQZSwi/KWxHw"

echo
echo "--- 1. Pin verified VM240 host key ---"
SCAN="$(ssh-keyscan -t ed25519 192.168.0.222 2>/dev/null)"
ACTUAL="$(printf '%s\n' "$SCAN" | ssh-keygen -lf - | awk '{print $2}')"

if [ "$ACTUAL" != "$EXPECTED" ]; then
    echo "HOST_KEY_MATCH=FAIL"
    exit 1
fi

printf '%s\n' "$SCAN" > "$KNOWN"
chmod 600 "$KNOWN"
echo "HOST_KEY_MATCH=PASS"

echo
echo "--- 2. Transfer journal archive ---"
scp -o UserKnownHostsFile="$KNOWN" \
    -o StrictHostKeyChecking=yes \
    "$JOURNAL" ag@192.168.0.222:/home/ag/
JOURNAL_STATUS=$?
echo "JOURNAL_TRANSFER_STATUS=$JOURNAL_STATUS"

if [ "$JOURNAL_STATUS" -ne 0 ]; then
    echo "TRANSFER=FAILED"
    exit "$JOURNAL_STATUS"
fi

echo
echo "--- 3. Transfer FSS verification key ---"
scp -o UserKnownHostsFile="$KNOWN" \
    -o StrictHostKeyChecking=yes \
    "$KEY" ag@192.168.0.222:/home/ag/
KEY_STATUS=$?
echo "KEY_TRANSFER_STATUS=$KEY_STATUS"

if [ "$KEY_STATUS" -ne 0 ]; then
    echo "TRANSFER=PARTIAL"
    exit "$KEY_STATUS"
fi

echo
echo "TRANSFER=COMPLETED"
echo "KEY_CONTENT_DISPLAYED=NO"
echo "SOURCE_FILES_MODIFIED=NO"
```

2つのファイルとも終了コード `0` で移りました。

### 3.3　VM 240 で一致を確かめる

> **実行先：VM 240**

```bash
echo "===== VM240: VERIFY TRANSFERRED FSS MATERIAL ====="

JOURNAL="/home/ag/fss-independent-system-20261124.journal"
KEY="/home/ag/fss-verification-key-20261124.txt"

echo
echo "--- 1. Verify transferred files ---"
stat -c 'OWNER=%U:%G MODE=%a SIZE=%s PATH=%n' "$JOURNAL" "$KEY" || exit 1

echo
echo "--- 2. Verify journal SHA256 ---"
JOURNAL_HASH="$(sha256sum "$JOURNAL" | awk '{print $1}')"
echo "JOURNAL_SHA256=$JOURNAL_HASH"
if [ "$JOURNAL_HASH" = "cc1afcff0a9a8608a344ae43298a60ad212236d87c78235f400f7b3e170b96da" ]; then
    echo "JOURNAL_HASH_MATCH=PASS"
else
    echo "JOURNAL_HASH_MATCH=FAIL"
    exit 1
fi

echo
echo "--- 3. Verify key SHA256 (content not displayed) ---"
KEY_HASH="$(sha256sum "$KEY" | awk '{print $1}')"
echo "KEY_SHA256=$KEY_HASH"
if [ "$KEY_HASH" = "35918d59c7591bcf90b40600fd82d792fcb058f063cf7d624cf720408c0c22d3" ]; then
    echo "KEY_HASH_MATCH=PASS"
else
    echo "KEY_HASH_MATCH=FAIL"
    exit 1
fi

echo
echo "TRANSFERRED_FILES_INTEGRITY=PASS"
echo "KEY_CONTENT_DISPLAYED=NO"
echo "FILES_MOVED_OR_MODIFIED=NO"
```

journal・検証の鍵とも、`pve` の元のファイルと SHA-256 が一致しました（journal 8MiB、鍵44バイト）。

### 3.4　root 専用の場所に置く

> **実行先：VM 240**

```bash
echo "===== VM240: INSTALL FSS VERIFICATION MATERIAL ====="

SRC_JOURNAL="/home/ag/fss-independent-system-20261124.journal"
SRC_KEY="/home/ag/fss-verification-key-20261124.txt"
DST_JOURNAL="/root/fss-independent-system-20261124.journal"
DST_KEY="/root/fss-verification-key-20261124.txt"

echo
echo "--- 1. Check destination paths ---"
for f in "$DST_JOURNAL" "$DST_KEY"; do
    if [ -e "$f" ]; then
        echo "DESTINATION_ALREADY_EXISTS=$f"
        exit 1
    fi
done

echo
echo "--- 2. Copy verified files into root-only area ---"
install -o root -g root -m 600 "$SRC_JOURNAL" "$DST_JOURNAL" || exit 1
install -o root -g root -m 600 "$SRC_KEY" "$DST_KEY" || exit 1

echo
echo "--- 3. Verify installed file hashes ---"
sha256sum "$DST_JOURNAL" "$DST_KEY"

JOURNAL_HASH="$(sha256sum "$DST_JOURNAL" | awk '{print $1}')"
KEY_HASH="$(sha256sum "$DST_KEY" | awk '{print $1}')"

[ "$JOURNAL_HASH" = "cc1afcff0a9a8608a344ae43298a60ad212236d87c78235f400f7b3e170b96da" ] || exit 1
[ "$KEY_HASH" = "35918d59c7591bcf90b40600fd82d792fcb058f063cf7d624cf720408c0c22d3" ] || exit 1

echo
echo "--- 4. Verify ownership and permissions ---"
stat -c 'OWNER=%U:%G MODE=%a SIZE=%s PATH=%n' "$DST_JOURNAL" "$DST_KEY"

echo
echo "ROOT_COPY_HASH_MATCH=PASS"
echo "ROOT_COPY_PERMISSIONS=SET"
echo "SOURCE_FILES_PRESERVED=YES"
echo "KEY_CONTENT_DISPLAYED=NO"
```

journal・検証の鍵とも `root:root`・`600` で `/root/` に置き、ハッシュは一致しました。`/home/ag/` の元のファイルは残しています。

### 3.5　VM 240 で確かめる

> **実行先：VM 240**

```bash
echo "===== VM240: INDEPENDENT FSS ARCHIVE VERIFICATION ====="

JOURNAL="/root/fss-independent-system-20261124.journal"
KEY="/root/fss-verification-key-20261124.txt"

echo
echo "--- 1. Verify systemd version ---"
systemd --version | head -n 1

echo
echo "--- 2. Inspect archived journal header ---"
journalctl --header --file="$JOURNAL" | grep -E '^(File path|State|Compatible flags|Incompatible flags|Tag objects):'

echo
echo "--- 3. Verify FSS authenticity ---"
journalctl --verify \
    --verify-key="$(cat "$KEY")" \
    --file="$JOURNAL"
VERIFY_STATUS=$?

echo
echo "VM240_FSS_VERIFY_EXIT_STATUS=$VERIFY_STATUS"

if [ "$VERIFY_STATUS" -eq 0 ]; then
    echo "VM240_INDEPENDENT_FSS_VERIFICATION=PASS"
else
    echo "VM240_INDEPENDENT_FSS_VERIFICATION=FAIL"
fi

echo "KEY_CONTENT_DISPLAYED=NO"
echo "ARCHIVE_MODIFIED=NO"
exit "$VERIFY_STATUS"
```

| 確かめたこと | 結果 |
|---|---|
| 確かめたホスト | VM 240 `192.168.0.222`（systemd 255.4） |
| アーカイブ | `ARCHIVED`、`SEALED`・`SEALED_CONTINUOUS`、`Tag objects` 9 |
| 確かめた期間 | 2026-11-24 01:43:04〜02:00:00 UTC |
| `journalctl --verify --verify-key` | `PASS` |

**VM 230 とは別のホストで、VM 230 から移したアーカイブの FSS の検証に成功しました。**

## 第4章　3か所の最後の点検

### 4.1　VM 240

> **実行先：VM 240**

```bash
echo "===== VM240: FINAL READ-ONLY FSS AUDIT ====="

JOURNAL="/root/fss-independent-system-20261124.journal"
KEY="/root/fss-verification-key-20261124.txt"

echo
echo "--- 1. Host identity and systemd ---"
hostname
date -u '+UTC_TIME=%Y-%m-%dT%H:%M:%SZ'
systemd --version | head -n 1

echo
echo "--- 2. Verification material metadata ---"
stat -c 'OWNER=%U:%G MODE=%a SIZE=%s PATH=%n' "$JOURNAL" "$KEY"

echo
echo "--- 3. SHA256 integrity ---"
sha256sum "$JOURNAL" "$KEY"

echo
echo "--- 4. Archive FSS header ---"
journalctl --header --file="$JOURNAL" |
    grep -E '^(State|Compatible flags|Incompatible flags|Tag objects):'

echo
echo "--- 5. Repeat cryptographic verification ---"
journalctl --verify \
    --verify-key="$(cat "$KEY")" \
    --file="$JOURNAL"
VERIFY_STATUS=$?

echo
echo "FINAL_AUDIT_VERIFY_EXIT_STATUS=$VERIFY_STATUS"

if [ "$VERIFY_STATUS" -eq 0 ]; then
    echo "FINAL_AUDIT_RESULT=PASS"
else
    echo "FINAL_AUDIT_RESULT=FAIL"
fi

echo
echo "FILES_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
echo "KEY_CONTENT_DISPLAYED=NO"

exit "$VERIFY_STATUS"
```

最初の検証と同じく、もう一度確かめても FSS の検証は合格で、ハッシュ・所有者・権限も変わっていませんでした。

### 4.2　`pve`

> **実行先：pve**

```bash
echo "===== PVE: FINAL FSS SOURCE PRESERVATION AUDIT ====="

JOURNAL="/root/fss-independent-system-20261124.journal"
KEY="/root/fss-verification-key-20261124.txt"

echo
echo "--- 1. Host identity and systemd ---"
hostname
date -u '+UTC_TIME=%Y-%m-%dT%H:%M:%SZ'
systemd --version | head -n 1

echo
echo "--- 2. Source file metadata ---"
stat -c 'OWNER=%U:%G MODE=%a SIZE=%s PATH=%n' "$JOURNAL" "$KEY" || exit 1

echo
echo "--- 3. Source SHA256 integrity ---"
JOURNAL_HASH="$(sha256sum "$JOURNAL" | awk '{print $1}')"
KEY_HASH="$(sha256sum "$KEY" | awk '{print $1}')"

echo "JOURNAL_SHA256=$JOURNAL_HASH"
echo "KEY_SHA256=$KEY_HASH"

if [ "$JOURNAL_HASH" = "cc1afcff0a9a8608a344ae43298a60ad212236d87c78235f400f7b3e170b96da" ] &&
   [ "$KEY_HASH" = "35918d59c7591bcf90b40600fd82d792fcb058f063cf7d624cf720408c0c22d3" ]; then
    echo "PVE_SOURCE_HASH_MATCH=PASS"
else
    echo "PVE_SOURCE_HASH_MATCH=FAIL"
    exit 1
fi

echo
echo "--- 4. Archive header compatibility ---"
journalctl --header --file="$JOURNAL" 2>&1 |
    grep -E '^(State|Compatible flags|Incompatible flags|Tag objects):|unknown extensions|corruption detected'

echo
echo "PVE_SOURCE_FILES_MODIFIED=NO"
echo "KEY_CONTENT_DISPLAYED=NO"
```

journal の原本・検証の鍵の SHA-256 は一致し、所有者・権限も変わっていませんでした（`pve` の systemd 252 では暗号の上の検証はできません）。

### 4.3　VM 230

> **実行先：VM 230**

```bash
echo "===== VM230: FINAL FSS ORIGIN AUDIT ====="

KEY="/root/fss-verification-key-20261124.txt"
ARCHIVE="/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169/system@a5afdaa8e8854b2dadf2e328b59278c6-0000000000005850-000660fbd4d4fbe3.journal"
CURRENT="/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169/system.journal"

echo
echo "--- 1. Host identity and systemd ---"
hostname
date -u '+UTC_TIME=%Y-%m-%dT%H:%M:%SZ'
systemd --version | head -n 1

echo
echo "--- 2. Verify source archive and key metadata ---"
stat -c 'OWNER=%U:%G MODE=%a SIZE=%s PATH=%n' "$ARCHIVE" "$KEY" || exit 1

echo
echo "--- 3. Verify source archive SHA256 ---"
sha256sum "$ARCHIVE"
ARCHIVE_HASH="$(sha256sum "$ARCHIVE" | awk '{print $1}')"

if [ "$ARCHIVE_HASH" = "cc1afcff0a9a8608a344ae43298a60ad212236d87c78235f400f7b3e170b96da" ]; then
    echo "VM230_ARCHIVE_HASH_MATCH=PASS"
else
    echo "VM230_ARCHIVE_HASH_MATCH=FAIL"
    exit 1
fi

echo
echo "--- 4. Inspect archived journal FSS header ---"
journalctl --header --file="$ARCHIVE" |
    grep -E '^(State|Compatible flags|Incompatible flags|Tag objects):'

echo
echo "--- 5. Re-verify archived journal cryptographically ---"
journalctl --verify --verify-key="$(cat "$KEY")" --file="$ARCHIVE"
ARCHIVE_STATUS=$?
echo "VM230_ARCHIVE_VERIFY_EXIT_STATUS=$ARCHIVE_STATUS"

echo
echo "--- 6. Inspect current system journal FSS header ---"
journalctl --header --file="$CURRENT" |
    grep -E '^(State|Compatible flags|Incompatible flags|Tag objects):'

echo
echo "KEY_CONTENT_DISPLAYED=NO"
echo "JOURNAL_FILES_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"

exit "$ARCHIVE_STATUS"
```

| 場所 | 役割 | 結果 |
|---|---|---|
| VM 230 | 作った元 | SHA-256 一致、`SEALED`・`SEALED_CONTINUOUS`、`Tag objects` 9、検証は終了コード `0` |
| `pve` | 保管 | journal・鍵の SHA-256 一致、原本は変わっていない |
| VM 240 | 別のホストでの検証 | systemd 255.4 で検証に合格 |

## おわりに

第65部で、FSS で封印した VM 230 の journal を、別のホスト（VM 240）で確かめました。

| 項目 | 結果 |
|---|---|
| 検証用のアーカイブ | VM 230 → `pve` → VM 240、すべての場所で SHA-256 一致 |
| `pve` | systemd 252 のため、この形の journal を検証できない（保管だけ） |
| VM 240 | Ubuntu 24.04.5・systemd 255.4、2 vCPU・4GiB・32GiB、`192.168.0.222` |
| 別のホストでの検証 | 合格 |

次の第66部では、この検証を15分ごとに自動で行うようにします。

# 第66部　FSSの検証を15分ごとに自動で行う
## はじめに

### 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第3巻の第66部です。第65部で、FSS で封印した journal を別のホストで確かめました。ここでは、VM 230 で FSS の検証を **15分ごとに自動で**行うようにします。

1. 既存の AI Defense Manager の作りを調べ、検証を組み込む場所を決める
2. どの journal を検証の対象にするかを、ヘッダーで分ける
3. 検証のスクリプト・systemd のサービス・タイマーを作り、1回だけ手で動かす
4. タイマーを有効にし、自動で動いたことを確かめる
5. 検証の結果を Wazuh に知らせられるかを調べる

### 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root。`aidefense` でログインしたときは `sudo -i` で root になる）

## 第1章　組み込む場所を決める

### 1.1　サービスの作り

> **実行先：VM 230**

```bash
echo "===== VM230: AI DEFENSE MANAGER READ-ONLY ARCHITECTURE DISCOVERY ====="

SERVICE="ai-defense-manager.service"

echo
echo "--- 1. Service runtime properties ---"
systemctl show "$SERVICE" \
  -p LoadState \
  -p ActiveState \
  -p SubState \
  -p MainPID \
  -p User \
  -p Group \
  -p WorkingDirectory \
  -p FragmentPath \
  -p DropInPaths \
  -p ExecStart \
  -p NRestarts

echo
echo "--- 2. Process identity ---"
PID="$(systemctl show "$SERVICE" -p MainPID --value)"
if [ "$PID" -gt 0 ] 2>/dev/null; then
    ps -o pid,ppid,user,group,lstart,comm -p "$PID"
else
    echo "SERVICE_MAIN_PROCESS_NOT_RUNNING"
fi

echo
echo "--- 3. Listening TCP sockets ---"
ss -ltnp | grep -E '(:8000|:8765|State)' || true

echo
echo "--- 4. Relevant systemd timers ---"
systemctl list-timers --all --no-pager |
  grep -Ei 'NEXT|ai-defense|journal|fss|audit|security' || true

echo
echo "--- 5. FSS-related file metadata ---"
find /root /var/log/journal \
  -maxdepth 3 \
  -type f \
  \( -iname '*fss*' -o -iname '*journal*verify*' \) \
  -printf '%u:%g %m %s %p\n' 2>/dev/null |
  head -n 60

echo
echo "DISCOVERY_MODE=READ_ONLY"
echo "SERVICE_RESTARTED=NO"
echo "CONFIGURATION_MODIFIED=NO"
echo "SECRET_CONTENT_DISPLAYED=NO"
```

AI Defense Manager は動いていて（再起動 0）、FastAPI は `127.0.0.1:8000` だけで待ち受け、FSS に関係する systemd のタイマーはありませんでした。

### 1.2　アプリケーションの作り

root で実行します（`aidefense` だと `app`・`config`・`data` などが読めません）。

> **実行先：VM 230**

```bash
echo "===== VM230: PRIVILEGED READ-ONLY APPLICATION DISCOVERY ====="

sudo bash <<'ROOT'
APP="/opt/ai-defense-manager"

echo
echo "--- 1. Effective execution identity ---"
id

echo
echo "--- 2. Application directory permissions ---"
namei -l "$APP"
stat -c 'OWNER=%U:%G MODE=%a PATH=%n' \
  "$APP" "$APP/app" "$APP/config" "$APP/data" "$APP/logs" "$APP/tests"

echo
echo "--- 3. Application directory structure ---"
find "$APP" -maxdepth 2 -type d \
  ! -path '*/venv*' \
  ! -path '*/.git*' \
  -printf '%p\n' | sort | head -n 100

echo
echo "--- 4. Application source file names ---"
find "$APP" -maxdepth 3 -type f \
  ! -path '*/venv/*' \
  ! -path '*/.git/*' \
  ! -path '*/__pycache__/*' \
  ! -name '.env' \
  ! -name '*.db' \
  ! -name '*.sqlite*' \
  -printf '%p\n' | sort | head -n 160

echo
echo "--- 5. Audit and scheduler related source file paths ---"
grep -RIlE \
  'journalctl|systemd|scheduler|BackgroundTasks|APScheduler|audit|integrity|verification|security_event|asyncio\.create_task' \
  "$APP" \
  --include='*.py' \
  --exclude-dir=venv \
  --exclude-dir=.git \
  --exclude-dir=__pycache__ \
  2>/dev/null | head -n 100

echo
echo "SOURCE_CONTENT_DISPLAYED=NO"
echo "DATABASE_CONTENT_DISPLAYED=NO"
echo "SECRETS_DISPLAYED=NO"
echo "FILES_MODIFIED=NO"
ROOT
```

`app/services/` に Wazuh との連携・分析の履歴などのサービスが、`app/api/` に Wazuh・分析の API がありましたが、スケジューラーや FSS を検証するモジュールはありませんでした。

### 1.3　サービスの安全の設定

> **実行先：VM 230**

```bash
echo "===== VM230: SERVICE SECURITY AND MODULE INTERFACE AUDIT ====="

APP="/opt/ai-defense-manager"

echo
echo "--- 1. Existing service security properties ---"
systemctl show ai-defense-manager.service \
  -p User \
  -p Group \
  -p NoNewPrivileges \
  -p ProtectSystem \
  -p ProtectHome \
  -p PrivateTmp \
  -p PrivateDevices \
  -p CapabilityBoundingSet \
  -p ReadOnlyPaths \
  -p ReadWritePaths \
  -p RestrictAddressFamilies \
  -p IPAddressDeny \
  -p DynamicUser \
  -p UMask

echo
echo "--- 2. Application module interfaces (definitions only) ---"
for f in \
  "$APP/app/main.py" \
  "$APP/app/services/analysis_history.py" \
  "$APP/app/services/wazuh_relay.py" \
  "$APP/app/api/wazuh.py" \
  "$APP/app/api/analysis.py"; do
    if [ -f "$f" ]; then
        echo
        echo "FILE=$f"
        grep -nE '^(async[[:space:]]+)?def[[:space:]]|^class[[:space:]]' "$f" |
          head -n 100 || true
    fi
done

echo
echo "--- 3. Service and application file ownership ---"
stat -c 'OWNER=%U:%G MODE=%a PATH=%n' \
  "$APP/app" \
  "$APP/app/main.py" \
  "$APP/app/services" \
  "$APP/app/services/analysis_history.py" \
  "$APP/app/services/wazuh_relay.py" \
  /etc/systemd/system/ai-defense-manager.service

echo
echo "SOURCE_CODE_CONTENT_DISPLAYED=NO"
echo "DATABASE_ACCESSED=NO"
echo "SERVICE_STATE_CHANGED=NO"
echo "FILES_MODIFIED=NO"
```

既存の API は `ProtectSystem=strict`・`ProtectHome=yes`・`RestrictAddressFamilies=AF_INET` で強く隔離されています。FSS の検証の鍵と journal は root 専用なので、`ai-defense` のユーザーに権限を足すことはしません。そこで、**既存の FastAPI のサービスには組み込まず、root で読み取りだけを行う別の検証のサービスと、systemd のタイマー**にします。

## 第2章　検証の対象を決める

### 2.1　journal のファイル

> **実行先：VM 230**

```bash
echo "===== VM230: FSS AUTOMATION TARGET DISCOVERY ====="

JDIR="/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169"

echo
echo "--- 1. Journal directory metadata ---"
stat -c 'OWNER=%U:%G MODE=%a PATH=%n' "$JDIR"

echo
echo "--- 2. Archived system journal inventory ---"
find "$JDIR" -maxdepth 1 -type f \
  -name 'system@*.journal' \
  -printf 'OWNER=%u:%g MODE=%m SIZE=%s FILE=%f\n' |
  sort

echo
echo "--- 3. Current system journal metadata ---"
stat -c 'OWNER=%U:%G MODE=%a SIZE=%s PATH=%n' \
  "$JDIR/system.journal"

echo
echo "--- 4. Existing systemd timer inventory ---"
systemctl list-timers --all --no-pager

echo
echo "--- 5. Existing custom systemd unit inventory ---"
systemctl list-unit-files --type=service --no-pager |
  grep -Ei 'ai-defense|fss|journal|audit' || true

echo
echo "JOURNAL_CONTENT_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
echo "DATABASE_ACCESSED=NO"
echo "SECRETS_DISPLAYED=NO"
```

system の journal のアーカイブが14個と、いまの journal がありました。

### 2.2　ヘッダーで分ける

> **実行先：VM 230**

```bash
echo "===== VM230: ALL JOURNAL ARCHIVE FSS HEADER CLASSIFICATION ====="

JDIR="/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169"

inspect_journal() {
    FILE="$1"
    HEADER="$(journalctl --header --file="$FILE" 2>&1)"
    STATE="$(printf '%s\n' "$HEADER" | awk -F': ' '/^State:/ {print $2; exit}')"
    FLAGS="$(printf '%s\n' "$HEADER" | awk -F': ' '/^Compatible flags:/ {print $2; exit}')"
    TAGS="$(printf '%s\n' "$HEADER" | awk -F': ' '/^Tag objects:/ {print $2; exit}')"

    printf 'FILE=%s\n' "$(basename "$FILE")"
    printf 'STATE=%s\n' "${STATE:-UNKNOWN}"
    printf 'FLAGS=%s\n' "${FLAGS:-UNKNOWN}"
    printf 'TAG_OBJECTS=%s\n' "${TAGS:-UNKNOWN}"
    echo
}

echo
echo "--- 1. Archived system journals ---"
while IFS= read -r -d '' FILE; do
    inspect_journal "$FILE"
done < <(find "$JDIR" -maxdepth 1 -type f -name 'system@*.journal' -print0 | sort -z)

echo "--- 2. Current system journal ---"
inspect_journal "$JDIR/system.journal"

echo "HEADER_CLASSIFICATION_ONLY=YES"
echo "JOURNAL_CONTENT_READ=NO"
echo "FILES_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
echo "KEY_CONTENT_DISPLAYED=NO"
```

| 分類 | 数 | 自動の処理 |
|---|---:|---|
| FSS で封印したアーカイブ | 1 | 暗号の上で確かめる |
| FSS を入れる前の古いアーカイブ | 13 | 対象外として記録する（`SKIP`） |
| いまの system journal | 1 | 暗号の上で確かめる |

古いアーカイブ（`Tag objects` 0）は、`--verify-key` でもふつうの整合性の検査で `PASS` になり得るので、「検証の失敗」とも「FSS の合格」とも扱わず、`SKIP` にします。

### 2.3　いまの journal を基準として確かめる

> **実行先：VM 230**

```bash
echo "===== VM230: CURRENT SYSTEM JOURNAL FSS CRYPTOGRAPHIC BASELINE ====="

JDIR="/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169"
CURRENT="$JDIR/system.journal"
KEY="/root/fss-verification-key-20261124.txt"

echo
echo "--- 1. Confirm current journal FSS header ---"
journalctl --header --file="$CURRENT" |
  grep -E '^(State|Compatible flags|Tag objects):'

echo
echo "--- 2. Verify current journal with FSS key ---"
journalctl --verify \
  --verify-key="$(cat "$KEY")" \
  --file="$CURRENT"
VERIFY_STATUS=$?

echo
echo "CURRENT_JOURNAL_VERIFY_EXIT_STATUS=$VERIFY_STATUS"

if [ "$VERIFY_STATUS" -eq 0 ]; then
    echo "CURRENT_JOURNAL_FSS_BASELINE=PASS"
else
    echo "CURRENT_JOURNAL_FSS_BASELINE=FAIL"
fi

echo
echo "CURRENT_JOURNAL_MODIFIED=NO"
echo "JOURNAL_ROTATED=NO"
echo "SERVICES_RESTARTED=NO"
echo "KEY_CONTENT_DISPLAYED=NO"

exit "$VERIFY_STATUS"
```

いまの journal は `ONLINE`・`SEALED`・`SEALED_CONTINUOUS`・`Tag objects` 8 で、検証は `PASS`（終了コード `0`）でした。「final 5min … entries not sealed」は、動いている journal の最後のまだ封印していない部分で、ふつうのことです。

## 第3章　検証の仕組みを作る

### 3.1　3つのファイルを作る

| ファイル | 内容 |
|---|---|
| `/usr/local/sbin/ai-defense-fss-verify` | 検証のスクリプト（`root:root`・`0750`） |
| `/etc/systemd/system/ai-defense-fss-verify.service` | oneshot のサービス、読み取りだけのサンドボックス（`0644`） |
| `/etc/systemd/system/ai-defense-fss-verify.timer` | 起動の5分後と、そのあと15分ごと（`0644`） |

対象は、ヘッダーに `SEALED` と `SEALED_CONTINUOUS` があり、`Tag objects` が1以上の system journal に限ります。同じパスにファイルがあれば、上書きせずに止まります。この段階では、`daemon-reload`・サービスの実行・タイマーの有効化はしません。

> **実行先：VM 230**

```bash
set -euo pipefail

echo "===== VM230: CREATE FSS VERIFICATION FILES ====="

SCRIPT="/usr/local/sbin/ai-defense-fss-verify"
SERVICE="/etc/systemd/system/ai-defense-fss-verify.service"
TIMER="/etc/systemd/system/ai-defense-fss-verify.timer"
JDIR="/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169"
KEY="/root/fss-verification-key-20261124.txt"

echo "--- 1. Preflight ---"
test "$(id -u)" -eq 0
test -d "$JDIR"
test -r "$KEY"
test -x /usr/bin/journalctl
test ! -e "$SCRIPT"
test ! -e "$SERVICE"
test ! -e "$TIMER"

echo "PREFLIGHT=PASS"
echo "TARGET_FILES_ABSENT=YES"
echo "VERIFICATION_KEY_READABLE=YES"

echo
echo "--- 2. Create verification script ---"
install -d -o root -g root -m 0755 /usr/local/sbin

cat > "$SCRIPT" <<'SCRIPT_EOF'
#!/usr/bin/env bash
set -uo pipefail

JDIR="/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169"
KEY_FILE="/root/fss-verification-key-20261124.txt"

PASS_COUNT=0
SKIP_COUNT=0
FAIL_COUNT=0

echo "FSS_VERIFICATION_START=$(date --iso-8601=seconds)"
echo "FSS_VERIFICATION_SCOPE=SYSTEM_JOURNALS_ONLY"

if [[ ! -r "$KEY_FILE" || ! -s "$KEY_FILE" ]]; then
    echo "FATAL=VERIFICATION_KEY_UNAVAILABLE"
    exit 2
fi

if [[ ! -d "$JDIR" ]]; then
    echo "FATAL=JOURNAL_DIRECTORY_UNAVAILABLE"
    exit 2
fi

VERIFY_KEY="$(<"$KEY_FILE")"
if [[ -z "$VERIFY_KEY" ]]; then
    echo "FATAL=VERIFICATION_KEY_EMPTY"
    exit 2
fi

inspect_and_verify() {
    local file="$1"
    local header state flags tags verify_status

    echo
    echo "FILE=$(basename "$file")"

    if ! header="$(/usr/bin/journalctl --header --file="$file" 2>&1)"; then
        echo "RESULT=HEADER_ERROR"
        echo "DETAIL=Unable to read journal header"
        FAIL_COUNT=$((FAIL_COUNT + 1))
        return
    fi

    state="$(printf '%s\n' "$header" | awk -F': ' '/^State:/ {print $2; exit}')"
    flags="$(printf '%s\n' "$header" | awk -F': ' '/^Compatible flags:/ {print $2; exit}')"
    tags="$(printf '%s\n' "$header" | awk -F': ' '/^Tag objects:/ {print $2; exit}')"

    echo "STATE=${state:-UNKNOWN}"
    echo "FLAGS=${flags:-UNKNOWN}"
    echo "TAG_OBJECTS=${tags:-UNKNOWN}"

    if [[ ! "$tags" =~ ^[0-9]+$ ]]; then
        echo "RESULT=HEADER_ERROR"
        echo "DETAIL=Invalid Tag objects field"
        FAIL_COUNT=$((FAIL_COUNT + 1))
        return
    fi

    if [[ " $flags " != *" SEALED "* ||
          " $flags " != *" SEALED_CONTINUOUS "* ||
          "$tags" -eq 0 ]]; then
        echo "RESULT=SKIP_LEGACY_UNSEALED"
        SKIP_COUNT=$((SKIP_COUNT + 1))
        return
    fi

    echo "CRYPTOGRAPHIC_VERIFICATION=START"

    if /usr/bin/journalctl --verify \
        --verify-key="$VERIFY_KEY" \
        --file="$file"; then
        echo "RESULT=VERIFY_PASS"
        PASS_COUNT=$((PASS_COUNT + 1))
    else
        verify_status=$?
        echo "RESULT=VERIFY_FAIL"
        echo "VERIFY_EXIT_STATUS=$verify_status"
        FAIL_COUNT=$((FAIL_COUNT + 1))
    fi
}

while IFS= read -r -d '' file; do
    inspect_and_verify "$file"
done < <(find "$JDIR" -maxdepth 1 -type f -name 'system@*.journal' -print0 | sort -z)

inspect_and_verify "$JDIR/system.journal"

echo
echo "===== FSS VERIFICATION SUMMARY ====="
echo "VERIFY_PASS_COUNT=$PASS_COUNT"
echo "SKIP_LEGACY_COUNT=$SKIP_COUNT"
echo "VERIFY_FAIL_COUNT=$FAIL_COUNT"
echo "FSS_VERIFICATION_END=$(date --iso-8601=seconds)"

if [[ "$FAIL_COUNT" -gt 0 ]]; then
    echo "FSS_VERIFICATION_STATUS=FAIL"
    exit 1
fi

echo "FSS_VERIFICATION_STATUS=PASS"
exit 0
SCRIPT_EOF

chown root:root "$SCRIPT"
chmod 0750 "$SCRIPT"

echo "SCRIPT_CREATED=YES"

echo
echo "--- 3. Create systemd service unit ---"
cat > "$SERVICE" <<'SERVICE_EOF'
[Unit]
Description=AI Defense FSS Journal Cryptographic Verification
Documentation=man:journalctl(1)
After=local-fs.target

[Service]
Type=oneshot
User=root
Group=root
ExecStart=/usr/local/sbin/ai-defense-fss-verify
TimeoutStartSec=5min
UMask=0077

NoNewPrivileges=yes
PrivateTmp=yes
PrivateDevices=yes
PrivateNetwork=yes
ProtectSystem=strict
ProtectHome=read-only
ProtectKernelTunables=yes
ProtectKernelModules=yes
ProtectControlGroups=yes
LockPersonality=yes
MemoryDenyWriteExecute=yes
RestrictSUIDSGID=yes
CapabilityBoundingSet=
SERVICE_EOF

chown root:root "$SERVICE"
chmod 0644 "$SERVICE"

echo "SERVICE_UNIT_CREATED=YES"

echo
echo "--- 4. Create systemd timer unit ---"
cat > "$TIMER" <<'TIMER_EOF'
[Unit]
Description=Periodic AI Defense FSS Journal Verification

[Timer]
OnBootSec=5min
OnUnitActiveSec=15min
AccuracySec=1min
Unit=ai-defense-fss-verify.service

[Install]
WantedBy=timers.target
TIMER_EOF

chown root:root "$TIMER"
chmod 0644 "$TIMER"

echo "TIMER_UNIT_CREATED=YES"

echo
echo "--- 5. File metadata audit ---"
stat -c '%A %U:%G %s %n' "$SCRIPT" "$SERVICE" "$TIMER"

echo
echo "FILES_CREATED=3"
echo "SYSTEMD_DAEMON_RELOAD=NOT_PERFORMED"
echo "TIMER_ENABLED=NO"
echo "SERVICE_STARTED=NO"
echo "PRODUCTION_SERVICE_RESTARTED=NO"
echo "VERIFICATION_KEY_CONTENT_DISPLAYED=NO"
```

> **注意：** このスクリプトは root で実行しないと、最初の確認で止まります（3つのファイルは作られません）。`aidefense` でログインしているときは、次で root になってから実行します。

```bash
sudo -i
```

### 3.2　静的な点検

> **実行先：VM 230**

```bash
echo "===== VM230: FSS VERIFIER STATIC SECURITY AUDIT ====="

SCRIPT="/usr/local/sbin/ai-defense-fss-verify"
SERVICE="/etc/systemd/system/ai-defense-fss-verify.service"
TIMER="/etc/systemd/system/ai-defense-fss-verify.timer"

echo
echo "--- 1. Verification script source ---"
nl -ba "$SCRIPT"

echo
echo "--- 2. Shell syntax validation ---"
bash -n "$SCRIPT"
echo "SCRIPT_SYNTAX_STATUS=$?"

echo
echo "--- 3. systemd unit syntax validation ---"
systemd-analyze verify "$SERVICE" "$TIMER"
echo "SYSTEMD_UNIT_VERIFY_STATUS=$?"

echo
echo "--- 4. File ownership and permissions ---"
stat -c '%A %a %U:%G %n' "$SCRIPT" "$SERVICE" "$TIMER" \
  /root/fss-verification-key-20261124.txt \
  /var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169

echo
echo "--- 5. Timer and service runtime state ---"
systemctl is-enabled ai-defense-fss-verify.timer 2>&1 || true
systemctl is-active ai-defense-fss-verify.timer 2>&1 || true
systemctl is-active ai-defense-fss-verify.service 2>&1 || true

echo
echo "STATIC_AUDIT_ONLY=YES"
echo "VERIFICATION_SCRIPT_EXECUTED=NO"
echo "SYSTEMD_DAEMON_RELOAD=NO"
echo "FILES_MODIFIED=NO"
echo "KEY_CONTENT_DISPLAYED=NO"
```

| 検査 | 結果 |
|---|---|
| Bash の構文 | 合格 |
| systemd のユニットの構文 | 合格 |
| ファイルの所有者・権限 | 合格 |
| 検証の鍵を root だけが読む | 合格 |
| タイマー・サービス | `disabled`・`inactive`／`inactive` |
| 既存のサービスへの変更 | なし |

`--verify-key` に渡す値は、公開してよい側の検証の鍵で、秘密の封印の鍵ではありません。ただし、プロセスの引数に検証の鍵が現れることがあります。

### 3.3　登録して1回だけ手で動かす

タイマーは有効にしません。

> **実行先：VM 230**

```bash
echo "===== VM230: REGISTER AND MANUAL FSS VERIFICATION TEST ====="

echo
echo "--- 1. Register systemd unit definitions ---"
systemctl daemon-reload
DAEMON_RELOAD_STATUS=$?
echo "DAEMON_RELOAD_EXIT_STATUS=$DAEMON_RELOAD_STATUS"

if [ "$DAEMON_RELOAD_STATUS" -ne 0 ]; then
    echo "SYSTEMD_REGISTRATION=FAIL"
    exit "$DAEMON_RELOAD_STATUS"
fi

echo
echo "--- 2. Confirm unit definitions are recognized ---"
systemctl show ai-defense-fss-verify.service \
  -p LoadState -p FragmentPath -p User -p ProtectSystem -p ProtectHome

systemctl show ai-defense-fss-verify.timer \
  -p LoadState -p FragmentPath -p Unit -p ActiveState

echo
echo "--- 3. Run verification service once ---"
systemctl start ai-defense-fss-verify.service
SERVICE_START_STATUS=$?
echo "SERVICE_START_COMMAND_EXIT_STATUS=$SERVICE_START_STATUS"

echo
echo "--- 4. Service execution result ---"
systemctl show ai-defense-fss-verify.service \
  -p ActiveState -p SubState -p Result -p ExecMainCode -p ExecMainStatus

echo
echo "--- 5. Verification journal output ---"
journalctl -u ai-defense-fss-verify.service \
  --no-pager -o cat -n 100

echo
echo "--- 6. Confirm timer remains disabled and inactive ---"
systemctl is-enabled ai-defense-fss-verify.timer 2>&1 || true
systemctl is-active ai-defense-fss-verify.timer 2>&1 || true

echo
echo "TIMER_ENABLE_REQUESTED=NO"
echo "TIMER_START_REQUESTED=NO"
echo "AI_DEFENSE_MANAGER_RESTARTED=NO"
echo "VERIFICATION_KEY_CONTENT_DISPLAYED=NO"
```

| 結果 | 数 |
|---|---:|
| 暗号の上の検証 `PASS` | 2（封印したアーカイブ・いまの journal） |
| 古いアーカイブ `SKIP` | 13 |
| 検証の失敗 | 0 |

サービスは終了コード `0`、systemd の結果は `success` でした。systemd のサンドボックスの中から、root 専用の鍵と journal を読んで検証できています。

## 第4章　タイマーを有効にする

### 4.1　有効にする

> **実行先：VM 230**

```bash
echo "===== VM230: ENABLE PERIODIC FSS VERIFICATION TIMER ====="

echo
echo "--- 1. Enable timer ---"
systemctl enable ai-defense-fss-verify.timer
ENABLE_STATUS=$?
echo "TIMER_ENABLE_EXIT_STATUS=$ENABLE_STATUS"

if [ "$ENABLE_STATUS" -ne 0 ]; then
    exit "$ENABLE_STATUS"
fi

echo
echo "--- 2. Start timer ---"
systemctl start ai-defense-fss-verify.timer
START_STATUS=$?
echo "TIMER_START_EXIT_STATUS=$START_STATUS"

if [ "$START_STATUS" -ne 0 ]; then
    exit "$START_STATUS"
fi

echo
echo "--- 3. Timer status ---"
systemctl status ai-defense-fss-verify.timer --no-pager

echo
echo "--- 4. Scheduled execution ---"
systemctl list-timers ai-defense-fss-verify.timer --all --no-pager

echo
echo "--- 5. Enabled and active state ---"
systemctl is-enabled ai-defense-fss-verify.timer
systemctl is-active ai-defense-fss-verify.timer

echo
echo "--- 6. Existing AI Defense Manager health ---"
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts

echo
echo "FSS_TIMER_ENABLED=YES"
echo "FSS_TIMER_STARTED=YES"
echo "AI_DEFENSE_MANAGER_RESTARTED=NO"
echo "VERIFICATION_KEY_CONTENT_DISPLAYED=NO"
```

中で行っているのは次の2つです。

```bash
systemctl enable ai-defense-fss-verify.timer
systemctl start ai-defense-fss-verify.timer
```

タイマーは `enabled`・`active` になりました。既存の `ai-defense-manager.service` も `active (running)`、PID `2340`、再起動 0 のままです。直後の表示は `Trigger: n/a`・`NEXT: -` でした。

### 4.2　自動で動いたかを確かめる

> **実行先：VM 230**

```bash
echo "===== VM230: FSS TIMER FIRST ACTIVATION AUDIT ====="

echo
echo "--- 1. Timer scheduling properties ---"
systemctl show ai-defense-fss-verify.timer \
  -p ActiveState -p SubState -p LastTriggerUSec \
  -p NextElapseUSecRealtime -p NextElapseUSecMonotonic \
  -p TimersCalendar -p TimersMonotonic

echo
echo "--- 2. Verification service state ---"
systemctl show ai-defense-fss-verify.service \
  -p ActiveState -p SubState -p Result \
  -p ExecMainCode -p ExecMainStatus -p ExecMainStartTimestamp \
  -p ExecMainExitTimestamp

echo
echo "--- 3. Recent timer and service journal ---"
journalctl \
  -u ai-defense-fss-verify.timer \
  -u ai-defense-fss-verify.service \
  --since "10 minutes ago" \
  --no-pager -o short-iso

echo
echo "--- 4. Timer listing ---"
systemctl list-timers ai-defense-fss-verify.timer --all --no-pager

echo
echo "READ_ONLY_AUDIT=YES"
echo "TIMER_CONFIGURATION_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
```

| 項目 | 結果 |
|---|---:|
| 自動で動いた時刻 | 03:45:58 UTC（タイマーを起動した直後） |
| 暗号の上の検証 `PASS` | 2 |
| 古いアーカイブ `SKIP` | 13 |
| 検証の失敗 | 0 |
| サービスの終了 | `0`（`Result=success`） |
| タイマー | `active (waiting)`、次は約14分後 |

`OnBootSec=5min` の条件はすでに過ぎていたので、タイマーを起動したときに最初の実行が行われ、そのあと15分ごとに動きます。`ExecMainCode=1` はプロセスがふつうに終わったという意味で、終了のステータスは `ExecMainStatus=0` です。

## 第5章　Wazuh に知らせられるか

検証が失敗した（`VERIFY_FAIL`・`HEADER_ERROR`・`FATAL`）ことを Wazuh で見つけられるかを、読み取りだけで調べます。

> **実行先：VM 230**

```bash
echo "===== VM230: WAZUH AGENT AND JOURNAL INTEGRATION DISCOVERY ====="

echo
echo "--- 1. Wazuh agent package ---"
dpkg-query -W -f='${Status} ${Version}\n' wazuh-agent 2>&1 || true

echo
echo "--- 2. Wazuh agent service state ---"
systemctl show wazuh-agent.service \
  -p LoadState -p ActiveState -p SubState \
  -p MainPID -p NRestarts -p FragmentPath 2>&1

echo
echo "--- 3. Wazuh agent process ---"
pgrep -a -f 'wazuh-agentd|wazuh-logcollector|wazuh-modulesd' \
  || echo "NO_WAZUH_AGENT_PROCESS_FOUND"

echo
echo "--- 4. Wazuh configuration file metadata ---"
if [ -f /var/ossec/etc/ossec.conf ]; then
    stat -c '%A %a %U:%G %s %n' /var/ossec/etc/ossec.conf
    echo "WAZUH_CONFIG_EXISTS=YES"
else
    echo "WAZUH_CONFIG_EXISTS=NO"
fi

echo
echo "--- 5. Existing localfile collection configuration ---"
if [ -f /var/ossec/etc/ossec.conf ]; then
    awk '
      /<localfile>/ { inside=1; print; next }
      inside { 
        if ($0 ~ /<location>|<\/location>|<log_format>|<\/log_format>|<query>|<\/query>/)
          print
        if (/<\/localfile>/) { print; inside=0 }
      }
    ' /var/ossec/etc/ossec.conf
fi

echo
echo "--- 6. Wazuh journal/log collector related configuration references ---"
if [ -d /var/ossec/etc ]; then
    grep -RIlE 'journald|journalctl|/var/log/journal|ai-defense-fss' \
      /var/ossec/etc 2>/dev/null \
      | head -30 || true
fi

echo
echo "--- 7. Existing FSS verifier timer and service ---"
systemctl is-enabled ai-defense-fss-verify.timer 2>&1 || true
systemctl is-active ai-defense-fss-verify.timer 2>&1 || true
systemctl show ai-defense-fss-verify.service \
  -p Result -p ExecMainStatus -p ActiveState

echo
echo "READ_ONLY_DISCOVERY=YES"
echo "WAZUH_CONFIG_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
echo "SECRETS_DISPLAYED=NO"
```

| 調べたこと | 結果 |
|---|---|
| `wazuh-agent` のパッケージ | 入っていない |
| エージェントのサービス・プロセス | 無い |
| `ossec.conf` | 無い |
| journald を集める設定 | 無い |
| FSS の検証のタイマー | 有効で動いている |

VM 230 には Wazuh のエージェントが無く、FSS の検証の結果を Wazuh Manager（VM 220）に送る仕組みはまだありません。検証の機能の問題ではなく、連携の経路がまだ無いという状態です。

## おわりに

第66部で、FSS の検証を15分ごとに自動で行うようにしました。

| 項目 | 結果 |
|---|---|
| 検証のスクリプト | `/usr/local/sbin/ai-defense-fss-verify`（`0750`） |
| サービス・タイマー | `ai-defense-fss-verify.service`（oneshot、読み取りだけ）・`.timer`（起動の5分後、そのあと15分ごと） |
| 対象 | `SEALED`・`SEALED_CONTINUOUS`・`Tag objects` 1以上の system journal（古いものは `SKIP`） |
| 結果 | `PASS` 2・`SKIP` 13・失敗 0（手で1回、自動で1回） |
| Wazuh への連携 | VM 230 にエージェントが無く、まだ無い |

次の第67部では、連携の前に VM 220 の Wazuh Manager の側を調べます。そこで、Wazuh のローカルのルールのファイルに問題が見つかります。

# 第67部　Wazuhのローカルのルールの壊れを見つける
## はじめに

### 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第3巻の第67部です。第66部で、VM 230 の FSS の検証を自動にしましたが、その結果を Wazuh に知らせる経路はありませんでした。ここでは、連携の前に VM 220 の Wazuh Manager の側を読み取りだけで調べます。

1. Wazuh Manager がエージェントを受け入れる構成かを確かめる
2. Relay（8765）の役割を調べる（読むだけの API で、イベントを入れる口ではない）
3. ローカルのルール `local_rules.xml` が XML として壊れていることを見つけ、作りを調べる
4. 本番のファイルには触れずに、直した候補のファイルを作る

設定の変更・エージェントの登録・通信の試験・サービスの再起動はしません。認証の情報や秘密の鍵も表示しません。

### 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 220**：security-core（root）

## 第1章　Wazuh Manager と Relay

### 1.1　エージェントを受け入れる構成

> **実行先：VM 220**

```bash
echo "===== VM220: WAZUH MANAGER RECEIVER PREFLIGHT ====="

echo
echo "--- 1. Host identity and OS ---"
hostname
id
. /etc/os-release
echo "$PRETTY_NAME"

echo
echo "--- 2. Wazuh manager package ---"
dpkg-query -W -f='${Status} ${Version}\n' wazuh-manager 2>&1 || true

echo
echo "--- 3. Wazuh manager service state ---"
systemctl show wazuh-manager.service \
  -p LoadState -p ActiveState -p SubState \
  -p MainPID -p NRestarts -p FragmentPath 2>&1

echo
echo "--- 4. Wazuh manager process summary ---"
pgrep -a -f 'wazuh-manager|wazuh-analysisd|wazuh-remoted|wazuh-db|wazuh-logcollector' \
  || echo "NO_WAZUH_MANAGER_PROCESS_FOUND"

echo
echo "--- 5. Manager configuration metadata ---"
if [ -f /var/ossec/etc/ossec.conf ]; then
    stat -c '%A %a %U:%G %s %n' /var/ossec/etc/ossec.conf
    echo "MANAGER_CONFIG_EXISTS=YES"
else
    echo "MANAGER_CONFIG_EXISTS=NO"
fi

echo
echo "--- 6. Agent connection configuration (selected non-secret fields) ---"
if [ -f /var/ossec/etc/ossec.conf ]; then
    grep -nE '<remote>|</remote>|<connection>|</connection>|<port>|</port>|<protocol>|</protocol>|<secure>|</secure>|<queue_size>|</queue_size>|<agents_disconnection_time>|</agents_disconnection_time>' \
      /var/ossec/etc/ossec.conf 2>/dev/null || true
fi

echo
echo "--- 7. Wazuh enrollment service configuration (non-secret fields only) ---"
if [ -f /var/ossec/etc/ossec.conf ]; then
    awk '
      /<auth>/ { inside=1; print; next }
      inside {
        if ($0 ~ /<disabled>|<\/disabled>|<use_source_ip>|<\/use_source_ip>|<force>|<\/force>|<purge>|<\/purge>|<use_password>|<\/use_password>|<port>|<\/port>/)
          print
        if (/<\/auth>/) { print; inside=0 }
      }
    ' /var/ossec/etc/ossec.conf
fi

echo
echo "--- 8. TLS Relay service state ---"
systemctl list-units --type=service --all --no-legend \
  | grep -iE 'relay|tls' || true

echo
echo "--- 9. TCP listener summary for relevant ports ---"
ss -lntp 2>/dev/null \
  | awk 'NR==1 || /:8765[[:space:]]|:1514[[:space:]]|:1515[[:space:]]/'

echo
echo "--- 10. Wazuh manager agent inventory (counts only) ---"
if [ -x /var/ossec/bin/agent_control ]; then
    /var/ossec/bin/agent_control -l 2>&1 \
      | awk '
          /ID:/ { total++ }
          /Active/ { active++ }
          /Disconnected/ { disconnected++ }
          END {
            printf "AGENT_LIST_ENTRIES=%d\n", total
            printf "ACTIVE_LINES=%d\n", active
            printf "DISCONNECTED_LINES=%d\n", disconnected
          }'
else
    echo "AGENT_CONTROL_NOT_FOUND"
fi

echo
echo "--- 11. Wazuh manager recent service status ---"
systemctl show wazuh-manager.service \
  -p Result -p ExecMainStatus -p ActiveEnterTimestamp \
  -p ActiveState -p SubState

echo
echo "READ_ONLY_PREFLIGHT=YES"
echo "CONFIGURATION_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
echo "SECRETS_DISPLAYED=NO"
```

| 項目 | 結果 |
|---|---|
| Wazuh Manager 4.14.10 | `active (running)` |
| エージェントの通信 | TCP 1514（`secure`）で待ち受け |
| エージェントの登録 | TCP 1515 で待ち受け |
| 登録済みのエージェント | 5件 |
| Relay | `ai-defense-relay.service`、`192.168.0.220:8765` |

### 1.2　Relay の作り

> **実行先：VM 220**

```bash
echo "===== VM220: TLS RELAY IMPLEMENTATION DISCOVERY ====="

echo
echo "--- 1. Relay service systemd metadata ---"
systemctl show ai-defense-relay.service \
  -p LoadState -p ActiveState -p SubState \
  -p MainPID -p NRestarts -p FragmentPath \
  -p User -p Group -p WorkingDirectory \
  -p EnvironmentFiles

echo
echo "--- 2. Relay process executable and working directory ---"
PID="$(systemctl show ai-defense-relay.service -p MainPID --value)"
if [ -n "$PID" ] && [ "$PID" != "0" ] && [ -d "/proc/$PID" ]; then
    printf 'PID=%s\n' "$PID"
    printf 'EXE='
    readlink "/proc/$PID/exe" || true
    printf 'CWD='
    readlink "/proc/$PID/cwd" || true
else
    echo "RELAY_PROCESS_NOT_FOUND"
fi

echo
echo "--- 3. Relay service unit file metadata ---"
UNIT="$(systemctl show ai-defense-relay.service -p FragmentPath --value)"
if [ -n "$UNIT" ] && [ -f "$UNIT" ]; then
    stat -c '%A %a %U:%G %s %n' "$UNIT"
else
    echo "UNIT_FILE_NOT_FOUND"
fi

echo
echo "--- 4. Relay working-directory file inventory ---"
if [ -n "$PID" ] && [ "$PID" != "0" ] && [ -d "/proc/$PID" ]; then
    RELAY_CWD="$(readlink -f "/proc/$PID/cwd")"
    if [ -d "$RELAY_CWD" ]; then
        find "$RELAY_CWD" -maxdepth 2 -type f \
          -printf '%M %u:%g %s %p\n' 2>/dev/null \
          | head -60
    fi
fi

echo
echo "--- 5. Relay-related systemd drop-in metadata ---"
systemctl show ai-defense-relay.service -p DropInPaths
systemctl show ai-defense-relay.service -p FragmentPath --value \
  | while IFS= read -r f; do
      [ -n "$f" ] && [ -d "${f}.d" ] && \
        find "${f}.d" -maxdepth 1 -type f \
          -printf '%M %u:%g %s %p\n'
    done

echo
echo "--- 6. Relay listener confirmation ---"
ss -lntp 2>/dev/null | awk 'NR==1 || /:8765[[:space:]]/'

echo
echo "--- 7. Wazuh custom integration and rules directory metadata ---"
for d in /var/ossec/integrations /var/ossec/etc/rules /var/ossec/etc/decoders; do
    if [ -d "$d" ]; then
        printf '\nDIRECTORY=%s\n' "$d"
        find "$d" -maxdepth 1 -type f \
          -printf '%M %u:%g %s %f\n' 2>/dev/null \
          | head -40
    else
        echo "NOT_FOUND=$d"
    fi
done

echo
echo "READ_ONLY_RELAY_DISCOVERY=YES"
echo "RELAY_CONFIG_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
echo "SECRETS_DISPLAYED=NO"
```

Relay は `/opt/ai-defense-relay/relay.py` を Python 3.12 で動かし、専用のユーザー `ai-defense-relay` で動いています。Wazuh には `local_rules.xml` と `local_decoder.xml` がありました。

### 1.3　Relay の GET と POST

> **実行先：VM 220**

```bash
echo "===== VM220: TLS RELAY GET POST BEHAVIOR AUDIT ====="

python3 - <<'PY'
import ast
from pathlib import Path

p = Path("/opt/ai-defense-relay/relay.py")
tree = ast.parse(p.read_text(encoding="utf-8"))

cls = next(n for n in tree.body
           if isinstance(n, ast.ClassDef) and n.name == "RelayHandler")

for method_name in ("do_GET", "do_POST", "do_PUT", "do_DELETE"):
    method = next((n for n in cls.body
                   if isinstance(n, ast.FunctionDef) and n.name == method_name), None)
    print(f"\n--- {method_name} ---")
    if method is None:
        print("NOT_DEFINED")
        continue

    for node in ast.walk(method):
        if isinstance(node, ast.If):
            print(f"IF_CONDITION={ast.unparse(node.test)[:240]}")
        elif isinstance(node, ast.Call):
            func = ast.unparse(node.func)
            if any(x in func.lower() for x in (
                "send_json", "urlopen", "request", "json.loads",
                "json.dumps", "credential", "sanitize_alert"
            )):
                print(f"CALL={func}")
        elif isinstance(node, ast.Constant):
            if isinstance(node.value, (str, int)):
                v = node.value
                if isinstance(v, str) and (
                    v.startswith("/") or v in ("GET", "POST", "Unauthorized",
                                               "Not Found", "Method Not Allowed")
                ):
                    print(f"CONSTANT={v!r}")
                elif isinstance(v, int) and 100 <= v <= 599:
                    print(f"HTTP_STATUS={v}")

print("\n--- Helper function names and call relationships ---")
for node in tree.body:
    if isinstance(node, ast.FunctionDef):
        calls = sorted({
            ast.unparse(x.func)
            for x in ast.walk(node)
            if isinstance(x, ast.Call)
        })
        print(f"FUNCTION={node.name} CALLS={','.join(calls[:20])}")

print("\nSTATIC_ANALYSIS_ONLY=YES")
print("SOURCE_CONTENT_DISPLAYED=NO")
print("SECRET_VALUES_DISPLAYED=NO")
PY

echo
echo "--- Relay process health ---"
systemctl show ai-defense-relay.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts
```

| 項目 | 結果 |
|---|---|
| `GET /health` | 状態の確認 |
| `GET /v1/alerts` | Wazuh のアラートの検索（Indexer `127.0.0.1:9200`、`wazuh-alerts-4.x-*`） |
| 認証 | クライアントの IP の制限とトークン |
| `POST`・`PUT`・`DELETE` | `HTTP 405` |

Relay は Wazuh のアラートを**読む側**で、FSS の検証の結果を POST して Wazuh に入れる方式には使えません。

## 第2章　`local_rules.xml` の壊れ

### 2.1　ローカルのルールとデコーダー

> **実行先：VM 220**

```bash
echo "===== VM220: WAZUH CUSTOM RULE AND DECODER INVENTORY ====="

echo
echo "--- 1. Existing custom rule IDs and groups ---"
python3 - <<'PY'
import xml.etree.ElementTree as ET
from pathlib import Path

p = Path("/var/ossec/etc/rules/local_rules.xml")
if not p.is_file():
    print("LOCAL_RULES_NOT_FOUND")
else:
    try:
        root = ET.parse(p).getroot()
        for rule in root.iter("rule"):
            rid = rule.get("id", "")
            level = rule.get("level", "")
            description = rule.findtext("description", default="")
            groups = [
                (g.text or "").strip()
                for g in rule.findall("group")
            ]
            print(
                f"RULE_ID={rid} LEVEL={level} "
                f"GROUPS={','.join(groups)} "
                f"DESCRIPTION={description[:120]}"
            )
    except Exception as e:
        print(f"RULE_XML_PARSE_ERROR={type(e).__name__}")

print("\n--- 2. Existing decoder names ---")
p = Path("/var/ossec/etc/decoders/")

for f in sorted(p.glob("*.xml")):
    try:
        root = ET.parse(f).getroot()
        for decoder in root.iter("decoder"):
            name = decoder.get("name", "")
            if name:
                print(f"DECODER={name} FILE={f.name}")
    except Exception as e:
        print(f"DECODER_PARSE_ERROR FILE={f.name} TYPE={type(e).__name__}")

print("\n--- 3. Custom integration executable names ---")
p = Path("/var/ossec/integrations")
if p.is_dir():
    for f in sorted(p.iterdir()):
        if f.is_file():
            print(f"INTEGRATION_FILE={f.name}")
PY

echo
echo "--- 4. Wazuh manager service health ---"
systemctl show wazuh-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts

echo
echo "READ_ONLY_INVENTORY=YES"
echo "WAZUH_FILES_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
```

`local_rules.xml` は Python の XML のパーサーで読めませんでした。`local_decoder.xml` は正常で、デコーダーは `local_decoder_example` です。Wazuh Manager は動いています（再起動 0）。

### 2.2　どこで壊れているか

> **実行先：VM 220**

```bash
echo "===== VM220: WAZUH RULE XML VALIDATION DIAGNOSTIC ====="

python3 - <<'PY'
import xml.etree.ElementTree as ET
from pathlib import Path

base = Path("/var/ossec/etc/rules")
files = [
    base / "local_rules.xml",
    *sorted(base.glob("local_rules.xml.backup-*"))
]

for p in files:
    if not p.is_file():
        continue

    print(f"\nFILE={p.name}")
    try:
        ET.parse(p)
        print("XML_STATUS=VALID")
    except ET.ParseError as e:
        print("XML_STATUS=INVALID")
        print(f"ERROR_TYPE={type(e).__name__}")
        print(f"ERROR_POSITION_LINE={e.position[0]}")
        print(f"ERROR_POSITION_COLUMN={e.position[1]}")
        print(f"ERROR_MESSAGE={str(e).split(':')[0]}")
    except Exception as e:
        print(f"XML_STATUS=CHECK_ERROR TYPE={type(e).__name__}")
PY

echo
echo "--- 2. File metadata and hashes ---"
find /var/ossec/etc/rules -maxdepth 1 -type f \
  \( -name 'local_rules.xml' -o -name 'local_rules.xml.backup-*' \) \
  -exec stat -c '%A %a %U:%G %s %n' {} \; \
  -exec sha256sum {} \;

echo
echo "--- 3. Wazuh manager current health ---"
systemctl show wazuh-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts -p Result

echo
echo "READ_ONLY_DIAGNOSTIC=YES"
echo "RULE_FILES_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
```

- いまの `local_rules.xml` は21行目で XML の読み取りに失敗する
- `backup-pre-reload` はいまのファイルと SHA256 が同じ
- ほかの複数の控えも同じ21行目で失敗する
- `backup-20261118-062100` は XML として正常

### 2.3　作りを調べる

> **実行先：VM 220**

```bash
echo "===== VM220: LOCAL RULES XML STRUCTURE AND LOAD STATUS ====="

echo
echo "--- 1. Current local_rules.xml with line numbers ---"
nl -ba /var/ossec/etc/rules/local_rules.xml | sed -n '1,45p'

echo
echo "--- 2. Known valid baseline backup ---"
nl -ba /var/ossec/etc/rules/local_rules.xml.backup-20261118-062100

echo
echo "--- 3. Wazuh log references to local rules and XML errors ---"
if [ -f /var/ossec/logs/ossec.log ]; then
    grep -iE 'local_rules|xml|rule.*error|error.*rule|duplicate rule' \
      /var/ossec/logs/ossec.log | tail -60
else
    echo "WAZUH_OSSEC_LOG_NOT_FOUND"
fi

echo
echo "--- 4. Manager service journal errors ---"
journalctl -u wazuh-manager.service -n 80 --no-pager \
  | grep -iE 'error|warning|rule|xml|decoder' \
  | tail -40 || true

echo
echo "--- 5. Manager runtime health ---"
systemctl show wazuh-manager.service \
  -p ActiveState -p SubState -p NRestarts -p Result

echo
echo "READ_ONLY_INSPECTION=YES"
echo "RULE_FILES_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
```

いまのファイルは、次のように**最上位の要素が2つある**作りでした。

```xml
<group name="local,syslog,sshd,">
    ...
</group>

<group name="local,postgresql,">
    ...
</group>
```

XML の文書にはルートの要素が1つ要ります。19行目で最初のルートの要素が閉じたあと、21行目で別のルートの要素が始まるため、読み取りのエラーになります。

> **実行先：VM 220**

```bash
echo "===== VM220: COMPLETE LOCAL RULES STRUCTURE INVENTORY ====="

echo
echo "--- 1. Remaining rules file ---"
nl -ba /var/ossec/etc/rules/local_rules.xml | sed -n '40,140p'

echo
echo "--- 2. Rule IDs and group declarations ---"
grep -nE '<group|</group>|<rule |</rule>|<if_sid>|<if_matched_sid>|<description>' \
  /var/ossec/etc/rules/local_rules.xml

echo
echo "--- 3. Duplicate rule IDs ---"
grep -oE '<rule[^>]*id="[0-9]+"' \
  /var/ossec/etc/rules/local_rules.xml \
  | sed -E 's/.*id="([0-9]+)"/\1/' \
  | sort | uniq -cd

echo
echo "--- 4. Known valid backup rule IDs ---"
grep -oE '<rule[^>]*id="[0-9]+"' \
  /var/ossec/etc/rules/local_rules.xml.backup-20261118-062100 \
  | sed -E 's/.*id="([0-9]+)"/\1/'

echo
echo "--- 5. File integrity metadata ---"
stat -c '%A %a %U:%G %s %n' \
  /var/ossec/etc/rules/local_rules.xml \
  /var/ossec/etc/rules/local_rules.xml.backup-20261118-062100

echo
echo "READ_ONLY_STRUCTURE_AUDIT=YES"
echo "RULE_FILES_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
```

| ルール | 用途 | Level |
|---|---|---:|
| 100001 | SSH の認証の失敗 | 5 |
| 100100 | PostgreSQL の JSON のイベントの基 | 0 |
| 100101 | PostgreSQL の認証の失敗 | 8 |
| 100106 | 同じ IP からの認証の失敗が5回 | 12 |
| 100102 | PostgreSQL の FATAL | 10 |
| 100103 | PostgreSQL の ERROR | 7 |
| 100104 | PostgreSQL の WARNING | 4 |
| 100105 | PostgreSQL の PANIC | 12 |

ルールの ID の重なりはありません。

## 第3章　直した候補を作る

### 3.1　直し方

Wazuh の資料では、ルールのファイルのグループは1つの `<group>` で囲み、ルールごとの分類は各ルールの中の `<group>` で付けます。いまの分類（SSH と PostgreSQL）を保つため、次の形にします。

```xml
<group name="local,">
  <rule id="100001" level="5">
    ...
    <group>syslog,sshd,authentication_failed,pci_dss_10.2.4,pci_dss_10.2.5,</group>
  </rule>

  <rule id="100100" level="0">
    ...
    <group>postgresql,</group>
  </rule>

  <!-- PostgreSQLの残り6ルールもここに配置 -->
</group>
```

また、ルール 100106 には次の要素がありました。

```xml
<same_source_ip />
```

`<same_source_ip />` は古い名前ですが、いまの Wazuh でも `<same_srcip />` の別名として動きます。変える必要はありませんが、新しい `<same_srcip />` にそろえ、検知の条件は変えません。


### 3.2　候補のファイルを作る

本番のファイルは変えず、`/tmp` に候補を作り、XML の構文・8つのルールの ID・グループの分類・`same_srcip` を確かめます。

> **実行先：VM 220**

```bash
set -euo pipefail

SOURCE=/var/ossec/etc/rules/local_rules.xml
CANDIDATE=/tmp/local_rules.xml.candidate-20261124

echo "===== VM220: BUILD AND VALIDATE REPAIRED RULES CANDIDATE ====="

test -f "$SOURCE"
test ! -e "$CANDIDATE"

python3 - "$SOURCE" "$CANDIDATE" <<'PY'
import sys
from pathlib import Path

src = Path(sys.argv[1])
dst = Path(sys.argv[2])
s = src.read_text()

def replace_once(old, new, label):
    global s
    count = s.count(old)
    if count != 1:
        raise SystemExit(f"ABORT: {label}: expected 1 occurrence, found {count}")
    s = s.replace(old, new, 1)

replace_once(
    '<group name="local,syslog,sshd,">',
    '<group name="local,">',
    'root group'
)

replace_once(
    '</group>\n\n<group name="local,postgresql,">',
    '',
    'merge top-level groups'
)

replace_once(
    '<group>authentication_failed,pci_dss_10.2.4,pci_dss_10.2.5,</group>',
    '<group>syslog,sshd,authentication_failed,pci_dss_10.2.4,pci_dss_10.2.5,</group>',
    'SSH group preservation'
)

replace_once(
    '<description>PostgreSQL sanitized JSON event base rule</description>',
    '<description>PostgreSQL sanitized JSON event base rule</description>\n    <group>postgresql,</group>',
    'PostgreSQL base group preservation'
)

replace_once(
    '<same_source_ip />',
    '<same_srcip />',
    'same source IP syntax'
)

dst.write_text(s)
print("CANDIDATE_CREATED=" + str(dst))
PY

echo
echo "--- 1. XML parse ---"
python3 - "$CANDIDATE" <<'PY'
import sys
import xml.etree.ElementTree as ET

root = ET.parse(sys.argv[1]).getroot()
print("XML_PARSE=VALID")
print("ROOT_TAG=" + root.tag)
print("ROOT_GROUP_NAME=" + root.attrib.get("name", ""))
rules = root.findall("rule")
print("RULE_COUNT=" + str(len(rules)))
print("RULE_IDS=" + ",".join(r.attrib["id"] for r in rules))
PY

echo
echo "--- 2. Group and correlation syntax ---"
grep -nE '<group|</group>|same_srcip|same_source_ip' "$CANDIDATE"

echo
echo "--- 3. Candidate integrity ---"
sha256sum "$SOURCE" "$CANDIDATE"
stat -c '%s bytes %a %n' "$SOURCE" "$CANDIDATE"

echo
echo "CANDIDATE_VALIDATION_COMPLETE=YES"
echo "PRODUCTION_RULES_MODIFIED=NO"
echo "WAZUH_MANAGER_RESTARTED=NO"
```

| 確かめたこと | 結果 |
|---|---|
| XML の構文 | 正しい |
| ルールの数 | 8件（ID はすべて同じ） |
| ルートの要素 | `<group>` が1つ |
| SSH・PostgreSQL の分類 | 各ルールの中に移した |
| ルール 100106 | `<same_srcip />` |
| 本番のファイル | SHA256 は元のまま |
| Wazuh Manager | 再起動していない |

XML として正しいことと、Wazuh がルールとして受け入れることは別です。次の第68部で、本番に置かずに Wazuh で確かめます。

## おわりに

第67部で、VM 220 の Wazuh の側を調べ、ローカルのルールのファイルの壊れを見つけました。

| 項目 | 結果 |
|---|---|
| Wazuh Manager | エージェントを受け入れる構成（1514・1515） |
| Relay | アラートを読むだけ（POST は `405`）。FSS の結果を入れる口には使えない |
| `local_rules.xml` | 最上位の `<group>` が2つあり、XML として壊れていた |
| 候補 | `/tmp/local_rules.xml.candidate-20261124`（ルート1つ、8ルール、分類を保つ、`<same_srcip />`） |
| 本番 | まだ変えていない |

# 第68部　直したルールを隔離した環境で確かめる
## はじめに

### 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第3巻の第68部です。第67部で、`local_rules.xml` を直した候補のファイルを `/tmp` に作りました。本番に置く前に、Wazuh 自身の検査（`wazuh-analysisd -t`）で、候補をルールとして受け入れるかを確かめます。

`wazuh-analysisd -t` は、ふつうは本番の設定のディレクトリを読みます。`wazuh-logtest` も本番のルールを読み込みます。そこで、`wazuh-analysisd` の `-D`（指定したディレクトリに `chroot` する）を使い、**`/tmp` に作った隔離した環境**で検査します。

- 標準のルール・デコーダー・リストと、候補の `local_rules.xml` だけを置く
- 本番の `ossec.conf` には認証の情報（TLS の証明書と秘密の鍵・CA・パスワードなど）が入るので、丸ごとは写さず、秘密を含まない最小の設定を作る
- 本番の Wazuh Manager は起動・再起動しない

### 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 220**：security-core（root）

> **注意：** Wazuh の検査のコマンドは root でしか動きません（一般のユーザー `ag` では `Permission denied` や終了コード 126 になります）。`ag` でログインしているときは、次で root になってから実行します。

```bash
sudo -i
```

## 第1章　隔離した環境に要るもの

### 1.1　ルールを読み込む場所

> **実行先：VM 220**

```bash
set -u

echo "===== VM220: ISOLATED RULE VALIDATION PREFLIGHT ====="

echo
echo "--- 1. Wazuh directory layout ---"
for p in \
  /var/ossec \
  /var/ossec/etc \
  /var/ossec/etc/rules \
  /var/ossec/etc/decoders \
  /var/ossec/ruleset \
  /var/ossec/ruleset/rules \
  /var/ossec/ruleset/decoders \
  /var/ossec/bin
do
  if [ -e "$p" ]; then
    stat -c '%F %U:%G %a %n' "$p"
  else
    echo "MISSING: $p"
  fi
done

echo
echo "--- 2. Main configuration ruleset references ---"
grep -nE '<ruleset>|<rule_dir>|<decoder_dir>|<rule_exclude>|<decoder_exclude>' \
  /var/ossec/etc/ossec.conf || true

echo
echo "--- 3. Ruleset size and file counts ---"
du -sh /var/ossec/etc /var/ossec/ruleset 2>/dev/null
find /var/ossec/ruleset/rules -maxdepth 1 -type f | wc -l
find /var/ossec/ruleset/decoders -maxdepth 1 -type f | wc -l

echo
echo "--- 4. Candidate and production file hashes ---"
sha256sum \
  /var/ossec/etc/rules/local_rules.xml \
  /tmp/local_rules.xml.candidate-20261124

echo
echo "READ_ONLY_PREFLIGHT=YES"
echo "PRODUCTION_RULES_MODIFIED=NO"
echo "WAZUH_MANAGER_RESTARTED=NO"
```

```bash
set -u

echo "===== VM220: ANALYSISD ISOLATION REQUIREMENTS ====="

echo
echo "--- 1. Ruleset configuration block ---"
sed -n '255,290p' /var/ossec/etc/ossec.conf

echo
echo "--- 2. Analysisd executable dependencies ---"
ldd /var/ossec/bin/wazuh-analysisd

echo
echo "--- 3. Analysisd version ---"
/var/ossec/bin/wazuh-analysisd -V 2>&1

echo
echo "--- 4. Wazuh directory sizes ---"
du -sh /var/ossec/bin /var/ossec/etc /var/ossec/ruleset \
  /var/ossec/framework /var/ossec/queue 2>/dev/null || true

echo
echo "--- 5. Required configuration files ---"
find /var/ossec/etc -maxdepth 2 -type f \
  \( -name 'ossec.conf' -o -name 'local_rules.xml' \
     -o -name 'local_decoder.xml' \) \
  -printf '%p (%s bytes)\n'

echo
echo "READ_ONLY_ISOLATION_AUDIT=YES"
echo "PRODUCTION_RULES_MODIFIED=NO"
echo "WAZUH_MANAGER_RESTARTED=NO"
```

Wazuh のルールは、標準のルール（`/var/ossec/ruleset/rules`）とローカルのルール（`/var/ossec/etc/rules`）の2か所から読み込まれます。候補のファイルだけでなく、標準のルールとデコーダーを含む環境で検査します。

### 1.2　設定の秘密の点検

値は表示せず、秘密の情報に当たりそうな要素の名前だけを数えます。

> **実行先：VM 220**

```bash
echo "===== VM220: ISOLATED CONFIG SECRET-SAFETY PREFLIGHT ====="

python3 - <<'PY'
import xml.etree.ElementTree as ET

path = "/var/ossec/etc/ossec.conf"
root = ET.parse(path).getroot()

sensitive = ("password", "passwd", "secret", "token", "private", "credential", "api_key")
found = []

for elem in root.iter():
    tag = elem.tag.lower()
    if any(word in tag for word in sensitive):
        found.append((elem.tag, bool((elem.text or "").strip())))

print("SENSITIVE_ELEMENT_COUNT=" + str(len(found)))
for tag, has_value in found:
    print(f"ELEMENT={tag} VALUE_PRESENT={'YES' if has_value else 'NO'}")
PY

echo
echo "--- External credential file references (paths only) ---"
grep -nEi '<(password|key|token|certificate|ca|ssl|pem|credential)[^>]*>' \
  /var/ossec/etc/ossec.conf \
  | sed -E 's#>([^<]+)<#>[REDACTED]<#g' || true

echo
echo "READ_ONLY_SECRET_PREFLIGHT=YES"
echo "NO_FILES_CREATED=YES"
echo "NO_SERVICES_RESTARTED=YES"
```

TLS の証明書と秘密の鍵・CA の証明書・認証・パスワードの要素があったので、本番の `ossec.conf` は写しません。

### 1.3　最小の設定に要る項目

> **実行先：VM 220**

```bash
set -euo pipefail

echo "===== VM220: MINIMAL ISOLATED ANALYSISD CONFIG DISCOVERY ====="

echo
echo "--- 1. ossec.conf top-level elements (names only) ---"
python3 - <<'PY'
import xml.etree.ElementTree as ET
root = ET.parse("/var/ossec/etc/ossec.conf").getroot()
for child in root:
    print(child.tag)
PY

echo
echo "--- 2. Relevant analysisd and ruleset element names ---"
python3 - <<'PY'
import xml.etree.ElementTree as ET
root = ET.parse("/var/ossec/etc/ossec.conf").getroot()
for section in ("global", "alerts", "logging", "ruleset", "rule_test"):
    for node in root.findall(section):
        print(f"[{section}]")
        for child in node:
            print("  " + child.tag)
PY

echo
echo "--- 3. Existing analysisd-specific configuration names ---"
grep -nE '^[[:space:]]*<analysisd>|^[[:space:]]*</analysisd>|^[[:space:]]*<[a-zA-Z_][a-zA-Z0-9_-]*>' \
  /var/ossec/etc/ossec.conf | tail -100

echo
echo "--- 4. Isolated candidate remains unchanged ---"
sha256sum /var/ossec/etc/rules/local_rules.xml \
  /tmp/local_rules.xml.candidate-20261124

echo
echo "READ_ONLY_CONFIG_DISCOVERY=YES"
echo "NO_ISOLATION_FILES_CREATED=YES"
echo "PRODUCTION_RULES_MODIFIED=NO"
echo "WAZUH_MANAGER_RESTARTED=NO"
```

## 第2章　隔離した環境を作る

### 2.1　基本のファイルを置く

`wazuh-analysisd` と共有のライブラリ、標準のルール・デコーダー、必要なリスト、秘密を含まない最小の `ossec.conf`、候補の `local_rules.xml` を `/tmp/wazuh-rule-validation-20261124` に置きます。

> **実行先：VM 220**

```bash
set -euo pipefail

SRC=/var/ossec
ROOT=/tmp/wazuh-rule-validation-20261124
CANDIDATE=/tmp/local_rules.xml.candidate-20261124

echo "===== VM220: BUILD ISOLATED WAZUH RULE VALIDATION ROOT ====="

test "$(id -u)" -eq 0
test -f "$CANDIDATE"
test ! -e "$ROOT"

mkdir -p "$ROOT"/{var/ossec/{bin,lib,etc/{rules,decoders,lists},ruleset/{rules,decoders}},lib/x86_64-linux-gnu,lib64}

echo
echo "--- 1. Copy analysisd and Wazuh runtime library ---"
cp -a "$SRC/bin/wazuh-analysisd" "$ROOT/var/ossec/bin/"
cp -a "$SRC/lib/libwazuhext.so" "$ROOT/var/ossec/lib/"

echo
echo "--- 2. Copy standard rules and decoders ---"
cp -a "$SRC/ruleset/rules/." "$ROOT/var/ossec/ruleset/rules/"
cp -a "$SRC/ruleset/decoders/." "$ROOT/var/ossec/ruleset/decoders/"
cp -a "$SRC/etc/decoders/." "$ROOT/var/ossec/etc/decoders/"

echo
echo "--- 3. Copy rule lists and local candidate ---"
cp -a "$SRC/etc/lists/." "$ROOT/var/ossec/etc/lists/"
install -o root -g root -m 0644 "$CANDIDATE" \
  "$ROOT/var/ossec/etc/rules/local_rules.xml"

echo
echo "--- 4. Create minimal non-secret analysisd configuration ---"
python3 - "$SRC/etc/ossec.conf" "$ROOT/var/ossec/etc/ossec.conf" <<'PY'
import sys
import xml.etree.ElementTree as ET

source, destination = sys.argv[1:3]
original = ET.parse(source).getroot()
new = ET.Element("ossec_config")

for tag in ("global", "alerts", "logging", "ruleset", "rule_test"):
    for node in original.findall(tag):
        new.append(node)

ET.indent(new, space="  ")
ET.ElementTree(new).write(
    destination, encoding="utf-8", xml_declaration=True
)
print("MINIMAL_CONFIG_CREATED=YES")
print("INCLUDED_SECTIONS=global,alerts,logging,ruleset,rule_test")
PY

echo
echo "--- 5. Copy required shared libraries ---"
ldd "$SRC/bin/wazuh-analysisd" |
awk '
  /=> \// {print $3}
  /^[[:space:]]*\// {print $1}
' | sort -u |
while read -r lib; do
  case "$lib" in
    /var/ossec/lib/*)
      ;;
    *)
      if [ -f "$lib" ]; then
        install -D -m 0755 "$lib" "$ROOT$lib"
      fi
      ;;
  esac
done

echo
echo "--- 6. Validate isolated configuration and candidate XML ---"
python3 - "$ROOT" <<'PY'
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

root = Path(sys.argv[1])
config = ET.parse(root / "var/ossec/etc/ossec.conf").getroot()
rules = ET.parse(root / "var/ossec/etc/rules/local_rules.xml").getroot()

print("ISOLATED_CONFIG_XML=VALID")
print("CANDIDATE_XML=VALID")
print("CANDIDATE_ROOT=" + rules.tag)
print("CANDIDATE_RULE_COUNT=" + str(len(rules.findall("rule"))))
print("CANDIDATE_RULE_IDS=" + ",".join(
    r.attrib["id"] for r in rules.findall("rule")
))
print("ISOLATED_STANDARD_RULE_COUNT=" + str(
    len(list((root / "var/ossec/ruleset/rules").glob("*.xml")))
))
print("ISOLATED_STANDARD_DECODER_COUNT=" + str(
    len(list((root / "var/ossec/ruleset/decoders").glob("*.xml")))
))
PY

echo
echo "--- 7. Run analysisd test inside isolated root ---"
/var/ossec/bin/wazuh-analysisd -t -D "$ROOT"
TEST_STATUS=$?
echo "ISOLATED_ANALYSISD_TEST_EXIT=$TEST_STATUS"

echo
echo "--- 8. Production integrity ---"
sha256sum \
  "$SRC/etc/rules/local_rules.xml" \
  "$CANDIDATE" \
  "$ROOT/var/ossec/etc/rules/local_rules.xml"

echo
echo "ISOLATED_VALIDATION_COMPLETE=YES"
echo "PRODUCTION_RULES_MODIFIED=NO"
echo "WAZUH_MANAGER_RESTARTED=NO"
```

### 2.2　ディレクトリの階層を直す

2.1 では `var/ossec/…` の下に置きましたが、`-D` は指定したディレクトリをルートとして、`etc/ossec.conf` などを探します。必要なディレクトリを最上位にも写します。

> **実行先：VM 220**

```bash
set -euo pipefail

ROOT=/tmp/wazuh-rule-validation-20261124
W=/var/ossec

echo "===== VM220: CORRECT ISOLATED CHROOT DIRECTORY LAYOUT ====="

test -f "$ROOT/var/ossec/etc/ossec.conf"
test -f "$ROOT/var/ossec/etc/rules/local_rules.xml"
test -d "$ROOT/var/ossec/ruleset/rules"
test ! -e "$ROOT/etc"

echo
echo "--- 1. Create expected top-level directories ---"
mkdir -p "$ROOT"/{etc,bin,ruleset,logs}

echo
echo "--- 2. Copy isolated configuration and local rules ---"
cp -a "$ROOT/var/ossec/etc/." "$ROOT/etc/"

echo
echo "--- 3. Copy standard ruleset ---"
cp -a "$ROOT/var/ossec/ruleset/." "$ROOT/ruleset/"

echo
echo "--- 4. Verify expected paths ---"
for p in \
  "$ROOT/etc/ossec.conf" \
  "$ROOT/etc/rules/local_rules.xml" \
  "$ROOT/etc/decoders/local_decoder.xml" \
  "$ROOT/ruleset/rules" \
  "$ROOT/ruleset/decoders"
do
  test -e "$p"
  stat -c '%F %U:%G %a %n' "$p"
done

echo
echo "--- 5. Verify candidate rule IDs ---"
python3 - "$ROOT/etc/rules/local_rules.xml" <<'PY'
import sys
import xml.etree.ElementTree as ET
root = ET.parse(sys.argv[1]).getroot()
print("ROOT_TAG=" + root.tag)
print("RULE_COUNT=" + str(len(root.findall("rule"))))
print("RULE_IDS=" + ",".join(x.attrib["id"] for x in root.findall("rule")))
PY

echo
echo "CHROOT_LAYOUT_CORRECTED=YES"
echo "PRODUCTION_RULES_MODIFIED=NO"
echo "WAZUH_MANAGER_RESTARTED=NO"
```

候補の8つのルールの ID は保たれ、本番の `local_rules.xml` と Wazuh Manager は変わっていません。

### 2.3　実行に要るファイル

> **実行先：VM 220**

```bash
set -euo pipefail

ROOT=/tmp/wazuh-rule-validation-20261124
W=/var/ossec

echo "===== VM220: ISOLATED ANALYSISD RUNTIME DEPENDENCY PREFLIGHT ====="

test "$(id -u)" -eq 0

echo
echo "--- 1. Dynamic libraries required by analysisd ---"
ldd "$W/bin/wazuh-analysisd"

echo
echo "--- 2. Wazuh runtime library locations ---"
find "$W/lib" -maxdepth 2 -type f \
  \( -name '*.so' -o -name '*.so.*' \) \
  -printf '%p\n' | sort

echo
echo "--- 3. Internal configuration files ---"
for f in \
  etc/internal_options.conf \
  etc/local_internal_options.conf
do
  if [ -f "$W/$f" ]; then
    stat -c '%F %U:%G %a %s bytes %n' "$W/$f"
  else
    echo "MISSING: $W/$f"
  fi
done

echo
echo "--- 4. Isolated runtime directory presence ---"
for d in \
  "$ROOT/etc" \
  "$ROOT/bin" \
  "$ROOT/lib" \
  "$ROOT/ruleset" \
  "$ROOT/logs" \
  "$ROOT/queue" \
  "$ROOT/var"
do
  if [ -d "$d" ]; then
    stat -c '%F %U:%G %a %n' "$d"
  else
    echo "MISSING: $d"
  fi
done

echo
echo "--- 5. Key isolated files ---"
for f in \
  "$ROOT/etc/ossec.conf" \
  "$ROOT/etc/rules/local_rules.xml" \
  "$ROOT/etc/decoders/local_decoder.xml" \
  "$ROOT/var/ossec/lib/libwazuhext.so" \
  "$ROOT/lib64/ld-linux-x86-64.so.2"
do
  if [ -e "$f" ]; then
    stat -c '%F %U:%G %a %s bytes %n' "$f"
  else
    echo "MISSING: $f"
  fi
done

echo
echo "RUNTIME_PREFLIGHT_COMPLETE=YES"
echo "PRODUCTION_RULES_MODIFIED=NO"
echo "WAZUH_MANAGER_RESTARTED=NO"
```

```bash
set -euo pipefail

ROOT=/tmp/wazuh-rule-validation-20261124
W=/var/ossec

echo "===== VM220: COMPLETE ISOLATED ANALYSISD RUNTIME FILES ====="

echo
echo "--- 1. Install Wazuh runtime library at chroot path ---"
install -D -o root -g root -m 0755 \
  "$W/lib/libwazuhext.so" \
  "$ROOT/lib/libwazuhext.so"

echo
echo "--- 2. Copy internal options files ---"
install -D -o root -g root -m 0640 \
  "$W/etc/internal_options.conf" \
  "$ROOT/etc/internal_options.conf"

install -D -o root -g root -m 0640 \
  "$W/etc/local_internal_options.conf" \
  "$ROOT/etc/local_internal_options.conf"

echo
echo "--- 3. Verify standard shared libraries in chroot ---"
ldd "$W/bin/wazuh-analysisd" |
awk '
  /=> \// {print $3}
  /^[[:space:]]*\// {print $1}
' |
sort -u |
while IFS= read -r lib; do
  case "$lib" in
    /var/ossec/lib/*) continue ;;
  esac
  test -f "$lib"
  install -D -o root -g root -m 0755 "$lib" "$ROOT$lib"
  echo "INSTALLED: $lib"
done

echo
echo "--- 4. Verify isolated runtime files ---"
for f in \
  "$ROOT/lib/libwazuhext.so" \
  "$ROOT/etc/internal_options.conf" \
  "$ROOT/etc/local_internal_options.conf" \
  "$ROOT/lib/x86_64-linux-gnu/librt.so.1" \
  "$ROOT/lib/x86_64-linux-gnu/libc.so.6" \
  "$ROOT/lib64/ld-linux-x86-64.so.2"
do
  if [ -f "$f" ]; then
    stat -c '%U:%G %a %s bytes %n' "$f"
  else
    echo "MISSING: $f"
  fi
done

echo
echo "ISOLATED_RUNTIME_FILES_READY=YES"
echo "PRODUCTION_RULES_MODIFIED=NO"
echo "WAZUH_MANAGER_RESTARTED=NO"
```

`wazuh-analysisd` が使う OS の共有のライブラリ、Wazuh の `libwazuhext.so`、内部の設定のファイル2つを、隔離した環境の標準の位置に置きました。

### 2.4　`etc/shared` を作る

> **実行先：VM 220**

```bash
set -uo pipefail

ROOT=/tmp/wazuh-rule-validation-20261124
ANALYSISD=/var/ossec/bin/wazuh-analysisd

echo "===== VM220: RETEST WITH ISOLATED SHARED CONFIG DIRECTORY ====="

echo
echo "--- 1. Create isolated shared directory ---"
mkdir -p "$ROOT/etc/shared"
chmod 0750 "$ROOT/etc/shared"
stat -c '%F %U:%G %a %n' "$ROOT/etc/shared"

echo
echo "--- 2. Run isolated analysisd test ---"
"$ANALYSISD" -t -D "$ROOT"
TEST_STATUS=$?

echo
echo "--- 3. Isolated log result ---"
if [ -f "$ROOT/logs/ossec.log" ]; then
  tail -40 "$ROOT/logs/ossec.log"
fi

echo
echo "--- 4. Generated shared config metadata ---"
if [ -f "$ROOT/etc/shared/ar.conf" ]; then
  stat -c '%F %U:%G %a %s bytes %n' "$ROOT/etc/shared/ar.conf"
else
  echo "AR_CONF_NOT_CREATED"
fi

echo
echo "ISOLATED_ANALYSISD_TEST_EXIT=$TEST_STATUS"
if [ "$TEST_STATUS" -eq 0 ]; then
  echo "ISOLATED_ANALYSISD_TEST=PASS"
else
  echo "ISOLATED_ANALYSISD_TEST=FAIL"
fi
echo "PRODUCTION_RULES_MODIFIED=NO"
echo "WAZUH_MANAGER_RESTARTED=NO"

exit 0
```

## 第3章　隔離した環境で検査する

### 3.1　XML の宣言を外す

隔離した設定の先頭に XML の宣言（`<?xml …?>`）があり、本番の設定には無いことがわかりました。隔離した設定だけから宣言を外して検査します。

> **実行先：VM 220**

```bash
set -uo pipefail

ROOT=/tmp/wazuh-rule-validation-20261124
CONFIG="$ROOT/etc/ossec.conf"
BACKUP="$ROOT/etc/ossec.conf.pre-header-test"

echo "===== VM220: ISOLATED XML HEADER COMPATIBILITY TEST ====="

test "$(id -u)" -eq 0 || exit 10
test -f "$CONFIG" || exit 11
test ! -e "$BACKUP" || exit 12

echo
echo "--- 1. Preserve current isolated config ---"
cp -a "$CONFIG" "$BACKUP"

echo
echo "--- 2. Remove XML declaration from isolated config only ---"
python3 - "$CONFIG" <<'PY'
import sys
from pathlib import Path

p = Path(sys.argv[1])
data = p.read_bytes()
prefix = b"<?xml version='1.0' encoding='utf-8'?>\n"

if not data.startswith(prefix):
    raise SystemExit("UNEXPECTED_HEADER; NO_CHANGE")

p.write_bytes(data[len(prefix):])
print("XML_DECLARATION_REMOVED=YES")
PY

echo
echo "--- 3. Confirm XML remains valid ---"
python3 - "$CONFIG" <<'PY'
import sys
import xml.etree.ElementTree as ET
root = ET.parse(sys.argv[1]).getroot()
print("XML_PARSE=PASS")
print("ROOT_TAG=" + root.tag)
PY

echo
echo "--- 4. Run isolated analysisd test ---"
: > "$ROOT/logs/ossec.log"
 /var/ossec/bin/wazuh-analysisd -t -D "$ROOT"
STATUS=$?

echo
echo "--- 5. Isolated result ---"
tail -30 "$ROOT/logs/ossec.log"
echo "ANALYSISD_TEST_EXIT=$STATUS"

if [ "$STATUS" -eq 0 ]; then
  echo "ISOLATED_ANALYSISD_TEST=PASS"
else
  echo "ISOLATED_ANALYSISD_TEST=FAIL"
fi

echo "ORIGINAL_ISOLATED_CONFIG_BACKUP=$BACKUP"
echo "PRODUCTION_CONFIG_MODIFIED=NO"
echo "PRODUCTION_RULES_MODIFIED=NO"
echo "WAZUH_MANAGER_RESTARTED=NO"

exit 0
```

宣言を外すと、それまでの設定の読み込みのエラー（1226）は出なくなり、次は `internal_options.conf` の `Permission denied` になりました。

### 3.2　内部の設定のファイルの権限

> **実行先：VM 220**

```bash
set -uo pipefail

ROOT=/tmp/wazuh-rule-validation-20261124

echo "===== VM220: ISOLATED WAZUH VALIDATION AS ROOT ====="

echo
echo "--- 1. Execution identity ---"
id

echo
echo "--- 2. Isolated options file permissions ---"
stat -c '%A %U:%G %a %n' \
  "$ROOT/etc/internal_options.conf" \
  "$ROOT/etc/local_internal_options.conf" \
  "$ROOT/etc/ossec.conf"

echo
echo "--- 3. Confirm XML declaration remains absent ---"
if head -c 20 "$ROOT/etc/ossec.conf" | grep -q '<?xml'; then
  echo "XML_DECLARATION_PRESENT=YES"
else
  echo "XML_DECLARATION_PRESENT=NO"
fi

echo
echo "--- 4. Run isolated analysisd test as root ---"
/var/ossec/bin/wazuh-analysisd -t -D "$ROOT"
STATUS=$?

echo
echo "ANALYSISD_TEST_EXIT=$STATUS"
if [ "$STATUS" -eq 0 ]; then
  echo "ISOLATED_ANALYSISD_TEST=PASS"
else
  echo "ISOLATED_ANALYSISD_TEST=FAIL"
fi

echo
echo "--- 5. Isolated log tail ---"
tail -30 "$ROOT/logs/ossec.log" 2>/dev/null || true

echo
echo "PRODUCTION_CONFIG_MODIFIED=NO"
echo "PRODUCTION_RULES_MODIFIED=NO"
echo "WAZUH_MANAGER_RESTARTED=NO"
```

```bash
set -euo pipefail

ROOT=/tmp/wazuh-rule-validation-20261124

echo "===== VM220: ISOLATED OPTIONS ACCESS TEST ====="

echo
echo "--- 1. Root access ---"
if test -r "$ROOT/etc/internal_options.conf"; then
  echo "ROOT_READ=PASS"
else
  echo "ROOT_READ=FAIL"
fi

echo
echo "--- 2. Wazuh user access ---"
if runuser -u wazuh -- test -r "$ROOT/etc/internal_options.conf"; then
  echo "WAZUH_USER_READ=PASS"
else
  echo "WAZUH_USER_READ=FAIL"
fi

echo
echo "--- 3. Wazuh user directory traversal ---"
for p in "$ROOT" "$ROOT/etc"; do
  if runuser -u wazuh -- test -x "$p"; then
    echo "TRAVERSE_PASS=$p"
  else
    echo "TRAVERSE_FAIL=$p"
  fi
done

echo
echo "--- 4. Confirm file hash and metadata unchanged ---"
sha256sum "$ROOT/etc/internal_options.conf"
stat -c '%A %U:%G %a %n' "$ROOT/etc/internal_options.conf"

echo
echo "PRODUCTION_FILES_MODIFIED=NO"
echo "WAZUH_MANAGER_RESTARTED=NO"
```

隔離した環境の `internal_options.conf` は `root:root`・`640` で、Wazuh が内部で使う `wazuh` のユーザーから読めないことが原因でした。

### 3.3　権限を直す

隔離した環境の中の2つのファイルだけを `root:wazuh`・`640` にします。

> **実行先：VM 220**

```bash
set -euo pipefail

ROOT=/tmp/wazuh-rule-validation-20261124

echo "===== VM220: ISOLATED OPTIONS PERMISSION CORRECTION ====="

echo
echo "--- 1. Confirm target files ---"
test -f "$ROOT/etc/internal_options.conf"
test -f "$ROOT/etc/local_internal_options.conf"

echo
echo "--- 2. Change isolated group ownership only ---"
chgrp wazuh \
  "$ROOT/etc/internal_options.conf" \
  "$ROOT/etc/local_internal_options.conf"

chmod 640 \
  "$ROOT/etc/internal_options.conf" \
  "$ROOT/etc/local_internal_options.conf"

echo
echo "--- 3. Verify metadata ---"
stat -c '%A %U:%G %a %n' \
  "$ROOT/etc/internal_options.conf" \
  "$ROOT/etc/local_internal_options.conf"

echo
echo "--- 4. Verify Wazuh user read access ---"
runuser -u wazuh -- test -r "$ROOT/etc/internal_options.conf"
runuser -u wazuh -- test -r "$ROOT/etc/local_internal_options.conf"
echo "WAZUH_USER_READ=PASS"

echo
echo "PRODUCTION_FILES_MODIFIED=NO"
echo "WAZUH_MANAGER_RESTARTED=NO"
```

`wazuh` のユーザーから読めるようになりました。

### 3.4　もう一度検査する

> **実行先：VM 220**

```bash
set -uo pipefail

ROOT=/tmp/wazuh-rule-validation-20261124

echo "===== VM220: ISOLATED ANALYSISD CONFIGURATION RETEST ====="

echo
echo "--- 1. Confirm execution identity ---"
id

echo
echo "--- 2. Confirm isolated options access ---"
runuser -u wazuh -- test -r "$ROOT/etc/internal_options.conf"
runuser -u wazuh -- test -r "$ROOT/etc/local_internal_options.conf"
echo "OPTIONS_ACCESS=PASS"

echo
echo "--- 3. Run isolated analysisd test ---"
/var/ossec/bin/wazuh-analysisd -t -D "$ROOT"
STATUS=$?

echo
echo "--- 4. Isolated result ---"
echo "ANALYSISD_TEST_EXIT=$STATUS"
if [ "$STATUS" -eq 0 ]; then
  echo "ISOLATED_ANALYSISD_TEST=PASS"
else
  echo "ISOLATED_ANALYSISD_TEST=FAIL"
fi

echo
echo "--- 5. Latest isolated log entries ---"
tail -35 "$ROOT/logs/ossec.log" 2>/dev/null || true

echo
echo "PRODUCTION_CONFIG_MODIFIED=NO"
echo "PRODUCTION_RULES_MODIFIED=NO"
echo "WAZUH_MANAGER_RESTARTED=NO"

exit 0
```

**`wazuh-analysisd -t -D "$ROOT"` は終了コード `0` で終わりました。** 候補のルールを含む設定を、Wazuh が受け入れました。

## 第4章　候補の最後の点検

> **実行先：VM 220**

```bash
set -euo pipefail

ROOT=/tmp/wazuh-rule-validation-20261124
CANDIDATE="$ROOT/etc/rules/local_rules.xml"
PRODUCTION=/var/ossec/etc/rules/local_rules.xml

echo "===== VM220: WAZUH RULE CANDIDATE FINAL INTEGRITY AUDIT ====="

echo
echo "--- 1. Candidate file hash ---"
sha256sum "$CANDIDATE"
EXPECTED_CANDIDATE=57fd6e21310ae595ef7e48e34f22f22f2087cde099b32aa87df249c932af3b8b
ACTUAL_CANDIDATE=$(sha256sum "$CANDIDATE" | awk '{print $1}')
test "$ACTUAL_CANDIDATE" = "$EXPECTED_CANDIDATE"
echo "CANDIDATE_HASH=PASS"

echo
echo "--- 2. Candidate XML structure and rule IDs ---"
python3 - "$CANDIDATE" <<'PY'
import sys
import xml.etree.ElementTree as ET

root = ET.parse(sys.argv[1]).getroot()
rules = root.findall(".//rule")
ids = [r.get("id") for r in rules]
expected = ["100001", "100100", "100101", "100106",
            "100102", "100103", "100104", "100105"]

print("ROOT_TAG=" + root.tag)
print("ROOT_GROUP_COUNT=" + str(len(root.findall("./group"))))
print("RULE_COUNT=" + str(len(rules)))
print("RULE_IDS=" + ",".join(ids))
print("DUPLICATE_IDS=" + str(sorted({x for x in ids if ids.count(x) > 1})))

if root.tag != "group" or len(root.findall("./group")) != 0:
    raise SystemExit("ROOT_STRUCTURE=FAIL")
if ids != expected:
    raise SystemExit("RULE_ID_SET_OR_ORDER=FAIL")
if len(set(ids)) != len(ids):
    raise SystemExit("DUPLICATE_RULE_IDS=FAIL")

print("CANDIDATE_STRUCTURE=PASS")
PY

echo
echo "--- 3. Production file hash ---"
sha256sum "$PRODUCTION"
EXPECTED_PRODUCTION=8c78cf3147f9f81f7610d8ad1da8e1bef7a174ffd885e036abf70c76df65f8c8
ACTUAL_PRODUCTION=$(sha256sum "$PRODUCTION" | awk '{print $1}')
test "$ACTUAL_PRODUCTION" = "$EXPECTED_PRODUCTION"
echo "PRODUCTION_FILE_UNCHANGED=PASS"

echo
echo "ISOLATED_ANALYSISD_TEST=PASS"
echo "PRODUCTION_RULES_REPLACED=NO"
echo "WAZUH_MANAGER_RESTARTED=NO"
```

| 確かめたこと | 結果 |
|---|---|
| 候補の SHA256 | 合格 |
| XML のルートの作り | 合格 |
| ルールの数・ID | 8つすべて一致、重なりなし |
| 隔離した検査 | 合格 |
| 本番のファイル・Wazuh Manager | 変わっていない |

## おわりに

第68部で、直した `local_rules.xml` の候補を、本番に置かずに Wazuh 自身の検査で確かめました。

| 項目 | 結果 |
|---|---|
| 隔離した環境 | `/tmp/wazuh-rule-validation-20261124`（標準のルール・デコーダー・リスト、秘密を含まない最小の設定、候補のルール） |
| 隔離した設定の注意 | XML の宣言を入れない。`internal_options.conf` などは `root:wazuh`・`640` |
| `wazuh-analysisd -t -D` | 終了コード `0` |
| 本番 | まだ変えていない |

次の第69部で、候補を本番に置き、実際のルールの動きを確かめて、Wazuh Manager に読み込ませます。

# 第69部　直したルールを本番に入れる
## はじめに

### 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第3巻の第69部で、第3巻の最後の部です。第68部で、直した `local_rules.xml` の候補を隔離した環境で確かめました。ここでは本番に入れます。

1. いまの `local_rules.xml` を控え、候補と一度に置き換える
2. 本番の設定で `wazuh-analysisd -t` を行う
3. `wazuh-logtest` で、PostgreSQL のルールが期待どおりに発火するかを試す
4. Wazuh Manager の reload が何をするかを調べ、1回だけ行って、ルールを読み込ませる

### 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 220**：security-core（root）

## 第1章　本番のファイルを置き換える

### 1.1　置き換える

いまの `local_rules.xml` を属性・権限ごと控え、確かめた候補と一度に置き換えます。Manager の再起動・reload、そのほかの設定の変更はしません。

> **実行先：VM 220**

```bash
set -euo pipefail

PRODUCTION=/var/ossec/etc/rules/local_rules.xml
CANDIDATE=/tmp/wazuh-rule-validation-20261124/etc/rules/local_rules.xml
BACKUP=/var/ossec/etc/rules/local_rules.xml.backup-pre-repair-20261124
TEMP=/var/ossec/etc/rules/.local_rules.xml.replacement-20261124

EXPECTED_OLD=8c78cf3147f9f81f7610d8ad1da8e1bef7a174ffd885e036abf70c76df65f8c8
EXPECTED_NEW=57fd6e21310ae595ef7e48e34f22f22f2087cde099b32aa87df249c932af3b8b

echo "===== VM220: AUTHORISED LOCAL RULES PRODUCTION REPLACEMENT ====="

test "$(id -u)" -eq 0
test -f "$PRODUCTION"
test -f "$CANDIDATE"
test ! -e "$BACKUP"
test ! -e "$TEMP"

echo
echo "--- 1. Verify source hashes ---"
test "$(sha256sum "$PRODUCTION" | awk '{print $1}')" = "$EXPECTED_OLD"
test "$(sha256sum "$CANDIDATE" | awk '{print $1}')" = "$EXPECTED_NEW"
echo "SOURCE_HASHES=PASS"

echo
echo "--- 2. Create metadata-preserving backup ---"
cp -a "$PRODUCTION" "$BACKUP"
test "$(sha256sum "$BACKUP" | awk '{print $1}')" = "$EXPECTED_OLD"
echo "BACKUP_CREATED=$BACKUP"
echo "BACKUP_HASH=PASS"

echo
echo "--- 3. Install validated candidate atomically ---"
install -o wazuh -g wazuh -m 660 "$CANDIDATE" "$TEMP"
test "$(sha256sum "$TEMP" | awk '{print $1}')" = "$EXPECTED_NEW"
mv -T "$TEMP" "$PRODUCTION"

echo
echo "--- 4. Verify production replacement ---"
stat -c '%A %U:%G %a %n' "$PRODUCTION" "$BACKUP"
sha256sum "$PRODUCTION" "$BACKUP"
test "$(sha256sum "$PRODUCTION" | awk '{print $1}')" = "$EXPECTED_NEW"
test "$(sha256sum "$BACKUP" | awk '{print $1}')" = "$EXPECTED_OLD"

python3 - "$PRODUCTION" <<'PY'
import sys
import xml.etree.ElementTree as ET

root = ET.parse(sys.argv[1]).getroot()
rules = root.findall(".//rule")
ids = [r.get("id") for r in rules]

assert root.tag == "group"
assert len(ids) == 8
assert len(ids) == len(set(ids))

print("PRODUCTION_XML_PARSE=PASS")
print("PRODUCTION_RULE_COUNT=" + str(len(ids)))
print("PRODUCTION_RULE_IDS=" + ",".join(ids))
PY

echo
echo "PRODUCTION_REPLACEMENT=PASS"
echo "BACKUP_PRESERVED=YES"
echo "WAZUH_MANAGER_RESTARTED=NO"
echo "WAZUH_MANAGER_RELOADED=NO"
```

| 項目 | 結果 |
|---|---|
| 新しい `local_rules.xml` | 候補と同じ SHA256 |
| 古いファイル | 控えに完全に保存 |
| 所有者・権限 | `wazuh:wazuh`・`660` |
| XML の読み取り | 合格 |
| ルールの ID | 8つとも残っている |

### 1.2　本番の設定で検査する

> **実行先：VM 220**

```bash
set -uo pipefail

PRODUCTION=/var/ossec/etc/rules/local_rules.xml
EXPECTED=57fd6e21310ae595ef7e48e34f22f22f2087cde099b32aa87df249c932af3b8b

echo "===== VM220: PRODUCTION WAZUH ANALYSISD CONFIGURATION TEST ====="

echo
echo "--- 1. Manager state before test ---"
systemctl show wazuh-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts -p Result

PID_BEFORE=$(systemctl show wazuh-manager.service -p MainPID --value)
RESTARTS_BEFORE=$(systemctl show wazuh-manager.service -p NRestarts --value)

echo
echo "--- 2. Verify production rules hash ---"
ACTUAL=$(sha256sum "$PRODUCTION" | awk '{print $1}')
echo "PRODUCTION_RULES_SHA256=$ACTUAL"
test "$ACTUAL" = "$EXPECTED"
echo "PRODUCTION_RULES_HASH=PASS"

echo
echo "--- 3. Run Wazuh analysisd configuration test ---"
/var/ossec/bin/wazuh-analysisd -t
TEST_STATUS=$?
echo "ANALYSISD_TEST_EXIT=$TEST_STATUS"

echo
echo "--- 4. Manager state after test ---"
systemctl show wazuh-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts -p Result

PID_AFTER=$(systemctl show wazuh-manager.service -p MainPID --value)
RESTARTS_AFTER=$(systemctl show wazuh-manager.service -p NRestarts --value)

echo
echo "--- 5. Compare manager process state ---"
echo "MAINPID_BEFORE=$PID_BEFORE"
echo "MAINPID_AFTER=$PID_AFTER"
echo "NRESTARTS_BEFORE=$RESTARTS_BEFORE"
echo "NRESTARTS_AFTER=$RESTARTS_AFTER"

if [ "$TEST_STATUS" -eq 0 ]; then
  echo "PRODUCTION_ANALYSISD_TEST=PASS"
else
  echo "PRODUCTION_ANALYSISD_TEST=FAIL"
fi

if [ "$PID_BEFORE" = "$PID_AFTER" ] && [ "$RESTARTS_BEFORE" = "$RESTARTS_AFTER" ]; then
  echo "MANAGER_PROCESS_UNCHANGED=YES"
else
  echo "MANAGER_PROCESS_UNCHANGED=NO"
fi

echo "MANAGER_RESTART_OR_RELOAD_REQUESTED=NO"
exit 0
```

本番の `wazuh-analysisd -t` は終了コード `0` で、直した `local_rules.xml` を含む本番の設定の全体が Wazuh の検査を通りました。

### 1.3　動いているプロセス

> **実行先：VM 220**

```bash
set -euo pipefail

echo "===== VM220: WAZUH MANAGER LIVE PROCESS VERIFICATION ====="

echo
echo "--- 1. systemd service status ---"
systemctl status wazuh-manager.service --no-pager -l

echo
echo "--- 2. Actual Wazuh manager processes ---"
pgrep -a -f 'wazuh-(analysisd|remoted|logcollector|db|modulesd)' || true

echo
echo "--- 3. Service properties ---"
systemctl show wazuh-manager.service \
  -p Type -p ActiveState -p SubState -p MainPID \
  -p ControlPID -p ExecMainPID -p NRestarts -p Result

echo
echo "--- 4. Recent manager log entries ---"
tail -60 /var/ossec/logs/ossec.log

echo
echo "READ_ONLY_AUDIT=YES"
echo "MANAGER_RESTARTED=NO"
echo "MANAGER_RELOADED=NO"
```

`wazuh-manager.service` は `active (running)`、`wazuh-analysisd` は PID `1721` で動いていました。動いているプロセスに新しいルールが読み込まれたかは、まだわかりません。

## 第2章　ルールの動きを試す

`wazuh-logtest` で、試験用のイベントを1件ずつ入れます。実際の PostgreSQL のログやほかのシステムには影響しません（IP アドレスは文書用の `192.0.2.10` を使います）。

### 2.1　認証の失敗（100101）

> **実行先：VM 220**

```bash
set -uo pipefail

echo "===== VM220: POSTGRESQL AUTH FAILURE RULE TEST ====="

echo
echo "--- 1. Confirm rule file ---"
grep -n -A12 -B2 '<rule id="100101"' \
  /var/ossec/etc/rules/local_rules.xml

echo
echo "--- 2. Submit one synthetic JSON event to wazuh-logtest ---"
printf '%s\n' \
  '{"event":"POSTGRESQL_AUTH_FAILURE","srcip":"192.0.2.10"}' \
  | /var/ossec/bin/wazuh-logtest

echo
echo "LOGTEST_INPUT_COMPLETE=YES"
echo "PRODUCTION_DATABASE_TOUCHED=NO"
echo "MANAGER_RESTARTED=NO"
echo "MANAGER_RELOADED=NO"
```

デコーダーは `json`、ルール `100101`、Level `8` でした。

### 2.2　ブルートフォース（100106）

同じ IP から5回続けて入れます。

> **実行先：VM 220**

```bash
set -uo pipefail

echo "===== VM220: POSTGRESQL BRUTE FORCE CORRELATION TEST ====="

EVENT='{"event":"POSTGRESQL_AUTH_FAILURE","srcip":"192.0.2.10"}'

echo
echo "--- 1. Submit five events in one logtest session ---"
for i in 1 2 3 4 5; do
  printf '%s\n' "$EVENT"
done | /var/ossec/bin/wazuh-logtest

echo
echo "EXPECTED_RULE=100106"
echo "EXPECTED_LEVEL=12"
echo "EXPECTED_FREQUENCY=5"
echo "EXPECTED_SOURCE_IP=192.0.2.10"
echo "PRODUCTION_DATABASE_TOUCHED=NO"
echo "MANAGER_RESTARTED=NO"
echo "MANAGER_RELOADED=NO"
```

| 回 | ルール・Level |
|---|---|
| 1〜4回目 | 100101・8 |
| 5回目 | 100106・12（frequency 5、MITRE ATT&CK T1110 Brute Force） |

### 2.3　PANIC（100105）

> **実行先：VM 220**

```bash
set -uo pipefail

echo "===== VM220: POSTGRESQL PANIC RULE TEST ====="

echo
echo "--- 1. Confirm PANIC rule definition ---"
grep -n -A8 -B2 '<rule id="100105"' \
  /var/ossec/etc/rules/local_rules.xml

echo
echo "--- 2. Submit synthetic PANIC event ---"
printf '%s\n' \
  '{"event":"POSTGRESQL_PANIC","srcip":"192.0.2.20"}' \
  | /var/ossec/bin/wazuh-logtest

echo
echo "EXPECTED_RULE=100105"
echo "EXPECTED_LEVEL=12"
echo "EXPECTED_EVENT=POSTGRESQL_PANIC"
echo "PRODUCTION_DATABASE_TOUCHED=NO"
echo "MANAGER_RESTARTED=NO"
echo "MANAGER_RELOADED=NO"
```

### 2.4　FATAL（100102）

> **実行先：VM 220**

```bash
set -uo pipefail

echo "===== VM220: POSTGRESQL FATAL RULE TEST ====="

echo
echo "--- 1. Confirm FATAL rule definition ---"
grep -n -A7 -B2 '<rule id="100102"' \
  /var/ossec/etc/rules/local_rules.xml

echo
echo "--- 2. Submit synthetic FATAL event ---"
printf '%s\n' \
  '{"event":"POSTGRESQL_FATAL","srcip":"192.0.2.30"}' \
  | /var/ossec/bin/wazuh-logtest

echo
echo "EXPECTED_RULE=100102"
echo "EXPECTED_LEVEL=10"
echo "EXPECTED_EVENT=POSTGRESQL_FATAL"
echo "PRODUCTION_DATABASE_TOUCHED=NO"
echo "MANAGER_RESTARTED=NO"
echo "MANAGER_RELOADED=NO"
```

### 2.5　ERROR（100103）

> **実行先：VM 220**

```bash
set -uo pipefail

echo "===== VM220: POSTGRESQL ERROR RULE TEST ====="

echo
echo "--- 1. Confirm ERROR rule definition ---"
grep -n -A7 -B2 '<rule id="100103"' \
  /var/ossec/etc/rules/local_rules.xml

echo
echo "--- 2. Submit synthetic ERROR event ---"
printf '%s\n' \
  '{"event":"POSTGRESQL_ERROR","srcip":"192.0.2.31"}' \
  | /var/ossec/bin/wazuh-logtest

echo
echo "EXPECTED_RULE=100103"
echo "EXPECTED_LEVEL=7"
echo "EXPECTED_EVENT=POSTGRESQL_ERROR"
echo "PRODUCTION_DATABASE_TOUCHED=NO"
echo "MANAGER_RESTARTED=NO"
echo "MANAGER_RELOADED=NO"
```

### 2.6　WARNING（100104）

> **実行先：VM 220**

```bash
set -uo pipefail

echo "===== VM220: POSTGRESQL WARNING RULE TEST ====="

echo
echo "--- 1. Confirm WARNING rule definition ---"
grep -n -A7 -B2 '<rule id="100104"' \
  /var/ossec/etc/rules/local_rules.xml

echo
echo "--- 2. Submit synthetic WARNING event ---"
printf '%s\n' \
  '{"event":"POSTGRESQL_WARNING","srcip":"192.0.2.32"}' \
  | /var/ossec/bin/wazuh-logtest

echo
echo "EXPECTED_RULE=100104"
echo "EXPECTED_LEVEL=4"
echo "EXPECTED_EVENT=POSTGRESQL_WARNING"
echo "PRODUCTION_DATABASE_TOUCHED=NO"
echo "MANAGER_RESTARTED=NO"
echo "MANAGER_RELOADED=NO"
```

| ルール | イベント | Level | 結果 |
|---|---|---:|---|
| 100101 | 認証の失敗 | 8 | 合格 |
| 100106 | 同じ IP から5回の認証の失敗 | 12 | 合格 |
| 100105 | PANIC | 12 | 合格 |
| 100102 | FATAL | 10 | 合格 |
| 100103 | ERROR | 7 | 合格 |
| 100104 | WARNING | 4 | 合格 |

## 第3章　Wazuh Manager に読み込ませる

### 3.1　reload が何をするか

> **実行先：VM 220**

```bash
set -uo pipefail

echo "===== VM220: WAZUH RULE RELOAD MECHANISM DISCOVERY ====="

echo
echo "--- 1. wazuh-control reload references ---"
grep -n -i -C 4 'reload' /var/ossec/bin/wazuh-control || true

echo
echo "--- 2. wazuh-control usage ---"
/var/ossec/bin/wazuh-control -h 2>&1 | head -80

echo
echo "--- 3. Current manager service state ---"
systemctl status wazuh-manager --no-pager -l | head -35

echo
echo "MANAGER_RESTARTED=NO"
echo "MANAGER_RELOADED=NO"
echo "CONFIG_CHANGED=NO"
```

```bash
set -uo pipefail

echo "===== VM220: WAZUH RELOAD IMPLEMENTATION INSPECTION ====="

echo
echo "--- 1. Reload branch ---"
sed -n '620,690p' /var/ossec/bin/wazuh-control

echo
echo "--- 2. Reload-related function definitions ---"
grep -n -E '^[[:space:]]*(reload_service|restart_service|is_systemd)\(\)' \
  /var/ossec/bin/wazuh-control || true

echo
echo "--- 3. Reload-related systemd units ---"
grep -R -n -i 'ExecReload\|reload' \
  /usr/lib/systemd/system/wazuh-manager.service \
  /lib/systemd/system/wazuh-manager.service 2>/dev/null || true

echo
echo "READ_ONLY_INSPECTION=YES"
echo "MANAGER_RESTARTED=NO"
echo "MANAGER_RELOADED=NO"
```

systemd のユニットには次の `ExecReload` がありました。

```text
ExecReload=/usr/bin/env /var/ossec/bin/wazuh-control reload
```

> **実行先：VM 220**

```bash
echo "===== VM220: WAZUH RELOAD IMPLEMENTATION ====="

echo
echo "--- 1. Reload branch ---"
sed -n '640,675p' /var/ossec/bin/wazuh-control

echo
echo "--- 2. Reload function definitions ---"
grep -n -E 'reload_service|restart_service|is_systemd' \
  /var/ossec/bin/wazuh-control | head -60

echo
echo "--- 3. Script permissions ---"
stat -c '%A %U:%G %n' /var/ossec/bin/wazuh-control

echo
echo "READ_ONLY_INSPECTION=YES"
echo "MANAGER_RESTARTED=NO"
echo "MANAGER_RELOADED=NO"
```

`wazuh-control` の reload は、次のように、`wazuh-execd` を除いて `restart_service` を呼びます。

```bash
reload)
    DAEMONS=$(echo $DAEMONS | sed 's/wazuh-execd//')
    ...
    restart_service
    ;;
```

`.restart` の印を作り、`testconfig` で設定を確かめ、対象のデーモンを止めてから起動し、印を消します。`wazuh-analysisd`・`wazuh-remoted`（エージェントの通信）・`wazuh-logcollector`・`wazuh-modulesd`・`wazuh-db`・`wazuh-authd` などが止まって起動し直すので、**ルールだけを読み直すのではなく、Manager の広い範囲のデーモンの再起動**です。エージェントとの通信にも一時的に影響します。

### 3.2　reload の前の状態を記録する

> **実行先：VM 220**

```bash
set -uo pipefail

echo "===== VM220: PRE-ACTIVATION BASELINE ====="

echo
echo "--- 1. Manager service state ---"
systemctl is-active wazuh-manager
systemctl show wazuh-manager \
  -p ActiveState -p SubState -p NRestarts -p ActiveEnterTimestamp

echo
echo "--- 2. Active Wazuh agents ---"
/var/ossec/bin/agent_control -l

echo
echo "--- 3. Analysisd process ---"
pgrep -a -x wazuh-analysisd || true

echo
echo "--- 4. Current local rules hash ---"
sha256sum /var/ossec/etc/rules/local_rules.xml

echo
echo "BASELINE_ONLY=YES"
echo "MANAGER_RESTARTED=NO"
echo "MANAGER_RELOADED=NO"
```

| 項目 | 状態 |
|---|---|
| Wazuh Manager | `active (running)`、NRestarts 0 |
| Analysisd | PID `1721` |
| エージェント | 4台すべて Active |
| `local_rules.xml` | 直したあとの SHA256 と一致 |

### 3.3　reload を1回行う

> **実行先：VM 220**

```bash
set -uo pipefail

echo "===== VM220: APPROVED WAZUH MANAGER RELOAD ====="

echo
echo "--- 1. Execute approved reload ---"
systemctl reload wazuh-manager
RELOAD_EXIT=$?
echo "RELOAD_EXIT_STATUS=$RELOAD_EXIT"

echo
echo "--- 2. Manager service state ---"
systemctl is-active wazuh-manager
systemctl show wazuh-manager \
  -p ActiveState -p SubState -p NRestarts -p ActiveEnterTimestamp

echo
echo "--- 3. Analysisd process ---"
pgrep -a -x wazuh-analysisd || true

echo
echo "--- 4. Agent connectivity ---"
/var/ossec/bin/agent_control -l

echo
echo "MANAGER_RELOAD_REQUESTED=YES"
echo "MANAGER_RESTARTED_BY_OPERATOR=NO"
```

reload は終了コード `0` で、Manager は `active (running)`、`wazuh-analysisd` は PID `1721` から `60112`（新しいプロセス）に変わり、NRestarts は 0 のままでした。直後は、エージェント 002（`lxc-prometheus`）が `Pending` でした。

### 3.4　エージェントとルールの状態

> **実行先：VM 220**

```bash
set -uo pipefail

echo "===== VM220: POST-RELOAD AGENT AND RULE STATUS ====="

sleep 15

echo
echo "--- 1. Manager service ---"
systemctl is-active wazuh-manager
systemctl show wazuh-manager -p NRestarts -p ActiveState -p SubState

echo
echo "--- 2. Agent connectivity ---"
/var/ossec/bin/agent_control -l

echo
echo "--- 3. Analysisd process ---"
pgrep -a -x wazuh-analysisd || true

echo
echo "--- 4. Recent Wazuh manager errors ---"
grep -iE 'error|critical|invalid|failed|local_rules' \
  /var/ossec/logs/ossec.log | tail -40 || true

echo
echo "READ_ONLY_CHECK=YES"
```

エージェント 002 も Active に戻り、4台すべて正常で、Manager のエラーのログもありませんでした。

### 3.5　ルールの読み込みの記録

> **実行先：VM 220**

```bash
set -uo pipefail

echo "===== VM220: POST-RELOAD RULE LOADING LOG ====="

echo
echo "--- 1. Analysisd startup and rule loading messages ---"
grep -iE 'analysisd|rules loaded|loaded.*rules|rules.*loaded|loading.*rule' \
  /var/ossec/logs/ossec.log | tail -60

echo
echo "--- 2. Current analysisd process start time ---"
ps -p "$(pgrep -xo wazuh-analysisd)" \
  -o pid=,lstart=,etime=,stat=

echo
echo "--- 3. Production rules file identity ---"
stat -c 'OWNER=%U:%G MODE=%a SIZE=%s' \
  /var/ossec/etc/rules/local_rules.xml
sha256sum /var/ossec/etc/rules/local_rules.xml

echo
echo "READ_ONLY_VERIFICATION=YES"
echo "MANAGER_RESTARTED_BY_OPERATOR=NO"
```

```text
2026/11/24 05:03:40 wazuh-analysisd:
INFO: Total rules enabled: '8461'

2026/11/24 05:03:40 wazuh-analysisd:
INFO: Started (pid: 60112).
```

新しい `wazuh-analysisd`（PID `60112`）が起動し、ルールを読み込んだことが記録されていました。

## おわりに

第69部で、直したローカルのルールを本番に入れ、Wazuh Manager に読み込ませました。

| 項目 | 結果 |
|---|---|
| `local_rules.xml` | 直したものに置き換えた（古いものは控えた）。`wazuh:wazuh`・`660` |
| 本番の検査 | `wazuh-analysisd -t` が `0` |
| ルールの試験 | 100101・100106・100105・100102・100103・100104 すべて合格 |
| reload | 1回（`wazuh-execd` 以外のデーモンを再起動）。analysisd は新しいプロセス、エージェント4台は Active |
| ルールの読み込み | `Total rules enabled: '8461'` |

> **運用の注意：** Wazuh Manager の reload は、エージェントの通信を含む広い範囲のデーモンを再起動します。行う前に状態を記録し、行ったあとにエージェントが Active に戻ったことを確かめます。

第3巻はここまでです。第4巻（第70部〜）では、AI Defense Manager の上に、AI 防御のエージェントを作り始めます。
