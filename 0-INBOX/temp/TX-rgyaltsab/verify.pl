use strict; use warnings; use utf8; use File::Glob q(bsd_glob);
sub rd { my $f=shift; utf8::encode($f) if utf8::is_utf8($f); open my $h,'<:raw',$f or die "open $f"; local $/; my $x=<$h>; utf8::decode($x); $x=~s/\r|\x{feff}//g; $x }
sub st { my $s=shift; $s=~s/[\s\x{a0}\x{200b}]+//g; $s }
my ($com)=grep { my $n=$_; utf8::decode($n); index($n,'རྒྱལ་ཚབ')>=0 } glob("1-SOURCES/Commentaries/*.md");
my ($root)=glob("1-SOURCES/Text/*.md");
my ($dir)=grep { -d } glob("0-INBOX/*"); ($dir)=grep { my $n=$_; utf8::decode($n); index($n,'རྒྱལ་ཚབ')>=0 } glob("0-INBOX/*");
my ($out)=bsd_glob("$dir/*-transcluded.md");
my $A=rd($com); my $T=rd($out);
my $B=$T; $B=~s/!\[\[[^\]]*\]\]//g;
print "commentary text identical: ",(st($B) eq st($A)?"yes":"NO"),"\n";
my %blocks; my %file;
sub blocks { my $f=shift; return $file{$f} if $file{$f}; my %h; for my $p (split /\n[ \t\x{a0}]*\n|\n(?=#)|(?<=\n)#[^\n]*\n/, rd($f)) { if ($p=~/\^([\w-]+)\s*$/) { my $id=$1; die "dup id $id" if exists $h{$id}; my $x=$p; $x=~s/\s*\^[\w-]+\s*$//; $h{$id}=$x } } $file{$f}=\%h }
my ($got,$n,$missing,$badcut,%seen)=('',0,0,0);
my @L=split /\n/,$T;
for my $i (0..$#L) { next unless $L[$i]=~/^!\[\[(.+)#\^([\w-]+)\]\]$/; my ($f,$id)=($1,$2); $n++; $seen{"$f#$id"}++;
  my $x=blocks($f)->{$id}; if (defined $x) { $got.=$x } else { $missing++ }
  if ($i==0 || $L[$i-1]!~/!\[\[/) { my $k=$i-1; $k-- while $k>=0 && ($L[$k]!~/\S/ || $L[$k]=~/^!\[\[/);
    my $prev=$k>=0?$L[$k]:'';  $prev=~s/[\s\x{a0}\x{200b}་]+$//;
    unless ($prev=~/(?:།|༎|༑|༔|[གཀཤ][\x{f71}-\x{f84}]*)$/ || $prev=~/^(#|---)/) { $badcut++; print "cut? line ",$i+1,": …",substr($prev,-50),"\n" } } }
my @inline=grep { /!\[\[/ && !/^!\[\[[^\]]+\]\]$/ } @L;
my $r=rd($root); $r=~s/\A---\n.*?\n---\n//s; $r=~s/^#.*$//mg; $r=~s/\^[\w-]+//g;
print "embeds $n, unresolved $missing, repeated ",scalar(grep { $_>1 } values %seen),", embeds not on own line ",scalar(@inline),", cuts without shad $badcut\n";
print "root reassembled from embeds equals source root: ",(st($got) eq st($r)?"yes":"NO"),"\n";
