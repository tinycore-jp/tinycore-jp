## 注記 / Notes

### wbar 2.3.0（見つからないソース / Missing source）
- 本家 TinyCore の `wbar.tcz` は wbar 2.3.0（本家のパッチ入り）です。元の配布元 code.google.com は閉鎖していて、2.3.0 の tarball も本家のパッチも見つかりませんでした。
- 代わりに「近い版」として、作者のリポジトリ（rodolf0/wbar、取得時点のコミット）と Debian の wbar 2.3.4 の元 tarball を入れています。**これは wbar.tcz の正確なソースではありません。**
- 本家のフォーラムで正確なソースを問い合わせます。見つかり次第、差し替えます。
- The upstream `wbar.tcz` is wbar 2.3.0 with Tiny Core patches. Its original site (code.google.com) is gone and we could not find the 2.3.0 tarball or the patches. As the closest available sources we include the author's repository (rodolf0/wbar) and Debian's wbar 2.3.4 orig tarball. **These are not the exact sources of wbar.tcz.** We will ask Team Tiny Core and replace them when found.

### 版を推定したもの / Versions estimated
- core.gz の `libsysfs`（sysfsutils 2.1.0）と `bcrypt`（1.1）、Xlibs の `xlsfonts`（1.0.8）と `showrgb`（rgb 1.1.0）は、バイナリに版の表示が無いため推定です。
- Versions of sysfsutils, bcrypt, xlsfonts and rgb are estimates because the binaries do not report them.

### そのほか / Others
- 本家 GUI の翻訳（base-locale.tcz）の元は、fltk_projects の `translations/`（`ja.po` を含む）です。
- 本家 GUI ツール（Xprogs）は fltk_projects、Xvesa は tinyx、tc-config などのスクリプトは Core-scripts（いずれも github.com/tinycorelinux）です。
- `mplus-fonts.tcz` の本家のソースは、旧プロジェクト（OSDN tinycore-jp）の `tinycore-ja-source-4.5.2.tar.gz` です。
- `tcjp-fltk-xft.tcz` の `libfltk.so.1.3` は本家 `fltk-full.tcz` から取り出したもので、ソースは fltk-1.3（1.3.11）と同じです。

### 本家 GUI の日本語訳 / Japanese translation of the GUI tools
- `tcjp-locale.tcz` の `tinycore.mo` の元は、このプロジェクトのリポジトリの `po/ja.po` です（本家 fltk_projects の translations/ja.po に tcjp が手を入れたもの。Launchpad 由来の訳で BSD ライセンス）。
- The `tinycore.mo` in `tcjp-locale.tcz` is built from `po/ja.po` in our repository (based on translations/ja.po of fltk_projects, Launchpad translations under the BSD license).
