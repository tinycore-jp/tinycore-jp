#!/bin/bash
# ISO に入れた部品のソースを集めて、Releases に付ける tar を作る
#   usage: bash tools/collect-sources.sh        （src/ で実行。一覧は config/sources.txt）
#   取得物: cache/sources/<まとまり>/ （2回目以降は再利用）
#   出力:   out-src/tinycore-jp-<版>-src-<まとまり>.tar と out-src/SOURCES.md
set -euo pipefail
cd "$(dirname "$0")/.."
TCJPVER=${TCJPVER:-0.1-alpha}
TC=http://tinycorelinux.net
C=cache/sources; O=out-src
mkdir -p "$C" "$O"
LIST=$(mktemp); trap 'rm -f "$LIST"' EXIT     # まとまり<TAB>ファイル<TAB>出どころ

fetch() { # url dest
  [ -s "$2" ] && return 0
  echo "  download: $1"
  local i; for i in $(seq 1 30); do
    curl -fsSL --retry 3 -C - -o "$2.part" "$1" && { mv "$2.part" "$2"; return 0; }
    echo "  （途切れたので続きから取り直し $i）"; sleep 3
  done
  return 1
}
add() { printf '%s\t%s\t%s\n' "$1" "$2" "$3" >> "$LIST"; }

while read -r grp kind loc name; do
  [ -z "${grp:-}" ] && continue
  case "$grp" in \#*|TC=*) continue;; esac
  loc=${loc//\$TC/$TC}; [ "${name:-}" = "#" ] && name=""; case "${name:-}" in \#*) name="";; esac
  mkdir -p "$C/$grp"
  case "$kind" in
    url)
      f=${name:-${loc##*/}}; fetch "$loc" "$C/$grp/$f"; add "$grp" "$f" "$loc" ;;
    dir)
      sub=$(basename "$loc"); mkdir -p "$C/$grp/$sub"
      for f in $(curl -fsS "$loc" | grep -oE 'href="[^"?/]+"' | sed 's/href=//;s/"//g'); do
        fetch "$loc$f" "$C/$grp/$sub/$f"; add "$grp" "$sub/$f" "$loc$f"
      done ;;
    git)
      sha=$(curl -fsS "https://api.github.com/repos/$loc/commits/HEAD" | grep '"sha"' | sed 's/.*"sha": *"\([0-9a-f]*\)".*/\1/' | sed -n 1p || true)
      [ -n "$sha" ] || { echo "コミットが分かりません: $loc"; exit 1; }
      f="${loc#*/}-${sha:0:12}.tar.gz"
      fetch "https://github.com/$loc/archive/$sha.tar.gz" "$C/$grp/$f"; add "$grp" "$f" "https://github.com/$loc (commit $sha)" ;;
    local)
      f=${name:-${loc##*/}}; [ -s "$loc" ] || { echo "ありません: $loc（先に build.sh を実行）"; exit 1; }
      cp -u "$loc" "$C/$grp/$f"; add "$grp" "$f" "${loc}" ;;
    *) echo "不明な種類: $kind"; exit 1 ;;
  esac
done < <(tr -d '\r' < config/sources.txt | sed -e 's/[[:space:]]#.*//')

echo "== SOURCES.md と tar を作る"
S=$O/SOURCES.md
{
  echo "# Tiny Core Linux Japanese Edition $TCJPVER — ソース一覧 / Source list"
  echo
  echo "ISO（TinyCore-17.1-ja.iso）に入っている部品のソースです。本家と元の配布元のファイルを無改変で集めました。"
  echo "These are the sources of the components in the ISO, collected unmodified from Tiny Core Linux and the original upstreams."
  echo
  echo "本家の入手先 / Upstream: $TC/17.x/x86/release/src/ , $TC/17.x/x86/tcz/src/ (16.x, 15.x, 10.x, 5.x も使用 / also used)"
  echo "このプロジェクトのスクリプト / Our scripts: https://github.com/tinycore-jp/tinycore-jp"
  echo
}> "$S"
for grp in kernel core ext; do
  grep -q "^$grp	" "$LIST" || continue
  T=tinycore-jp-$TCJPVER-src-$grp.tar
  { echo "## $T"; echo; echo "| ファイル / File | 大きさ / Bytes | SHA256 | 出どころ / Source |"; echo "| --- | ---: | --- | --- |"; } >> "$S"
  files=()
  while IFS=$'\t' read -r g f src; do
    [ "$g" = "$grp" ] || continue
    files+=("$f")
    printf '| %s | %s | `%s` | %s |\n' "$f" "$(stat -c %s "$C/$grp/$f")" "$(sha256sum "$C/$grp/$f" | cut -d' ' -f1)" "$src" >> "$S"
  done < "$LIST"
  echo >> "$S"
done
# 注記（見つからないソース・版を推定したものなど）
[ -f config/sources-notes.md ] && { tr -d '\r' < config/sources-notes.md; echo; } >> "$S"
for grp in kernel core ext; do
  grep -q "^$grp	" "$LIST" || continue
  T=tinycore-jp-$TCJPVER-src-$grp.tar
  mapfile -t files < <(awk -F"	" -v g="$grp" '$1==g{print $2}' "$LIST")
  cp "$S" "$C/$grp/SOURCES.md"
  (cd "$C/$grp" && tar --format=gnu --owner=0 --group=0 -cf "../../../$O/$T" SOURCES.md "${files[@]}")
  echo "  $T: $(stat -c %s "$O/$T") バイト"
done
(cd "$O" && sha256sum *.tar > SHA256SUMS-src.txt)
ls -l "$O"
du -cb "$O"/*.tar | tail -1
