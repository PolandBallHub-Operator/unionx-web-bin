# v1 と v8 posix-plus の比較・POSIX互換性

## 内容の違い

| 項目 | v1 (`unionx.js`) | v8 (`unionx-upp-v8.js`) |
|---|---|---|
| `Unionx.version` | 1.0.0 | 2.0.1 (posix-plus 2.2.0) |
| `uname -r` / os-release | 6.1.0-web | 2.0.1-purejs / 2.0.1 |
| サイズ (gzip -9) | 2.1 MB (446 KB) | 4.7 MB (858 KB) |
| コマンド名の数 | 172 | 261 (削除なし) |
| 追加API | - | `Unionx.ipc`, `Unionx.bundled` |
| シェル | - | 配列, `[[ ]]`, プロセス置換 (ソース記載) |
| その他 | - | `vfs`, `rat` |

保存先は両版とも IndexedDB `Unionx_DB` です。v1 で書いたファイルは v8 で読めました。

## テスト結果

環境: Node 22 + fake-indexeddb (実ブラウザは未確認)。期待値は dash + GNU coreutils などの実行結果との比較です。

| テスト | v1 | v8 |
|---|---|---|
| POSIXユーティリティの有無 | 65/155 (42%) | 120/155 (77%) |
| 基本動作 (stdoutと終了コード) | 86/131 | 125/131 |
| 境界ケース | 20/32 | 28/32 |
| 同梱 `test/unixgeek.sh` | 306/308 | 305/308 |

- 155項目の一覧は POSIX.1-2024 を基に手作業で作ったもので、公式の一覧との照合はしていません。
- 境界ケース35件のうち、参照の dash 側が原因で判定できない3件は除外しました。
- unixgeek.sh の #247 と #263 はテスト側の期待値の誤りです。
- これは POSIX 認証や適合率ではありません。

## v8 の未提供 (35)

admin asa c17 cflow ctags cxref delta gencat get gettext lex localedef lp mailx make msgfmt newgrp ngettext prs rmdel sact sccs strip tabs talk tput unget uucp uustat uux val vi what xgettext yacc

## v8 で見つかった問題 (直す順の目安)

| 問題 | 再現 | v1 |
|---|---|---|
| 外部コマンドにfd 3が渡らない(終了コードは0) | `{ printf Y >&3; } 3>f; cat f` → `Bad file descriptor` | 正常 (退行) |
| `\0`で始まる8進の解釈誤り | `printf '\002X'` → `\0` `0` `2` `X` | - |
| 非対話シェルで alias が効かない | `sh` スクリプト内の `alias hi=...` → `hi: command not found` | 正常 (退行) |
| `time -p` 未対応 | `time -p true` | 同様 |
| `bc` が切り捨てず丸める | `scale=4; 22/7` → 3.1429 (正: 3.1428) | bcなし |
| `pr -2` (段組み) 未対応 | `pr -t -2` | prなし |
| `getconf PATH` 未対応 | | getconfなし |
| 特殊ビルトイン前の代入が残らない | `V=1 :; echo $V` → 空 | 同様 |
| `sed` の単独 `w file` が書かない | `sed -n 'w out'` 形式 (`s///w` は正常) | 同様 |
| awk の参照で配列要素が作られない | `awk 'BEGIN{a[1]; print (1 in a)}'` → 0 | 同様 |

fd 3 の問題は `printf` `echo` が `/bin` の実ファイルになったことが原因と推測しています(未確認)。

## 表記の不整合

- ファイル名は v8、内部バージョンは 2.0.1 です。
- ソース先頭コメントは posix-plus 2.1.0 と 2.2.0 が混在し、存在しない `unionx-posix-plus.js` を案内しています。
