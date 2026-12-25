# independent check: every "X la N ste" announcement in the source against the node opening just before it
use strict; use warnings; use utf8; binmode STDOUT,':utf8';
my $d='0-INBOX/temp/TOC-gyan';
sub norm { my $s=shift; $s=~s/[\x{200b}\r]//g; $s=~s/\x{a0}/ /g; $s }
open my $s,'<:utf8',"$d/source-snapshot.md" or die; my @src=map { chomp; norm($_) } <$s>;
my @n; my %k;
open my $h,'<:utf8',"$d/assembled.tsv" or die; while (<$h>) { chomp; my @f=split /\t/; push @n,{id=>$f[0],t=>$f[1],L=>$f[2],c=>index($src[$f[2]-1],$f[3])}; (my $p=$f[0])=~s/\.?[^.]+$//; $k{$p}++ }
my @s=sort { $a->{L}<=>$b->{L} || $a->{c}<=>$b->{c} || length($a->{id})<=>length($b->{id}) } @n;
my %v=('གཉིས'=>2,'གསུམ'=>3,'བཞི'=>4,'ལྔ'=>5,'དྲུག'=>6,'བདུན'=>7,'བརྒྱད'=>8,'དགུ'=>9,'བཅུ'=>10);
my ($tot,$ok)=(0,0); my @bad;
for my $i (8..$#src) { my $x=$src[$i];
  while ($x=~/(?:ལ་|ལའང་|ལ་ཡང་|དབྱེ་ན་)(གཉིས|གསུམ|བཞི|ལྔ|དྲུག|བདུན|བརྒྱད|དགུ|བཅུ)(?:་སྟེ|་ཏེ|་ཡོད་དེ|་ལས)?་?།/g) { my ($N,$at)=($v{$1},$-[0]); $tot++;
    my @cand=grep { $_->{L}<$i+1 || ($_->{L}==$i+1 && $_->{c}<=$at) } @s; my $last=$cand[-1];
    # accept the node itself or a recent node with that many children
    my $hit=0; for my $m (reverse @cand[($#cand>7?$#cand-7:0)..$#cand]) { if (($k{$m->{id}}//0)==$N) { $hit=1; last } }
    if ($hit) { $ok++ } else { push @bad,($i+1)." N=$N near $last->{id} (kids ".($k{$last->{id}}//0).") | ".substr($x,$at>90?$at-90:0,($at>90?90:$at)+30) } } }
print "announcements $tot, matched $ok, to review ",scalar(@bad),"\n"; print "$_\n" for @bad;
