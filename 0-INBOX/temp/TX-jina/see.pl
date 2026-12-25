use strict; use warnings; use utf8; binmode STDOUT,':utf8';
sub rd { open my $h,'<:raw',$_[0] or die; local $/; my $x=<$h>; utf8::decode($x); $x=~s/[\x{200b}\x{feff}\r]//g; split /\n/,$x }
my ($ch,$from,$step,$count,$w)=@ARGV; my (%c,%r);
for (rd("com-ch$ch.txt")) { my ($L,$t)=split /\t/,$_,2; $c{$L}=$t }
for (rd("root-ch$ch.txt")) { my ($k,$i,$t)=split /\t/,$_,3; $r{"$k:$i"}=$t }
my @u=rd("units-ch$ch.tsv"); my $n=0;
for (my $j=$from; $j<@u && $n<$count; $j+=$step,$n++) { my ($k,$a,$b,$L,$an,$cf)=split /\t/,$u[$j]; $L="L$L" unless $L=~/^L/; my $s=$c{$L}; my $p=index($s,$an); 
  print "[$k $a-$b $cf $L] ",join(' ',map { $r{"$k:$_"} } $a..$b),"\n   => ",substr($s,$p<0?0:$p,$w),"\n" }
