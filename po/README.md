# po — 本家 GUI ツールの日本語訳（tcjp 版）

| ファイル | 中身 |
| --- | --- |
| `ja.upstream.po` | 本家の訳そのもの（github.com/tinycorelinux/fltk_projects の `translations/ja.po`、2014-06-12 版）。本家 `base-locale.tcz` の日本語訳の元 |
| `ja.overrides.tsv` | tcjp が変えた訳の一覧（ボタンからはみ出す訳を短くしたもの、本家で空だった訳） |
| `ja.po` | `perl tools/po-apply.pl po/ja.upstream.po po/ja.overrides.tsv po/ja.po` で作ったもの。build.sh が `tools/po2mo.pl` で tinycore.mo にして tcjp-locale.tcz に入れる |

## 出どころとライセンス
- 本家の訳は Launchpad（Rosetta）の tctools 翻訳から書き出されたもの。翻訳者は hatochan さん、BALLOON a.k.a. Fu-sen. さんほか Launchpad の翻訳者の皆さん。
  2010〜2012年の旧プロジェクト（OSDN tinycore-jp）の `Xprogs-ja/fltk_projects-ja/ja.po` も同じ Launchpad の訳がもと。
- Launchpad で作られた訳は BSD ライセンスで提供されます（Launchpad の利用条件）。本家 `base-locale.tcz` の表記も BSD。
- tcjp の変更（`ja.overrides.tsv`）も同じく BSD で提供します。

## はみ出しの確認
`perl tools/pofit.pl po/ja.po <fltk_projects のフォルダ>` で、ソースに書かれたボタンなどの幅と訳の長さを比べ、はみ出しそうなものを出します
（全角 = 14px、半角 = 8.4px の見積もり。ラベルが部品の外に描かれる入力欄・ダイヤル・チェックボックスは誤検出になることがあります）。
