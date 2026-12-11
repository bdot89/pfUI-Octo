# The header's watch (10 Dec 2026): run from the pfUI folder, once, right after tools\MakeXmasArt.ps1 - draws
# img\xmas\hand-hour.tga / hand-minute.tga and takes the painted hands off the watch in frame1.tga.
# hands: 64 x 64, pointing up from the middle, at most 21 px long (so a turned square of 45 px shows it whole)
sub hand{ my($f,$len,$w,$tail)=@_; my $o=pack("C18",0,0,2,0,0,0,0,0,0,0,0,0,64,0,64,0,32,40);
 for $y(0..63){for $x(0..63){ my($in,$rim)=(0,0);
  for $sy(0..3){for $sx(0..3){ my $px=$x+($sx+.5)/4-32; my $py=32-($y+($sy+.5)/4); # up = +
   my $t=$py<-$tail?-$tail:$py>$len?$len:$py; my $d=sqrt($px**2+($py-$t)**2);
   my $hw=$w*(1-.45*($t>0?$t/$len:0)); $hub=sqrt($px**2+$py**2);
   if($d<=$hw||$hub<=3){$in++} elsif($d<=$hw+1.8||$hub<=4.8){$rim++} }}
  my $a=($in+$rim*.75)/16; my $k=$a>0?($in/16)/$a:0; $k=1 if $k>1;
  $o.=pack("C4",map{int($_*$k+12*(1-$k))}(178,226,250)).""; substr($o,-1,1)=chr(int($a*255+.5)); }}
 open F,">:raw","img/xmas/$f.tga" or die; print F $o; close F }
hand("hand-minute",21,2.3,2); hand("hand-hour",14,3,1);
# the painted hands off the watch (frame1.tga starts at x 1, y 5 of the picture)
open F,"<:raw","img/xmas/frame1.tga"; undef $/; $d=<F>; close F; die if length $d!=18+512*512*4;
sub at{18+(($_[1]-5)*512+($_[0]-1))*4}
for $y(141..152){ my($l,$r)=$y<=144?(181,185):(180,189); my @a=unpack("C4",substr($d,at($l,$y),4)); my @b=unpack("C4",substr($d,at($r,$y),4));
 for $x($l+1..$r-1){ my $t=($x-$l)/($r-$l); substr($d,at($x,$y),4)=pack("C4",map{int($a[$_]*(1-$t)+$b[$_]*$t+.5)}0..3) } }
open F,">:raw","img/xmas/frame1.tga"; print F $d; close F;
