# perl tools/MakeEmotes.pl <lang> <dbc folder>   (25 Dec 2026): env\emotes_<lang>.lua, the lines the client writes for emotes
# ("%s waves at %s."), the server's restart messages, and spell texts with a place in them (Hearthstone), from the client's
# own DBC files. Then: perl tools/MakeLangPack.pl <lang> words
use strict; my ($lang, $dbc) = @ARGV; my $col = { koKR => 1, frFR => 2, deDE => 3, zhCN => 4, ruRU => 5, esES => 6 }->{$lang} or die "usage";
my %w; sub q1 { my $s = shift; $s =~ s/([\\"])/\\$1/g; $s =~ s/\r//g; $s =~ s/\n/\\n/g; qq{"$s"} }
for (['EmotesTextData', 1], ['ServerMessages', 1], ['Spell', 138], ['Spell', 147]) { my ($f, $c) = @$_;
  open my $h, '<:raw', "$dbc/DBFilesClient_$f.dbc" or die $f; local $/; my $d = <$h>; my (undef, $n, $cc, $rs) = unpack 'a4V4', $d; my $st = 20 + $n * $rs;
  for my $i (0 .. $n - 1) { my @r = unpack 'V*', substr $d, 20 + $i * $rs, $rs; my ($e, $t) = map { my $o = $st + $r[$_]; substr $d, $o, index($d, "\0", $o) - $o } $c, $c + $col;
    if ($f eq 'Spell') { next unless $e =~ /\$z/ && $e !~ /\$[^z]/ && $t !~ /\$[^z]/; s/\$z/%s/g for $e, $t }
    s/^\s+|\s+$//g for $e, $t; next if $e !~ /[a-z]{2}/ || $t !~ /[\x80-\xff]/ || $e eq $t; next if (() = $e =~ /%s/g) != (() = $t =~ /%s/g);
    $w{q1($e)} //= q1($t) } }
open my $o, '>:raw', "env/emotes_$lang.lua"; print $o "-- made by tools\\MakeEmotes.pl from the client's DBC files; read by tools\\MakeLangPack.pl, not by the game\nif UpsiUI_Skip then return end\npfUI_translation = pfUI_translation or {}\nfor en, l in pairs({\n";
print $o "[$_] = $w{$_},\n" for sort keys %w; print $o "}) do pfUI_translation[\"$lang\"][en] = pfUI_translation[\"$lang\"][en] or l end\n"; print scalar(keys %w), " lines\n";
