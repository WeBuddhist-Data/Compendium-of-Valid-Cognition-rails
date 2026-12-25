use strict; use warnings; use utf8; binmode STDOUT,':utf8';
open my $h,'<:utf8','0-INBOX/temp/TOC-jina/source-snapshot.md' or die; my @l=<$h>; s/[\x{200b}\r\n]//g for @l;
my $re=qr/(?<![\x{f40}-\x{fbc}་])ད་ནི|སྐབས་སུ་བབ་པ|(?:བཤད|བསྟན|བརྗོད|དགག|བཀག|བརྟགས|སུན་ཕྱུང)་?(?:པ་)?ཟིན་(?:ཏོ|ནས|ཏེ|པ་དང|པ་ན)|ཡོངས་སུ་བཅད་པ་(?:དང་པོ|གཉིས་པ|གསུམ་པ|བཞི་པ|ལྔ་པ|དྲུག་པ)/;
my %n; for (@l) { while (/($re)/g) { $n{$1}++ } } print "$_=$n{$_}  " for sort keys %n; print "\n";
my ($from,$to)=@ARGV;
for my $i (($from//1)-1..($to//@l)-1) { my $x=$l[$i]; my $last=-200;
  while ($x=~/$re/g) { my $p=$-[0]; next if $p-$last<60; $last=$p; my $a=$p>110?$p-110:0; print $i+1,":$p: ",substr($x,$a,$p-$a),"▶",substr($x,$p,130),"\n" } }
