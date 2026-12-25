require './0-INBOX/temp/TX-mchan/common.pl';
use strict; use warnings; use utf8; our $W;

# root paragraphs
my @par; { my @l=lines("$W/root-snapshot.md"); my $fm=0; my @cur;
  my $flush=sub { return unless @cur; my $id; $id=$1 if $cur[-1]=~/\^(\d+-\d+)\s*$/; s/\s*\^\d+-\d+\s*$// for @cur; push @par,{id=>$id,lines=>[@cur]}; @cur=() };
  for (@l) { if ($fm<2) { $fm++ if /^---\s*$/; next } my $x=$_; $x=~s/\x{200b}//g; if ($x=~/^#/ || $x!~/\S/) { $flush->(); next } push @cur,$x }
  $flush->(); }
die "paragraphs ".scalar(@par)."\n" unless @par==314;

# commentary syllables with positions (columns counted without zero-width spaces)
my @c=map { my $x=$_; $x=~s/\x{200b}//g; $x } lines("$W/source-snapshot.md");
my (@cs,@cl,@cc);
for my $L (1..@c) { next if $L<10; while ($c[$L-1]=~/[^་།༑༔༈༄༅༌༎༠-༩\s\x{a0}]+/g) { push @cs,$&; push @cl,$L; push @cc,$-[0] } }
sub stem { my $s=shift; $s=~s/(?<=.)(འི|འོ|འང|འམ)$//; $s }
my %freq; $freq{stem($_)}++ for @cs; my $M=@cs;
my %w; sub weight { my $s=stem(shift); $w{$s}//=do { my $v=log($M/($freq{$s}||1))/log($M/3); $v<0.12?0.12:$v>1?1:$v } }

# ranges: root paragraphs -> commentary lines
my %range=(1=>[20,89],2=>[90,167],3=>[168,267],4=>[268,299],5=>[300,391],6=>[392,441]);
my %chap; for my $p (0..$#par) { my $id=$par[$p]{id}; next unless $id; next if $id=~/^0-/; my ($ch)=$id=~/^(\d+)-/; push @{$chap{$ch}},$p }
# the chapter-6 colophon has no block ID
for my $p (0..$#par) { push @{$chap{6}},$p if !$par[$p]{id} && $par[$p]{lines}[0]=~/ལྟག་ཆོད་བརྟག་པའི་ལེའུ/ }

open my $out,'>:utf8',"$W/align.tsv" or die;
for my $ch (1..6) {
  my ($from,$to)=@{$range{$ch}};
  my @J=grep { $cl[$_]>=$from && $cl[$_]<=$to } 0..$#cs; my $m=@J;
  my (@r,@rp,@rl,@first,@last);
  for my $p (@{$chap{$ch}}) { my $ln=0; for my $t (@{$par[$p]{lines}}) { my @s=grep { !/^[༠-༩]+$/ } syl($t); for my $k (0..$#s) { push @r,$s[$k]; push @rp,$p; push @rl,$ln; push @first,$k==0?1:0; push @last,$k==$#s?1:0 } $ln++ } }
  my $n=@r;
  my @cst=map { stem($cs[$_]) } @J; my @cw=map { $cs[$_] } @J;
  my @bt; # per root syllable: traceback string
  my @Bp=(0)x($m+1); my @Mp=(-1e9)x($m+1);
  for my $i (0..$n-1) {
    my $ri=$r[$i]; my $rs=stem($ri); my $wt=weight($ri); my $gp=$last[$i]?0:0.012; my $bonus=$first[$i]?0.15:0.7;
    my @B=(-0.05*($i+1)); my @Mc=(-1e9); my $tb="\0" x ($m+1); my $B0=$B[0];
    for my $j (1..$m) {
      my $sc = $cw[$j-1] eq $ri ? $wt : $cst[$j-1] eq $rs ? 0.7*$wt : undef;
      my $mv=-1e9; my $code=0;
      if (defined $sc) { $mv=$Bp[$j-1]; my $x=$Mp[$j-1]+$bonus; if ($x>$mv) { $mv=$x; $code|=4 } $mv+=$sc }
      my $b=$Bp[$j]-0.05; my $d=2; # up: skip root syllable
      my $left=$B[$j-1]-$gp; if ($left>=$b) { $b=$left; $d=1 }
      if ($mv>=$b) { $b=$mv; $d=3 }
      push @B,$b; push @Mc,$mv; vec($tb,$j,8)=$code|$d;
    }
    push @bt,$tb; @Bp=@B; @Mp=@Mc;
  }
  # traceback: end anywhere in the last row
  my $j=0; for (1..$m) { $j=$_ if $Bp[$_]>$Bp[$j] }
  my @pos=(undef)x$n; my $i=$n-1; my $state='B';
  while ($i>=0 && $j>0) { my $v=vec($bt[$i],$j,8);
    if ($state eq 'B') { my $d=$v&3; if ($d==1) { $j-- } elsif ($d==2) { $i-- } else { $state='M' } }
    else { $pos[$i]=$J[$j-1]; my $fromM=$v&4; $i--; $j--; $state=$fromM?'M':'B' } }
  for my $k (0..$n-1) { my $g=$pos[$k]; print $out join("\t",$ch,$rp[$k],$rl[$k],$r[$k],defined $g?($cl[$g],$cc[$g],$g):('','','')),"\n" }
  my $hit=grep { defined } @pos; print "chapter $ch: root syllables $n, matched $hit, commentary syllables $m\n";
}
