use strict; use warnings; use utf8;
my $d='0-INBOX/temp/TX-rang';
sub rd { open my $h,'<:raw',$_[0] or die; local $/; my $x=<$h>; utf8::decode($x); $x }
sub wr { my ($f,$x)=@_; utf8::encode($x); open my $h,'>:raw',$f or die; print $h $x }
# two closing phrases the commentary omits go after their verse, not above it
my @c=split /\r?\n/,rd("$d/source-snapshot.md"); s/[\x{200b}\x{feff}]//g for @c;
for (['fix-1.tsv','1-20',82],['fix-3.tsv','5-5',986]) { my ($f,$k,$L)=@$_; my $a=substr($c[$L-1],0,20); my $t=rd("$d/$f");
  $t=~s/^(\Q$k\E\t1\t1\t)L?\d+\t[^\t]*/$1L$L\t$a/m or die "no row $k"; wr("$d/$f",$t) }
my $code=<<'END';
# where two root paragraphs share one commentary verse, put the second above its own line
sub syl { [ grep { length } split /[་།༑༔༈༄༅༌༎\s\x{a0}]+/,$_[0] ] }
sub lcs { my ($x,$y)=@_; my @p=(0) x (@$y+1); for my $v (@$x) { my @r=(0); for my $j (1..@$y) { $r[$j]= $v eq $y->[$j-1] ? $p[$j-1]+1 : ($p[$j]>$r[$j-1]?$p[$j]:$r[$j-1]) } @p=@r } $p[-1] }
my $moved=0;
for my $n (1..$#u) { my ($u,$p)=@u[$n,$n-1]; next unless $u->{col}==0 && $p->{col}==0 && $u->{L}==$p->{L} && $u->{L}<=@c;
  my $root=syl($par{$u->{k}}[$u->{from}-1]); my ($best,$off)=(0,0);
  for my $o (0..7) { my $x=$c[$u->{L}-1+$o]//''; last unless $x=~/\S/; last if $o && length($x)>60; my $y=syl($x); next unless @$y; my $s=2*lcs($root,$y)/(@$root+@$y); ($best,$off)=($s,$o) if $s>$best }
  next unless $off && $best>=0.6 && $c[$u->{L}-2+$off]=~/(?:།|[གཀཤ][\x{f71}-\x{f84}]*)[\s\x{a0}]*$/;
  my $new=$u->{L}+$off; die "order after move $u->{k}\n" if $n<$#u && $u[$n+1]{L}<$new; $u->{L}=$new; $moved++ }
print "moved inside a shared verse $moved\n";
END
my $b=rd("$d/build.pl"); $b=~s/(?=# lines of one root paragraph that start)/$code/ or die "patch"; wr("$d/build.pl",$b);
