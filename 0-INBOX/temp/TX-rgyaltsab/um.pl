require './0-INBOX/temp/TX-rgyaltsab/common.pl'; use strict; use warnings; use utf8; our (@R,$W);
my @c=lines("$W/source-snapshot.md"); s/\x{200b}//g for @c;
my @A=map { chomp; [split /\t/] } do { open my $h,'<:utf8',"$W/align.tsv"; <$h> };
my $prev=-1;
for my $u (@A) { if ($u->[2]>=0) { $prev=$u->[3]; next }
  my ($L,$col)=@$u; my $x=$c[$L-1]; my $a=$col-60; $a=0 if $a<0; my $pre=substr($x,$a,$col-$a); my $post=substr($x,$col,90);
  if ($post!~/\S/) { my $k=$L; $k++ while $k<@c && $c[$k]!~/\S/; $post.=' ⏎ '.substr($c[$k],0,90) }
  print "L$L col$col after R$prev | $pre ▶ $post\n" }
