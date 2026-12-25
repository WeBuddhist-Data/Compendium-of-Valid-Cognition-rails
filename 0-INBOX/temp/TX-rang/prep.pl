use strict; use warnings; use utf8; binmode STDOUT,':utf8';
my $d='0-INBOX/temp/TX-rang';
sub rd { open my $h,'<:raw',$_[0] or die "$_[0]"; local $/; my $x=<$h>; utf8::decode($x); $x=~s/[\x{200b}\x{feff}\r]//g; split /\n/,$x }
sub spew { open my $h,'>:raw',$_[0] or die; my $x=$_[1]; utf8::encode($x); print $h $x }
my @r=rd("$d/root-snapshot.md");
# root paragraphs: key is the block id, or "<previous id>+" for a paragraph without one
my (@par,@cur); my $fm=0; my $prev='0-0'; my %plus;
my $flush=sub { return unless @cur; my $id; $id=$1 if $cur[-1]=~/\^(\d+-\d+)\s*$/; s/\s*\^\d+-\d+\s*$// for @cur;
  my $key=$id // $prev.('+' x ++$plus{$prev}); $prev=$id if defined $id; push @par,{key=>$key,lines=>[@cur]}; @cur=() };
for (@r) { if ($fm<2) { $fm++ if /^---\s*$/; next } if (/^#/ || !/\S/) { $flush->(); next } push @cur,$_ }
$flush->();
my $rl=''; for my $p (@par) { my $j=0; for (@{$p->{lines}}) { $j++; $rl.="$p->{key}\t$j\t$_\n" } }
spew("$d/root-lines.tsv",$rl);
print "root paragraphs ",scalar(@par),"\n";
