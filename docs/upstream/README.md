# 本家に送る修正の案（未送付）

| ファイル | 内容 |
| --- | --- |
| `mnttool-refresh-gettext.patch` | マウントツールの「Refresh」ボタンを翻訳できるようにする（今はソースに英語で直書きされていて、どの言語でも英語のまま） |

ほかに翻訳の対象になっていない文：Apps・ScmApps の「First run - would you like the system to pick the fastest mirror?」（`fl_choice` / `fl_ask` に直書き）。
本家が取り込めば、tcjp は `po/ja.overrides.tsv` に訳を足すだけで日本語にできる。
送るときはユーザーの了解を取ってから（本家フォーラムか GitHub の tinycorelinux/fltk_projects）。
