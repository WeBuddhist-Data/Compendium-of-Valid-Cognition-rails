use strict; use warnings; use utf8; binmode STDOUT,':utf8';
my $d='0-INBOX/temp/TX-rang';
sub enc { my $p=shift; utf8::encode($p); $p }
sub rd { open my $h,'<:raw',$_[0] or die "$_[0]"; local $/; my $x=<$h>; utf8::decode($x); $x=~s/\r//g; split /\n/,$x }
sub spew { open my $h,'>:raw',$_[0] or die; print $h enc($_[1]) }
my @c=map { my $x=$_; $x=~s/[\x{200b}\x{feff}]//g; $x } rd("$d/source-snapshot.md");
my (@order,%par); for (rd("$d/root-lines.tsv")) { my ($k,$i,$t)=split /\t/,$_,3; push @order,$k unless $par{$k}; $par{$k}[$i-1]=$t }
my @u=map { my ($k,$from,$to,$L,$col,$conf,$note)=split /\t/; $col=~s/^\@//; {k=>$k,from=>$from,to=>$to,L=>$L,col=>$col,conf=>$conf,note=>$note//''} } rd("$d/units-ch1.tsv");
# order check
my ($pl,$pc,$back)=(0,0,0); for (@u) { if ($_->{L}<$pl || ($_->{L}==$pl && $_->{col}<$pc)) { $back++ } else { ($pl,$pc)=($_->{L},$_->{col}) } }
print "units ",scalar(@u),", out of order $back\n";
# table of contents with source lines
my $name='ཚད་མ་ཀུན་བཏུས་རང་འགྲེལ། ཕྱོགས་གླང་།';
my %line; for (rd(enc("0-INBOX/$name/$name TOC notes.md"))) { $line{$1}=$2 if /^\| ([\d.]+) \| (\d+) \|/ }
my @toc; for (rd(enc("0-INBOX/$name/$name TOC Tree.md"))) { push @toc,"L$line{$2}\t$1$2 $3\n" if /^(\s*)\* ([\d.]+?)\.? (.*)$/ }
spew("$d/toc.txt",join '',@toc);
my @range=([9,223],[224,500],[501,832],[833,968],[969,1280],[1281,scalar(@c)]);
for my $p (1..3) { my @ch=(2*$p-1,2*$p); my ($lo,$hi)=($range[$ch[0]-1][0],$range[$ch[1]-1][1]);
  my %in=map {($_,1)} grep { my ($n)=/^(\d+)/; my $x=$n==0?1:$n; $x==$ch[0]||$x==$ch[1] } @order;
  my %mk; push @{$mk{$_->{L}}{$_->{col}}},"⟦$_->{k}:$_->{from}-$_->{to}⟧" for grep { $in{$_->{k}} } @u;
  my $t=''; for my $n ($lo..$hi) { my $x=$c[$n-1]; next unless $x=~/\S/ || $mk{$n}; for my $col (sort { $b<=>$a } keys %{$mk{$n}||{}}) { substr($x,$col<length $x?$col:length $x,0)=join('',@{$mk{$n}{$col}}) } $t.="L$n\t$x\n" }
  spew("$d/review-$p.txt",$t);
  my %at; push @{$at{$_->{k}}},$_ for @u;
  my $r=''; for my $k (grep { $in{$_} } @order) { $r.="== $k\n"; my $n=@{$par{$k}}; my %start; $start{$_->{from}}=$_ for @{$at{$k}||[]};
    $r.="   (NOT PLACED)\n" unless $at{$k};
    for my $i (1..$n) { if (my $s=$start{$i}) { $r.="  -> ⟦$k:$s->{from}-$s->{to}⟧ at L$s->{L}".($s->{note}?"  ($s->{note})":'')."\n" } $r.="   $i  $par{$k}[$i-1]\n" } }
  spew("$d/root-$p.txt",$r);
  print "part $p: commentary lines $lo-$hi, ",scalar(keys %in)," root paragraphs, ",length($t)," chars\n" }
