require './0-INBOX/temp/TX-mchan/common.pl';
use strict; use warnings; use utf8; our $W;
my $WRITE=grep { $_ eq '--write' } @ARGV;
sub enc { my $p=shift; utf8::encode($p); $p }
sub dec { my $p=shift; utf8::decode($p); $p }
sub st { my $s=shift; $s=~s/[\s\x{a0}\x{200b}\x{feff}]+//g; $s }

my $name='ཚད་མ་ཀུན་བཏུས་མཆན་འགྲེལ་རིག་ལམ་རབ་གསལ།';
my $com="1-SOURCES/Commentaries/$name.md";
my @rf=glob("1-SOURCES/Text/*.md"); die "root file?\n" unless @rf==1; my $ROOT=dec($rf[0]);
my $A=slurp(enc($com));
die "commentary changed\n" unless $A eq slurp("$W/source-snapshot.md");
die "root changed\n" unless slurp($rf[0]) eq slurp("$W/root-snapshot.md");

# ---- root paragraphs ----
my @par; { my @l=lines("$W/root-snapshot.md"); my $fm=0; my @cur;
  my $flush=sub { return unless @cur; my $id; $id=$1 if $cur[-1]=~/\^(\d+-\d+)\s*$/; s/\s*\^\d+-\d+\s*$// for @cur; push @par,{id=>$id,lines=>[@cur]}; @cur=() };
  for (@l) { if ($fm<2) { $fm++ if /^---\s*$/; next } my $x=$_; $x=~s/\x{200b}//g; if ($x=~/^#/ || $x!~/\S/) { $flush->(); next } push @cur,$x }
  $flush->(); }
die "paragraphs\n" unless @par==314;
{ my $prev='0-1'; for my $p (@par) { $prev=$p->{id} if $p->{id}; $p->{base}=$p->{id}//$prev } }

# ---- commentary ----
my @raw=split /\r?\n/,$A,-1; my @c=map { my $x=$_; $x=~s/\x{200b}//g; $x } @raw;
sub shadend { $_[0]=~/(?:།|༎|༑|༔|[གཀཤ][\x{f71}-\x{f84}]*[ \x{a0}])[\s\x{a0}\x{feff}་༠-༩]*$/ }
# places where a line may be cut: its start, and after a shad
my %cuts; sub cuts { my $L=shift; @{ $cuts{$L}//=do { my $s=$c[$L-1]; my @p=(0); while ($s=~/(?:[།༎༑༔]|[གཀཤ][\x{f71}-\x{f84}]*(?=[ \x{a0}]))(?:[\s\x{a0}]*[།༎༑༔])*[\s\x{a0}]*/g) { push @p,pos($s) if pos($s)<length($s) && substr($s,pos($s))!~/^[།༎༑༔]/ } \@p } } }

# ---- matches per root line ----
my %m; { open my $h,'<:utf8',"$W/align.tsv" or die; while (<$h>) { chomp; my ($ch,$p,$ln,$s,$L,$col,$g)=split /\t/,$_,-1; push @{$m{$p}[$ln]},[$L,$col,$g,length $s] if $g ne '' } }

# pieces: [par, first line index, text, home line, column of first match, column after last match]
my @pc;
sub piece { my ($p,$text,$L,$col,$end,$ln,$h)=@_; push @pc,{p=>$p,t=>$text,L=>$L,c=>$col,e=>$end,ln=>$ln,h=>$h||[]} }

# start and end of a root line inside its home commentary line, ignoring isolated stray matches
sub place { my @t=@_; my %n; $n{$_->[0]}++ for @t; my ($L)=sort { $n{$b}<=>$n{$a} || $a<=>$b } keys %n;
  my @h=grep { $_->[0]==$L } @t; my @run=([$h[0]]); for (1..$#h) { if ($h[$_][2]-$h[$_-1][2]<=4) { push @{$run[-1]},$h[$_] } else { push @run,[$h[$_]] } }
  shift @run while @run>1 && @{$run[0]}<2 && $run[1][0][2]-$run[0][-1][2]>8;
  pop @run while @run>1 && @{$run[-1]}<2 && $run[-1][0][2]-$run[-2][-1][2]>8;
  return ($L,$run[0][0][1],$run[-1][-1][1]+$run[-1][-1][3],[map { $_->[1] } map { @$_ } @run]) }

# long prose paragraph 3-62 is explained in several commentary paragraphs: split it at its own sentences
my %frag=(
 '3-62'=>[ ['མ་ངེས་པར་འགྱུར།',263,'^གསུམ་པ་སྐབས་དང་མཚུངས་པ'], ['ཞེས་པ་འདི་ལ་མ་གྲུབ་མིན།',265,'^དཔྱད་བསྒྲུབ་བྱ་དང་མཚུངས་པ'], ['བྱེ་བྲག་པའི་ལྟར་ན།',265,'^ཡང་དུས་ལས་འདས་པ་ནི'], [undef,267,0] ] );

for my $p (0..$#par) { my $P=$par[$p]; my $id=$P->{id}//'';
  if ($p<=2) { my $col=index($c[18], $p==2 ? 'འགྱུར་ཕྱག་ནི' : 'རྒྱ་གར་སྐད་དུ'); die "front\n" if $col<0; piece($p,join("\n",@{$P->{lines}}),19,$col,$col+1,0); next }
  if ($frag{$id}) { my $t=join(' ',@{$P->{lines}}); my $from=0;
    for my $f (@{$frag{$id}}) { my ($end,$L,$col)=@$f; my $to=defined $end ? index($t,$end,$from+1) : length $t; die "frag $id\n" if $to<0;
      if ($col=~/^\^(.*)/) { $col=index($c[$L-1],$1); die "frag phrase $1\n" if $col<0 }
      piece($p,substr($t,$from,$to-$from),$L,$col,$col+1,0); $from=$to } next }
  my @ls=@{$P->{lines}};
  for my $ln (0..$#ls) { my @t=@{$m{$p}[$ln]||[]};
    if (@t) { my ($L,$col,$end,$h)=place(@t); piece($p,$ls[$ln],$L,$col,$end,$ln,$h) }
    else { piece($p,$ls[$ln],undef,undef,undef,$ln) } } }

# lines that could not be matched: blocks the commentary does not contain go to the end of the file
my $last=$#c+1; $last-- while $c[$last-1]!~/\S/;
for my $k (0..$#pc) { my $P=$par[$pc[$k]{p}]; my $id=$P->{id}//'';
  my $tail= $id eq '6-29' || $id eq '6-30' || (!$id && $P->{lines}[0]=~/སློབ་དཔོན་ཕྱོགས་ཀྱི་གླང་པོས་མཛད་པ་རྫོགས་སོ/);
  if ($tail) { @{$pc[$k]}{qw(L c e)}=($last+1,0,1); next }
  # 5-66 introduces 5-67, so it goes with the following lines
  if ($id eq '5-66') { my ($n)=grep { ($par[$pc[$_]{p}]{id}//'') eq '5-67' && defined $pc[$_]{L} } 0..$#pc; @{$pc[$k]}{qw(L c e)}=@{$pc[$n]}{qw(L c e)} }
}
# a paragraph with almost no matched words (a label such as 1-20) stays with what precedes it
for my $k (1..$#pc) { my $p=$pc[$k]{p}; next if $p<=2 || $pc[$k]{L}&&$pc[$k]{L}>$last; my $id=$par[$p]{id}//''; next if $frag{$id}||$id eq '5-66';
  my ($tot,$hit)=(0,0); $tot+=syl($_) for @{$par[$p]{lines}}; $hit+=@{$_||[]} for @{$m{$p}||[]};
  if (!defined $pc[$k]{L} || $hit<0.3*$tot) { @{$pc[$k]}{qw(L c e)}=@{$pc[$k-1]}{qw(L c e)} } }

# ---- insertion points ----
# where each part of the commentary's own section tree opens (same list as the TOC tree)
my @node; { my $t=do { open my $h,'<:utf8','0-INBOX/temp/TOC-tsad-mchan/mktree.pl' or die; local $/; <$h> };
  while ($t=~/^ \['([\d.]+)','[^']*','([^']+)',(\d+)/mg) { my ($id,$x,$L)=($1,$2,$3); my $col=index($c[$L-1],$x); next if $col<0; my ($cut)=reverse grep { $_<=$col } cuts($L); push @node,[$L,$cut,$id] }
  die "nodes\n" unless @node>30; @node=sort { $a->[0]<=>$b->[0] || $a->[1]<=>$b->[1] } @node }
sub node_of { my ($L,$col)=@_; my $n=0; for (@node) { last if $_->[0]>$L || ($_->[0]==$L && $_->[1]>$col); $n++ } $n }
# lines of one root paragraph explained in the same commentary paragraph stay together
my @unit; for (@pc) { if (@unit && $unit[-1]{p}==$_->{p} && $unit[-1]{L}==$_->{L} && node_of($unit[-1]{L},$unit[-1]{c})==node_of($_->{L},$_->{c}) && !$frag{$par[$_->{p}]{id}//''}) { $unit[-1]{e}=$_->{e} if $_->{e}>$unit[-1]{e}; push @{$unit[-1]{t}},$_->{t}; push @{$unit[-1]{h}},@{$_->{h}} } else { push @unit,{p=>$_->{p},L=>$_->{L},c=>$_->{c},e=>$_->{e},t=>[$_->{t}],h=>[@{$_->{h}}]} } }
my ($pl,$pcol,$pend)=(0,0,0); my @ooo; my @ph; my $prevt='';
for my $u (@unit) { my ($L,$col)=@$u{qw(L c)};
  my $label=@{$par[$u->{p}]{lines}}==1 && $par[$u->{p}]{lines}[0]=~/^(?:བར་སྐབས|བསྡུ་བ)[^།]{0,14}ཚིགས/;
  if ($label && $pl) { ($u->{iL},$u->{ic})=($pl,$pcol); next }
  if ($L<$pl) { push @ooo,"$par[$u->{p}]{base} L$L after L$pl"; ($u->{iL},$u->{ic})=($pl,$pcol); next }
  if ($L>$#c+1 || $L>$last) { ($u->{iL},$u->{ic})=($L,0) }
  else { my $min= $L==$pl ? $pend : 0; my @ok=grep { $_<=$col && $_>=$min } cuts($L);
    # the previous verse's last words are often woven into the sentence that explains the next one:
    # cut at that sentence anyway when most of the previous verse stays above the cut
    if ($L==$pl) { my ($best)=reverse grep { $_<=$col && $_>$pcol } cuts($L);
      if (defined $best && (!@ok || $ok[-1]<$best)) { my $spill=grep { $_>=$best } @ph; my $fine=$col-$best<=2 || (@ph && ($spill<=0.5*@ph || ($spill<=8 && $spill<=0.6*@ph)));
        print "spill $spill/",scalar(@ph)," ",($fine?'cut':'MERGE')," L$L\@$best $par[$u->{p}]{base}\n" if $ENV{BLOCKED};
        if ($ENV{SHOW} && !$fine) { print "  PREV: ",$prevt,"\n  THIS: ",join(' / ',@{$u->{t}}),"\n  TEXT: ",substr($c[$L-1],$pcol,$best-$pcol),"  ◆◆  ",substr($c[$L-1],$best,$col-$best),"  ▶▶  ",substr($c[$L-1],$col,120),"\n\n" }
        push @ok,$best if $fine } }
    # never put a verse before the part of the commentary it belongs to
    my $n=node_of($L,$col); if ($n && $node[$n-1][0]==$L) { my $b=$node[$n-1][1]; @ok=grep { $_>=$b } @ok; push @ok,$b unless @ok || ($L==$pl && $b<$pcol) }
    if (@ok) { ($u->{iL},$u->{ic})=($L,$ok[-1]) }
    else { die "no cut L$L:$col\n" unless $L==$pl; ($u->{iL},$u->{ic})=($pl,$pcol) }
    if ($u->{ic}==0) { my $k=$u->{iL}-2; $k-- while $k>=0 && $c[$k]!~/\S/; die "line start without shad before L$u->{iL}: ".substr($c[$k],-60)."\n" unless $k<0 || shadend($c[$k]) } }
  $prevt=join(' / ',@{$u->{t}});
  @ph=($u->{iL}==$pl && $u->{ic}==$pcol) ? (@ph,@{$u->{h}}) : @{$u->{h}};
  ($pl,$pcol,$pend)=($u->{iL},$u->{ic}, $L==$pl && $pend>$u->{e} ? $pend : $u->{e}) }
print "OUT OF ORDER: $_\n" for @ooo;

if ($ENV{FAR}) { for my $u (@unit) { next if $u->{iL}>$last; my $g=substr($c[$u->{iL}-1],$u->{ic}, $u->{L}==$u->{iL} && $u->{c}>$u->{ic} ? $u->{c}-$u->{ic} : 0); my $n=() =syl($g); if ($n>22 || $u->{L}!=$u->{iL}) { my $t=join('/',@{$u->{t}}); print "L$u->{iL}:$u->{ic} (+$n, L$u->{L}) $par[$u->{p}]{base} ",substr($t,0,34),"\n      ▶ ",substr($g,0,70),"  …  ",substr($c[$u->{L}-1],$u->{c},40),"\n" } } exit }
if ($ENV{LIST}) { my ($from,$to)=split /-/,$ENV{LIST}; my $prev=''; my $n=0; my $show=0;
  for my $u (@unit) { my $k="$u->{iL}:$u->{ic}"; if ($k ne $prev) { $n++; $prev=$k; $show=$n>=$from && $n<=$to; print "$n L$k ▶ ",($u->{iL}<=$last?substr($c[$u->{iL}-1],$u->{ic},48):'(end)'),"\n" if $show }
    if ($show) { my $t=join('/',@{$u->{t}}); print "   $par[$u->{p}]{base} ",(length $t>46?substr($t,0,30).'…'.substr($t,-14):$t),"\n" } }
  print "insertion points $n\n"; exit }

# ---- embeds: whole source paragraphs where possible, else a copy block ----
my $dir="0-INBOX/$name"; die "folder missing\n" unless -d enc($dir);
my $copy="$dir/རྩ་བ། རིག་ལམ་རབ་གསལ་དུམ་བུར་ཕྱེས་པ།.md"; my $out="$dir/$name-transcluded.md"; my $notes="$dir/$name-transclusion-notes.md";
my %nunit; $nunit{$_->{p}}++ for @unit;
my (%sfx,@copy,%copytext,%ins);
for my $u (@unit) { my $P=$par[$u->{p}]; my $e;
  if ($P->{id} && $nunit{$u->{p}}==1) { $e="![[$ROOT#^$P->{id}]]" }
  else { die "suffix $P->{base}\n" if ($sfx{$P->{base}}//0)>=26; my $id=$P->{base}.chr(ord('a')+($sfx{$P->{base}}++));
    my @ls=@{$u->{t}}; s/^\s+|\s+$//g for @ls; push @copy,join("\n",@ls)." ^$id"; $copytext{$id}=join('',@ls); $e="![[$copy#^$id]]" }
  push @{$ins{$u->{iL}}{$u->{ic}}},$e }

# ---- assemble ----
my $nl=$A=~/\r\n/?"\r\n":"\n";
sub rawcol { my ($s,$col)=@_; my $i=0; my $n=0; while ($i<length $s && $n<$col) { $n++ if substr($s,$i,1) ne "\x{200b}"; $i++ } $i }
sub rs { my $s=shift; $s=~s/[\s\x{a0}]+$//; $s }
my @res;
for my $i (1..@raw) { my $l=$raw[$i-1];
  unless ($ins{$i}) { push @res,$l; next }
  my @cols=sort { $a<=>$b } keys %{$ins{$i}}; my @rc=map { rawcol($l,$_) } @cols; my @cs=(@rc,length $l);
  push @res,rs(substr($l,0,$rc[0])) if $rc[0]>0;
  for my $k (0..$#cols) { push @res,'' if @res && $res[-1]=~/\S/; push @res,@{$ins{$i}{$cols[$k]}},'',rs(substr($l,$rc[$k],$cs[$k+1]-$rc[$k])) } }
for my $i (sort { $a<=>$b } grep { $_>@raw } keys %ins) { push @res,'' if @res && $res[-1]=~/\S/; push @res,@{$ins{$i}{$_}} for sort { $a<=>$b } keys %{$ins{$i}} }
my $t=join($nl,@res); $t.=$nl unless $t=~/\n$/;

# ---- verify ----
sub bare { my $s=shift; $s=~s/!\[\[[^\]]*\]\]//g; st($s) }
die "commentary text changed\n" unless bare($t) eq bare($A);
my %src; for my $P (@par) { $src{$P->{id}}=join('',@{$P->{lines}}) if $P->{id} }
my $got=''; my ($emb,$fromsrc)=(0,0); my %used;
while ($t=~/!\[\[([^\]#]*)#\^([\w-]+)\]\]/g) { $emb++; my ($f,$b)=($1,$2); die "embed twice $b\n" if $used{"$f#$b"}++;
  my $x=$f eq $ROOT ? $src{$b} : $f eq $copy ? $copytext{$b} : undef; $fromsrc++ if $f eq $ROOT; die "unresolved $b\n" unless defined $x; $got.=$x }
die "root text not covered exactly once in order\n" unless st($got) eq st(join('',map { @{$_->{lines}} } @par));
my %at; push @{$at{"$_->{iL}:$_->{ic}"}},$_ for @unit;
printf "embeds %d (source %d, copy %d), insertion points %d, root paragraphs split %d, out of order %d\n",$emb,$fromsrc,scalar(@copy),scalar(keys %at),scalar(grep { $_>1 } values %nunit),scalar(@ooo);
exit unless $WRITE;

sub spew { my ($f,$x)=@_; die "exists: $f\n" if -e enc($f); open my $h,'>:raw',enc($f) or die "write: $!"; print $h enc($x); close $h }
spew($copy,"---\nderived_from: $ROOT\nnote: only the root passages that the commentary explains in separate paragraphs (or that have no block ID in the source), split accordingly; all others are transcluded from the source file itself\nstatus: draft\n---\n\n".join("\n\n",@copy)."\n");
spew($out,$t);
spew($notes,"# Transclusion notes — $name\n\nPlaced by aligning the root syllables, in order, against the commentary, which weaves the root words into its own sentences. Not checked by a human. Line numbers refer to the commentary in `1-SOURCES/Commentaries/` as of this build.\n\n".slurp("$W/notes-body.md"));
print "written\n";
