#!/usr/bin/perl
# .po から .mo（GNU gettext のバイナリ形式）を作る。msgfmt が無い Windows 用
#   usage: perl tools/po2mo.pl in.po out.mo
#   対応: 単純な msgid/msgstr（複数行の文字列も可）。msgctxt・複数形・fuzzy は対象外（fuzzy は飛ばす）
use strict; use warnings;
my ($in, $out) = @ARGV; die "usage: in.po out.mo\n" unless $out;
open my $f, '<:raw', $in or die "$in: $!"; local $/; my $t = <$f>; close $f;
$t =~ s/\r\n/\n/g;
sub unq { my $s = shift; my $r = ''; while ($s =~ /"((?:[^"\\]|\\.)*)"/g) { $r .= $1 } $r =~ s/\\(.)/$1 eq 'n' ? "\n" : $1 eq 't' ? "\t" : $1/ge; $r }
my %m;
for my $b (split /\n\n+/, $t) {
  next if $b =~ /^#, .*fuzzy/m;
  my ($id) = $b =~ /^msgid ((?:"(?:[^"\\]|\\.)*"\s*)+)/m or next;
  my ($st) = $b =~ /^msgstr ((?:"(?:[^"\\]|\\.)*"\s*)+)/m or next;
  my ($i, $s) = (unq($id), unq($st));
  next if $s eq '' ;
  $m{$i} = $s;
}
my @k = sort keys %m; my $n = @k;
my $oo = 28; my $to = $oo + 8 * $n; my $d = $to + 8 * $n;
my ($ot, $tt, $data) = ('', '', '');
for my $k (@k) { $ot .= pack('VV', length $k, $d + length $data); $data .= $k . "\0" }
for my $k (@k) { $tt .= pack('VV', length $m{$k}, $d + length $data); $data .= $m{$k} . "\0" }
open my $o, '>:raw', $out or die "$out: $!";
print $o pack('VVVVVVV', 0x950412de, 0, $n, $oo, $to, 0, $d), $ot, $tt, $data;
close $o;
print "  $out: $n 件\n";
