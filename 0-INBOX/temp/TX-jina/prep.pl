use strict; use warnings; use utf8; binmode STDOUT,':utf8';
my $d='0-INBOX/temp/TX-jina';
sub rd { open my $h,'<:raw',$_[0] or die "$_[0]"; local $/; my $x=<$h>; utf8::decode($x); $x=~s/[\x{200b}\x{feff}\r]//g; split /\n/,$x }
sub spew { open my $h,'>:raw',$_[0] or die; my $x=$_[1]; utf8::encode($x); print $h $x }
my @c=rd("$d/source-snapshot.md"); my @r=rd("$d/root-snapshot.md");
# root paragraphs: key is the block id, or "<previous id>+" for a paragraph without one
my (@par,@cur); my $fm=0; my $prev='0-0'; my %plus;
my $flush=sub { return unless @cur; my $id; $id=$1 if $cur[-1]=~/\^(\d+-\d+)\s*$/; s/\s*\^\d+-\d+\s*$// for @cur;
  my $key=$id // $prev.('+' x ++$plus{$prev}); $prev=$id if defined $id; push @par,{key=>$key,lines=>[@cur]}; @cur=() };
for (@r) { if ($fm<2) { $fm++ if /^---\s*$/; next } if (/^#/ || !/\S/) { $flush->(); next } push @cur,$_ }
$flush->();
my $rl=''; for my $p (@par) { my $j=0; for (@{$p->{lines}}) { $j++; $rl.="$p->{key}\t$j\t$_\n" } }
spew("$d/root-lines.tsv",$rl);
my %rng=(ch1=>[10,933,qr/^(?:0-|1-)/],ch2=>[935,1511,qr/^2-/],ch3=>[1513,2457,qr/^3-/],ch4=>[2459,2652,qr/^4-/],ch5=>[2654,3312,qr/^5-/],ch6=>[3314,3527,qr/^6-/]);
for my $k (sort keys %rng) { my ($a,$b,$re)=@{$rng{$k}};
  my $com=''; for my $i ($a..$b) { $com.="L$i\t$c[$i-1]\n" if $c[$i-1]=~/\S/ }
  my $root=join '', grep { /$re/ } map { "$_\n" } split /\n/,$rl;
  spew("$d/com-$k.txt",$com); spew("$d/root-$k.txt",$root); my @n=$root=~/\n/g; print "$k: com ",length $com," chars, ",scalar(()=$com=~/\n/g)," paragraphs, root lines ",scalar(@n),"\n" }
print "root paragraphs ",scalar(@par),", without id: ",join(' ',map { $_->{key} } grep { $_->{key}=~/\+/ } @par),"\n";
