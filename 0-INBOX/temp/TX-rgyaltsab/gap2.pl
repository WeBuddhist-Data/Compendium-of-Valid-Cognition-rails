require './0-INBOX/temp/TX-rgyaltsab/common.pl'; use strict; use warnings; use utf8; our (@R,$W);
my @c=lines("$W/source-snapshot.md"); my @S; my @pos; for my $i (0..$#c) { my $x=$c[$i]; $x=~s/\x{200b}//g; while ($x=~/([^་།༑༔༈༄༅༌\s\x{a0}]+)/g) { push @S,$1; push @pos,[$i+1,$-[1]] } }
my %at; for my $k (0..$#pos) { $at{"$pos[$k][0]:$pos[$k][1]"}=$k }
my @A=map { chomp; [split /\t/] } do { open my $h,'<:utf8',"$W/align.tsv"; <$h> };
my (@cov,@beg,@end); for my $x (@A) { next if $x->[2]<0; my $s=$at{"$x->[0]:$x->[1]"}; my $o=$s; for ($x->[2]..$x->[3]) { $cov[$_]=1; $beg[$_]=$s; $end[$_]=$o+=@{$R[$_]{syl}}; } }
my $j=0; while ($j<@R) { if ($cov[$j]) { $j++; next } my $a=$j; $j++ while $j<@R && !$cov[$j];
  my $p=$a-1; $p-- while $p>=0 && !$cov[$p]; my $from=$p>=0?$end[$p]:0; my $to=$j<@R?$beg[$j]+1:@S;
  for my $r ($a..$j-1) { my $l=$R[$r]{syl}; my $n=@$l; my @best=(0,-1);
    for my $s ($from..$to-1) { for my $m ($n-2..$n+2) { next if $m<2||$s+$m>@S; my $sc=2*lcs($l,[@S[$s..$s+$m-1]])/($n+$m); @best=($sc,$s,$m) if $sc>$best[0] } }
    my ($sc,$s,$m)=@best; my $t=$R[$r]{text}; $t=~s/\s*།\s*།?\s*$//;
    if ($s<0) { print "R$r $R[$r]{id} [$t] NONE (range $from-$to)\n"; next }
    my $a0=$s-10; $a0=0 if $a0<0; my $b=$s+$m+6; $b=$#S if $b>$#S;
    printf "R%d %s L%d sc %.2f [%s]\n    …%s ◆ %s ◇ %s…\n",$r,$R[$r]{id},$pos[$s][0],$sc,substr($t,0,70),join('་',@S[$a0..$s-1]),join('་',@S[$s..$s+$m-1]),join('་',@S[$s+$m..$b]) } }
