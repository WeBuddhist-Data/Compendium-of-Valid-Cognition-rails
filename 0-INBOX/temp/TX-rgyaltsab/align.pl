require './0-INBOX/temp/TX-rgyaltsab/common.pl'; use strict; use warnings; use utf8; our (@R,$W);
my @c=lines("$W/source-snapshot.md");
my @S; my @pos; for my $i (0..$#c) { my $x=$c[$i]; $x=~s/\x{200b}//g; while ($x=~/([^་།༑༔༈༄༅༌\s\x{a0}]+)/g) { push @S,$1; push @pos,[$i+1,$-[1]] } }
my @M; for my $k (0..$#S-1) { push @M,$k+2 if $S[$k] eq 'རྩ' && $S[$k+1]=~/^བ$/ }
print "root lines ",scalar(@R),", markers ",scalar(@M),"\n";
sub score { my ($j,$s)=@_; my $l=$R[$j]{syl}; my $n=@$l; return (0,0) unless $n; my $e=$s+$n+1; $e=$#S if $e>$#S; my $best=0; my $len=$n;
  for my $m ($n-2..$n+2) { next if $m<1 || $s+$m-1>$#S; my $c=lcs($l,[@S[$s..$s+$m-1]]); my $sc=2*$c/($n+$m); if ($sc>$best) { $best=$sc; $len=$m } } ($best,$len) }
my $ptr=0; my @out;
for my $m (@M) { my ($bj,$bs)=(-1,0);
  for my $j (0..$#R) { my ($s,$len)=score($j,$m); my $near=$j>=$ptr-3 && $j<$ptr+14; next unless $near || ($s>=0.9 && @{$R[$j]{syl}}>=6 && $j>=$ptr-12 && $j<$ptr+40); my $adj=$s - ($near && $j>=$ptr ? 0 : 0.1); if ($adj>$bs) { $bs=$adj; $bj=$j } }
  if ($bs<0.55) { push @out,[$m,-1,-1,$bs]; next }
  my $j=$bj; my $s=$m; my $last=$bj; while ($j<@R) { my ($sc,$len)=score($j,$s); last if $sc<0.7; $last=$j; $s+=$len; $j++ }
  push @out,[$m,$bj,$last,$bs,$s]; $ptr=$last+1 if $bj>=$ptr-10 && $bj<$ptr+40 }
open my $o,'>:utf8',"$W/align.tsv" or die;
for (@out) { my ($m,$a,$b,$s,$e)=@$_; my ($ln,$col)=@{$pos[$m]//[0,0]}; print $o join("\t",$ln,$col,$a,$b,sprintf('%.2f',$s),join(' ',@S[$m..($m+11>$#S?$#S:$m+11)])),"\n" }
my @cov=(0)x@R; for (@out) { next if $_->[1]<0; $cov[$_]++ for $_->[1]..$_->[2] }
print "matched ",scalar(grep{$_->[1]>=0}@out),"; unmatched ",scalar(grep{$_->[1]<0}@out),"; root lines covered ",scalar(grep{$_}@cov),"; covered twice+ ",scalar(grep{$_>1}@cov),"\n";
my $back=0; my $p=-1; for (@out) { next if $_->[1]<0; $back++ if $_->[1]<$p; $p=$_->[2] } print "order steps back $back\n";
