---
title: "AI自律型サイバー防御システム 構築マニュアル 第1巻"
subtitle: "第10部　AI Defense Managerの準備"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第1巻の第10部です。第9部で Collector を復旧し、監視の基盤を点検しました。第10部では、構築を次の段階に進め、AIによる分析と判断を受け持つ新しいVM「AI Defense Manager」（VM 230）を作って、初期の設定と確認を行います。

## 本書の表記

- コマンドは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 各手順の冒頭に「実行先」を示します。

# 第1章　AI Defense Manager（VM 230）の作成

AIによる分析・判断・対処を受け持つ部分は、既存のVMに入れず、独立した新しいVMとして作ります。

## 1.1　置き場所と空きの確認

**実行先：Proxmoxホスト pve（root）**

⟦C0⟧

⟦C1⟧

`local-lvm`（ボリュームグループ `pve`）は NVMe SSD（`/dev/nvme0n1p3`）の上にあります。構築時のThin Poolは約794GiBで、使用率は60.86%でした。

⟦C2⟧

VMID 230 が使われていないこと（設定が存在しないこと）を確認します。

⟦C3⟧

⟦C4⟧

構築時は、`ubuntu-24.04.5-live-server-amd64.iso` があり、ホストのメモリは約283GiBのうち約124GiBが空いていました。

## 1.2　VMの作成と起動

| 項目 | 設定 |
|---|---|
| VMID / 名前 | 230 / `ai-defense-manager` |
| CPU / メモリ | 4コア（`host`） / 8GB |
| ディスク | `local-lvm` に100GB（`discard=on`、`iothread=1`） |
| ネットワーク | `vmbr0`（virtio） |
| QEMU Guest Agent | 有効 |

**実行先：Proxmoxホスト pve（root）**

⟦C5⟧

Thin Poolの空きが足りなくなったときの保護が無効だという警告が出ますが、作成はされます。

⟦C6⟧

⟦C7⟧

⟦C8⟧

⟦C9⟧

## 1.3　Ubuntu Serverのインストール

Proxmox の Web画面で VM 230 の「コンソール」を開き、`Try or Install Ubuntu Server` を選んで、次の設定でインストールします。

| 項目 | 設定 |
|---|---|
| 言語 | English |
| キーボード | Japanese |
| ネットワーク | DHCP |
| Proxy | 空欄 |
| Mirror | デフォルト |
| ストレージ | Use an entire disk（100GBの仮想ディスクだけを対象にする）、LVM 有効 |
| ユーザー名 | `aidefense` |
| ホスト名 | `ai-defense-manager` |
| OpenSSH Server | インストールする |
| Featured snaps | 何も選ばない |

ストレージの画面では、100GBの仮想ディスク以外（ホストのディスクや RAID_A・RAID_B）を選ばないよう注意します。

# 第2章　ネットワークと周辺のサーバーへの到達

## 2.1　アドレスと経路

**実行先：VM 230 ai-defense-manager（root）**

⟦C10⟧

⟦C11⟧

構築時は、DHCPで `192.168.0.33/24` が割り当てられ、デフォルトゲートウェイは `192.168.0.1` でした。

## 2.2　security-core と Ollama への到達

**実行先：VM 230 ai-defense-manager（root）**

⟦C12⟧

⟦C13⟧

既存のOllama（GPUサーバー、`192.168.0.180`）のAPIに接続し、使えるモデルの一覧を取得します。

⟦C14⟧

# 第3章　OSの更新と初期の確認

## 3.1　パッケージの更新

**実行先：VM 230 ai-defense-manager（root）**

⟦C15⟧

⟦C16⟧

まず、何が変わるかを試すだけの実行（シミュレーション）で確かめます。

⟦C17⟧

構築時は、更新29件・新規インストール0件・削除0件で、systemd 関連の11件は保留（対象外）でした。

⟦C18⟧

⟦C19⟧

構築時は `REBOOT_NOT_REQUIRED` で、再起動は不要でした。

## 3.2　SSHの状態

**実行先：VM 230 ai-defense-manager（root）**

⟦C20⟧

⟦C21⟧

⟦C22⟧

⟦C23⟧

⟦C24⟧

構築時は、Windows PC（`192.168.0.251`）から `aidefense` でパスワード認証によりSSH接続していて、root・`aidefense` のどちらにも公開鍵は登録されていませんでした。今の接続を保つため、公開鍵認証への切り替えなどSSHの設定は変更していません。

## 3.3　資源の確認

**実行先：VM 230 ai-defense-manager（root）**

⟦C25⟧

⟦C26⟧

⟦C27⟧

⟦C28⟧

⟦C29⟧

構築時は、ルートの割り当てが48GBで、ボリュームグループ `ubuntu-vg`（約98GB）には空きが残っていました（インストーラーの既定の動きです）。メモリは7.8GiB、CPUは AMD EPYC の4コアでした。

## 3.4　ネットワーク・時刻・ホスト名

**実行先：VM 230 ai-defense-manager（root）**

⟦C30⟧

⟦C31⟧

構築時の設定は、シンプルなDHCPでした（変更不要）。

⟦C32⟧

⟦C33⟧

## 3.5　WazuhのAPIとOllamaのAPIへの到達

**実行先：VM 230 ai-defense-manager（root）**

⟦C34⟧

⟦C35⟧

どちらも `succeeded` と表示されれば到達できます。

## 3.6　Python

**実行先：VM 230 ai-defense-manager（root）**

⟦C36⟧

⟦C37⟧

構築時は Python 3.12.3 でした。

# 第10部のまとめ

## 行ったこと

| 順番 | 内容 |
|---|---|
| 1 | AI Defense Manager（VM 230）を作るための置き場所と空きを確かめた |
| 2 | VM 230（`192.168.0.33`）を作り、Ubuntu Server 24.04.5 を入れた |
| 3 | ネットワークと周辺のサーバー（security-core・Ollama）への到達を確かめた |
| 4 | OSを更新し、SSH・資源・時刻・WazuhのAPIとOllamaのAPIへの到達・Pythonを確かめた |

## 残った課題

- **【リスク・未対応】** VM 230 のSSHは、パスワード認証のままです。公開鍵認証への切り替えは行っていません。
