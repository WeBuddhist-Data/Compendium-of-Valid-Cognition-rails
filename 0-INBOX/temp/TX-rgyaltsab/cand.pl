require './0-INBOX/temp/TX-rgyaltsab/common.pl'; use strict; use warnings; use utf8; our (@R,$W);
my @c=lines("$W/source-snapshot.md"); s/\x{200b}//g for @c;
my $all=join("\n",@c); my @off=(0); push @off,$off[-1]+length($_)+1 for @c;
for (@ARGV) { my ($L,$col,$j)=split /:/; my $p=$off[$L-1]+$col; my $a=$p-520; $a=0 if $a<0;
  my $x=substr($all,$a,$p-$a+90); $x=~s/\n+/ ⏎ /g; print "### L$L R$j [$R[$j]{id}] ",substr($R[$j]{text},0,230),"\n",($j?"  prev: ".substr($R[$j-1]{text},-70)."\n":''),"  …$x\n" }
