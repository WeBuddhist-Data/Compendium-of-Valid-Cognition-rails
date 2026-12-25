use strict; use warnings; use utf8; binmode STDOUT,':utf8';
my $d='0-INBOX/temp/TOC-tsad-gyaltsab';
open my $h,'<:utf8',"$d/source-snapshot.md" or die; my @l=<$h>; s/[\r\n]+$// for @l;
for (['c1',1,546],['c2',547,970],['c3',971,1464],['c4',1465,1647],['c5',1648,2069],['c6',2070,scalar @l]) { my ($c,$a,$b)=@$_; my $sz=0;
  open my $o,'>:utf8',"$d/read/$c.txt" or die;
  for my $j ($a..$b) { my $x=$l[$j-1]; $x=~s/\x{200b}//g; $x=~s/\x{a0}/ /g; next unless $x=~/\S/; $sz+=length $x;
    my @seg; while (length $x>700) { my $p=rindex(substr($x,0,700),'།'); $p=699 if $p<300; push @seg,substr($x,0,$p+1); $x=substr($x,$p+1) } push @seg,$x;
    print $o "$j| ",shift(@seg),"\n"; print $o "$j+ $_\n" for @seg }
  print "$c lines $a-$b chars $sz\n" }
