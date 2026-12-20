# 本書のスクリプト / Scripts From the Book

『AI自律型サイバー防御システム 構築マニュアル』第1巻〜第5巻（第1部〜第259部）の本文に載せたスクリプトです。

Scripts printed in "AI Autonomous Cyber Defense System Build Manual", Volumes 1–5 (Parts 1–259).

## 収録の基準 / What is included

- 本文の手順で実行するスクリプト（bash 5,089本、PowerShell 10本、SQL 4本、Python 1本、合計 5,104本）を収めました。
- 実行して失敗した・エラーになったスクリプトは除いています（61本）。本書では、失敗の原因と直し方を説明するためにそれらを載せていますが、ここには直したあとの手順だけを収めています。除いたスクリプトとその理由は `EXCLUDED.csv` にあります。
- コードの一部の抜粋、実行結果の例、図は、スクリプトではないため収めていません。
- プログラムの表示とコメントは英語です（日本語版を含むすべての版で、プログラムは英語として扱います）。テストのデータとして使う日本語の文字列は、そのまま残しています。

- 5,104 scripts that the procedures run (bash 5,089, PowerShell 10, SQL 4, Python 1).
- Scripts whose run failed or errored are left out (61). The book shows them to explain
  the fix; only the steps after the fix are included here. See `EXCLUDED.csv`.
- Code excerpts, sample output and diagrams are not scripts and are not included.
- Program messages and comments are in English. Japanese strings used as test data are kept.

## ファイルの構成 / Layout

| パス / Path | 内容 / Contents |
|---|---|
| `volumeV/partNNN/chCC-SS.ext` | 第NNN部 第CC章で使う SS 番目のスクリプト / script SS of chapter CC of part NNN |
| `INDEX.md` | 部ごとの一覧（章・節・実行先・行数） / index by part (chapter, section, host, lines) |
| `INDEX.csv` | 同じ一覧の CSV（日本語と英語の章題・節・実行先） / the same index as CSV (Japanese and English titles) |
| `EXCLUDED.csv` | 除いたスクリプトと理由 / scripts left out and why |

`ch00` は、章の前（「はじめに」など）に載せたものです。 / `ch00` means before the first chapter (for example the introduction).

各ファイルの先頭には、巻・部・章・節・実行先を英語のコメントで書いています。

Each file starts with an English comment giving the volume, part, chapter, section and host.

## 使うときの注意 / Before you run anything

- 本書の順番どおりに、書かれた実行先（ホストとユーザー）で実行してください。多くのスクリプトは、前のスクリプトの結果を前提にしています。
- IP アドレス・ホスト名・パスは、本書の構築環境のものです。お使いの環境に合わせて読み替えてください。
- 本番を変えるスクリプトは、本書の説明（バックアップ、確認の手順）を読んでから実行してください。ファイアウォールを変えるスクリプト（第5巻）は、特に注意してください。
- ファイルには実行の権限を付けていません。中身を確かめてから実行してください。

- Run the scripts in the book's order, on the stated host and user. Many depend on earlier ones.
- IP addresses, hostnames and paths are those of the author's build environment; adapt them.
- Read the book's explanation (backups, checks) before running anything that changes production,
  especially the firewall scripts in Volume 5.
- The files are not marked executable. Read each one before running it.
