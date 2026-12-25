use strict; use warnings; use utf8; binmode STDOUT,':utf8';
# hand splits: a later line of a stanza is quoted on its own further down
sub rd { open my $h,'<:raw',$_[0] or die; local $/; my $x=<$h>; utf8::decode($x); $x=~s/\r//g; split /\n/,$x }
for (['3','3-24',3,'L1894','དེ་བཞིན་ཐེ་ཚོམ་རྟགས་དག་ལས།'],['3','3-51',3,'L2199','རྩོད་པ་མེད་ཕྱིར་ཡང་ཞེས་པས'],['3','3-53',2,'L2235','ཁས་བླངས་ནས་ཀྱང་ཞེས་པ'],['3','3-54',3,'L2263','སྦྱོར་བ་གཉིས་ཀྱང་རིགས་མ་ཡིན།'],['5','5-14',4,'L2806','དེ་སྟོན་ཏེ།']) {
  my ($ch,$k,$at,$L,$an)=@$_; my $f="units-ch$ch.tsv"; my @r=rd($f); my @o; my $done=0;
  for (@r) { my @c=split /\t/,$_,7; if (@c>5 && $c[0] eq $k && $c[1]<$at && $c[2]>=$at) { my @n=@c; $c[2]=$at-1; @n[1,3,4,5,6]=($at,$L,$an,'H','split by hand: quoted on its own here'); push @o,join("\t",@c),join("\t",@n); $done++ } else { push @o,$_ } }
  die "not split $k\n" unless $done==1; open my $h,'>:raw',$f or die; for (@o) { my $x="$_\n"; utf8::encode($x); print $h $x } }
print "split 5\n";
