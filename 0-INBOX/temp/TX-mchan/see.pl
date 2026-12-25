require './0-INBOX/temp/TX-mchan/common.pl';
use strict; use warnings; use utf8; our $W;
my @par; { my @l=lines("$W/root-snapshot.md"); my $fm=0; my @cur;
  my $flush=sub { return unless @cur; my $id; $id=$1 if $cur[-1]=~/\^(\d+-\d+)\s*$/; s/\s*\^\d+-\d+\s*$// for @cur; push @par,{id=>$id//'-',lines=>[@cur]}; @cur=() };
  for (@l) { if ($fm<2) { $fm++ if /^---\s*$/; next } my $x=$_; $x=~s/\x{200b}//g; if ($x=~/^#/ || $x!~/\S/) { $flush->(); next } push @cur,$x } $flush->(); }
my @c=map { my $x=$_; $x=~s/\x{200b}//g; $x } lines("$W/source-snapshot.md");
my %pos; open my $h,'<:utf8',"$W/align.tsv" or die; while (<$h>) { chomp; my ($ch,$p,$ln,$s,$L,$col,$g)=split /\t/,$_,-1; push @{$pos{$p}},[$L,$col] if $g ne '' }
for my $a (@ARGV) { my ($x,$y)=split /-/,$a; for my $p ($x..($y//$x)) { my @m=@{$pos{$p}||[]};
  print "### $p [$par[$p]{id}] ",join(' / ',@{$par[$p]{lines}}),"\n";
  if (@m) { my ($L,$col)=@{$m[0]}; my $z=$m[-1]; print "   first L$L:$col …",substr($c[$L-1],$col>40?$col-40:0,$col>40?40:$col),"▶",substr($c[$L-1],$col,60),"  | last L$z->[0]:$z->[1]\n" } } }
