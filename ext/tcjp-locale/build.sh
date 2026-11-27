#!/bin/sh
# QEMU 内の Tiny Core で実行される（root）。$PKG に拡張の中身を作る。
# localedef は glibc_apps.tcz、元データは glibc_i18n_locale.tcz（/usr/share/i18n）
set -e
CM=/tmp/tcjp-charmaps
mkdir -p "$CM" "$PKG/usr/lib/locale"
zcat /usr/share/i18n/charmaps/UTF-8.gz > "$CM/UTF-8"
# -c: 警告があっても出力する（ja_JP の定義は警告が出ることがある）
localedef -c -i ja_JP -f "$CM/UTF-8" "$PKG/usr/lib/locale/ja_JP.UTF-8" || [ -f "$PKG/usr/lib/locale/ja_JP.UTF-8/LC_CTYPE" ]
# glibc は "ja_JP.UTF-8" と正規化した "ja_JP.utf8" の両方を探す
ln -s ja_JP.UTF-8 "$PKG/usr/lib/locale/ja_JP.utf8"
ls -l "$PKG/usr/lib/locale/ja_JP.UTF-8"
