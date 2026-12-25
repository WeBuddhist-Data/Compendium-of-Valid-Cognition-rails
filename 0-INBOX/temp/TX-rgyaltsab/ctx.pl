require './0-INBOX/temp/TX-rgyaltsab/common.pl'; use strict; use warnings; use utf8; our (@R,$W);
my @c=lines("$W/source-snapshot.md"); s/\x{200b}//g for @c;
my @A=map { chomp; [split /\t/] } do { open my $h,'<:utf8',"$W/align.tsv"; <$h> };
for my $arg (@ARGV) { my ($x,$y)=split /-/,$arg; for my $L ($x..$y) { my $t=$c[$L-1]; next unless $t=~/\S/;
  my @u=grep {$_->[0]==$L && $_->[2]>=0} @A; my %ins; $ins{$_->[1]}="⟦R$_->[2]".($_->[3]>$_->[2]?"-$_->[3]":'').'⟧' for @u;
  substr($t,$_,0,$ins{$_}) for sort {$b<=>$a} keys %ins;
  $t=~s/(.{130}).{90,}?(?=.{70}(?:རྩ་བ|⟦))/$1 …… /g;
  print "L$L ",(length($t)>640 ? substr($t,0,420).' …… '.substr($t,-170) : $t),"\n" } }
