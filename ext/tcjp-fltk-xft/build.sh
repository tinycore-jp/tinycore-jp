#!/bin/sh
# QEMU 内で実行。本家 fltk-full.tcz から Xft 対応の libfltk.so.1.3 だけを取り出す
# （本家 fltk-1.3.tcz は Xft なしのビルドで、日本語を X のコアフォントで描こうとして「□」になる）
set -e
X=/tmp/fltk-full
rm -rf "$X"
unsquashfs -n -d "$X" /tmp/job/tcz/extract/fltk-full.tcz >/dev/null
mkdir -p "$PKG/usr/local/lib/fltk-xft"
cp "$X/usr/local/fltk-full/libfltk.so.1.3" "$PKG/usr/local/lib/fltk-xft/"
# 参考: ライブラリの中に名前が出てくる .so（DT_NEEDED と dlopen の両方。libgtk-3 は dlopen で、無くても動く）
echo "  libfltk.so.1.3 refs: $(grep -a -o 'lib[A-Za-z0-9_+-]*\.so\.[0-9]*' "$PKG/usr/local/lib/fltk-xft/libfltk.so.1.3" | sort -u | tr '\n' ' ')"
