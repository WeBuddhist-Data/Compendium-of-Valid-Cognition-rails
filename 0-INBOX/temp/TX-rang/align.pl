# align root lines to the verse lines the autocommentary itself contains
use strict; use warnings; use utf8; binmode STDOUT,':utf8';
my $d='0-INBOX/temp/TX-rang';
sub rd { open my $h,'<:raw',$_[0] or die; local $/; my $x=<$h>; utf8::decode($x); $x=~s/[\x{200b}\x{feff}\r]//g; split /\n/,$x }
sub syl { [ grep { length } split /[་།༑༔༈༄༅༌༎\s\x{a0}]+/,$_[0] ] }
sub lcs { my ($a,$b)=@_; my @p=(0) x (@$b+1); for my $x (@$a) { my @c=(0); for my $j (1..@$b) { $c[$j]= $x eq $b->[$j-1] ? $p[$j-1]+1 : ($p[$j]>$c[$j-1]?$p[$j]:$c[$j-1]) } @p=@c } $p[-1] }
my @c=rd("$d/source-snapshot.md");
# verse lines: short lines that end in a shad; a group is a run of them
my @isv; for my $i (8..$#c) { $isv[$i]=1 if $c[$i]=~/\S/ && length($c[$i])<=60 && $c[$i]=~/(?:[།༎༑]|[གཀཤ][\x{f71}-\x{f84}]*)[\s\x{a0}]*$/ }
my @cl; my ($g,$off)=(0,0);
for my $i (8..$#c) { my $x=$c[$i]; next unless $x=~/\S/;
  if ($isv[$i]) { if ($i>0 && $isv[$i-1]) { $off++ } else { $g++; $off=0 } }
  my $st=0; while ($x=~/(།[\s\x{a0}]*(?:།[\s\x{a0}]*)*|༎[\s\x{a0}]*|༑[\s\x{a0}]*(?:༑[\s\x{a0}]*)*|[གཀཤ][\x{f71}-\x{f84}]*[ \x{a0}]+|$)/g) { my $e=pos($x); my $s=substr($x,$st,$e-$st); push @cl,{L=>$i+1,col=>$st,s=>syl($s),v=>$isv[$i]?1:0,g=>$isv[$i]?$g:0,off=>$off,text=>$s} if $s=~/[\x{f40}-\x{f6c}]/; $st=$e; last if $e>=length $x } }
my @R; for (rd("$d/root-lines.tsv")) { my ($k,$i,$t)=split /\t/,$_,3; push @R,{k=>$k,i=>$i,s=>syl($t),t=>$t} }
my %ix; for my $j (0..$#cl) { my %u; $ix{$_}{$j}=1 for @{$cl[$j]{s}} }
my @pairs;
for my $i (0..$#R) { my $s=$R[$i]{s}; next unless @$s; my %h; my %u; for my $y (grep { !$u{$_}++ } @$s) { $h{$_}++ for keys %{$ix{$y}||{}} }
  for my $j (keys %h) { next if $h{$j}*2<@$s && @$s>2; my $m=$cl[$j]{s}; next if @$m>2*@$s+4; my $sim=2*lcs($s,$m)/(@$s+@$m); next if $sim<0.5 || (!$cl[$j]{v} && $sim<0.65);
    push @pairs,[$i,$j,$sim*$sim+($cl[$j]{v}?0.25:0),$sim] } }
# heaviest strictly increasing chain (Fenwick tree over commentary clauses)
@pairs=sort { $a->[0]<=>$b->[0] || $b->[1]<=>$a->[1] } @pairs;
my @tr; my $N=@cl+1; my @best;
for my $p (0..$#pairs) { my (undef,$j,$w)=@{$pairs[$p]}; my ($v,$from)=(0,-1); for (my $x=$j;$x>0;$x&=$x-1) { if ($tr[$x] && $tr[$x][0]>$v) { ($v,$from)=@{$tr[$x]} } }
  $best[$p]=[$v+$w,$from]; for (my $x=$j+1;$x<=$N;$x+=$x&-$x) { $tr[$x]=[$v+$w,$p] if !$tr[$x] || $v+$w>$tr[$x][0] } }
my ($top,$tp)=(0,-1); for (0..$#pairs) { ($top,$tp)=($best[$_][0],$_) if $best[$_][0]>$top }
my @hit; for (my $p=$tp;$p>=0;$p=$best[$p][1]) { $hit[$pairs[$p][0]]=$pairs[$p] }
open my $o,'>:raw',"$d/align.tsv" or die;
my %n; for my $i (0..$#R) { my $h=$hit[$i]; my $line;
  if ($h) { my $c=$cl[$h->[1]]; $line=join("\t",$R[$i]{k},$R[$i]{i},$h->[1],$c->{L},$c->{col},sprintf('%.2f',$h->[3]),$c->{v},$c->{g},$c->{off}); $n{$c->{v}?'verse':'inline'}++; $n{weak}++ if $h->[3]<0.7 } else { $line=join("\t",$R[$i]{k},$R[$i]{i},-1); $n{none}++ }
  utf8::encode($line); print $o "$line\n" }
print "clauses ",scalar(@cl),", root lines ",scalar(@R),": ",join(' ',map {"$_=$n{$_}"} sort keys %n),"\n";
open my $q,'>:raw',"$d/clauses.tsv" or die; for my $j (0..$#cl) { my $x=join("\t",$j,@{$cl[$j]}{qw(L col v g off)},$cl[$j]{text}); utf8::encode($x); print $q "$x\n" }
