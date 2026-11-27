#!/bin/sh
# QEMU 内で実行。JIS X 0208 のビットマップフォント（BDF、build.sh が bdf/ に置く）を PCF に変換する
# bdftopcf は本家 Xorg-7.7-bin.tcz から取り出して使う（Xorg-7.7-bin 自体は Mesa を引き込むので読み込まない）
set -e
X=/tmp/xorg-bin
rm -rf "$X"
unsquashfs -n -d "$X" /tmp/job/tcz/extract/Xorg-7.7-bin.tcz usr/local/bin/bdftopcf >/dev/null
F=$PKG/usr/local/lib/X11/fonts/misc
mkdir -p "$F" "$PKG/usr/local/share/tcjp"
E=$(dirname "$0")
: > "$PKG/usr/local/share/tcjp/fonts.dir.jis"
for b in "$E"/bdf/*.bdf; do
	n=$(basename "$b" .bdf)
	"$X/usr/local/bin/bdftopcf" -t "$b" | gzip -9n > "$F/$n.pcf.gz"
	xlfd=$(grep -m1 '^FONT ' "$b" | sed 's/^FONT //' | tr 'A-Z' 'a-z' | tr -d '\r')
	echo "$n.pcf.gz $xlfd" >> "$PKG/usr/local/share/tcjp/fonts.dir.jis"
	echo "  $n.pcf.gz: $xlfd"
done
mkdir -p "$PKG/usr/local/share/doc/tcjp-xfonts-jis"
cp "$E"/bdf/COPYING.* "$PKG/usr/local/share/doc/tcjp-xfonts-jis/"
