use strict; use warnings; use utf8; binmode STDOUT,':utf8';
sub rd { open my $h,'<:raw',$_[0] or die; local $/; my $x=<$h>; utf8::decode($x); $x=~s/[\x{200b}\x{feff}\r]//g; split /\n/,$x }
sub syl { grep { length } split /[་།༑༔༈༄༅༌\s\x{a0}]+/,$_[0] }
for my $ch (1..6) { my (@L,@T,%r,%idx);
  for (rd("com-ch$ch.txt")) { my ($L,$t)=split /\t/,$_,2; $L=~s/L//; push @L,$L; push @T,$t }
  $idx{$L[$_]}=$_ for 0..$#L;
  for (rd("root-ch$ch.txt")) { my ($k,$i,$t)=split /\t/,$_,3; $r{"$k:$i"}=$t }
  for (rd("units-ch$ch.tsv")) { my ($k,$a,$b,$L)=split /\t/; next unless defined $L; $L=~s/L//; next unless $b>$a && defined $idx{$L};
    LINE: for my $i ($a+1..$b) { my @s=syl($r{"$k:$i"}); next unless @s>=4;
      my $q=qr/\Q$s[0]\E་\Q$s[1]\E་\Q$s[2]\E[^།]{0,30}[།\s]{0,4}(?:ཞེས|ཅེས)/;
      for my $p ($idx{$L}..$idx{$L}+14) { last if $p>$#T; if ($T[$p]=~$q) { my $c=$-[0]; if ($p-$idx{$L}>=3) { print "== ch$ch $k $a-$b at L$L | split at $i: ",$r{"$k:$i"},"\n   L$L[$p]: ",substr($T[$p],$c>110?$c-110:0,$c>110?110:$c),"▶",substr($T[$p],$c,50),"\n"; last LINE } last } } } } }
