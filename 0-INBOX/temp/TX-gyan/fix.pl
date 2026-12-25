# hand corrections: move to the true section opening after a final ga (shad omitted by orthography)
use strict; use warnings; use utf8; binmode STDOUT,':utf8';
sub rd { open my $h,'<:raw',$_[0] or die; local $/; my $x=<$h>; utf8::decode($x); $x=~s/\r//g; split /\n/,$x }
my %fix=(ch2=>{'2-3:4'=>['L669','གཞུང་དོན་ནི།'],'2-60:5'=>['L952','འོ་ན་སྒྲ་ལས']},
         ch3=>{'3-1:3'=>['L1004','གཉིས་པ་ནི། ཕྱོགས་ཚིག་ནི'],'3-20:1'=>['L1181','གཉིས་པ་ནི། སྒྲ་མི་རྟག་པར']},
         ch6=>{'6-30:1'=>[undef,undef]});
for my $ch (sort keys %fix) { my $f="units-$ch.tsv"; my $n=0; my @o;
  for (rd($f)) { my @c=split /\t/,$_,7; my $x=@c>5 ? $fix{$ch}{"$c[0]:$c[1]"} : undef;
    if ($x) { $n++; if ($x->[0]) { @c[3,4]=@$x; $c[6]='moved by hand to the section opening after a final ga (no shad glyph there)' } else { $c[6]='commentary does not gloss it; kept with the other colophons' } $_=join("\t",@c) } push @o,$_ }
  die "$ch: $n\n" unless $n==keys %{$fix{$ch}}; open my $h,'>:raw',$f or die; for (@o) { my $y="$_\n"; utf8::encode($y); print $h $y } print "$ch fixed $n\n" }
