use strict; use warnings; use utf8; binmode STDOUT,':utf8';
my $d='0-INBOX/temp/TX-jina'; my $WRITE=grep { $_ eq '--write' } @ARGV;
sub enc { my $p=shift; utf8::encode($p); $p }
sub slurp { open my $h,'<:raw',$_[0] or die "$!\n"; local $/; my $x=<$h>; utf8::decode($x); $x }
my $name='ཚད་མ་ཀུན་བཏུས་འགྲེལ་བཤད། ཇི་ནེནྡྲ་བུདྡྷི།';
my $rootrel="1-SOURCES/Text/ཚད་མ་ཀུན་བཏུས།\x{a0}རྩ་བ།.md";
my $A=slurp(enc("1-SOURCES/Commentaries/$name.md"));
die "commentary changed\n" unless $A eq slurp("$d/source-snapshot.md");
die "root changed\n" unless slurp(enc($rootrel)) eq slurp("$d/root-snapshot.md");
my @raw=split /\r?\n/,$A,-1; pop @raw if @raw && $raw[-1] eq '';
my @c=map { my $x=$_; $x=~s/[\x{200b}\x{feff}]//g; $x } @raw;

# root paragraphs in order
my (@order,%par); for (split /\n/,slurp("$d/root-lines.tsv")) { my ($k,$i,$t)=split /\t/,$_,3; push @order,$k unless $par{$k}; $par{$k}[$i-1]=$t }

my (@u,@bad);
for my $ch (1..6) { my $f="$d/units-ch$ch.tsv"; unless (-e $f) { die "missing $f\n" unless $ENV{PARTIAL}; next } my $n=0;
  for (split /\r?\n/,slurp($f)) { $n++; s/\x{feff}|\x{200b}//g; next unless /\S/; my ($k,$from,$to,$L,$anchor,$conf,$note)=split /\t/,$_,7;
    unless (defined $conf && $L=~/^L?(\d+)$/) { push @bad,"ch$ch row $n: malformed" unless $n==1; next } $L=$1;
    push @u,{ch=>$ch,row=>$n,k=>$k,from=>$from,to=>$to,L=>$L,a=>$anchor,conf=>$conf,note=>$note//''} } }

# coverage: every root line exactly once, in root order
my @want=map { my $k=$_; map { "$k:$_" } 1..@{$par{$k}} } @order;
my @got=map { my $u=$_; map { "$u->{k}:$_" } $u->{from}..$u->{to} } @u;
my $i=0; $i++ while $i<@want && $i<@got && $want[$i] eq $got[$i];
push @bad,"coverage differs at #$i: want ".($want[$i]//'-')." got ".($got[$i]//'-')." (".scalar(@want)." vs ".scalar(@got).")" unless $i==@want && $i==@got;

# positions: anchor on its line, at line start or after a shad, never going backwards
my ($pl,$pc)=(0,0);
for my $u (@u) {
  # root passages the commentary never takes up go after its last line
  if ($u->{note}=~/not in commentary/) { $u->{L}=@c+1; $u->{col}=0; ($pl,$pc)=($u->{L},0); next }
  my $s=$c[$u->{L}-1]; my $a=$u->{a}; $a=~s/^\s+|\s+$//g; my $w="ch$u->{ch} row $u->{row} $u->{k}";
  my @hits; my $p=-1; while (($p=index($s,$a,$p+1))>=0) { my $pre=substr($s,0,$p); push @hits,$p if $pre=~/^\s*$/ || $pre=~/(?:།|༎|༑|༔|[གཀཤ][\x{f71}-\x{f84}]*[ \x{a0}])[\s\x{a0}]*$/ }
  unless (@hits) { push @bad,"$w: anchor ".(index($s,$a)<0?'not on':'not after a shad on')." L$u->{L}: $a"; next }
  my $col=$hits[0]; $col=0 if substr($s,0,$col)=~/^\s*$/;
  my ($h)=grep { $u->{L}>$pl || $_>=$pc } @hits; $col=$h if defined $h && $u->{L}==$pl;
  if ($u->{L}<$pl || ($u->{L}==$pl && $col<$pc)) { push @bad,"$w: goes backwards L$u->{L}:$col after L$pl:$pc"; next }
  $u->{col}=$col; ($pl,$pc)=($u->{L},$col) }
if (@bad) { print "$_\n" for @bad; die scalar(@bad)." problems\n" }
# lines of one root paragraph that start at the same place are one unit
my %rank=(H=>0,M=>1,L=>2); my @m;
for my $u (@u) { my $p=$m[-1];
  if ($p && $p->{k} eq $u->{k} && $p->{L}==$u->{L} && $p->{col}==$u->{col}) { $p->{to}=$u->{to}; $p->{conf}=$u->{conf} if $rank{$u->{conf}}>$rank{$p->{conf}}; $p->{note}=join('; ',grep { /\S/ } $p->{note},$u->{note}) } else { push @m,{%$u} } }
print "merged ",@u-@m,"\n"; @u=@m;

# embeds
my $dir="0-INBOX/$name"; die "folder missing\n" unless -d enc($dir);
my $copy="$dir/རྩ་བ། ཇི་ནེནྡྲའི་འགྲེལ་དུམ་བུར་ཕྱེས་པ།.md"; my $out="$dir/$name-transcluded.md"; my $notes="$dir/$name-transclusion-notes.md";
my (%sfx,@copy,%copytext,%ins,%split);
for my $u (@u) { my $k=$u->{k}; my @P=@{$par{$k}}; my $e;
  my $hasid=$k!~/\+$/;
  if ($hasid && $u->{from}==1 && $u->{to}==@P) { $e="![[$rootrel#^$k]]" }
  else { (my $base=$k)=~s/\++$//; die "suffix $base\n" if ($sfx{$base}//0)>=26; my $id=$base.chr(ord('a')+($sfx{$base}++));
    my @ls=@P[$u->{from}-1..$u->{to}-1]; for (@ls) { s/\s*\^\d+-\d+\s*$//; s/^\s+|\s+$//g }
    push @copy,join("\n",@ls)." ^$id"; $copytext{$id}=join('',@ls); $e="![[$copy#^$id]]"; $split{$k}=1 if $hasid }
  push @{$ins{$u->{L}}{$u->{col}}},$e }

# assemble
my $nl=$A=~/\r\n/?"\r\n":"\n";
sub rawcol { my ($s,$col)=@_; my $i=0; my $n=0; while ($i<length $s && $n<$col) { $n++ if substr($s,$i,1)!~/[\x{200b}\x{feff}]/; $i++ } $i }
sub rs { my $s=shift; $s=~s/[\s\x{a0}]+$//; $s }
my @res;
for my $n (1..@raw) { my $l=$raw[$n-1];
  unless ($ins{$n}) { push @res,$l; next }
  my @cols=sort { $a<=>$b } keys %{$ins{$n}}; my @rc=map { rawcol($l,$_) } @cols; my @cs=(@rc,length $l);
  push @res,rs(substr($l,0,$rc[0])) if $rc[0]>0;
  for my $k (0..$#cols) { push @res,'' if @res && $res[-1]=~/\S/; push @res,@{$ins{$n}{$cols[$k]}},'',rs(substr($l,$rc[$k],$cs[$k+1]-$rc[$k])) } }
if ($ins{@raw+1}) { push @res,'' if @res && $res[-1]=~/\S/; push @res,@{$ins{@raw+1}{0}} }
my $t=join($nl,@res).$nl;

# verify
sub st { my $s=shift; $s=~s/[\s\x{a0}\x{200b}\x{feff}]+//g; $s }
sub bare { my $s=shift; $s=~s/!\[\[[^\]]*\]\]//g; st($s) }
die "commentary text changed\n" unless bare($t) eq bare($A);
my %src; for my $k (@order) { my @l=@{$par{$k}}; s/\s*\^\d+-\d+\s*$// for @l; $src{$k}=join('',@l) }
my $got=''; my ($emb,$fromsrc)=(0,0); my %used;
while ($t=~/!\[\[([^\]#]*)#\^([\w-]+)\]\]/g) { $emb++; my ($f,$b)=($1,$2); die "embed twice $b\n" if $used{"$f#$b"}++;
  my $x=$f eq $rootrel ? $src{$b} : $f eq $copy ? $copytext{$b} : undef; $fromsrc++ if $f eq $rootrel; die "unresolved $b\n" unless defined $x; $got.=$x }
die "root text not covered exactly once in order\n" unless st($got) eq st(join('',map { $src{$_} } @order));
my %at; $at{"$_->{L}:$_->{col}"}++ for @u; my %conf; $conf{$_->{conf}}++ for @u;
printf "embeds %d (source %d, copy %d), insertion points %d, root paragraphs split %d, confidence %s\n",$emb,$fromsrc,scalar(@copy),scalar(keys %at),scalar(keys %split),join(' ',map { "$_=$conf{$_}" } sort keys %conf);
exit unless $WRITE;

sub spew { my ($f,$x)=@_; die "exists: $f\n" if -e enc($f); open my $h,'>:raw',enc($f) or die "write: $!"; print $h enc($x); close $h }
spew($copy,"---\nderived_from: $rootrel\nnote: only the root passages that the commentary explains in separate places (or that have no block ID in the source), split accordingly; all others are transcluded from the source file itself\nstatus: draft\n---\n\n".join("\n\n",@copy)."\n");
spew($out,$t);
my %first; $first{$_}=$par{$_} for @order;
sub row { my $u=shift; my $t=$par{$u->{k}}[$u->{from}-1]; $t=~s/\s*\^\d+-\d+\s*$//; $t=substr($t,0,50); "| $u->{k} | $u->{from}-$u->{to} | ".($u->{L}>@c?"མཇུག":$u->{L})." | $t |\n" }
my $head="| རྩ་བ། | ཚིག་རྐང་། | འགྲེལ་པའི་ཚིག་ཕྲེང་། | རྩ་བའི་འགོ |\n|---|---|---|---|\n";
my $low=join "", map { row($_) } grep { $_->{conf} eq "L" } @u;
my $mid=join "", map { row($_) } grep { $_->{conf} eq "M" } @u;
spew($notes,"# Transclusion notes — $name\n\n".slurp("$d/notes-body.md")."\n## ཐེ་ཚོམ་ཅན། (ཚིག་དངོས་མ་རྙེད།)\nངེས་པར་བལྟ་དགོས། ཚིག་ཕྲེང་ཞེས་པ་ནི་ 1-SOURCES ཡི་འགྲེལ་པའི་ .md ཨང་ཡིན།\n\n$head$low\n## ནང་དོན་ལྟར་བརྟགས་པ།\nའགྲེལ་པས་ཚིག་དེ་དྲངས་མེད་པའམ། བཤད་འགོ་གང་ཡིན་བརྟག་དགོས་པ།\n\n$head$mid");
print "written\n";
