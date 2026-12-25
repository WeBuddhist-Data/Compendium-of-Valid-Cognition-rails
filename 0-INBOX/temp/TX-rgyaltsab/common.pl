use strict; use warnings; use utf8; binmode STDOUT,':utf8';
our $W='0-INBOX/temp/TX-rgyaltsab';
sub slurp { open my $h,'<:raw',$_[0] or die "$_[0]: $!"; local $/; my $t=<$h>; utf8::decode($t); $t }
sub lines { my $t=slurp($_[0]); $t=~s/\r//g; split /\n/,$t,-1 }
sub syl { my $s=shift; $s=~s/\x{200b}|\x{feff}//g; grep { length } split /[་།༑༔༈༄༅༌\s\x{a0}]+/,$s }
# root: one record per content line
our @R; { my @l=lines("$W/root-snapshot.md"); my @cur; my $fm=0;
  for (@l) { if ($fm<2) { $fm++ if /^---\s*$/; next } my $x=$_; $x=~s/\x{200b}//g; next if $x=~/^#/; if ($x!~/\S/) { next }
    my $id; $id=$1 if $x=~s/\s*\^(\d+-\d+)\s*$//; push @cur,$x; if ($id) { my $k=0; push @R,{id=>$id,k=>++$k-1,n=>scalar(@cur),text=>$_,syl=>[syl($_)]} for (); my $i=0; for my $t (@cur) { push @R,{id=>$id,k=>$i++,n=>scalar(@cur),text=>$t,syl=>[syl($t)]} } @cur=() } } }
sub lcs { my ($a,$b)=@_; my @p=(0)x(@$b+1); for my $x (@$a) { my @c=(0); for my $j (1..@$b) { push @c, $x eq $b->[$j-1] ? $p[$j-1]+1 : ($p[$j]>$c[$j-1]?$p[$j]:$c[$j-1]) } @p=@c } $p[-1] }
1;
