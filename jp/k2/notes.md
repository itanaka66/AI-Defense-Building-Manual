# 後編追加分 notes (147〜162前半)
## 147 ハードリンクPASS、PGバックアップのsystemd、初回実行
- 147:0 hardlink test (=146.27) → PASS (結果 147:1)
- 147:3 静的確認 20L ; 147:6 12L(02:00検証) ; 147:8 8L ; 
- 147:10 service/timer 作成(無効) 45L → disabled/inactive ; 147:12 確認 19L
- 147:15 はい → 147:16 初回実行 18L → 成功 daily/2026-11-22 weekly/2026-W47
- 147:19 検証 36L → 600 root, SHA 21 OK, pg_restore --list 17, hardlink共有
- 147:23 スクリプト・unit表示 15L ; 147:27 世代名確認 20L(148:1 結果)
## 148 スクリプト安全化、タイマー有効化、LXC109初回前確認
- 148:3 ユーザーが cp -al 誤実行(無害) → 148:4.1 再確認 15L (省略可)
- 148:7 はい → 148:9 安全化版スクリプト置換 325L (backup /root/pg-logical-backup.sh.before-safety-fix-20261122) ★
- 148:12 内容確認 21L → 279行
- 148:15 はい → 148:17 timer enable 19L → 次回 11/23 02:00
- 148:20 ユーザー「この試験は成功したことにして先に進んで」
- 148:22 LXC109前確認 18L
## 149 LXC109初回バックアップ(NFS)・ジョブ有効化・thin pool再調査・CT310準備
- 149:1 はい → 149:2 vzdump 109 truenas-backup 14L → 成功 31秒 473MiB vzdump-lxc-109-2026_11_22-20_28_42
- 149:5.1 整合性 27L → zstd OK (TAR_LIST_EXIT=141 は head の SIGPIPE)
- 149:9 はい → 149:10 pvesh set enabled 1 15L → 有効
- 149:16 thin pool 28L ; 149:20 23L ; 149:23 18L ; → 追加容量なし、自動拡張保留(他VG流用しない)
- 149:26 CT310 準備 21L → free, local-lvm 304GiB
## 150 CT310復元試験(ロール・権限まで)
- 150:1 了承 → 150:3 pct restore 310 22L → 成功、ただし net0 が元IP（前回同様）
- 150:7 pct set 310 net0 link_down onboot 0 10L
- 150:13 はい → 150:14 起動・確認 38L → starting up
- 150:17 ログ確認 26L → recovery完了 accepting
- 150:21 DB/拡張 39L → 17 DB, vector 3
- 150:25 ロール/権限 49L ; 150:29 実効権限 39L → wazuh_collector INSERT only (14列)
- 150:33 shutdown 16L → CT310 停止・残す（削除しない）
- 注: superuser の他ロール（agent_user 等）は別論点
## 151 アクセス監査・dump 0700・定期監査・TrueNAS API
- 151:3 権限監査 34L → postgresql 0700/0600 OK, dump 0755・アーカイブ 0644
- 151:8.1 dump/vzdump.conf 21L ; 151:11 提案 chmod 700 dump (151.11.0 1L) → ユーザー実行
- 151:14 確認 19L ; 151:18 定期監査 22L → 両方有効
- 151:23/25 TrueNAS shell 前提→失敗 ; 151:26「pveから制御」 ; 151:27 ssh 7L → refused ; 151:30 API到達 17L → 401
## 152-153 TrueNAS API: dataset backup 暗号化なし LZ4, snapshot 探索
- 152:2 auth 9L → 200 ; 152:5 dataset 23L(空) ; 152:8 raw 23L → backup encrypted false
- 152:10 snapshot 27L parse error ; 152:12 /pool/snapshot/query 404 ; 152:16 docs 19L ; 152:20 get_methods 405 ; 152:22 /pool/snapshot 404 → 省略
- 153:5 docs 21L ; 153:9 ; 153:13 ; 153:16 ; 153:19 /api/v2.0 spec ; 153:23 path inventory 35L → /zfs/snapshot, /pool/snapshottask
- 153:27 GET def 18L ; 153:30 list 36L → 2件(system), backup 0
- 153:33 tasks jq error(end) → 153:36/154:0 修正版 34L → []
## 154-155 スナップショットタスク作成
- 154:7 POST schema 31L ; 154:11 hierarchy 38L → 子なし recursive false
- 推奨: 日次04:00 7日 / 週次日曜04:10 4週 / 月次1日04:20 3か月 ; 154:15 はい
- 154:17 3件作成 125L → 日次が2件作成され(ID1,2) シェル > 待ち → Ctrl+C ; 154:26 一覧 32L
- 154:31 はい → 154:33 ID2 削除 23L ; 155:1 確認 ID1のみ
- 155:2 週次 10L → ID3 ; 155:4 月次 10L → ID4 ; 155:7 検証 25L → 3件
- 155:12 事前監査 44L ; 155:15 30L ; 155:18 job 13L
## 155(後半)-157 11/23障害: PG成功・LXC失敗・PVE再起動・NFS未マウント
- 155:23 08:58 実績確認 46L → PG success だが postgresql空・dump無・03:00 ERR
- 155:27 mount確認 24L → NFS未マウント(06:50:27開始 06:51:57タイムアウト)
- 155:31 疎通 31L → ping/rpc/export OK ; 155:37 kernel/systemd ログ 29L
- 156:3 起動時ネットワーク 30L → PVE 06:50:22 再起動 ; 156:7 RPC/TCP 32L → OK, load 136
- 156:11 負荷 24L → r 132-146, VM101 llama-server ; 156:16 37L ; ユーザー「過負荷のLXCを止めました」 → 77.91
- 156:20 35L → 39 ; 156:24 VM100 起動時刻 25L → 06:54:12 ; 156:28 pve-guests 26L → 完了07:21:17 ; 156:32 23L
- 156:35 提案: VM100起動+RPC応答待ちスクリプト → 157:1 はい
- 157:6 truenas-nfs-ready.sh + service + drop-in 107L ★ ; cp --parents エラー → 157:10 再退避+検証 38L
- 157:14 マウント試験 44L → 成功・書込OK
- 157:18 影響確認 47L → PG 11/23 あり, LXC 11/23 失敗(Permission denied)
- 157:22 SHA 21L → OK ; 訂正: 03:00失敗は06:50再起動では説明できない
- 157:26 比較 36L → unprivileged UID 100000 vs dump 700 root
- 157:32 UID100000 書込テスト 39L → 失敗 ; 157:38 ACL API 16L
