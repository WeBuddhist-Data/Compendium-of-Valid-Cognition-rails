use strict; use warnings; use utf8; binmode STDOUT,':utf8';
my $d='0-INBOX/temp/TOC-tsad-gyaltsab'; my $c=shift or die "chunk\n";
sub norm { my $s=shift; $s=~s/[\x{200b}\r]//g; $s=~s/\x{a0}/ /g; $s }
open my $s,'<:utf8',"$d/source-snapshot.md" or die; my @src=map { chomp; norm($_) } <$s>;
(my $all=join('',@src))=~s/\s+//g;
my @u=('','གཅིག་','གཉིས་','གསུམ་','བཞི་','ལྔ་','དྲུག་','བདུན་','བརྒྱད་','དགུ་');
my @ord=('དང་པོ','གཉིས་པ','གསུམ་པ','བཞི་པ','ལྔ་པ','དྲུག་པ','བདུན་པ','བརྒྱད་པ','དགུ་པ','བཅུ་པ');
for my $tens (['བཅུ་',11,14],['བཅོ་ལྔ་པ',15,15],['བཅུ་',16,17],['བཅོ་བརྒྱད་པ',18,18],['བཅུ་',19,19]) { my ($p,$a,$b)=@$tens; if ($p=~/པ$/) { push @ord,$p; next } push @ord,"$p$u[$_-10]པ" for $a..$b }
push @ord,'ཉི་ཤུ་པ'; push @ord,"ཉི་ཤུ་རྩ་$u[$_]པ" for 1..9;
my $ORD=join '|',map quotemeta, sort { length($b)<=>length($a) } @ord;
open my $h,'<:utf8',"$d/parts/$c.tsv" or die "parts/$c.tsv: $!";
my ($err,$warn,$n,$pl,$pc,%seen,%last)=(0,0,0,0,0);
while (<$h>) { chomp; $_=norm($_); next unless /\S/; $n++;
  my @f=split /\t/,$_,-1; if (@f!=5) { print "ERR row $.: fields ".scalar(@f)."\n"; $err++; next }
  my ($id,$t,$N,$cue,$ty)=@f;
  if ($id!~/^\d+(\.\d+)*$/ || $N!~/^\d+$/ || $N<1 || $N>@src || $ty!~/^[AU]$/) { print "ERR row $.: bad id/line/type\n"; $err++; next }
  my @p=split /\./,$id; my $me=pop @p; my $par=join '.',@p;
  if (!exists $last{$par}) { if ($par ne '' && !$seen{$par}) { if (%seen) { print "ERR $id: parent missing\n"; $err++ } } $last{$par}=$me-1 if !$seen{$par} }
  if (%seen && $me!=($last{$par}//0)+1) { print "ERR $id: sibling number (expected ".(($last{$par}//0)+1).")\n"; $err++ } $last{$par}=$me; $seen{$id}++;
  if ($seen{$id}>1) { print "ERR $id: duplicate\n"; $err++ }
  my $col=index($src[$N-1],$cue);
  if ($col<0) { print "ERR $id: cue not on line $N: $cue\n"; $err++ }
  else { if ($N<$pl || ($N==$pl && $col<$pc)) { print "ERR $id: order goes back (line $N col $col)\n"; $err++ } ($pl,$pc)=($N,$col) }
  if ($ty eq 'A') { (my $core=$t)=~s/^(?:$ORD)་//; $core=~s/[།་\s]+$//; $core=~s/\s+//g;
    if (index($all,$core)<0) { print "WARN $id: title not verbatim: $t\n"; $warn++ }
    unless ($t=~/།$/ || $t=~/[གཀཤ][\x{f71}-\x{f84}]*$/) { print "ERR $id: title ends wrongly: $t\n"; $err++ } }
}
print "nodes $n errors $err warnings $warn\n";
