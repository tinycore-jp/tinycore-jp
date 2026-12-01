#!/usr/bin/perl
# po/ja.upstream.po に po/ja.overrides.tsv の訳を当てて po/ja.po を作る
#   usage: perl tools/po-apply.pl po/ja.upstream.po po/ja.overrides.tsv po/ja.po
use strict; use warnings; use utf8;
binmode STDOUT, ":encoding(UTF-8)"; binmode STDERR, ":encoding(UTF-8)";
my ($in, $ov, $out) = @ARGV; die "usage: upstream.po overrides.tsv out.po\n" unless $out;
my %new; my @order;
open my $o, '<:encoding(UTF-8)', $ov or die "$ov: $!";
while (<$o>) { s/\r?\n$//; next if /^#/ || !/\t/; my ($id, $s) = split /\t/, $_, 2; $new{$id} = $s; push @order, $id }
close $o;
open my $f, '<:encoding(UTF-8)', $in or die "$in: $!"; local $/; my $t = <$f>; close $f;
$t =~ s/\r\n/\n/g;
my %done;
my @blocks = split /\n\n/, $t;
for my $b (@blocks) {
  my ($id) = $b =~ /^msgid "(.*)"$/m; next unless defined $id && exists $new{$id};
  (my $s = $new{$id}) =~ s/(["\\])/\\$1/g;
  $b =~ s/^msgstr ".*"$/msgstr "$s"/m;
  $b =~ s/^#, fuzzy\n//m;
  $done{$id} = 1;
}
my @miss = grep { !$done{$_} } @order;
warn "  ja.po に無い msgid: $_\n" for @miss;
$blocks[0] =~ s/^"PO-Revision-Date: .*"$/"PO-Revision-Date: 2026-12-01 00:00+0900\\n"/m;
$blocks[0] =~ s/^"Last-Translator: .*"$/"Last-Translator: Tiny Core Linux Japanese Edition (tinycore-jp)\\n"/m;
$blocks[0] =~ s/^(# Japanese translation for tctools\n)/$1# Modified by Tiny Core Linux Japanese Edition (tinycore-jp), 2026: shorter labels and missing translations.\n/m;
open my $w, '>:encoding(UTF-8)', $out or die "$out: $!"; print $w join("\n\n", @blocks); close $w;
printf "  %d 件の訳を変更 -> %s\n", scalar(keys %done), $out;
