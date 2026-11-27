#!/bin/sh
# QEMU のビルド用VM（Tiny Core 17.x）の中で root で実行される。
#   1. ビルド用の拡張（localedef, mksquashfs, mkisofs）を読み込む
#   2. ext/ の定義から tcjp-*.tcz を作る
#   3. TinyCore の ISO の cde に拡張を足して日本語版 ISO を作る
#   4. 結果（out/）を出力ディスクに tar で書く
# usage: sh job.sh /dev/sdX(出力ディスク)
set -e
OUTDEV=$1
J=/tmp/job
OUT=/tmp/out
. "$J/TCJP-INPUT"          # TCVER TCJPVER VOLID ISONAME EXTS SITE
rm -rf "$OUT"; mkdir -p "$OUT/tcz"
chmod -R a+rX "$J"

step() { echo; echo "== $*"; }

step "ビルド用の拡張を読み込む"
for t in $(cat "$J/tcz/builder.lst"); do
	su tc -c "tce-load -i $J/tcz/builder/$t" >/dev/null || { echo "tce-load failed: $t"; exit 1; }
done
command -v localedef mksquashfs mkisofs

step "core.gz の部品の版（ソース一覧 config/sources.txt の確認用）"
for c in "udevadm --version" "sudo -V" "zsync -V" "pccardctl -V" "bcrypt -v" "busybox"; do
	echo "\$ $c: $($c 2>&1 | head -1)"
done

step "Xlibs.tcz の部品の版（ソース一覧の確認用）"
rm -rf /tmp/xlibs
unsquashfs -n -d /tmp/xlibs "$J/iso/cde/optional/Xlibs.tcz" usr/local/share/Xlibs >/dev/null 2>&1 && cat /tmp/xlibs/usr/local/share/Xlibs/versions || echo "(versions が読めません)"

step "tcjp 拡張を作る: $EXTS"
for n in $EXTS; do
	E=$J/ext/$n
	PKG=/tmp/pkg/$n
	rm -rf "$PKG"; mkdir -p "$PKG"
	[ -d "$E/files" ] && cp -a "$E/files/." "$PKG/"
	[ -f "$E/build.sh" ] && PKG=$PKG sh "$E/build.sh"
	# 所有者とパーミッション（Windows 側の属性は当てにしない）
	chown -R 0:0 "$PKG"
	find "$PKG" -type d -exec chmod 755 {} +
	find "$PKG" -type f -exec chmod 644 {} +
	for d in "$PKG/usr/local/bin" "$PKG/usr/local/sbin"; do [ -d "$d" ] && chmod 755 "$d"/*; done
	if [ -d "$PKG/usr/local/tce.installed" ]; then
		chown 0:50 "$PKG/usr/local/tce.installed"; chmod 775 "$PKG/usr/local/tce.installed"
		chmod 755 "$PKG/usr/local/tce.installed"/*
	fi
	T=$OUT/tcz/$n.tcz
	mksquashfs "$PKG" "$T" -noappend -no-progress -quiet
	(cd "$PKG" && find . -not -type d | sed 's|^\.||' | sort) > "$T.list"
	(cd "$OUT/tcz" && md5sum "$n.tcz" > "$n.tcz.md5.txt")
	[ -f "$E/dep" ] && tr -d '\r' < "$E/dep" > "$T.dep"
	SIZE=$(du -h "$T" | cut -f1)
	tr -d '\r' < "$E/info" | sed -e "s|@SIZE@|$SIZE|" -e "s|@TCVER@|$TCVER|" -e "s|@TCJPVER@|$TCJPVER|" -e "s|@SITE@|$SITE|" > "$T.info"
	echo "  $n.tcz ($SIZE)"
done

step "ISO を作る: $ISONAME"
ISO=/tmp/iso
rm -rf "$ISO"; cp -a "$J/iso" "$ISO"
OPT=$ISO/cde/optional
for t in $(cat "$J/tcz/payload.lst"); do
	cp "$J/tcz/payload/$t" "$J/tcz/payload/$t.md5.txt" "$OPT/"
	[ -s "$J/tcz/payload/$t.dep" ] && cp "$J/tcz/payload/$t.dep" "$OPT/"
done
for n in $EXTS; do cp "$OUT/tcz/$n.tcz" "$OUT/tcz/$n.tcz.md5.txt" "$OPT/"; [ -f "$OUT/tcz/$n.tcz.dep" ] && cp "$OUT/tcz/$n.tcz.dep" "$OPT/"; done
# 依存順に onboot.lst / copy2fs.lst の後ろに足す（本家の TinyCore ISO と同じく、全部を列挙する）
for l in onboot.lst copy2fs.lst; do
	tr -d '\r' < "$J/tcz/payload.lst" >> "$ISO/cde/$l"
	for n in $EXTS; do echo "$n.tcz" >> "$ISO/cde/$l"; done
done
tr -d '\r' < "$J/isolinux.cfg" > "$ISO/boot/isolinux/isolinux.cfg"
[ -f "$J/boot.msg" ] && tr -d '\r' < "$J/boot.msg" > "$ISO/boot/isolinux/boot.msg"
rm -f "$ISO/boot/isolinux/boot.cat"
chown -R 0:0 "$ISO"; chmod -R a+rX "$ISO"
mkisofs -quiet -l -J -R -V "$VOLID" -A "Tiny Core Linux Japanese Edition $TCJPVER (TinyCore $TCVER)" \
	-no-emul-boot -boot-load-size 4 -boot-info-table \
	-b boot/isolinux/isolinux.bin -c boot/isolinux/boot.cat \
	-o "$OUT/$ISONAME" "$ISO"
(cd "$OUT" && md5sum "$ISONAME" > "$ISONAME.md5.txt")
cp "$ISO/cde/onboot.lst" "$OUT/onboot.lst"
ls -l "$OUT" "$OUT/tcz"

step "結果を出力ディスクに書く"
tar -cf "$OUTDEV" -C "$OUT" .
sync
