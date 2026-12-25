use strict; use warnings; use utf8; binmode STDOUT,':utf8';
my $d='0-INBOX/temp/TX-rang';
sub rd { open my $h,'<:raw',$_[0] or die; local $/; my $x=<$h>; utf8::decode($x); $x=~s/[\x{200b}\x{feff}\r]//g; split /\n/,$x }
sub syl { [ grep { length } split /[་།༑༔༈༄༅༌༎\s\x{a0}]+/,$_[0] ] }
sub lcs { my ($a,$b)=@_; my @p=(0) x (@$b+1); for my $x (@$a) { my @c=(0); for my $j (1..@$b) { $c[$j]= $x eq $b->[$j-1] ? $p[$j-1]+1 : ($p[$j]>$c[$j-1]?$p[$j]:$c[$j-1]) } @p=@c } $p[-1] }
sub sim { my ($a,$b)=(syl($_[0]),syl($_[1])); @$a+@$b ? 2*lcs($a,$b)/(@$a+@$b) : 0 }
my @c=rd("$d/source-snapshot.md");
my %par; for (rd("$d/root-lines.tsv")) { my ($k,$i,$t)=split /\t/,$_,3; $par{$k}[$i-1]=$t }
my @P=map { [split /\t/] } rd("$d/placed.tsv");
for my $n (1..$#P) { my ($k,$from,$to,$L,$col)=@{$P[$n]}; my $p=$P[$n-1]; next unless $col==0 && $L==$p->[3] && $p->[4]==0;
  my ($best,$off)=(0,0); for my $o (0..7) { last unless ($c[$L-1+$o]//'')=~/\S/; last if $o && length($c[$L-1+$o])>60; my $s=sim($par{$k}[$from-1],$c[$L-1+$o]); ($best,$off)=($s,$o) if $s>$best }
  my $prevbest=0; my $po=0; for my $o (0..7) { last unless ($c[$L-1+$o]//'')=~/\S/; my $s=sim($par{$p->[0]}[$p->[2]-1],$c[$L-1+$o]); ($prevbest,$po)=($s,$o) if $s>$prevbest }
  printf "%s:%d L%d prev=%s(last at +%d %.2f) this first at +%d %.2f\n",$k,$from,$L,$p->[0],$po,$prevbest,$off,$best;
  print "     root: $par{$k}[$from-1]\n"; for my $o (0..$off) { print "     +$o $c[$L-1+$o]\n" if $off }
}
