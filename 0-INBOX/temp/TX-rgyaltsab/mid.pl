require './0-INBOX/temp/TX-rgyaltsab/common.pl'; use strict; use warnings; use utf8; our (@R,$W);
my @c=lines("$W/source-snapshot.md"); my @S; my @pos; for my $i (0..$#c) { my $x=$c[$i]; $x=~s/\x{200b}//g; while ($x=~/([^་།༑༔༈༄༅༌\s\x{a0}]+)/g) { push @S,$1; push @pos,[$i+1,$-[1]] } }
my @A=map { chomp; [split /\t/] } do { open my $h,'<:utf8',"$W/align.tsv"; <$h> };
my $ptr=0; my $ai=0;
for my $m (0..$#S-3) { next unless $m>=2 && $S[$m-2] eq 'རྩ' && $S[$m-1] eq 'བ';
  my ($L,$col)=@{$pos[$m]}; my $u=$A[$ai++]; die "desync $ai $L $u->[0]" unless $u->[0]==$L && $u->[1]==$col;
  $ptr=$u->[2] if $u->[2]>=0;
  my @hit;
  for my $j ($ptr-4..$ptr+8) { next if $j<0||$j>$#R; my $l=$R[$j]{syl}; my $at0 = @$l>=2 && $S[$m] eq $l->[0] && $S[$m+1] eq $l->[1];
     for my $o (2..@$l-2) { my $k=0; $k++ while $o+$k<@$l && $S[$m+$k] eq $l->[$o+$k]; push @hit,"R$j\@$o(k=$k/".(@$l-$o).")" if $k>=3 || ($k>=2 && $o+$k==@$l) } }
  print "L$L col$col unit R$u->[2]-$u->[3] : @hit : ",join('་',@S[$m..$m+5]),"\n" if @hit }
