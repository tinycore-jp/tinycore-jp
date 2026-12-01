#!/bin/bash
# Tiny Core Linux 日本語版（tcjp）ビルドスクリプト
#   Windows の Git Bash で動く（Linux でも可）。必要: bash, curl, gzip, perl, md5sum, tar, QEMU (qemu-system-i386)
#   出力: out/TinyCore-<版>-ja.iso と out/tcz/tcjp-*.tcz
#
# 流れ:
#   1. 本家の TinyCore ISO・拡張・M+フォント・SKK辞書を cache/ に取得（2回目以降は再利用）
#   2. それらと ext/ の定義、vm/job.sh を1つの tar（入力ディスク）にまとめる
#   3. 本家の vmlinuz + core.gz に vm/bootlocal.sh を重ねて QEMU で起動し、
#      Tiny Core の中で localedef・mksquashfs・mkisofs を実行（Windows には無い道具を本家の拡張で使う）
#   4. VM が出力ディスクに書いた tar を out/ に展開
#
# NTT OS（同じユーザーの個人用ビルド）の build.sh の fetch / 依存解決 / isoread.pl を元にしています。
set -euo pipefail
cd "$(dirname "$0")"

TCVER=17.1                 # 本家のリリース
TCX=17.x
ARCH=x86
TCJPVER=${TCJPVER:-0.1.1-alpha}
BOOTCODES="lang=ja_JP.UTF-8 kmap=qwerty/jp106 tz=JST-9 noutc desktop=flwm_topside"
SITE=${SITE:-"https://github.com/tinycore-jp/tinycore-jp"}
MIRROR=${MIRROR:-http://tinycorelinux.net}
BASE=$MIRROR/$TCX/$ARCH
QEMU=${QEMU:-"/c/Program Files/qemu/qemu-system-i386.exe"}
VMMEM=${VMMEM:-1024}
EXTS="tcjp-locale tcjp-fonts tcjp-skk-jisyo tcjp-fltk-xft tcjp-xfonts-jis tcjp-setup"   # 作る順（tcjp-setup が他に依存）
ISONAME=TinyCore-$TCVER-ja.iso
VOLID=TinyCore-ja

CACHE=cache; WORK=work; OUT=out
mkdir -p "$CACHE/tcz" "$OUT"
rm -rf "$WORK"; mkdir -p "$WORK/in/tcz/builder" "$WORK/in/tcz/payload" "$WORK/in/tcz/extract" "$WORK/jobfs/opt"

fetch() { # url dest  (キャッシュがあれば再取得しない)
  [ -s "$2" ] || { echo "  download: ${1##*/}"; curl -fsSL --retry 3 -o "$2.part" "$1" && mv "$2.part" "$2"; }
}
md5ok() { (cd "$(dirname "$1")" && md5sum -c --status "$(basename "$1").md5.txt"); }
strip() { sed -e 's/#.*//' -e 's/[[:space:]]*$//' -e '/^$/d' "$1" | tr -d '\r'; }
winpath() { if command -v cygpath >/dev/null; then cygpath -w "$1"; else echo "$1"; fi; }

echo "== 1. 本家 TinyCore $TCVER の ISO"
fetch "$BASE/release/TinyCore-$TCVER.iso.md5.txt" "$CACHE/TinyCore-$TCVER.iso.md5.txt"
fetch "$BASE/release/TinyCore-$TCVER.iso" "$CACHE/TinyCore-$TCVER.iso"
md5ok "$CACHE/TinyCore-$TCVER.iso" || { echo "MD5 mismatch: TinyCore-$TCVER.iso"; rm -f "$CACHE/TinyCore-$TCVER.iso"; exit 1; }
perl tools/isoread.pl "$CACHE/TinyCore-$TCVER.iso" "$WORK/in/iso" >/dev/null
rm -f "$WORK/in/iso/boot/isolinux/boot.cat"
[ -f "$WORK/in/iso/boot/core.gz" ] || { echo "core.gz が ISO にありません"; exit 1; }

echo "== 2. 拡張の依存解決"
declare -A seen
resolve() { # name.tcz listvar
  local p=$1; local -n lst=$2
  [ -n "${seen[$p]:-}" ] && return; seen[$p]=1
  fetch "$BASE/tcz/$p.dep" "$CACHE/tcz/$p.dep" 2>/dev/null || : > "$CACHE/tcz/$p.dep"
  local d; for d in $(tr -d '\r' < "$CACHE/tcz/$p.dep"); do resolve "$d" "$2"; done
  lst+=("$p")
}
# ISO 入り（TinyCore の cde）は追加しない
for f in "$WORK/in/iso/cde/optional/"*.tcz; do seen[$(basename "$f")]=1; done
payload=(); for p in $(strip config/payload.txt | awk '{print $1}'); do resolve "$p.tcz" payload; done
seen=(); builder=(); for p in $(strip config/builder.txt | awk '{print $1}'); do resolve "$p.tcz" builder; done
echo "  ISOに追加: ${payload[*]}"
echo "  ビルド用: ${builder[*]}"

echo "== 3. 拡張の取得"
getall() { # dir names...
  local dir=$1; shift; local p
  for p in "$@"; do
    fetch "$BASE/tcz/$p" "$CACHE/tcz/$p"
    fetch "$BASE/tcz/$p.md5.txt" "$CACHE/tcz/$p.md5.txt"
    md5ok "$CACHE/tcz/$p" || { echo "MD5 mismatch: $p"; rm -f "$CACHE/tcz/$p"; exit 1; }
    cp "$CACHE/tcz/$p" "$CACHE/tcz/$p.md5.txt" "$dir/"
    [ -s "$CACHE/tcz/$p.dep" ] && cp "$CACHE/tcz/$p.dep" "$dir/"
    echo "$p" >> "$dir.lst"
  done
}
: > "$WORK/in/tcz/payload.lst"; : > "$WORK/in/tcz/builder.lst"
getall "$WORK/in/tcz/payload" "${payload[@]}"
getall "$WORK/in/tcz/builder" "${builder[@]}"
: > "$WORK/in/tcz/extract.lst"
getall "$WORK/in/tcz/extract" $(strip config/extract.txt | awk '{print $1".tcz"}')

echo "== 4. フォントと SKK 辞書"
GF=https://github.com/google/fonts/raw/main/ofl/mplus1p
fetch "$GF/MPLUS1p-Regular.ttf" "$CACHE/MPLUS1p-Regular.ttf"
fetch "$GF/MPLUS1p-Bold.ttf" "$CACHE/MPLUS1p-Bold.ttf"
fetch "https://github.com/google/fonts/raw/main/ofl/mplus1code/MPLUS1Code%5Bwght%5D.ttf" "$CACHE/MPLUS1Code-wght.ttf"   # 等幅（urxvt 用）
fetch "https://github.com/google/fonts/raw/main/ofl/mplus1code/OFL.txt" "$CACHE/MPLUS1Code-OFL.txt"
fetch "$GF/OFL.txt" "$CACHE/MPLUS1p-OFL.txt"
fetch https://github.com/skk-dev/dict/raw/master/SKK-JISYO.M "$CACHE/SKK-JISYO.M"
cp -r ext "$WORK/in/ext"
F=$WORK/in/ext/tcjp-fonts/files/usr/local/share/fonts/mplus1p; mkdir -p "$F"
cp "$CACHE/MPLUS1p-Regular.ttf" "$CACHE/MPLUS1p-Bold.ttf" "$F/"; cp "$CACHE/MPLUS1p-OFL.txt" "$F/OFL.txt"
C=$WORK/in/ext/tcjp-fonts/files/usr/local/share/fonts/mplus1code; mkdir -p "$C"
cp "$CACHE/MPLUS1Code-wght.ttf" "$C/MPLUS1Code-Variable.ttf"; cp "$CACHE/MPLUS1Code-OFL.txt" "$C/OFL.txt"
# 本家 GUI ツールの日本語訳（po/ja.po、tcjp で短くしたもの）を .mo にして tcjp-locale に入れる
M=$WORK/in/ext/tcjp-locale/files/usr/local/share/tcjp/locale/ja/LC_MESSAGES; mkdir -p "$M"
perl tools/po2mo.pl po/ja.po "$M/tinycore.mo"
mkdir -p "$WORK/in/ext/tcjp-skk-jisyo/files/usr/local/share/skk"
cp "$CACHE/SKK-JISYO.M" "$WORK/in/ext/tcjp-skk-jisyo/files/usr/local/share/skk/"
# JIS X 0208 のビットマップフォント（X.Org）。VM 内で PCF に変換する（tcjp-xfonts-jis）
fetch https://www.x.org/releases/individual/font/font-misc-misc-1.1.3.tar.xz "$CACHE/font-misc-misc-1.1.3.tar.xz"
fetch https://www.x.org/releases/individual/font/font-jis-misc-1.0.4.tar.xz "$CACHE/font-jis-misc-1.0.4.tar.xz"
J=$WORK/in/ext/tcjp-xfonts-jis/bdf; mkdir -p "$J"
tar -xJOf "$CACHE/font-misc-misc-1.1.3.tar.xz" font-misc-misc-1.1.3/k14.bdf > "$J/k14.bdf"
tar -xJOf "$CACHE/font-misc-misc-1.1.3.tar.xz" font-misc-misc-1.1.3/COPYING > "$J/COPYING.font-misc-misc"
tar -xJOf "$CACHE/font-jis-misc-1.0.4.tar.xz" font-jis-misc-1.0.4/jiskan16.bdf > "$J/jiskan16.bdf"
tar -xJOf "$CACHE/font-jis-misc-1.0.4.tar.xz" font-jis-misc-1.0.4/COPYING > "$J/COPYING.font-jis-misc"

echo "== 5. 入力ディスクと VM の initrd"
sed -e "s|@TCVER@|$TCVER|g" -e "s|@TCJPVER@|$TCJPVER|g" -e "s|@BOOTCODES@|$BOOTCODES|g" iso/isolinux.cfg > "$WORK/in/isolinux.cfg"
cp vm/job.sh "$WORK/in/job.sh"
cat > "$WORK/in/TCJP-INPUT" <<EOF
TCVER='$TCVER'
TCJPVER='$TCJPVER'
VOLID='$VOLID'
ISONAME='$ISONAME'
EXTS='$EXTS'
SITE='$SITE'
EOF
# 先頭のファイル名 TCJP-INPUT を VM 側が目印にする
(cd "$WORK/in" && tar --format=gnu --owner=0 --group=0 -cf ../input.tar TCJP-INPUT job.sh isolinux.cfg tcz ext iso)
cp vm/bootlocal.sh "$WORK/jobfs/opt/bootlocal.sh"
perl tools/mkcpio.pl "$WORK/jobfs" "$WORK/job.gz"
cat "$WORK/in/iso/boot/core.gz" "$WORK/job.gz" > "$WORK/vm.gz"
# 出力ディスク（VM が tar を書き込む）
printf 'TCJP-OUTPT' > "$WORK/output.img"; truncate -s 384M "$WORK/output.img"

echo "== 6. QEMU でビルド（数分かかります。ログ: $WORK/vm.log）"
[ -x "$QEMU" ] || command -v "$QEMU" >/dev/null || { echo "QEMU が見つかりません: $QEMU"; exit 1; }
timeout 3600 "$QEMU" -m "$VMMEM" -no-reboot -display none -monitor none \
  -kernel "$(winpath "$WORK/in/iso/boot/vmlinuz")" -initrd "$(winpath "$WORK/vm.gz")" \
  -append "loglevel=3 console=ttyS0 base norestore noswap text" \
  -drive "file=$(winpath "$WORK/input.tar"),format=raw,if=ide,index=0" \
  -drive "file=$(winpath "$WORK/output.img"),format=raw,if=ide,index=1" \
  -serial "file:$(winpath "$WORK/vm.log")" ${QEMU_EXTRA:-}
grep -a -q 'TCJP-RESULT: OK' "$WORK/vm.log" || { echo "VM でのビルドに失敗しました。$WORK/vm.log を見てください"; tail -40 "$WORK/vm.log"; exit 1; }

echo "== 7. 結果を取り出す"
# いったん out.new に出し、out/ を丸ごと入れ替える（out/ の ISO を QEMU などで開いていると入れ替えに失敗するので、そのときは out.new に残す）
rm -rf "$OUT.new" "$OUT.old"; mkdir -p "$OUT.new"
tar -xf "$WORK/output.img" -C "$OUT.new"
(cd "$OUT.new" && md5sum -c "$ISONAME.md5.txt")
if [ ! -e "$OUT" ] || mv "$OUT" "$OUT.old" 2>/dev/null; then
  mv "$OUT.new" "$OUT"; rm -rf "$OUT.old"
else
  echo "注意: $OUT/ が使用中（ISO を開いているプログラムがある）なので、新しい結果は $OUT.new/ に置きました"
  OUT=$OUT.new
fi
ls -l "$OUT" "$OUT/tcz"
echo "完了: $OUT/$ISONAME"
