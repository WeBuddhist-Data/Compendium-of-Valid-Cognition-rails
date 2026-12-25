use strict; use warnings; use utf8; binmode STDOUT,':utf8';
my $d='0-INBOX/temp/TOC-rang'; my $WRITE=grep { $_ eq '--write' } @ARGV;
my $name='ཚད་མ་ཀུན་བཏུས་རང་འགྲེལ། ཕྱོགས་གླང་།';
sub enc { my $p=shift; utf8::encode($p); $p }
sub rd { open my $h,'<:raw',$_[0] or die "$_[0]"; local $/; my $x=<$h>; utf8::decode($x); $x=~s/[\x{200b}\x{feff}\r]//g; $x=~s/\x{a0}/ /g; split /\n/,$x }
my @src=rd("$d/source-snapshot.md"); (my $all=join('',@src))=~s/\s+//g;
my (@rows,@drop);
for my $c (1..3) { for (rd("$d/parts/c$c.tsv")) { next unless /\S/; my ($lv,$cl,$N,$cue,$t,$ev)=split /\t/; die "bad $_" unless $lv=~/^\d$/; push @rows,{lv=>$lv,N=>$N,t=>$t,cue=>$cue,cl=>$cl} } }
# rows left out: the reader marked them doubtful, or they only repeat the chapter
my @why=([19,'ཚད་མ་ཀུན་ལས་བཏུས་པ་བརྩམ'],[153,''],[192,''],[271,''],[480,'འགྲེལ་པ་བྱེད་པ'],[502,'གཞན་དོན་རྗེས'],[512,''],[553,''],[564,''],[579,''],[970,''],[1342,''],[1344,''],[1395,'']);
my %top=(12=>1,1402=>8);
my @keep;
for my $r (@rows) { my $x=grep { $r->{N}==$_->[0] && index($r->{t},$_->[1])==0 } @why; if ($x) { push @drop,$r; next }
  $r->{lv}-- if $r->{N}>970 && $r->{N}<1280;
  $r->{t}='གཞན་གྱིས་བྱས་པའི་མངོན་སུམ་བརྟག་པ།' if $r->{N}==57;
  $r->{t}='སྤྱི་དང་ཁྱད་པར་དུ་བྱེད་པ་དང་། ཁྱད་པར་དུ་བྱ་བའི་རྣམ་གྲངས་ཀྱི་སྒྲ།' if $r->{N}==1108;
  push @keep,$r }
my @ch=([2,19,224,'མངོན་སུམ་གྱི་ལེའུ།'],[3,225,501,'རང་གི་དོན་གྱི་རྗེས་སུ་དཔག་པ།'],[4,502,833,'གཞན་གྱི་དོན་གྱི་རྗེས་སུ་དཔག་པའི་ལེའུ།'],[5,834,969,'དཔེ་དང་དཔེ་ལྟར་སྣང་བ་བརྟགས་པའི་ལེའུ།'],[6,970,1281,'གཞན་སེལ་བ་བརྟག་པའི་ལེའུ།'],[7,1282,1401,'ལྟག་གཅོད་བརྟག་པའི་ལེའུ།']);
my @n=({id=>'1',t=>'བཅོམ་ལྡན་འདས་ལ་བསྟོད་པ་བརྗོད་པ།',N=>12});
for my $c (@ch) { my ($no,$a,$b,$t)=@$c; push @n,{id=>"$no",t=>$t,N=>$a}; my @cnt=(0); my $prev=0;
  for my $r (grep { $_->{N}>=$a && $_->{N}<=$b && !$top{$_->{N}} } @keep) { my $lv=$r->{lv}; die "level jump L$r->{N} $r->{t} ($prev->$lv)\n" if $lv>$prev+1 || $lv<1; $cnt[$lv]++; $#cnt=$lv; $prev=$lv; $r->{id}=join('.',$no,@cnt[1..$lv]); push @n,$r } }
push @n,{id=>'8',t=>'མུ་སྟེགས་ཅན་འདི་ལ་སྙིང་པོ་མེད་པར་བསྟན།',N=>1402};
my ($nv,$bad)=(0,0); for (@n) { (my $c=$_->{t})=~s/[།་\s]+$//; $c=~s/\s+//g; if (index($all,$c)<0) { print "NOT VERBATIM $_->{id} $_->{t}\n"; $nv++ } $bad++ unless $_->{t}=~/།$/ || $_->{t}=~/[གཀཤ][\x{f71}-\x{f84}]*$/ }
my %k; for (@n) { (my $p=$_->{id})=~s/\.?\d+$//; $k{$p}++ }
print "nodes ",scalar(@n),", dropped ",scalar(@drop),", not verbatim $nv, bad endings $bad\n";
print "single child: ",join(' ',grep { $_ ne '' && $k{$_}==1 } sort keys %k),"\n";
sub line { my $x=shift; my @p=split /\./,$x->{id}; ('   ' x (@p-1))."* ".(@p==1?"$x->{id}.":$x->{id})." $x->{t}\n" }
my $tree=join '', map { line($_) } @n; print $tree unless $WRITE;
exit unless $WRITE;
my $dir="0-INBOX/$name"; mkdir enc($dir);
sub spew { my ($f,$x)=@_; die "exists $f\n" if -e enc($f); open my $h,'>:raw',enc($f) or die "$!"; print $h enc($x) }
spew("$dir/$name TOC Tree.md","---\nsource_file: 1-SOURCES/Commentaries/$name.md\nstage: toc-tree\ndate: 2026-12-25\nstatus: draft\n---\n\n## དཀར་ཆག\n\n$tree");
my $tb=join '', map { "| $_->{id} | $_->{N} | ".(!$_->{cl}?'ལེའུ་/སྟེང་རིམ།':$_->{cl} eq 'A'?'གསལ་བར་མཚམས་སྦྱར།':'འགོར་མིང་སྨོས་ཙམ།')." |\n" } @n;
my $dr=join '', map { "- ཚིག་ཕྲེང་ $_->{N}: $_->{t}\n" } grep { $_->{N}!=970 } @drop;
spew("$dir/$name TOC notes.md",<<"END");
# ས་བཅད་བཟོ་སྐབས་ཀྱི་ཟིན་བྲིས།

འགྲེལ་པ་འདིར་ཨང་གྲངས་དང་བཅས་པའི་ས་བཅད་ཕལ་ཆེར་མི་འདུག དེས་ན་དཀར་ཆག་འདི་གཞུང་རང་གིས་བརྗོད་བྱའི་མཚམས་སྦྱར་བའམ་མིང་སྨོས་པའི་གནས་གཞིར་བཟུང་ནས་བཟོས། མཚན་རྣམས་གཞུང་གི་ཚིག་རང་ཡིན། རིམ་པའི་དབྱེ་བ་ (གང་གི་ནང་དུ་གང་འདུས།) ཁ་ཤས་ནི་ནང་དོན་ལྟར་བརྟགས་པ་ཡིན་པས་བརྟག་དགོས།
agent གསུམ་གྱིས་འགྲེལ་པ་ཆ་ཚང་བཀླགས། ངས་རེ་རེ་བཞིན་བསྐྱར་དུ་བཀླགས་མེད། status draft.

## བསྐྱར་ཞིབ་དགོས་པའི་གནས།
- ལེའུ་གཉིས་པར་གཞུང་གི་ལེའུ་མཇུག་གི་མིང་ལ་ “ལེའུ” ཞེས་པ་མཚན་དང་མ་འབྲེལ་བས་མཚན་དུ་མ་བཅུག
- ལེའུ་གཉིས་པའི་ནང་གཞན་སྡེའི་ལུགས་རྣམས་སྡེ་ཚན་གཅིག་ཏུ་སྡུད་པའི་ཚིག་མི་འདུག་པས་རང་ལུགས་དང་རིམ་པ་མཉམ་དུ་བཞག ལེའུ་དང་པོར་ནི་འདུག (ཚིག་ཕྲེང་ ༥༧།)
- ལེའུ་ལྔ་པ་དང་བཞི་པར་མཚམས་སྦྱོར་གསལ་པོ་ཉུང་བས་རིམ་པ་ཐེ་ཚོམ་ཅན་ཡིན།
- ཚིག་ཕྲེང་ ༣༧༥ ཏུ་ “ཕྱིར་མཐོང་བ” འདུག་ཀྱང་ཚིག་ཕྲེང་ ༣༦༧ ལྟར་ “སྤྱིར་མཐོང་བ་ཅན” བྲིས།
- ཚིག་ཕྲེང་ ༡༣༡༣ གི་མཚན་ “བརྟགས་པ་དང་མཚུངས་པ” ནི་ “རྟག་པ” ཡིན་སྲིད་ཀྱང་གཞུང་ལྟར་བཞག

## དཀར་ཆག་ཏུ་མ་བཅུག་པ། (དགོས་ན་བཅུག་ཆོག)
$dr
## མཚན་རེ་རེའི་གནས།
| ས་བཅད། | ཚིག་ཕྲེང་། | རིགས། |
|---|---|---|
$tb
END
print "written\n";
