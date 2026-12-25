require './0-INBOX/temp/TX-rgyaltsab/common.pl'; use strict; use warnings; use utf8; our (@R,$W);
my @A=map { chomp; [split /\t/] } do { open my $h,'<:utf8',"$W/align.tsv"; <$h> };
my @cov; my %mk; for my $x (@A) { next if $x->[2]<0; for ($x->[2]..$x->[3]) { $cov[$_]=1; $mk{$_}//=$x->[0] } }
print "== uncovered runs (root index, block, between commentary lines)\n";
my $j=0; while ($j<@R) { if ($cov[$j]) { $j++; next } my $a=$j; $j++ while $j<@R && !$cov[$j];
  my $p=$a-1; $p-- while $p>=0 && !$cov[$p]; my $pl=$p>=0?$mk{$p}:0; my $nl=$j<@R?$mk{$j}:'end';
  print "R$a-",$j-1," L$pl..$nl: ",join(' / ',map { my $t=$R[$_]{text}; $t=~s/\s*།\s*།?\s*$//; "$R[$_]{id} ".substr($t,0,60) } $a..$j-1),"\n" }
print "== unmatched markers\n"; print "L$_->[0] $_->[5]\n" for grep { $_->[2]<0 } @A;
print "== order steps back / repeats\n"; my $pr=-1; for (@A) { next if $_->[2]<0; print "L$_->[0] R$_->[2]-$_->[3] ($R[$_->[2]]{id}) after R$pr sc $_->[4]\n" if $_->[2]<=$pr || $_->[2]>$pr+1; $pr=$_->[3] }
