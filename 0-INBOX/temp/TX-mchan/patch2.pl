use strict; use warnings; use utf8;
my $f='0-INBOX/temp/TX-mchan/build.pl'; open my $h,'<:utf8',$f or die; my $s=do { local $/; <$h> }; close $h;
my $spec=do { local $/; <DATA> };
for my $block (split /^=====\n/m,$spec) { my ($x,$y)=split /^-----\n/m,$block; s/\n\z// for $x,$y; my $i=index($s,$x); die "missing $x\n" if $i<0; substr($s,$i,length $x)=$y }
open $h,'>:utf8',$f or die; print $h $s; close $h;
__DATA__
# ---- insertion points ----
-----
# ---- insertion points ----
# where each part of the commentary's own section tree opens (same list as the TOC tree)
my @node; { my $t=do { open my $h,'<:utf8','0-INBOX/temp/TOC-tsad-mchan/mktree.pl' or die; local $/; <$h> };
  while ($t=~/^ \['([\d.]+)','[^']*','([^']+)',(\d+)/mg) { my ($id,$x,$L)=($1,$2,$3); my $col=index($c[$L-1],$x); next if $col<0; my ($cut)=reverse grep { $_<=$col } cuts($L); push @node,[$L,$cut,$id] }
  die "nodes\n" unless @node>30; @node=sort { $a->[0]<=>$b->[0] || $a->[1]<=>$b->[1] } @node }
sub node_of { my ($L,$col)=@_; my $n=0; for (@node) { last if $_->[0]>$L || ($_->[0]==$L && $_->[1]>$col); $n++ } $n }
=====
$unit[-1]{L}==$_->{L} && !$frag
-----
$unit[-1]{L}==$_->{L} && node_of($unit[-1]{L},$unit[-1]{c})==node_of($_->{L},$_->{c}) && !$frag
=====
my $fine=@ph && $spill<=0.5*@ph;
-----
my $fine=$col-$best<=2 || (@ph && ($spill<=0.5*@ph || ($spill<=8 && $spill<=0.6*@ph)));
=====
        push @ok,$best if $fine } }
-----
        push @ok,$best if $fine } }
    # never put a verse before the part of the commentary it belongs to
    my $n=node_of($L,$col); if ($n && $node[$n-1][0]==$L) { my $b=$node[$n-1][1]; @ok=grep { $_>=$b } @ok; push @ok,$b unless @ok }
