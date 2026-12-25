use strict; use warnings; use utf8;
open my $h,'<:raw','0-INBOX/temp/TX-jina/build.pl' or die; local $/; my $s=<$h>; utf8::decode($s);
$s=~s/TX-jina/TX-rang/;
$s=~s/my \$name='[^']*';/my \$name='ཚད་མ་ཀུན་བཏུས་རང་འགྲེལ། ཕྱོགས་གླང་།';/ or die "name";
$s=~s/རྩ་བ། ཇི་ནེནྡྲའི་འགྲེལ་དུམ་བུར་ཕྱེས་པ།/རྩ་བ། རང་འགྲེལ་གྱི་དུམ་བུར་ཕྱེས་པ།/ or die "copy";
my $new=<<'END';
my (@u,@bad);
# automatic placements, replaced paragraph by paragraph by the reviewed ones
my (%auto,%fix);
for (split /\r?\n/,slurp("$d/units-ch1.tsv")) { my ($k,$from,$to,$L,$col,$conf,$note)=split /\t/; $col=~s/^\@//; push @{$auto{$k}},{k=>$k,from=>$from,to=>$to,L=>$L,col=>$col,conf=>$conf,note=>$note//'',src=>'auto',w=>"auto $k"} }
for my $p (1..3) { my $f="$d/fix-$p.tsv"; unless (-e $f) { die "missing $f\n" unless $ENV{PARTIAL}; next } my $n=0;
  for (split /\r?\n/,slurp($f)) { $n++; s/\x{feff}|\x{200b}//g; next unless /\S/; my ($k,$from,$to,$L,$anchor,$conf,$note)=split /\t/,$_,7;
    unless (defined $conf && $L=~/^L?(\d+)$/) { push @bad,"fix-$p row $n: malformed" unless $n==1; next } $L=$1; $anchor=~s/\x{27E6}[^\x{27E7}]*\x{27E7}//g;
    unless ($par{$k}) { push @bad,"fix-$p row $n: unknown key $k"; next }
    push @{$fix{$k}},{k=>$k,from=>$from,to=>$to,L=>$L,a=>$anchor,conf=>$conf,note=>$note//'',src=>'fix',w=>"fix-$p row $n $k"} } }
for my $k (@order) { push @u,@{$fix{$k}||$auto{$k}||[]} }
printf "paragraphs revised %d, units %d\n",scalar(keys %fix),scalar(@u);

END
$s=~s/my \(\@u,\@bad\);\n.*?(?=# coverage)/$new/s or die "load";
my $pos=<<'END';
my ($pl,$pc)=(0,0);
sub aftershad { $_[0]=~/^\s*$/ || $_[0]=~/(?:།|༎|༑|༔|[གཀཤ][\x{f71}-\x{f84}]*[ \x{a0}])[\s\x{a0}]*$/ }
for my $u (@u) {
  if ($u->{note}=~/not in commentary/) { $u->{L}=@c+1; $u->{col}=0; ($pl,$pc)=($u->{L},0); next }
  my $s=$c[$u->{L}-1]; my $w=$u->{w};
  if ($u->{src} eq 'fix') { my $a=$u->{a}; $a=~s/^\s+|\s+$//g; my @hits; my $p=-1; while (($p=index($s,$a,$p+1))>=0) { push @hits,$p if aftershad(substr($s,0,$p)) }
    unless (@hits) { push @bad,"$w: anchor ".(index($s,$a)<0?'not on':'not after a shad on')." L$u->{L}: $a"; next }
    my ($h)=grep { $u->{L}>$pl || $_>=$pc } @hits; $u->{col}=defined $h?$h:$hits[0] }
  else { push @bad,"$w: not after a shad L$u->{L}:$u->{col}" unless aftershad(substr($s,0,$u->{col})) }
  $u->{col}=0 if substr($s,0,$u->{col})=~/^\s*$/;
  if ($u->{L}<$pl || ($u->{L}==$pl && $u->{col}<$pc)) { push @bad,"$w: goes backwards L$u->{L}:$u->{col} after L$pl:$pc"; next }
  ($pl,$pc)=($u->{L},$u->{col}) }
END
$s=~s/my \(\$pl,\$pc\)=\(0,0\);\nfor my \$u \(\@u\) \{.*?(?=if \(\@bad\))/$pos/s or die "pos";
utf8::encode($s); open my $o,'>:raw','0-INBOX/temp/TX-rang/build.pl' or die; print $o $s;
