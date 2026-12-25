# independent check of the written files, reading only what is on disk
use strict; use warnings; use File::Glob qw(bsd_glob); binmode STDOUT,':utf8';
sub rd { my $f=shift; open my $h,'<:raw',$f or die "cannot open\n"; local $/; my $x=<$h>; utf8::decode($x); $x=~s/[\x{200b}\x{feff}\r]//g; $x }
my ($out)=bsd_glob('0-INBOX/*/*-transcluded.md') ; ($out)=grep { my $p=$_; utf8::decode($p); $p=~/\x{f62}\x{f92}\x{fb1}\x{f53}/ } bsd_glob('0-INBOX/*/*-transcluded.md');
my ($src)=grep { my $p=$_; utf8::decode($p); $p=~/\x{f62}\x{f92}\x{fb1}\x{f53}/ } bsd_glob('1-SOURCES/Commentaries/*.md');
my @rf=bsd_glob('1-SOURCES/Text/*.md'); die "files\n" unless $out && $src && @rf==1;
my $t=rd($out); my $s=rd($src);
sub st { my $x=shift; $x=~s/\s+//g; $x }
(my $bare=$t)=~s/^!\[\[[^\]]*\]\]$//mg;
print "commentary text identical: ",(st($bare) eq st($s)?'yes':'NO'),"\n";
# blocks of every embedded file
my %blk;
sub blocks { my $f=shift; my $p=$f; utf8::encode($p); my %b; my @cur; my $fm=0;
  for (split /\n/,rd($p)) { if ($fm<2 && /^---\s*$/) { $fm++; next } next if $fm<2; if (/^#/ || !/\S/) { @cur=(); next } push @cur,$_; if (s/\s*\^([\w-]+)\s*$//) { $cur[-1]=$_; die "duplicate id $1\n" if $b{$1}; $b{$1}=join('',@cur); @cur=() } } \%b }
my @l=split /\n/,$t; my $gk=0; my ($emb,$bad,$dup,$inline,$spacing,$noshad,$points)=(0,0,0,0,0,0,0); my %used; my @seq; my $prevtext='';
for my $i (0..$#l) { my $x=$l[$i];
  if ($x=~/^!\[\[([^\]#]+)#\^([\w-]+)\]\]$/) { my ($f,$id)=($1,$2); $emb++; $blk{$f}//=blocks($f);
    $dup++ if $used{"$f#$id"}++; if (defined $blk{$f}{$id}) { push @seq,$blk{$f}{$id} } else { $bad++ }
    if ($i==0 || $l[$i-1]!~/^!\[\[/) { $points++; $spacing++ if $i>0 && $l[$i-1]=~/\S/;
      $gk++ if $prevtext ne '' && $prevtext!~/[\x{f0d}-\x{f14}][\s\x{a0}\x{f20}-\x{f29}\x{f0b}]*$/;       $noshad++ if $prevtext ne '' && $prevtext!~/(?:[\x{f0d}-\x{f14}]|[\x{f42}\x{f40}\x{f64}][\x{f71}-\x{f84}]*[ \x{a0}])[\s\x{a0}\x{f20}-\x{f29}\x{f0b}]*$/ }
    $spacing++ if $i<$#l && $l[$i+1]=~/\S/ && $l[$i+1]!~/^!\[\[/ }
  else { $inline++ if $x=~/!\[\[/; $prevtext=$x if $x=~/\S/ } }
print "embeds $emb, unresolved $bad, repeated $dup, embeds not on own line $inline, spacing faults $spacing\n";
print "insertion points $points, cuts without shad $noshad, of which after final ga/ka/sha (no shad glyph) $gk\n";
# root in source order
my @root; my $fm=0; for (split /\n/,rd($rf[0])) { if ($fm<2 && /^---\s*$/) { $fm++; next } next if $fm<2 || /^#/ || !/\S/; (my $y=$_)=~s/\s*\^[\w-]+\s*$//; push @root,$y }
print "root reassembled from embeds equals source root: ",(st(join '',@seq) eq st(join '',@root)?'yes':'NO'),"\n";
