use strict; use warnings; use utf8; binmode STDOUT,':utf8';
my $d='0-INBOX/temp/TOC-gyan';
sub norm { my $s=shift; $s=~s/[\x{200b}\r]//g; $s=~s/\x{a0}/ /g; $s }
open my $s,'<:utf8',"$d/source-snapshot.md" or die; my @src=map { chomp; norm($_) } <$s>; (my $all=join('',@src))=~s/\s+//g;
my %mount=(c2=>{9=>'2.2.1.2'},c3=>{9=>'2.2.2'},c4=>{9=>'2.2.2.1.1.2',10=>'2.2.2.1.2'},c5=>{9=>'2.2.2.1.3',10=>'2.3',14=>'3',11=>'A1',12=>'A2',13=>'A3'});
my (@n,%id);
for my $p (qw(c1 c2 c3 c4 c5)) { open my $h,'<:utf8',"$d/parts/$p.tsv" or die;
  while (<$h>) { chomp; $_=norm($_); next unless /\S/; my ($id,$t,$N,$cue,$ty)=split /\t/;
    if ($mount{$p}) { my ($root,$rest)=split /\./,$id,2; die "no mount $p $id" unless $mount{$p}{$root}; $id=$mount{$p}{$root}.(defined $rest?".$rest":'') }
    die "dup $id $p" if $id{$id}; $id{$id}=[$id,$t,$N,$cue,$ty,$p]; push @n,$id{$id} } }
my %APP;
# titles: drop page marks and stray shads that are in the source
for (@n) { my $t=$_->[1]; my $o=$t; $t=~s/༄༅།/་/g; $t=~s/[༴༈] //g; $t=~s/་་/་/g; $t=~s/་།(?=\S)/་/g; $t=~s/དུ།ཁྱབ/དུ་ཁྱབ/; $t=~s/འབྲེལ་པ་པ་ལ/འབྲེལ་པ་ལ/; $t=~s/རྟག དངོས/རྟག་དངོས/; if ($t ne $o) { $_->[1]=$t; print "clean $_->[0] [$_->[2]] $o => $t\n" } }
$id{'3'}[1]='གསུམ་པ་མཇུག་གི་དོན།';
# two unnumbered frames in the praise verse
{ my $b='2.1.1.1.3'; my @old=map { $id{"$b.$_"} or die } 1..4; delete $id{"$b.$_"} for 1..4;
  @old[0..1]; my $f1=["$b.1",'རྒྱུ་བསམ་སྦྱོར་ཕུན་སུམ་ཚོགས་པ།',104,'རང་རྒྱུ་བསམ་སྦྱོར','A','c1']; my $f2=["$b.2",'འབྲས་བུ་ཕུན་སུམ་ཚོགས་པ།',106,'འབྲས་བུ་ཕུན་སུམ་ཚོགས་པ','A','c1'];
  $old[$_][0]="$b.".($_<2?1:2).".".($_%2+1) for 0..3; $id{$_->[0]}=$_ for $f1,$f2,@old; push @n,$f1,$f2; }
sub key { join '.', map { /^A(\d+)$/ ? sprintf('Z%04d',$1) : sprintf('%04d',$_) } split /\./,$_[0] }
@n=sort { key($a->[0]) cmp key($b->[0]) } @n;
my @ord=('དང་པོ','གཉིས་པ','གསུམ་པ','བཞི་པ','ལྔ་པ','དྲུག་པ','བདུན་པ','བརྒྱད་པ','དགུ་པ','བཅུ་པ','བཅུ་གཅིག་པ','བཅུ་གཉིས་པ','བཅུ་གསུམ་པ','བཅུ་བཞི་པ','བཅོ་ལྔ་པ'); my $ORD=join '|',map quotemeta, sort { length($b)<=>length($a) } @ord;
my (%last,%kids,$err,$depth,@ordm,@nv,@back); $err=0; $depth=0; my $prev=0;
for (@n) { my ($id,$t,$N,$cue,$ty)=@$_; my @p=split /\./,$id; my $me=pop @p; my $par=join '.',@p; $depth=@p+1 if @p+1>$depth;
  if ($par ne '' && !$id{$par}) { print "NOPARENT $id\n"; $err++ }
  ($me=~s/^A//); if ($me!=($last{$par}//0)+1 && !($par eq '' && $id=~/^A/)) { print "SIBLING $id\n"; $err++ } $last{$par}=$me; $kids{$par}++;
  if (length $cue && index($src[$N-1],$cue)<0) { print "CUE $id\n"; $err++ }
  if ($ty eq 'A') { (my $c=$t)=~s/^(?:$ORD)་//; $c=~s/[།་\s]+$//; $c=~s/\s+//g; push @nv,"$id $t" if index($all,$c)<0 }
  if ($t=~/^($ORD)་/) { my $o=$1; push @ordm,"$id [$N] $t" if $o ne $ord[$me-1] }
  push @back,"$id $prev->$N" if $N<$prev; $prev=$N }
print "nodes ",scalar(@n)," depth $depth structural errors $err not-verbatim ",scalar(@nv),"\n"; print "  NV $_\n" for @nv;
print "ordinal does not match position: ",scalar(@ordm),"\n"; print "  $_\n" for @ordm;
print "text-order steps back: ",scalar(@back),"\n"; print "  $_\n" for @back;
my %t=map {($_->[0],$_->[1])} @n; my @one=grep { $_ ne '' && $kids{$_}==1 } sort keys %kids; print "single child: ",scalar(@one),"\n"; print "  $_ $t{$_}\n" for @one;
open my $o,'>:utf8',"$d/assembled.tsv" or die; print $o join("\t",@$_[0..4]),"\n" for @n;
