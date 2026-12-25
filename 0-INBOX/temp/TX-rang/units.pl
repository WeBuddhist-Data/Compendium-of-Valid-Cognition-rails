use strict; use warnings; use utf8; binmode STDOUT,':utf8';
my $d='0-INBOX/temp/TX-rang';
sub rd { open my $h,'<:raw',$_[0] or die "$_[0]"; local $/; my $x=<$h>; utf8::decode($x); $x=~s/\r//g; split /\n/,$x }
my @cl; for (rd("$d/clauses.tsv")) { my ($j,$L,$col,$v,$g,$off,$t)=split /\t/,$_,7; $cl[$j]={L=>$L,col=>$col,v=>$v,g=>$g,off=>$off,t=>$t} }
my @start; my $acc=0; for (0..$#cl) { $start[$_]=$acc; $acc+=length $cl[$_]{t} }
my (@order,%par); for (rd("$d/root-lines.tsv")) { my ($k,$i,$t)=split /\t/,$_,3; push @order,$k unless $par{$k}; $par{$k}[$i-1]=$t }
my %al; for (rd("$d/align.tsv")) { my ($k,$i,$j,$L,$col,$sim)=split /\t/; $al{"$k:$i"}=[$j,$sim] if $j>=0 }
my %man; if (-e "$d/manual.tsv") { for (rd("$d/manual.tsv")) { next unless /\S/; my ($k,$from,$L,$col,$note)=split /\t/; $man{"$k:$from"}=[$L,$col,$note//''] } }
my @u; my @nomatch; my ($pl,$pc)=(0,0); my @stats;
for my $k (@order) { my $n=@{$par{$k}}; my @seg; my $last;
  for my $i (1..$n) { my $h=$al{"$k:$i"}; next unless $h; my $j=$h->[0];
    if ($last && $start[$j]-$start[$last->[0]]-length($cl[$last->[0]]{t})<=60) { push @{$seg[-1]{lines}},[$i,$h] } else { push @seg,{lines=>[[$i,$h]]} } $last=$h }
  # a passage set by hand overrides the automatic placing
  my @mi=grep { $man{"$k:$_"} } 1..$n;
  if (@mi) { my @m=map { {from=>$_,L=>$man{"$k:$_"}[0],col=>$man{"$k:$_"}[1],conf=>'M',note=>$man{"$k:$_"}[2]} } @mi; die "manual $k must start at 1\n" unless $mi[0]==1;
    for (0..$#m) { $m[$_]{to}=$_<$#m?$m[$_+1]{from}-1:$n; push @u,{k=>$k,%{$m[$_]}} } next }
  unless (@seg) { push @nomatch,$k; next }
  for my $s (0..$#seg) { my $g=$seg[$s]; my $from=$s==0?1:$g->{lines}[0][0]; my $to=$s<$#seg?$seg[$s+1]{lines}[0][0]-1:$n;
    my ($i,$h)=@{$g->{lines}[0]}; my $c=$cl[$h->[0]]; my ($L,$col)=($c->{L},$c->{col});
    # keep a verse of the commentary whole: place the root above its first line
    if ($c->{v} && $c->{off}<4) { ($L,$col)=($c->{L}-$c->{off},0) }
    my $best=0; for (@{$g->{lines}}) { $best=$_->[1][1] if $_->[1][1]>$best }
    push @u,{k=>$k,from=>$from,to=>$to,L=>$L,col=>$col,conf=>($best>=0.7?'H':'M'),note=>($best>=0.7?'':'wording differs')} } }
open my $o,'>:raw',"$d/units-ch1.tsv" or die; for (@u) { my $x=join("\t",@$_{qw(k from to L)},'@'.$_->{col},$_->{conf},$_->{note}); utf8::encode($x); print $o "$x\n" }
print "units ",scalar(@u),", paragraphs without a match: ",scalar(@nomatch),"\n";
# show what still needs a hand: unmatched paragraphs with the placed neighbours
my %at; push @{$at{$_->{k}}},$_ for @u;
my %nm=map {($_,1)} @nomatch;
for my $x (0..$#order) { next unless $nm{$order[$x]}; my ($p,$q)=($x,$x); $p-- while $p>0 && $nm{$order[$p]}; $q++ while $q<$#order && $nm{$order[$q]};
  my $pp=$at{$order[$p]}[-1]; my $qq=$at{$order[$q]}[0];
  print "$order[$x] [",($pp?"$pp->{L}:$pp->{col}":'-'),"..",($qq?"$qq->{L}:$qq->{col}":'-'),"] ",join(' / ',@{$par{$order[$x]}}),"\n" }
