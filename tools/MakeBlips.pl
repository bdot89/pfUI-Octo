# The minimap dots of modules\dll-extras.lua (1 Jan 2027): run from the add-on's folder, writes img\blips\<name>.tga
# 32 x 32, a filled disc with a dark rim; the game draws them without smoothing and cannot tint them: one file per colour
use strict; use warnings;
my %c = (warrior => [199,156,110], mage => [105,204,240], rogue => [255,245,105], druid => [255,125,10], hunter => [171,212,115],
  shaman => [36,89,255], priest => [255,255,255], warlock => [148,130,201], paladin => [245,140,186],
  red => [255,60,50], orange => [255,150,40], yellow => [255,225,60], green => [80,230,90], cyan => [70,225,240],
  blue => [80,140,255], purple => [190,100,255], pink => [255,120,200], white => [255,255,255]);
for my $n (sort keys %c) {
  my $o = pack("C18", 0,0,2,0,0,0,0,0,0,0,0,0,32,0,32,0,32,40);
  for my $y (0..31) { for my $x (0..31) {
    my ($in, $rim) = (0, 0);
    for my $sy (0..3) { for my $sx (0..3) {
      my $d = sqrt(($x+($sx+.5)/4-16)**2 + ($y+($sy+.5)/4-16)**2);
      if ($d <= 8.5) { $in++ } elsif ($d <= 11.5) { $rim++ }
    } }
    my $a = $in + $rim; my $k = $a ? $in / $a : 0;
    $o .= pack("C4", (map { int($_ * $k + .5) } reverse @{ $c{$n} }), int($a / 16 * 255 + .5));
  } }
  open my $f, ">:raw", "img/blips/$n.tga" or die $!; print $f $o; close $f;
}
