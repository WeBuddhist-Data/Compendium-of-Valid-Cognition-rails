use strict; use warnings; use utf8; binmode STDOUT,':utf8';
open my $h,'<:utf8','0-INBOX/temp/TOC-jina/source-snapshot.md' or die; my @l=<$h>; s/[\x{200b}\r\n]//g for @l;
my $mode=shift;
for my $i (0..$#l) { my $x=$l[$i]; next unless length $x;
  if ($mode eq 'ann') { while ($x=~/(?:བརྟག|བརྟགས|བཤད|དགག|དགོག|སུན་དབྱུང|སུན་འབྱིན|དཔྱད|དཔྱོད|གཏན་ལ་དབབ|འབེབས)[^།]{0,18}(?:པའི་ཆེད་དུ|པའི་ཕྱིར|པར་འདོད་ནས|པར་འདོད་པས|པའི་དོན་དུ)[^།]{0,8}(?:གསུངས་པ|གསུངས་སོ)/g) { my $p=$-[0]; my $a=$p>70?$p-70:0; print $i+1,":$p: ",substr($x,$a,$p-$a),"▶",substr($x,$p,$+[0]-$p+25),"\n" } }
  else { my $s=substr($x,0,90); print $i+1,": $s\n" if $s=~/རིགས་པ་ཅན|བྱེ་བྲག་པ(?!ར)|གྲངས་ཅན|སེར་སྐྱ|དཔྱོད་པ་པ|སྤྱོད་པ་པ|རྩོད་པ་སྒྲུབ|རྒྱལ་དཔོག/ } }
