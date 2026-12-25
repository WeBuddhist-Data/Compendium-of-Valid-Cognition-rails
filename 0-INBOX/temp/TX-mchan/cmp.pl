use strict; use warnings; use utf8; binmode STDOUT,':utf8';
sub rd { my $f=shift; open my $h,'<:raw',$f or die "open $f"; local $/; my $x=<$h>; utf8::decode($x); $x }
my @f=glob("1-SOURCES/Commentaries/*.md"); my ($cur)=grep { my $n=$_; utf8::decode($n); index($n,'རིག་ལམ')>=0 } @f;
my %v=(now=>rd($cur), toc=>rd('0-INBOX/temp/TOC-tsad-mchan/source-snapshot.md'), head=>do { my $p=$cur; my $x=`git show "HEAD:$p"`; utf8::decode($x); $x });
for my $k (qw(head toc now)) { my $s=$v{$k}; printf "%-4s chars %d, CR %d, ZWSP %d, lines %d, conflict marks %d\n",$k,length $s,($s=~tr/\r//),($s=~tr/\x{200b}//),($s=~tr/\n//),scalar(()=$s=~/^(?:<<<<<<<|>>>>>>>)/mg) }
for my $k (qw(head toc)) { my @a=map { my $x=$_; $x=~s/[\r\x{200b}\x{feff}]//g; $x } split /\n/,$v{$k}; my @b=map { my $x=$_; $x=~s/[\r\x{200b}\x{feff}]//g; $x } split /\n/,$v{now};
  my @d=grep { ($a[$_]//'') ne ($b[$_]//'') } 0..(@a>@b?$#a:$#b); print "$k vs now: ",scalar(@d)," lines differ (ignoring CR/zero-width), first: @d[0..(@d>8?7:$#d)]\n";
  for (grep { defined } @d[0,1]) { print "  $k L",$_+1,": ",substr($a[$_]//'',0,90),"\n  now L",$_+1,": ",substr($b[$_]//'',0,90),"\n" } }
