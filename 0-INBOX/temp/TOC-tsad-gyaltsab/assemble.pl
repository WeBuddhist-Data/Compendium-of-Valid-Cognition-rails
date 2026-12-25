use strict; use warnings; use utf8; binmode STDOUT,':utf8';
my $d='0-INBOX/temp/TOC-tsad-gyaltsab';
sub norm { my $s=shift; $s=~s/[\x{200b}\r]//g; $s=~s/\x{a0}/ /g; $s }
open my $s,'<:utf8',"$d/source-snapshot.md" or die; my @src=map { chomp; norm($_) } <$s>; (my $all=join('',@src))=~s/\s+//g;
my %mount=(c2=>{9=>'3.2.1.2'},c3=>{9=>'3.2.2'},c4=>{9=>'3.2.2.1.1.2'},c5=>{9=>'3.2.2.1.2'},c6=>{9=>'3.2.2.1.3',8=>'3.3',10=>'4'});
my (@n,%id);
for my $p (qw(c1 c2 c3 c4 c5 c6)) { open my $h,'<:utf8',"$d/parts/$p.tsv" or die;
  while (<$h>) { chomp; $_=norm($_); next unless /\S/; my ($id,$t,$N,$cue,$ty)=split /\t/;
    if ($mount{$p}) { my ($root,$rest)=split /\./,$id,2; die "no mount $p $id" unless $mount{$p}{$root}; $id=$mount{$p}{$root}.(defined $rest?".$rest":'') }
    die "dup $id $p" if $id{$id}; $id{$id}=[$id,$t,$N,$cue,$ty,$p]; push @n,$id{$id} } }
my $fix=sub { my ($id,$re,$new)=@_; die "no node $id" unless $id{$id}; my $o=$id{$id}[1]; $id{$id}[1]=~s/$re/$new/ or die "no change $id $o"; print "fix $id (line $id{$id}[2]): $o => $id{$id}[1]\n" };
# c5 chapter opening carries no ordinal; the enumeration at line 971 makes it second
$id{'3.2.2.1.2'}[1]='གཉིས་པ་'.$id{'3.2.2.1.2'}[1];
# source repeats གཉིས་པ་ for a third part
for (grep { $_->[5] eq 'c5' && $_->[1]=~/^གཉིས་པ་/ && $_->[0]=~/\.3$/ } @n) { $fix->($_->[0],qr/^གཉིས་པ་/,'གསུམ་པ་') }
# ordinals the source gives no basis for
for ('3.1.1.1.3.1','3.1.1.1.3.2') { $fix->($_,qr/^(?:དང་པོ|གཉིས་པ)་/,'') }
my @src_ord=grep { $_->[5] eq 'c1' && $_->[1]=~/^གསུམ་པ་/ && index($src[$_->[2]-1],$_->[1]=~s/[།་]+$//r)<0 && $_->[3]=~/^གཉིས་པ/ } @n;
print "c1 ordinal corrected earlier: ",join(', ',map {"$_->[0] (line $_->[2])"} @src_ord),"\n";
sub key { join '.', map { sprintf '%04d',$_ } split /\./,$_[0] }
@n=sort { key($a->[0]) cmp key($b->[0]) } @n;
my @ord=('དང་པོ','གཉིས་པ','གསུམ་པ','བཞི་པ','ལྔ་པ','དྲུག་པ','བདུན་པ','བརྒྱད་པ','དགུ་པ','བཅུ་པ','བཅུ་གཅིག་པ','བཅུ་གཉིས་པ','བཅུ་གསུམ་པ','བཅུ་བཞི་པ','བཅོ་ལྔ་པ'); my $ORD=join '|',map quotemeta, sort { length($b)<=>length($a) } @ord;
my (%last,%kids,$err,$depth,@ordm,@nv,@back); $err=0; $depth=0; my $prev=0;
for (@n) { my ($id,$t,$N,$cue,$ty)=@$_; my @p=split /\./,$id; my $me=pop @p; my $par=join '.',@p; $depth=@p+1 if @p+1>$depth;
  if ($par ne '' && !$id{$par}) { print "NOPARENT $id\n"; $err++ }
  if ($me!=($last{$par}//0)+1) { print "SIBLING $id\n"; $err++ } $last{$par}=$me; $kids{$par}++;
  if (length $cue && index($src[$N-1],$cue)<0) { print "CUE $id\n"; $err++ }
  if ($ty eq 'A') { (my $c=$t)=~s/^(?:$ORD)་//; $c=~s/[།་\s]+$//; $c=~s/\s+//g; push @nv,"$id $t" if index($all,$c)<0 }
  if ($t=~/^($ORD)་/) { my $o=$1; push @ordm,"$id [$N] $t" if $o ne $ord[$me-1] }
  push @back,"$id $prev->$N" if $N<$prev; $prev=$N }
print "nodes ",scalar(@n)," depth $depth structural errors $err not-verbatim ",scalar(@nv),"\n"; print "  NV $_\n" for @nv;
print "ordinal does not match position: ",scalar(@ordm),"\n"; print "  $_\n" for @ordm;
print "text-order steps back: ",scalar(@back),"\n"; print "  $_\n" for @back;
my %t=map {($_->[0],$_->[1])} @n; my @one=grep { $_ ne '' && $kids{$_}==1 } sort keys %kids; print "single child: ",scalar(@one),"\n"; print "  $_ $t{$_}\n" for @one;
open my $o,'>:utf8',"$d/assembled.tsv" or die; print $o join("\t",@$_[0..4]),"\n" for @n;
