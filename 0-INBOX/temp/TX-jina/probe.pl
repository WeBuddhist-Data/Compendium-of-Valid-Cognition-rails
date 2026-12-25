use strict; use warnings; use utf8; binmode STDOUT,':utf8';
sub rd { open my $h,'<:raw',$_[0] or die; local $/; my $x=<$h>; utf8::decode($x); $x=~s/[\x{200b}\x{feff}\r]//g; split /\n/,$x }
sub syl { grep { length } split /[་།༑༔༈༄༅༌\s\x{a0}]+/,$_[0] }
my @c=rd('0-INBOX/temp/TX-jina/source-snapshot.md');
my @t=rd('0-INBOX/temp/TOC-jina/source-snapshot.md');
print "same text as TOC snapshot: ",(join("\n",@c) eq join("\n",@t)?'yes':'NO'),"\n";
my %rng=(1=>[154,933],2=>[935,1511],3=>[1513,2457],4=>[2459,2652],5=>[2654,3312],6=>[3314,3527]);
my @r=rd('0-INBOX/temp/TX-jina/root-snapshot.md');
my (%g,%tot,%h3,%h2);
for my $ch (keys %rng) { my $s=' '.join(' ',map { syl($c[$_-1]) } $rng{$ch}[0]..$rng{$ch}[1]).' '; $g{$ch}=$s }
my @cur; for (@r) { next if /^#|^\s*$/; my $x=$_; my $id; $id=$1 if $x=~s/\s*\^(\d+)-\d+\s*$//; push @cur,$x; next unless defined $id;
  if ($rng{$id}) { for my $l (@cur) { my @s=syl($l); next unless @s; $tot{$id}++; my $best=0; for my $n (reverse 2..@s) { my $hit=0; for my $i (0..@s-$n) { my $q=' '.join(' ',@s[$i..$i+$n-1]).' '; if (index($g{$id},$q)>=0) { $hit=1; last } } if ($hit) { $best=$n; last } } $h3{$id}++ if $best>=4 || $best==@s; $h2{$id}++ if $best>=3 || $best==@s } } @cur=() }
for (sort keys %tot) { print "ch$_: lines $tot{$_}, run>=4: ",$h3{$_}//0,", run>=3: ",$h2{$_}//0,"\n" }
