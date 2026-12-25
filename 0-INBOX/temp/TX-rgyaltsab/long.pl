require './0-INBOX/temp/TX-rgyaltsab/common.pl'; use strict; use warnings; use utf8; our (@R,$W);
my @c=lines("$W/source-snapshot.md"); my @S; my @pos; for my $i (0..$#c) { my $x=$c[$i]; $x=~s/\x{200b}//g; while ($x=~/([^་།༑༔༈༄༅༌\s\x{a0}]+)/g) { push @S,$1; push @pos,[$i+1,$-[1]] } }
my %at; $at{"$pos[$_][0]:$pos[$_][1]"}=$_ for 0..$#pos;
my @A=map { chomp; [split /\t/] } do { open my $h,'<:utf8',"$W/align.tsv"; <$h> };
for my $x (@A) { next if $x->[2]<0; my $s=$at{"$x->[0]:$x->[1]"}; for my $r ($x->[2]..$x->[3]) { my $l=$R[$r]{syl}; my $n=@$l;
    if ($n>=15 || $R[$r]{text}=~/གོ། །.{8,}/) { my $sc=lcs($l,[@S[$s..$s+$n+1]])/$n; printf "R%d L%d n=%d cov=%.2f ROOT: %s\n      COM: %s\n",$r,$x->[0],$n,$sc,substr($R[$r]{text},0,400),join('་',@S[$s..($s+$n+6>$#S?$#S:$s+$n+6)]) if $sc<0.97 || $R[$r]{text}=~/གོ། །.{8,}/ }
    $s+=$n } }
print "R620 unit: @{$_}\n" for grep { $_->[2]>=0 && $_->[2]<=620 && $_->[3]>=620 } @A;
