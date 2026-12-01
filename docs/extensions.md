# 自作の拡張（tcjp-*.tcz）の作り方

拡張は `ext/<名前>/` に定義を置くと、`build.sh` が QEMU 内の Tiny Core で `.tcz`・`.tcz.list`・`.tcz.md5.txt`・`.tcz.info`・`.tcz.dep` を作ります。

## 定義ファイル
| ファイル | 必須 | 中身 |
| --- | --- | --- |
| `info` | ○ | `.tcz.info` のひな形。`@SIZE@` `@TCVER@` `@TCJPVER@` `@SITE@` は自動で置き換え |
| `files/` | | 拡張のルート（`/`）にそのまま入るファイル |
| `dep` | | `.tcz.dep`（1行に1つ、`名前.tcz`） |
| `build.sh` | | VM 内で root で実行される。`$PKG` に中身を作る（`files/` のコピーの後） |

VM 内では、所有者を root に、ディレクトリを 755、ファイルを 644 にそろえます。
`usr/local/bin` `usr/local/sbin` の中と `usr/local/tce.installed/*` は 755、`tce.installed` 自体は root:staff 775（本家の決まり）。
圧縮は `mksquashfs $PKG name.tcz -noappend`。

新しい拡張を足すときは、`build.sh` の `EXTS`（作る順）に名前を追加します。

## 6つの拡張（0.1-alpha）

### tcjp-locale.tcz（約290KB）
glibc の日本語ロケール ja_JP.UTF-8。本家の `getlocale.tcz` と同じ材料で作ります。
- `build.sh`：`glibc_i18n_locale` の `charmaps/UTF-8.gz` を展開し、`glibc_apps` の `localedef -c -i ja_JP -f UTF-8` で `$PKG/usr/lib/locale/ja_JP.UTF-8/` に出力。`ja_JP.utf8` はそこへのシンボリックリンク
- 使い方：ブートオプション `lang=ja_JP.UTF-8`
- 本家 GUI ツールの日本語訳 `tinycore.mo` も入れる（`po/ja.po` から `tools/po2mo.pl` で作る。ボタンに収まるよう短くした tcjp 版）。読み込み時スクリプトが `/usr/local/share/locale/ja/LC_MESSAGES/tinycore.mo` を本家 base-locale のものから tcjp 版に付け替える

### tcjp-fonts.tcz（約4MB）
日本語 TrueType フォント M PLUS 1p（Regular / Bold）と等幅の M PLUS 1 Code（可変フォント）、fontconfig 設定。どちらも SIL OFL 1.1。
- 中身：`/usr/local/share/fonts/mplus1p/`（`build.sh` が google/fonts から取得して入れる。ライセンス文 `OFL.txt` 付き）、`/usr/local/etc/fonts/conf.d/65-tcjp.conf`（sans-serif・serif は M PLUS 1p、monospace は M PLUS 1 Code を優先）
- 依存：fontconfig.tcz
- 本家の `notocjk-regular-fonts-ttc.tcz` は 37MB あり、TinyCore の ISO（約25MB）には大きすぎるため使っていません

### tcjp-skk-jisyo.tcz（約64KB）
SKK 辞書 SKK-JISYO.M（GPL-2.0-or-later、skk-dev/dict）。
本家の `uim.tcz` には SKK の変換機能（`libuim-skk.so`）が入っていますが、辞書は入っていません。
- 中身：`/usr/local/share/skk/SKK-JISYO.M`

### tcjp-fltk-xft.tcz（約620KB）
本家 `fltk-1.3.tcz` は Xft なしのビルドで、本家の GUI ツール（Xprogs）と flwm が日本語を「□」で表示してしまう。
本家 `fltk-full.tcz`（Xft 対応だが Mesa 約46MB を引き込む）から `libfltk.so.1.3` だけを VM 内で取り出し、`/usr/local/lib/fltk-xft/` に置く。
読み込み時スクリプトが `/usr/local/lib/libfltk.so.1.3` をそれに差し替えて `ldconfig`。依存：fltk-1.3、libXft、libXinerama、libXcursor、libXrandr、cairo、libjpeg-turbo、libpng

### tcjp-xfonts-jis.tcz（約380KB）
JIS X 0208 のビットマップフォント（X.Org の `k14`＝14px・パブリックドメイン、`jiskan16`＝16px）。
uim-xim は変換中の文字を Compound Text（JIS X 0208）で送り、受け取る側は X のコアフォントで描くため、JIS X 0208 のフォントが無いと化ける。
VM 内で本家 `Xorg-7.7-bin.tcz` から取り出した `bdftopcf` で PCF に変換し、読み込み時に `/usr/local/lib/X11/fonts/misc/fonts.dir` に足す。

### tcjp-setup.tcz（約4KB）
まとめ役。依存で次を読み込みます。
`tcjp-locale` `tcjp-fonts` `tcjp-skk-jisyo` `tcjp-fltk-xft` `tcjp-xfonts-jis` `uim` `glibc_gconv`（辞書の EUC-JP を読むため） `kmaps` `mplus-fonts` `rxvt` `base-locale`

読み込み時スクリプト `/usr/local/tce.installed/tcjp-setup`（root で実行）：
1. ホームに `~/.uim`（SKK の設定）と `~/.X.d/tcjp-im`（X 起動時に `uim-xim` を起動）を置く。**既にあるファイルは上書きしない**
2. `~/.Xdefaults` に URxvt の設定（M PLUS 1 Code、uim）が無ければ追記
3. FLTK アプリ（本家の Xprogs・flwm は Xft なし）のために、X の `fonts.dir` の Unicode「misc-fixed」を M+ ビットマップ（`mplus-fonts.tcz`、漢字あり）に差し替える
4. `fc-cache` をバックグラウンドで実行

言語は変えません（ブートオプション `lang=` で決めます）。本家 TinyCore に後から入れるときは：

```
tce-load -wi tcjp-setup      # 本家リポジトリに無いので、実際は .tcz 一式を tce/optional に置いて tce-load -i
```

ブートオプションに `lang=ja_JP.UTF-8 kmap=qwerty/jp106 tz=JST-9` を足し、onboot.lst に `tcjp-setup.tcz` を入れます。

## 本家の拡張だけで済ませたもの
| 必要なもの | 方法 |
| --- | --- |
| 日本語106キーボード | `kmaps.tcz` ＋ `kmap=qwerty/jp106`（X の Xvesa もカーネルのキーマップを使う） |
| 日本時間 | `tz=JST-9`（POSIX 形式。tzdata は不要） |
| 端末 | `rxvt.tcz`（urxvt 9.31、Xft 対応） |
| 日本語入力 | `uim.tcz`（1.9.6、SKK 入り） |
| GUI の翻訳 | `base-locale.tcz`（日本語訳は2014年版。更新予定） |
