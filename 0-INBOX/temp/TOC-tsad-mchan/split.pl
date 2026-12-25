use strict; use warnings; use utf8; binmode STDOUT,':utf8';
my $d='0-INBOX/temp/TOC-tsad-mchan';
open my $h,'<:utf8',"$d/source-snapshot.md" or die; my @l=<$h>; s/[\r\n]+$// for @l; s/\x{200b}//g for @l; s/\x{a0}/ /g for @l;
my $tot=0; $tot+=length for @l; my ($k,$sz,$o)=(1,0,undef);
for my $j (1..@l) { my $x=$l[$j-1];
  if (!$o || ($sz>$tot/3 && $k<3)) { $k++ if $o; $sz=0; open $o,'>:utf8',"$d/c$k.txt" or die; print "c$k from line $j\n" }
  $sz+=length $x; next unless $x=~/\S/;
  my @seg; while (length $x>500) { my $p=rindex(substr($x,0,500),'།'); $p=499 if $p<200; push @seg,substr($x,0,$p+1); $x=substr($x,$p+1) } push @seg,$x;
  print $o "$j| ",shift(@seg),"\n"; print $o "$j+ $_\n" for @seg }
