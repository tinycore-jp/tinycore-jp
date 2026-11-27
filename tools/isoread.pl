# perl isoread.pl image.iso outdir  : extracts all files (ISO9660, prefers RR names)
use strict; my ($iso,$out)=@ARGV; open my $f,'<:raw',$iso or die; sub rd{my($l,$n)=@_;seek $f,$l*2048,0;read $f,my $b,$n;$b}
my $pvd=rd(16,2048); my $root=substr($pvd,156,34);
sub walk{ my($rec,$path)=@_; my($lba,$len)=unpack('x2 V x4 V',$rec); my $d=rd($lba,$len); my $p=0;
 while($p<length $d){ my $rl=ord substr($d,$p,1); if(!$rl){$p=(int($p/2048)+1)*2048;next}
  my $r=substr($d,$p,$rl); my $nl=ord substr($r,32,1); my $n=substr($r,33,$nl); my $fl=ord substr($r,25,1);
  my $su=substr($r,33+$nl+(($nl%2)?0:1)); if($su=~/NM(.)\x01\x00(.*)/s){ my $l=ord($1)-5; $n=substr($2,0,$l) } else { $n=~s/;1$//; $n=~s/\.$//; $n=lc $n }
  if($n ne "\0" && $n ne "\x01"){ if($fl&2){ mkdir "$out$path/$n"; walk($r,"$path/$n") } else { my($fl2,$fz)=unpack('x2 V x4 V',$r); open my $o,'>:raw',"$out$path/$n"; print $o rd($fl2,$fz); close $o; print "$path/$n $fz\n" } }
  $p+=$rl } }
mkdir $out; walk($root,"");
