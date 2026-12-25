use strict; use warnings; use utf8;
my $f='0-INBOX/temp/TX-mchan/build.pl'; open my $h,'<:utf8',$f or die; local $/; my $s=<$h>; close $h;
sub sub1 { my ($x,$y)=@_; s/\n\z// for $x,$y; my $i=index($s,$x); die "missing $x\n" if $i<0; substr($s,$i,length $x)=$y }
my @pairs;
my $spec=do { local $/; <DATA> };
for my $block (split /^=====\n/m,$spec) { my ($x,$y)=split /^-----\n/m,$block; sub1($x,$y) }
my $i=index($s,'    if ($ENV{BLOCKED}'); my $j=index($s,'    if (@ok) {',$i); die "diag\n" if $i<0||$j<0;
substr($s,$i,$j-$i)=<<'CODE';
    # the previous verse's last words are often woven into the sentence that explains the next one:
    # cut at that sentence anyway when most of the previous verse stays above the cut
    if ($L==$pl) { my ($best)=reverse grep { $_<=$col && $_>$pcol } cuts($L);
      if (defined $best && (!@ok || $ok[-1]<$best)) { my $spill=grep { $_>=$best } @ph; my $fine=@ph && $spill<=0.5*@ph;
        print "spill $spill/",scalar(@ph)," ",($fine?'cut':'MERGE')," L$L\@$best $par[$u->{p}]{base}\n" if $ENV{BLOCKED};
        push @ok,$best if $fine } }
CODE
open $h,'>:utf8',$f or die; print $h $s; close $h;
__DATA__
$run[-1][-1][1]+$run[-1][-1][3],scalar @h) }
-----
$run[-1][-1][1]+$run[-1][-1][3],[map { $_->[1] } map { @$_ } @run]) }
=====
sub piece { my ($p,$text,$L,$col,$end,$ln)=@_; push @pc,{p=>$p,t=>$text,L=>$L,c=>$col,e=>$end,ln=>$ln} }
-----
sub piece { my ($p,$text,$L,$col,$end,$ln,$h)=@_; push @pc,{p=>$p,t=>$text,L=>$L,c=>$col,e=>$end,ln=>$ln,h=>$h||[]} }
=====
my ($L,$col,$end)=place(@t); piece($p,$ls[$ln],$L,$col,$end,$ln)
-----
my ($L,$col,$end,$h)=place(@t); piece($p,$ls[$ln],$L,$col,$end,$ln,$h)
=====
push @{$unit[-1]{t}},$_->{t} }
-----
push @{$unit[-1]{t}},$_->{t}; push @{$unit[-1]{h}},@{$_->{h}} }
=====
e=>$_->{e},t=>[$_->{t}]} }
-----
e=>$_->{e},t=>[$_->{t}],h=>[@{$_->{h}}]} }
=====
my ($pl,$pcol,$pend)=(0,0,0); my @ooo;
-----
my ($pl,$pcol,$pend)=(0,0,0); my @ooo; my @ph;
=====
  if ($L<$pl) {
-----
  my $label=@{$par[$u->{p}]{lines}}==1 && $par[$u->{p}]{lines}[0]=~/^(?:བར་སྐབས|བསྡུ་བ)[^།]{0,14}ཚིགས/;
  if ($label && $pl) { ($u->{iL},$u->{ic})=($pl,$pcol); next }
  if ($L<$pl) {
=====
($pl,$pcol,$pend)=($u->{iL},$u->{ic}, $L==$pl && $pend>$u->{e} ? $pend : $u->{e}) }
-----
@ph=($u->{iL}==$pl && $u->{ic}==$pcol) ? (@ph,@{$u->{h}}) : @{$u->{h}};
  ($pl,$pcol,$pend)=($u->{iL},$u->{ic}, $L==$pl && $pend>$u->{e} ? $pend : $u->{e}) }
