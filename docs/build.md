# ビルドのしくみ

`bash build.sh`（Windows の Git Bash、または Linux）で、本家 TinyCore-17.1.iso に日本語化拡張を足した
`out/TinyCore-17.1-ja.iso` と、単体で使える `out/tcz/tcjp-*.tcz` ができます。

必要なもの: bash, curl, gzip, perl, md5sum, tar（Git for Windows に全部入っています）、QEMU（`qemu-system-i386`）。
QEMU が `C:\Program Files\qemu` 以外にあるときは `QEMU=/path/to/qemu-system-i386 bash build.sh`。

## 流れ
Windows には squashfs（.tcz）・localedef・mkisofs が無いので、**QEMU で本家の Tiny Core を起動し、その中で作ります。**

1. `cache/` に本家の ISO・拡張・M+ フォント・SKK 辞書を取得（本家のものは MD5 を確認）
2. それらと `ext/`・`vm/job.sh` を1つの tar にまとめ、QEMU の「入力ディスク」にする（先頭のファイル名 `TCJP-INPUT` が目印）
3. 本家の `core.gz` に `vm/bootlocal.sh` だけの小さな cpio（`tools/mkcpio.pl`）を重ねて起動
   （起動オプション `base norestore text console=ttyS0`）。VM は入力ディスクを展開して `job.sh` を実行する
   - `tce-load` で glibc_apps・glibc_i18n_locale・squashfs-tools・mkisofs-tools を読み込む
   - `ext/` の定義から `tcjp-*.tcz` を作る
   - 本家 ISO の `cde/optional` に拡張を足し、`onboot.lst`・`copy2fs.lst` に追記、`isolinux.cfg` を差し替えて mkisofs
4. VM が「出力ディスク」に tar で書いた結果を `out/` に展開。VM のログは `work/vm.log`（`TCJP-RESULT: OK` で成功）

## フォルダ
| 場所 | 中身 |
| --- | --- |
| `build.sh` | ビルド全体（ホスト側） |
| `config/payload.txt` | ISO に足す本家の拡張（依存は自動で解決。本家 ISO の cde に既にあるものは足さない） |
| `config/builder.txt` | VM 内のビルドだけに使う本家の拡張 |
| `ext/<名前>/` | 自作拡張の定義（[extensions.md](extensions.md)） |
| `vm/` | VM 内で動くスクリプト |
| `iso/isolinux.cfg` | 起動メニュー（`@BOOTCODES@` などは build.sh が置き換え） |
| `tools/` | `isoread.pl`（ISO の展開、Rock Ridge 対応）、`mkcpio.pl`（initrd の作成） |
| `cache/` `work/` `out/` | 取得物・作業用・成果物（git には入れない） |

## 変数
| 変数 | 既定 | 意味 |
| --- | --- | --- |
| `TCJPVER` | `0.1-alpha` | このプロジェクトの版 |
| `MIRROR` | `http://tinycorelinux.net` | 本家のミラー |
| `QEMU` | `/c/Program Files/qemu/qemu-system-i386.exe` | QEMU |
| `VMMEM` | `1024` | VM のメモリ（MB） |
| `QEMU_EXTRA` | なし | QEMU に足すオプション（例：`-accel whpx`） |

## ISO の起動メニュー
| 項目 | 起動オプション |
| --- | --- |
| Boot TinyCore (Japanese / JP106 keyboard)（既定） | `cde lang=ja_JP.UTF-8 kmap=qwerty/jp106 tz=JST-9` |
| Boot TinyCore (Japanese / US keyboard) | `cde lang=ja_JP.UTF-8 tz=JST-9` |
| Boot TinyCore (Japanese, slow devices, waitusb=5) | 既定 ＋ `waitusb=5` |
| Boot TinyCore (English) | `cde` |
| Boot Core (command line only). | なし |
