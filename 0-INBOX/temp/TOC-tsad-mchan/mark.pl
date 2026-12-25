use strict; use warnings; use utf8; binmode STDOUT,':utf8';
open my $h,'<:utf8','0-INBOX/temp/TOC-tsad-mchan/source-snapshot.md' or die; my $i=0; my ($from,$to)=@ARGV;
my $re=qr/(?:དང་པོ|(?:གཉིས|གསུམ|བཞི|ལྔ|དྲུག|བདུན|བརྒྱད|དགུ|བཅུ)་པ(?=[་།ོ ])|(?:ལ|སྟེ|དེ་ཡང་)་?\s*(?:གཉིས|གསུམ|བཞི|ལྔ|དྲུག|བདུན|བརྒྱད|དགུ|བཅུ)(?=[་]?[།༑ཏ]))/;
while (my $l=<$h>) { $i++; next if ($from && $i<$from) || ($to && $i>$to); $l=~s/\s+$//; $l=~s/\x{200b}//g; my $last=-1000;
  while ($l=~/$re/g) { my $p=$-[0]; next if $p-$last<60; $last=$p; my $a=$p>50?$p-50:0; print "$i:$p| ",substr($l,$a,$p-$a)," ▶",substr($l,$p,90),"\n" } }
