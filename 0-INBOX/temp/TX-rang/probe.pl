use strict; use warnings; use utf8; binmode STDOUT,':utf8';
my $d='0-INBOX/temp/TX-rang';
sub rd { open my $h,'<:raw',$_[0] or die; local $/; my $x=<$h>; utf8::decode($x); $x=~s/[\x{200b}\x{feff}\r]//g; split /\n/,$x }
sub syl { grep { length } split /[་།༑༔༈༄༅༌༎\s\x{a0}]+/,$_[0] }
my @c=rd("$d/source-snapshot.md"); my @cs; my @cl; my $fm=0;
for my $i (8..$#c) { for (syl($c[$i])) { push @cs,$_; push @cl,$i+1 } }
my $all=' '.join(' ',@cs).' ';
my %m; my $tot=0; $fm=0;
for (rd("$d/root-snapshot.md")) { if ($fm<2) { $fm++ if /^---\s*$/; next } next if /^#/ || !/\S/; s/\s*\^\d+-\d+\s*$//; my @s=syl($_); next unless @s; $tot++;
  my $best=0; for my $n (reverse 1..@s) { my $hit=0; for my $i (0..@s-$n) { if (index($all,' '.join(' ',@s[$i..$i+$n-1]).' ')>=0) { $hit=1; last } } if ($hit) { $best=$n; last } }
  my $r=$best==@s?'full':$best>=4?'run4+':$best==3?'run3':'low'; $m{$r}++ }
print "root lines $tot: ",join(' ',map {"$_=$m{$_}"} sort keys %m),"\n";
my ($vl,$pl)=(0,0); for my $i (8..$#c) { next unless $c[$i]=~/\S/; if (length($c[$i])<60 && $c[$i]=~/[།༎]\s*[།༎]?\s*$/) { $vl++ } else { $pl++ } } print "short verse-like lines $vl, other lines $pl\n";
