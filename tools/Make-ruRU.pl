# perl tools/Make-ruRU.pl <missing list> <out.lua> <translations...>  (18 Dec 2026)
# <missing list>: tests\run.lua with PFUI_DUMP_STRINGS + PFUI_DUMP_MISSING=ruRU writes it ("page<TAB>text", Lua escapes).
# translations, UTF-8: "English or its beginning¦Russian", "@page¦what¦why¦how" for a page's tips line. Texts in
# capitals get their Russian from the same text in small letters.
use strict; use utf8; use open qw(:std :utf8);
my ($miss,$out,@src)=@ARGV; my(%page,@keys);
open F,'<:utf8',$miss or die; while(<F>){s/[\r\n]+$//;my($p,$s)=split /\t/,$_,2;push @keys,$s;$page{$s}=$p} close F;
my %have=map{$_=>1}@keys; my(%ru,$bad);
for my $f(@src){open F,'<:utf8',$f or die;while(<F>){s/[\r\n]+$//;next unless length;my @c=split /¦/,$_;
  if($c[0]=~/^\@(.*)/){my $p=$1;my($k)=grep{$page{$_} eq $p && /^\|cffffd24dWhat\|r/}@keys;
    if(!$k||@c!=4){print "no tips: $_\n";$bad++;next}
    $ru{$k}="|cffffd24dЧто|r  $c[1]\\n|cffffd24dЗачем|r  $c[2]\\n|cffffd24dКак|r  $c[3]";next}
  my($e,$r)=@c; my @m=$have{$e}?($e):grep{index($_,$e)==0}@keys;
  if(@m!=1){ if(!@m && grep{$_ eq uc $e}@keys){$ru{$e}=$r;next} print scalar(@m)." matches: $e\n";$bad++;next}
  $ru{$m[0]}=$r}close F}
my %fr=('Focus'=>'фокуса','Focus target'=>'цели фокуса','Party'=>'группы','Party pets'=>'питомцев группы','Party targets'=>'целей группы','Pet'=>'питомца','Pet target'=>'цели питомца','Player'=>'игрока','Raid'=>'рейда','Target'=>'цели','Target of target'=>'цели цели',"Target's target's target"=>'цели цели цели');
for(@keys){if(/^Edit the (.*) frame: size/&&$fr{$1}){$ru{$_}="Изменить рамку $fr{$1}: размер, значки и эффекты — рядом с предпросмотром, остальное — на вкладках под ним."}}
for my $k(@keys){next if $ru{$k}||$k ne uc $k;my($s)=grep{uc($_) eq $k&&$_ ne $k}keys %ru;$ru{$k}=uc $ru{$s} if $s}
# the same colour codes and %s in both
for my $k(keys %ru){my $a=()=$k=~/%[sd]/g;my $b=()=$ru{$k}=~/%[sd]/g;print "format: $k\n" if $a!=$b;
  my $o=()=$ru{$k}=~/\|c[0-9a-f]{8}/g;my $r=()=$ru{$k}=~/\|r/g;print "colour: $k\n" if $o!=$r}
open O,'>:utf8',$out or die;
print O "-- pfUI Octo: ruRU text, fifth round (18 Dec 2026, Лев): everything the options drew without a Russian text since the\n-- fourth round. Made by tools\\Make-ruRU.pl; keys are the English texts exactly as drawn, an entry pfUI has is kept.\nlocal T = pfUI_translation and pfUI_translation[\"ruRU\"]\nif not T then return end\nlocal function add(words)\n  for k, v in pairs(words) do if rawget(T, k) == nil then T[k] = v end end\nend\n\n";
my $n=0;my $last='';my @o=sort{($page{$a}||'')cmp($page{$b}||'')||$a cmp $b}keys %ru;
while(my @part=splice @o,0,200){print O "add({\n";for(@part){my $p=$page{$_}||'';if($p ne $last){print O "-- $p\n";$last=$p}my($a,$b)=($_,$ru{$_});$b=~s/(?<!\\)"/\\"/g;print O "[\"$a\"] = \"$b\",\n";$n++}print O "})\n"}
close O; print "$n written; left English:\n"; print join(' # ',grep{!$ru{$_}}@keys),"\n";
