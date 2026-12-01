# 使っているソフト・フォント・辞書 / Third-party components

ISO（TinyCore-17.1-ja.iso）には、本家 Tiny Core Linux 17.1 の ISO の中身と、次のものが入ります。
The ISO contains upstream Tiny Core Linux 17.1 plus the components below.

## 本家 Tiny Core Linux 17.x の拡張（変更なし）/ Upstream extensions (unmodified)
出典 / Source: http://tinycorelinux.net/17.x/x86/tcz/ ・ソース / Sources: http://tinycorelinux.net/17.x/x86/tcz/src/

| 拡張 | 中身 | ライセンス（.tcz.info の表記） |
| --- | --- | --- |
| TinyCore 17.1 本体（vmlinuz, core.gz, cde の拡張） | Linux, BusyBox, Xvesa, FLTK, flwm, wbar ほか | GPL ほか（本家の表記どおり） |
| uim.tcz | uim 1.9.6（入力メソッド） | GPL-2 BSD LGPL-2.1 |
| glibc_gconv.tcz | glibc の文字コード変換 | glibc（LGPL）。.info の表記は「see list of sites below」 |
| kmaps.tcz | キーマップ | GPL |
| mplus-fonts.tcz | M+ ビットマップフォント | .info の表記は「mplus-fonts」（M+ FONTS のライセンス） |
| rxvt.tcz | rxvt-unicode 9.31 | GPL v3 |
| expat2, fontconfig, libXft | rxvt・フォントの依存 | expat2：OpenSource（COPYING）、fontconfig：GPL（.info の表記）、libXft：X11 |
| base-locale.tcz | 本家 GUI ツールの翻訳 5.3 | BSD |

正確な一覧は ISO の `cde/onboot.lst`、各拡張のライセンスは同じ名前の `.tcz.info` を見てください。

## 自作拡張に入れているもの / Bundled in tcjp extensions
| 拡張 | もの | 作者 | ライセンス | 出典 |
| --- | --- | --- | --- | --- |
| tcjp-locale | ja_JP.UTF-8 ロケール（glibc の locales/ja_JP から生成） | GNU C Library contributors | LGPL-2.1（ロケールデータ） | glibc_i18n_locale.tcz |
| tcjp-fonts | M PLUS 1p Regular / Bold | M+ FONTS PROJECT（Coji Morishita） | SIL Open Font License 1.1（`OFL.txt` 同梱） | https://github.com/google/fonts/tree/main/ofl/mplus1p |
| tcjp-fonts | M PLUS 1 Code（可変フォント） | M+ FONTS PROJECT | SIL Open Font License 1.1（`OFL.txt` 同梱） | https://github.com/google/fonts/tree/main/ofl/mplus1code |
| tcjp-skk-jisyo | SKK-JISYO.M | SKK Development Team | GPL-2.0-or-later（辞書ファイルの先頭に記載） | https://github.com/skk-dev/dict |
| tcjp-fltk-xft | libfltk.so.1.3（FLTK 1.3.11、本家 fltk-full.tcz から） | FLTK team | LGPL-2.0（FLTK の例外条項つき） | https://www.fltk.org/ |
| tcjp-xfonts-jis | k14（font-misc-misc 1.1.3） | X.Org | パブリックドメイン | https://www.x.org/releases/individual/font/ |
| tcjp-xfonts-jis | jiskan16（font-jis-misc 1.0.4） | X.Org（JIS X 9051-1984 より） | 「by permission to use」（COPYING 同梱） | https://www.x.org/releases/individual/font/ |
| tcjp-setup | 設定スクリプト | Tiny Core Linux Japanese Edition | GPL-2.0 | このリポジトリ |

## このリポジトリのファイル / Files in this repository
- すべて GPL-2.0（[LICENSE](../LICENSE)）。
- `tools/isoread.pl` は、このプロジェクトのメンバーの個人用ビルドから流用したもので、同じく GPL-2.0 で公開します。
- `po/ja.upstream.po`：本家 GUI ツールの日本語訳（fltk_projects の translations/ja.po）。Launchpad の tctools 翻訳から書き出されたもの（翻訳者 hatochan さん、BALLOON a.k.a. Fu-sen. さんほか）。Launchpad の訳は BSD ライセンス。
- `po/ja.overrides.tsv`・`po/ja.po`：tcjp が短くした訳と追加した訳（BSD）。tcjp-locale.tcz に tinycore.mo として入る。詳しくは [po/README.md](../po/README.md)
- 旧プロジェクト（OSDN tinycore-jp 4.5.2）のファイルそのものは入れていません。
