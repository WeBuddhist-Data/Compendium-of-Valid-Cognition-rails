use strict; use warnings; use utf8;
# print each insertion point as: root verses, then the commentary text up to the next point
require './0-INBOX/temp/TX-mchan/common.pl'; our $W;
my @c=map { my $x=$_; $x=~s/\x{200b}//g; $x } lines("$W/source-snapshot.md");
open my $h,'<:utf8',"$W/list.txt" or die; my @b;
while (<$h>) { chomp; if (/^\d+ L(\d+):(\d+)/) { push @b,{L=>$1,c=>$2,r=>[]} } elsif (/^   (\S+) (.*)/ && @b) { push @{$b[-1]{r}},"$1 $2" } }
my %want=map { $_=>1 } @ARGV;
for my $i (0..$#b) { next unless $want{$i+1}; my $b=$b[$i]; my $n=$b[$i+1];
  my $t= $n && $n->{L}==$b->{L} ? substr($c[$b->{L}-1],$b->{c},$n->{c}-$b->{c}) : substr($c[$b->{L}-1],$b->{c});
  print "[",$i+1," L$b->{L}] ",join(' || ',@{$b->{r}}),"\n   => ",(length $t>330 ? substr($t,0,230).' … '.substr($t,-90) : $t),"\n" }
