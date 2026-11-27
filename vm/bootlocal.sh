#!/bin/sh
# QEMU のビルド用VMで、起動の最後に root で実行される（core.gz に重ねる job.gz の /opt/bootlocal.sh）
# 入力ディスク（先頭が TCJP-INPUT の tar）を展開して job.sh を実行し、結果を出力ディスクに tar で書いて電源を切る
exec >/dev/ttyS0 2>&1
echo "TCJP-VM: start $(date)"
IN= ; OUTDEV=
i=0
while [ $i -lt 60 ]; do
	for d in /dev/sd? /dev/hd? /dev/vd?; do
		[ -b "$d" ] || continue
		m=$(dd if="$d" bs=10 count=1 2>/dev/null)
		[ "$m" = TCJP-INPUT ] && IN=$d
		[ "$m" = TCJP-OUTPT ] && OUTDEV=$d
	done
	[ -n "$IN" ] && [ -n "$OUTDEV" ] && break
	sleep 1; i=$((i + 1))
done
echo "TCJP-VM: input=$IN output=$OUTDEV"
if [ -n "$IN" ] && [ -n "$OUTDEV" ]; then
	mkdir -p /tmp/job && cd /tmp/job && tar -xf "$IN" && sh /tmp/job/job.sh "$OUTDEV" \
		&& echo "TCJP-RESULT: OK" || echo "TCJP-RESULT: FAIL"
else
	echo "TCJP-RESULT: FAIL (disks not found)"
	ls -l /dev/sd* /dev/hd* 2>/dev/null
fi
sync
poweroff
