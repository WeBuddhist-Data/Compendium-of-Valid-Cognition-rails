require './0-INBOX/temp/TX-rgyaltsab/common.pl';
use strict; use warnings; use utf8; our (@R,$W);
my $DRY=!grep { $_ eq '--write' } @ARGV;

sub enc { my $p=shift; utf8::encode($p); $p }
sub dec { my $p=shift; utf8::decode($p); $p }
sub st { my $s=shift; $s=~s/[\s\x{a0}\x{200b}\x{feff}]+//g; $s }

my @cf=glob("1-SOURCES/Commentaries/*.md"); my @com=grep { index(dec($_),'རྒྱལ་ཚབ')>=0 } @cf; die "commentary file?\n" unless @com==1;
my @rf=glob("1-SOURCES/Text/*.md"); die "root file?\n" unless @rf==1;
my $ROOT=dec($rf[0]);
my $A=slurp($com[0]);
{ my $x=$A; $x=~s/\r|\x{feff}//g; my $y=slurp("$W/source-snapshot.md"); $y=~s/\r|\x{feff}//g; die "commentary changed since placement\n" unless $x eq $y;
  my $r=slurp($rf[0]); $r=~s/\r|\x{feff}//g; my $s=slurp("$W/root-snapshot.md"); $s=~s/\r|\x{feff}//g; die "root changed since placement\n" unless $r eq $s; }

# ---- root paragraphs (a block ID covers one paragraph only) ----
my (@par,@lpar); { my @l=lines("$W/root-snapshot.md"); my $fm=0; my @cur; my $i=0;
  my $flush=sub { return unless @cur; my $id; $id=$1 if $cur[-1]{t}=~/\^(\d+-\d+)\s*$/; my $p={id=>$id,lines=>[map { $_->{i} } @cur]}; push @par,$p; $lpar[$_->{i}]=$p for @cur; @cur=() };
  for (@l) { if ($fm<2) { $fm++ if /^---\s*$/; next } my $x=$_; $x=~s/\x{200b}//g; if ($x=~/^#/ || $x!~/\S/) { $flush->(); next } push @cur,{t=>$x,i=>$i++} }
  $flush->(); die "line count $i\n" unless $i==@R; }
# paragraphs without an ID take the next paragraph's ID as the base name in the copy file
{ my $next; for my $p (reverse @par) { $next=$p->{id} if $p->{id}; $p->{base}=$p->{id}//$next } }
my @ltext=map { my $t=$_->{text}; $t=~s/\s*\^\d+-\d+\s*$//; $t=~s/\x{200b}//g; $t } @R;

# ---- lines that the commentary quotes in two or more separate places ----
my %split=(
  4=>['ལ་ཕྱག་འཚལ་','ནས།'], 8=>['མཚན་ཉིད་'], 12=>['དྲན་སོགས་'], 23=>['ཆགས་ལ་'], 72=>['ཡུལ་འདིའི་'], 75=>['དེ་ཡང་རིགས་'],
  90=>['གཉིས་ཞེ་'], 94=>['སྤྱི་དང་'], 102=>['དེ་ལྟ་ན'], 112=>['དབང་གཅིག་'], 118=>['སྙིང་སྟོབས་'], 123=>['གྲངས་ཅན་'],
  146=>['དབང་གཞན་'], 147=>['དེ་ལ།'], 196=>['རང་དོན་'], 198=>['ཡུལ་དང་'], 201=>['དེ་ལས་'], 295=>['བརྩད་པ་'],
  298=>['གཞན་ཉིད་'], 346=>['དེ་ལ་མངོན་'], 379=>['དེ་རྟགས་'], 405=>['རྗེས་དཔག་'], 439=>['འགལ་བ་'], 539=>['གང་དུ་'],
  552=>['རྣམ་པ།'], 566=>['ལྔ་པ་'], 575=>['དེ་ལ་ཡང་'], 581=>['སྤྱིར་བཏང་'], 585=>['དེ་ལ་ཡང་'], 589=>['གཞན་གྱི་'],
  98=>['དབང་པོ་'], 113=>['གསུམ་གྱི་'], 234=>['དོན་སྨོས་'], 322=>['ཐ་དད་'], 416=>['མ་གསལ་'], 607=>['དཔེ་ནི'], 609=>['ཁྱད་པར་'],
  668=>['དེ་ལ་'], 732=>['འཁྲུལ་པའི་'], 820=>['འདོད་པ་'],
  608=>['དེ་ཡོད་'], 619=>['རྩོད་པ་','མ་གྲུབ་'], 627=>['ཁྱད་པར་ཡོད་','གྲུབ་པའི་'],
  630=>['མ་ངེས་པར་','བསྒྲུབ་བྱ་དང་','མ་གྲུབ་མིན།','བྱེ་བྲག་པའི་'],
  689=>['རྩོད་པ་'], 704=>['དེ་ལ།'], 748=>['མི་སྲིད་'], 979=>['ཉུང་ལྟར་'], 983=>['རྣམ་པ་'], 1006=>['འདི་ལ་'],
  1009=>['གཅིག་ཉིད་'], 1031=>['རྟགས་མ་'], 1033=>['འདིར་ནི'],
);
my (@pc,%pix); # pieces in root order: [name, line, part, text]
for my $i (0..$#R) { my $t=$ltext[$i]; my @pts=(0);
  for my $m (@{$split{$i}||[]}) { my $p=index($t,$m,$pts[-1]+1); die "split $i $m\n" if $p<0; push @pts,$p }
  push @pts,length $t;
  for my $k (0..$#pts-1) { my $name=@pts>2 ? $i.chr(ord('a')+$k) : "$i"; $pix{$name}=@pc; push @pc,[$name,$i,$k,substr($t,$pts[$k],$pts[$k+1]-$pts[$k])] } }

# ---- commentary positions (columns are counted without zero-width spaces) ----
my @raw=split /\r?\n/,$A,-1; my @c=map { my $x=$_; $x=~s/\x{200b}//g; $x } @raw;
my @off=(0); push @off,$off[-1]+length($_)+1 for @c;
my $all=join("\n",@c);

# ---- automatic anchors ----
my %at; # piece name -> [line, col]
my %auto;
{ open my $h,'<:utf8',"$W/align.tsv" or die; while (<$h>) { chomp; my ($L,$col,$a,$b)=split /\t/; next if $a<0;
    for my $i ($a..$b) { for (grep { $_->[1]==$i } @pc) { $auto{$_->[0]}//=[$L,$col] } } } }
%at=%auto;

# ---- placements decided by reading the commentary ----
my @fix=(
  ['0','=1'],
  ['4a','=3'], ['4b','61:465'], ['4c','63:33'], ['5','63:33'], ['6','63:33'],
  ['8a','=7'], ['8b','82:325'],
  ['12a','=11'], ['12b','102:7'],
  ['23a','138:34'], ['23b','140:34'], ['24','140:34'],
  ['52','232:311'],
  ['72a','=71'], ['72b','278:269'], ['73','278:269'],
  ['75a','=74|280:362'], ['75b','286:0'], ['76','286:0'], ['77','286:0'],
  ['90a','311:469'], ['90b','313:30'],
  ['94a','317:31'], ['94b','323:142'],
  ['98a','335:34'], ['98b','335:^་དབང་པོ་ལས་དེ་མིན'],
  ['102a','339:339'], ['102b','341:315'],
  ['112a','368:106'], ['112b','368:582'],
  ['113a','372:6'], ['113b','372:^་གསུམ་གྱི་ཡུལ་མ་ཡིན'], ['234b','649:^་དོན་སྨོས་ཕྱིར'], ['322b','815:^་ཐ་དད་མིན'],
  ['118a','381:64'], ['118b','381:228'], ['119','381:228'], ['120','381:228'],
  ['123a','383:576'], ['123b','385:107'], ['124','385:107'],
  ['129','=127'], ['130','=127'],
  ['131','401:0'], ['132','401:0'],
  ['137','413:0'], ['138','413:0'],
  ['142','=141'],
  ['146a','=145'], ['146b','439:7'],
  ['147b','441:691'], ['148','441:691'],
  ['165','=164'],
  ['168','483:327'],
  ['196a','547:140'], ['196b','551:298'], ['197','551:298'],
  ['198a','555:53'], ['198b','555:463'], ['199','555:463'],
  ['201a','=200'], ['201b','563:277'],
  ['236','653:0'], ['237','653:0'], ['238','653:0'], ['239','653:0'],
  ['269','=268'], ['270','=268'],
  ['295a','=294'], ['295b','763:301'],
  ['298a','=297'], ['298b','770:260'], ['299','770:260'],
  ['346a','854:321'], ['346b','858:367'],
  ['379a','916:48'], ['379b','916:204'],
  ['390','936:0'], ['391','936:0'],
  ['405a','=404'], ['405b','960:142'],
  ['416a','=415'], ['416b','1010:524'], ['421','=420'], ['439a','=438'], ['439b','1071:434'],
  ['458','=457'], ['529','=528'],
  ['539a','=538'], ['539b','1284:311'], ['540','1284:311'],
  ['552a','1313:103'], ['552b','1313:260'], ['553','1313:260'],
  ['566a','=565'], ['566b','1344:42'],
  ['575a','1357:484'], ['575b','1357:624'], ['576','1357:624'],
  ['580','=579'],
  ['581a','1369:379'], ['581b','1371:187'], ['582','1371:187'],
  ['585a','1378:31'], ['585b','1380:45'], ['586','1380:45'],
  ['589a','=588'], ['589b','1384:6'],
  ['608a','1412:198'], ['608b','1414:7'],
  ['607b','1412:^་དཔེ་ནི'], ['609a','1416:65'], ['609b','1416:^་ཁྱད་པར་ལས་ཡིན་ནོ'], ['668b','1533:^་དེ་ལ་ཡང་'],
  ['619a','=618'], ['619b','1429:82'], ['619c','1431:6'],
  ['627a','1446:367'], ['627b','1448:6'], ['627c','1450:6'], ['628','1450:6'],
  ['630a','=629'], ['630b','1452:424'], ['630c','1452:545'], ['630d','1454:170'], ['630e','1454:481'],
  ['689a','=688'], ['689b','1574:108'],
  ['704a','=704a'], ['704b','1609:504'], ['705','1609:504'],
  ['732a','=731'], ['732b','1674:0'], ['748a','1699:6'], ['748b','1699:191'],
  ['794','=793'], ['795','=793'],
  ['820a','1820:6'], ['820b','1820:^་འདོད་པ་ལ་ཡང་མེད'],
  ['977','2121:276'], ['978','2121:276'],
  ['979a','2121:276'], ['979b','2123:7'], ['980','2123:7'],
  ['983a','=982'], ['983b','2125:^་རྣམ་པ་གཉིས'],
  ['987','=988'], ['991','=992'],
  ['1006a','=1005'], ['1006b','2171:49'], ['1007','2171:49'], ['1008','2171:49'],
  ['1009a','2171:49'], ['1009b','2173:183'], ['1010','2173:183'],
  ['1031a','=1030'], ['1031b','2213:7'],
  ['1033a','=1032'], ['1033b','2215:48'], ['1034','2215:48'], ['1035','2215:48'],
  ['1064','=1063'], ['1065','=1063'], ['1066','=1063'], ['1067','=1063'],
  # no shad between the heading "nI" and the quotation here, so the root goes before the heading
  ['901','1968:^གཉིས་པ་ཧ་ཅང'], ['902','1968:^གཉིས་པ་ཧ་ཅང'],
);
for my $f (@fix) { my ($n,$to)=@$f; die "no piece $n\n" unless exists $pix{$n};
  my @alt=split /\|/,$to,-1;
  if ($to=~/^=/) { my $ref=substr($alt[0],1); if ($ref eq $n) { die "no auto anchor $n\n" unless $at{$n}; next }
    my $r=$at{$ref}; $r//=do { my @k=split /:/,($alt[1]//''); @k==2?[@k]:undef }; die "no anchor for $ref (wanted by $n)\n" unless $r; $at{$n}=[@$r] }
  else { my ($L,$col)=split /:/,$alt[0];
    if ($col=~/^\^(.*)/) { my $p=index($c[$L-1],$1); die "phrase $L\n" if $p<0; $col=$p }
    die "col $L:$col\n" unless $col<=length $c[$L-1]; $at{$n}=[$L,$col] } }
my @miss=grep { !$at{$_->[0]} } @pc; die "unplaced: ",join(' ',map { $_->[0] } @miss),"\n" if @miss;

# ---- insertion point: the "root" marker in front of the quotation ----
sub shadend { $_[0]=~/(?:།|༎|༑|༔|[གཀཤ][\x{f71}-\x{f84}]*[ \x{a0}])[\s\x{a0}\x{feff}་]*$/ }
sub lc_of { my $q=shift; my $ln=0; my ($lo,$hi)=(0,$#c); while ($lo<=$hi) { my $m=int(($lo+$hi)/2); if ($off[$m]<=$q) { $ln=$m; $lo=$m+1 } else { $hi=$m-1 } } my $cl=$q-$off[$ln]; $cl=0 unless substr($c[$ln],0,$cl)=~/[^\s\x{a0}\x{feff}་]/; ($ln,$cl) }
sub ins_point { my ($L,$col)=@_; my $p=$off[$L-1]+$col; my $a=$p>60?$p-60:0; my $pre=substr($all,$a,$p-$a);
  my $q=$p; my $m; if ($pre=~/(རྩ་བ(?:་|།|༔|༎|༑|\s|\x{a0})*)$/) { $m=$1; $q=$p-length($m) }
  my ($ln,$cl)=lc_of($q);
  if (defined $m && $cl && !shadend(substr($c[$ln],0,$cl))) { $m=~/^(རྩ་བ་?[།༔༎༑]?[\s\x{a0}]*)/; ($ln,$cl)=lc_of($q+length $1);
    if (substr($c[$ln],$cl)!~/[^\s\x{a0}\x{feff}]/) { $ln++; $ln++ while $c[$ln]!~/\S/; $cl=0 } }
  return ($ln+1,$cl) }
my %where; my @bad;
for (@pc) { my $n=$_->[0]; my ($ln,$cl)=ins_point(@{$at{$n}}); $where{$n}=[$ln,$cl];
  if ($cl && !shadend(substr($c[$ln-1],0,$cl))) { push @bad,"$n L$ln:$cl …".substr($c[$ln-1],$cl>60?$cl-60:0,$cl>60?60:$cl)." ▶ ".substr($c[$ln-1],$cl,30) } }
for (@pc) { my ($ln,$cl)=@{$where{$_->[0]}}; next if $cl; my $k=$ln-2; $k-- while $k>0 && $c[$k]!~/\S/;
  push @bad,"$_->[0] L$ln:0 previous line ends without shad: ".substr($c[$k],-60) unless shadend($c[$k]) }
print "NOT AFTER SHAD: $_\n" for @bad; die "cuts without shad: ".scalar(@bad)."\n" if @bad;

# ---- order check ----
my @ooo; { my ($pl,$pc_)=(0,0); for (@pc) { my ($l,$cl)=@{$where{$_->[0]}}; if ($l<$pl || ($l==$pl && $cl<$pc_)) { push @ooo,"$_->[0] (L$l:$cl) after L$pl:$pc_" } ($pl,$pc_)=($l,$cl) } }
print "OUT OF ORDER: $_\n" for @ooo;

if ($ENV{LIST}) { my $prev=''; for (@pc) { my ($l,$cl)=@{$where{$_->[0]}}; my $k="$l:$cl"; if ($k ne $prev) { print "\n== L$l:$cl ▶ ",substr($all,$off[$l-1]+$cl,90)=~s/\n+/ ⏎ /gr,"\n"; $prev=$k } print "   R$_->[0] $_->[3]\n" =~ s/^(.{110}).+/$1…/r } exit }

if ($ENV{CHECK}) { my %g; my @keys; for (@pc) { my $k=join(':',@{$where{$_->[0]}}); push @keys,$k unless $g{$k}; push @{$g{$k}},$_ }
  for my $k (@keys) { my ($l,$cl)=split /:/,$k; my @q=syl(substr($all,$off[$l-1]+$cl,2500)); shift @q, shift @q while @q>1 && $q[0] eq 'རྩ' && $q[1] eq 'བ';
    my @w=map { syl($_->[3]) } @{$g{$k}}; my $n=@w; my $head=$n+4; $head=$#q+1 if $head>@q; my $sc=lcs(\@w,[@q[0..$head-1]])/$n;
    my $wide=lcs(\@w,[@q[0..($#q<$n*8+40?$#q:$n*8+40)]])/$n;
    printf "%.2f/%.2f L%d:%d n=%d %s\n      ROOT %s\n      COM  %s\n",$sc,$wide,$l,$cl,$n,join(' ',map { $_->[0] } @{$g{$k}}),join('་',@w[0..($#w<13?$#w:13)]),join('་',@q[0..($#q<15?$#q:15)]) if $sc<0.7 } exit }

if ($ENV{TAIL}) { my @ip=map { $off[$where{$_->[0]}[0]-1]+$where{$_->[0]}[1] } @pc;
  while ($all=~/(?<=[།༑༔])[\s\x{a0}་]*([^།༑༔\n]{2,80}?)[\s\x{a0}]*[།༑][\s\x{a0}]*[།༑]?[\s\x{a0}]*(?=རྩ་བ)/g) { my $s=$-[1]; my @q=syl($1); next unless @q>=2 && @q<=9;
    my $last=-1; for (0..$#pc) { $last=$_ if $ip[$_]<=$s } next if $last<0; next if $s-$ip[$last]<12;
    my @hit; for my $i (grep { $_>=0 } $last-4..$last) { my @w=syl($pc[$i][3]); next unless @w>@q; my @t=@w[@w-@q..$#w]; push @hit,$i if lcs(\@t,\@q)/@q>=0.6 }
    for my $i (@hit) { my ($l)=grep { $off[$_]>$s } 0..$#off; print "R$pc[$i][0] [$pc[$i][3]] at L$where{$pc[$i][0]}[0]:$where{$pc[$i][0]}[1] tail '@q' at L$l:",$s-$off[$l-1],"\n" } }
  exit }

if ($ENV{TSHEG}) { my @ip=map { $off[$where{$_->[0]}[0]-1]+$where{$_->[0]}[1] } @pc;
  while ($all=~/[།༑༔][\s\x{a0}]*་[\s\x{a0}]*(?=([^།༑༔\n]{1,70}))/g) { my $s=$+[0]; my $seg=$1;
    my $near=grep { my $d=$s-$_; $d>=0 && $d<20 } @ip; next if $near;
    my $last=-1; for (0..$#pc) { $last=$_ if $ip[$_]<=$s } next if $last<0;
    my ($l)=grep { $off[$_]>$s } 0..$#off; print "L$l:",$s-$off[$l-1]," '$seg' | last root R$pc[$last][0] [$pc[$last][3]] next R",($last<$#pc?"$pc[$last+1][0] [$pc[$last+1][3]]":''),"\n" }
  exit }

# ---- embeds: whole source paragraphs where possible, else a copy block ----
my %grp; for (@pc) { my ($l,$cl)=@{$where{$_->[0]}}; push @{$grp{$l}{$cl}},$_ }
my %sfx; my (@copy,%copytext,%ins);
my $copyname="རྩ་བ། ཚད་མ་ཀུན་བཏུས་ཚིགས་རྐང་ཕྱེས་པ།";
my $dir="0-INBOX/ཚད་མ་ཀུན་བཏུས་རྣམ་བཤད། རྒྱལ་ཚབ་རྗེ།";
die "folder missing\n" unless -d enc($dir);
my $copy="$dir/$copyname.md"; my $out="$dir/ཚད་མ་ཀུན་བཏུས་རྣམ་བཤད། རྒྱལ་ཚབ་རྗེ།-transcluded.md"; my $notes="$dir/ཚད་མ་ཀུན་བཏུས་རྣམ་བཤད། རྒྱལ་ཚབ་རྗེ།-transclusion-notes.md";
my %whole; # par -> number of pieces
for (@pc) { $whole{$lpar[$_->[1]]}++ }
for my $l (sort { $a<=>$b } keys %grp) { for my $cl (sort { $a<=>$b } keys %{$grp{$l}}) {
  my @runs; for my $p (@{$grp{$l}{$cl}}) { my $par=$lpar[$p->[1]]; if (@runs && $runs[-1][0]==$par) { push @{$runs[-1][1]},$p } else { push @runs,[$par,[$p]] } }
  for (@runs) { my ($par,$ps)=@$_;
    if ($par->{id} && @$ps==$whole{$par}) { push @{$ins{$l}{$cl}},"![[$ROOT#^$par->{id}]]" }
    else { my $id=$par->{base}.chr(ord('a')+($sfx{$par->{base}}++)); die "too many pieces $par->{base}\n" if $sfx{$par->{base}}>26;
      my @ls; my $last=-1; for my $p (@$ps) { if ($p->[1]==$last) { $ls[-1].=$p->[3] } else { push @ls,$p->[3]; $last=$p->[1] } }
      s/\s+$// for @ls; push @copy,join("\n",@ls)." ^$id"; $copytext{$id}=join('',map { $_->[3] } @$ps); push @{$ins{$l}{$cl}},"![[$copy#^$id]]" } } } }

# ---- assemble ----
my $nl=$A=~/\r\n/?"\r\n":"\n";
sub rawcol { my ($s,$col)=@_; my $i=0; my $n=0; while ($i<length $s && $n<$col) { $n++ if substr($s,$i,1) ne "\x{200b}"; $i++ } $i }
sub rs { my $s=shift; $s=~s/[\s\x{a0}]+$//; $s }
my @res;
for my $i (1..@raw) { my $l=$raw[$i-1];
  unless ($ins{$i}) { push @res,$l; next }
  my @cols=sort { $a<=>$b } keys %{$ins{$i}}; my @rc=map { rawcol($l,$_) } @cols; my @cuts=(@rc,length $l);
  push @res,rs(substr($l,0,$rc[0])) if $rc[0]>0;
  for my $k (0..$#cols) {
    push @res,'' if @res && $res[-1]=~/\S/;
    push @res,@{$ins{$i}{$cols[$k]}},'',rs(substr($l,$rc[$k],$cuts[$k+1]-$rc[$k])) } }
my $t=join($nl,@res);

# ---- verify ----
sub bare { my $s=shift; $s=~s/!\[\[[^\]]*\]\]//g; st($s) }
die "commentary text changed\n" unless bare($t) eq bare($A);
my %src; for my $p (@par) { $src{$p->{id}}=join('',map { $ltext[$_] } @{$p->{lines}}) if $p->{id} }
my $got=''; my $emb=0; my %used;
while ($t=~/!\[\[([^\]#]*)#\^([\w-]+)\]\]/g) { $emb++; my ($f,$b)=($1,$2); die "embed twice $f $b\n" if $used{"$f#$b"}++;
  my $x=$f eq $ROOT ? $src{$b} : $f eq $copy ? $copytext{$b} : undef; die "unresolved $f ^$b\n" unless defined $x; $got.=$x }
die "root text not covered exactly once in order\n" if !@ooo && st($got) ne st(join('',@ltext));
die "root text length differs\n" unless length(st($got))==length(st(join('',@ltext)));
printf "pieces %d, insertion points %d, embeds %d (source %d, copy %d), split lines %d, out of order %d\n", scalar(@pc), scalar(map { keys %$_ } values %grp), $emb, $emb-@copy, scalar(@copy), scalar(keys %split), scalar(@ooo);
exit if $DRY;

sub spew { my ($f,$x)=@_; die "exists: ".enc($f)."\n" if -e enc($f); open my $h,'>:raw',enc($f) or die "write: $!"; utf8::encode($x); print $h $x; close $h }
my $fm="---\nderived_from: $ROOT\nnote: only the root passages that the commentary quotes in separate places (or that have no block ID in the source), split accordingly; all others are transcluded from the source file itself\nstatus: draft\n---\n\n";
spew($copy,$fm.join("\n\n",@copy)."\n");
spew($out,$t);
spew($notes,"# Transclusion notes — ཚད་མ་ཀུན་བཏུས་རྣམ་བཤད། རྒྱལ་ཚབ་རྗེ།\n\nPlaced by matching the commentary's quotations against the root and by reading the unmatched passages. Not checked by a human. Line numbers refer to the commentary in `1-SOURCES/Commentaries/` as of this build.\n\n".slurp("$W/notes-body.md"));
print "written\n";
