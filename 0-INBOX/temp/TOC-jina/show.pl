use strict; use warnings; use utf8; binmode STDOUT,':utf8';
open my $h,'<:utf8','0-INBOX/temp/TOC-jina/source-snapshot.md' or die; my @l=<$h>; s/[\x{200b}\r\n]//g for @l;
my ($from,$to,$w)=@ARGV; $w//=150;
for my $i ($from-1..$to-1) { my $x=$l[$i]//''; next unless length $x; print $i+1,": ",(length $x>2*$w ? substr($x,0,$w)." … ".substr($x,-$w) : $x),"\n" }
