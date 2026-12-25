use strict; use warnings; use utf8; binmode STDOUT,':utf8';
open my $h,'<:utf8','source-snapshot.md' or die; my @l=<$h>; s/[\x{200b}\x{feff}\r\n]//g for @l;
my $num='གཉིས|གསུམ|བཞི|ལྔ|དྲུག|བདུན|བརྒྱད|དགུ|བཅུ(?:་[^་།]{1,8})?|༢|༣|༤|༥|༦|༧|༨|༩';
my $ord='དང་པོ|(?:གཉིས|གསུམ|བཞི|ལྔ|དྲུག|བདུན|བརྒྱད|དགུ|བཅུ|བཅུ་[^་།]{1,8}|ཉི་ཤུ[^་།]{0,8})་པ';
my @cl; # [line, index in line, text]
for my $i (8..$#l) { my $x=$l[$i]; next unless $x=~/\S/; my $k=0; while ($x=~/\G(.*?(?:།[ \x{a0}]*།*|༑[ \x{a0}]*༑*|$))/gc) { my $c=$1; last unless length $c; push @cl,[$i+1,$k++,$c] } }
my $open=0; my $n=0;
for my $j (0..$#cl) { my ($L,$k,$c)=@{$cl[$j]}; (my $t=$c)=~s/[།༑༈༔\s\x{a0}]+$//; $t=~s/^[༈༄༅།\s\x{a0}]+//; next unless length $t;
  my $ann = $t=~/(?:ལ|ལས|ལའང|ལ་ཡང|དབྱེ་ན|སྟེ|ཏེ)་?(?:་)?(?:$num)(?:་(?:སྟེ|ཏེ|ཡོད|ལས|ཡིན))?$/ || $t=~/(?:$num)་(?:སྟེ|ཏེ)$/;
  my $head= $t=~/^(?:$ord)(?:་|$|༌)/;
  my $ni = $t=~/ནི$/ && length($t)<80;
  if ($ann || $head) { my $s=length $t>150 ? substr($t,0,70).' … '.substr($t,-70) : $t; print "$L.$k ",($ann?'A':''),($head?'H':''),"| $s\n"; $n++ }
  if ($ann) { $open=1 } elsif ($open && !$head) { if ($t=~/(?:དང་|དང)$/ || ($open>=1 && $t=~/(?:པའོ|བའོ|ནོ|རོ|སོ|ལོ|གོ|ངོ|དོ|བོ|མོ|འོ)$/ && length($t)<90)) { print "$L.$k m| $t\n" if length($t)<110; $n++ ; $open++; $open=0 if $t!~/དང་?$/ || $open>14 } else { $open=0 } }
}
print STDERR "clauses $n\n";
