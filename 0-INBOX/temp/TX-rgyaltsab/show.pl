require './0-INBOX/temp/TX-rgyaltsab/common.pl'; use strict; use warnings; use utf8; our (@R,$W);
my @c=lines("$W/source-snapshot.md"); s/\x{200b}//g for @c;
my @A=map { chomp; [split /\t/] } do { open my $h,'<:utf8',"$W/align.tsv"; <$h> };
for my $arg (@ARGV) { if ($arg=~/^R(\d+)-(\d+)$/) { print "-- root\n"; for ($1..$2) { print "R$_ $R[$_]{id}.$R[$_]{k}/$R[$_]{n}: $R[$_]{text}\n" } }
 else { my ($L,$re)=split /:/,$arg,2; utf8::decode($re) if defined $re; my $x=$c[$L-1]; print "== L$L (len ",length($x),")\n"; my %u=map {($_->[1],"R$_->[2]-$_->[3]")} grep {$_->[0]==$L && $_->[2]>=0} @A; print "units: ",join(' ',map {"col$_=$u{$_}"} sort {$a<=>$b} keys %u),"\n";
   if (defined $re) { while ($x=~/$re/g) { my $p=pos($x); my $a=$p-220; $a=0 if $a<0; print "  [col ",$p,"] ",substr($x,$a,420),"\n" } } else { print substr($x,0,900),"\n" } } }
