#!/usr/bin/perl
# ディレクトリから initramfs 用の cpio (newc) + gzip を作る（cpio コマンド不要、Git Bash の perl で動く）
# usage: perl mkcpio.pl srcdir out.gz
#   所有者はすべて root。#! で始まるファイルと bin/ sbin/ の下は 755、それ以外は 644、ディレクトリは 755。
#   テキストの CRLF は LF に直す。
use strict; use warnings;
my ($src, $out) = @ARGV; die "usage: srcdir out.gz\n" unless $out;
my @ent; my $ino = 1000; my $now = time;
sub walk {
  my ($abs, $rel) = @_;
  opendir my $dh, $abs or die "$abs: $!";
  for my $n (sort grep { !/^\.\.?$/ } readdir $dh) {
    my $a = "$abs/$n"; my $r = $rel eq '' ? $n : "$rel/$n";
    if (-d $a) { push @ent, [$r, 040755, '']; walk($a, $r) }
    else {
      open my $fh, '<:raw', $a or die "$a: $!"; local $/; my $d = <$fh> // ''; close $fh;
      $d =~ s/\r\n/\n/g if $d !~ /\0/;
      my $mode = ($d =~ /^#!/ || $r =~ m{(^|/)s?bin/}) ? 0100755 : 0100644;
      push @ent, [$r, $mode, $d];
    }
  }
}
walk($src, '');
open my $o, '|-', "gzip -9 -n > \"$out\"" or die $!; binmode $o;
my $total = 0;
my $emit = sub {
  my ($name, $mode, $data) = @_;
  my @f = ($ino++, $mode, 0, 0, ($mode & 040000) ? 2 : 1, $now, length $data, 0, 0, 0, 0, length($name) + 1, 0);
  my $h = '070701' . join('', map { sprintf '%08X', $_ } @f) . $name . "\0";
  $h .= "\0" x ((4 - length($h) % 4) % 4);
  $data .= "\0" x ((4 - length($data) % 4) % 4);
  print $o $h, $data; $total += length($h) + length($data);
};
$emit->(@$_) for @ent;
$emit->('TRAILER!!!', 0, '');
print $o "\0" x ((512 - $total % 512) % 512);
close $o or die "gzip failed";
printf "cpio: %d entries -> %s\n", scalar @ent, $out;
