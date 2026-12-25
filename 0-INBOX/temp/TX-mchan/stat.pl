use strict; use warnings; use utf8; binmode STDOUT,':utf8';
open my $h,'<:utf8','0-INBOX/temp/TX-mchan/align.tsv' or die; my %B; my @o;
while (<$h>) { chomp; my ($ch,$p,$ln,$s,$L,$c,$g)=split /\t/,$_,-1; push @o,$p unless $B{$p}; push @{$B{$p}},[$ln,$s,$L,$c,$g] }
my ($low,$multi,$gap)=(0,0,0); my $hist='';
for my $p (@o) { my @t=@{$B{$p}}; my @m=grep { $_->[4] ne '' } @t; my $cov=@m/@t; my %L; $L{$_->[2]}++ for @m; my $mg=0; for (1..$#m) { my $d=$m[$_][4]-$m[$_-1][4]; $mg=$d if $d>$mg }
  $low++ if $cov<0.7; $multi++ if keys %L>1; $gap++ if $mg>30;
  printf "%3d cov %.2f gap %3d lines %s\n",$p,$cov,$mg,join(',',map {"$_:$L{$_}"} sort {$a<=>$b} keys %L) if ($cov<0.7 || keys %L>1 || $mg>40) && $ENV{LIST} }
print "blocks ",scalar(@o),", low coverage $low, spanning paragraphs $multi, internal gap>30 $gap\n";
