#!/usr/bin/perl
# 本家 GUI ツール（fltk_projects）のソースからボタンなどの幅を読み、訳がはみ出しそうなものを出す
#   usage: perl tools/pofit.pl ja.po <fltk_projects のフォルダ> [all]
#   文字の幅の見積もり: 全角 = 文字の大きさ、半角 = 0.6 倍、空白 = 0.3 倍（M PLUS 1p、FLTK の既定 14px）
use strict; use warnings; use utf8;
binmode STDOUT, ':encoding(UTF-8)';
my ($po, $dir, $all) = @ARGV;
die "usage: ja.po fltk_projects_dir [all]\n" unless $dir;
open my $f, '<:encoding(UTF-8)', $po or die "$po: $!"; local $/; my $t = <$f>; close $f;
my %tr;
for my $b (split /\n\n/, $t) {
  my ($id) = $b =~ /^msgid "(.*)"$/m; my ($s) = $b =~ /^msgstr "(.*)"$/m;
  $tr{$id} = $s if defined $id && defined $s && $s ne '';
}
sub px {
  my ($s, $sz) = @_; $s =~ s/&//g; my $w = 0;
  for my $c (split //, $s) { $w += ord($c) > 0x2E80 ? $sz : ($c eq ' ' ? $sz * 0.3 : $sz * 0.6) }
  return int($w);
}
my $re = qr/new (Fl_\w+)\((-?\d+),\s*(-?\d+),\s*(\d+),\s*(\d+),\s*(?:my)?gettext\("((?:[^"\\]|\\.)*)"\)/;
my %seen; my $ng = 0;
for my $file (sort glob "$dir/*/*.cxx") {
  open my $h, '<:encoding(UTF-8)', $file or next; local $/ = "\n"; my @L = <$h>; close $h;
  for my $i (0 .. $#L) {
    next unless $L[$i] =~ $re;
    my ($cls, $w, $id) = ($1, $4, $6);
    next unless exists $tr{$id};
    next if $cls =~ /Window|Tabs|Scroll|Pack|Tile|Browser|Text_Display|Text_Editor/;
    my $x = $2;
    my ($sz, $align) = (14, '');
    for my $j ($i + 1 .. ($i + 8 > $#L ? $#L : $i + 8)) {
      last if $L[$j] =~ /new Fl_/;
      $sz = $1 if $L[$j] =~ /labelsize\((\d+)\)/;
      $align .= $1 if $L[$j] =~ /align\(([^;]*)\)/;
    }
    # ラベルの置き場所: 入力欄・選択欄は部品の左（窓の左端からの余白で見積もる）、
    # 丸・四角のボタンは右（部品の幅から印の分を引く）、ほか（ボタン・グループの見出し）は部品の幅の中
    # align(FL_ALIGN_TOP など) で上下に置かれたラベルは部品の幅で見る
    my $avail = $align =~ /TOP|BOTTOM|Fl_Align\(1\)|Fl_Align\(2\)|Fl_Align\(5\)|Fl_Align\(6\)|Fl_Align\(9\)|Fl_Align\(10\)/ ? $w
              : $cls =~ /Input|Output|Choice|Counter|Spinner/ ? $x - 4
              : $cls =~ /Round_Button|Check_Button|Light_Button/ ? $w - 22 : $w - 8;
    my $need = px($tr{$id}, $sz);
    (my $rel = $file) =~ s{.*/([^/]+/[^/]+)$}{$1};
    next if $seen{"$rel:$id"}++;
    my $bad = $need > $avail;
    $ng++ if $bad;
    printf "%s\t%s:%d\t%s w=%d avail=%d need=%d\t%s => %s\n", ($bad ? 'NG' : 'ok'), $rel, $i + 1, $cls, $w, $avail, $need, $id, $tr{$id}
      if $bad || $all;
  }
}
print "NG: $ng\n";
