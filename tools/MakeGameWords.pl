# perl tools/MakeGameWords.pl <folder with the client's FrameXML files> [ruRU ...]   (25 Dec 2026)
# OctoWoW's client carries its own texts in seven languages (FrameXML\OctoLocale\OctoLocale_<lang>.lua), used only by a
# client that is itself set to that language. This turns them into word lists for UpsiUI, English text -> translated text:
#   env\game_<lang>.lua   (and env\game_names.lua: the names of the game's own texts and buttons, for pfUI.lang.GameTexts)
# The folder: tools\MakeGameWords.ps1 takes the files out of the client's MPQs. Run it again after a client patch.
use strict; use warnings; use utf8; use open qw(:std :utf8);
my ($dir, @langs) = @ARGV; @langs = qw(ruRU) unless @langs;
sub slurp { open my $h, '<:utf8', $_[0] or die "$_[0]: $!"; local $/; my $s = <$h>; $s =~ s/\r//g; $s =~ s/^\x{feff}//; $s }
my $STR = qr/"((?:[^"\\]|\\.)*)"/s;
my %en;
for my $f (glob "$dir/*.lua") { next if $f =~ /OctoLocale_/; my $s = slurp($f); $s =~ s/--\[\[.*?\]\]//gs; $s =~ s/^\s*--.*$//gm;
  while ($s =~ /\b([A-Z][A-Za-z0-9_]*)\s*=\s*(?:\1\s+or\s+)?$STR/g) { $en{$1} = $2 if !exists $en{$1} || $f =~ /GlobalStrings/ } }
# not on the screen, or not words: slash commands, voice macros, key names of the emotes
my $SKIP = qr/^(?:EMOTE\d+_(?:CMD|TOKEN)|SLASH_|VOICEMACRO|LAUGH_WORD|.*_CMD\d*$|KEY_[A-Z0-9]$|.*_TOKEN$|STARTUP_TEXT|VOICE_)/;
for my $lang (@langs) {
  my $s = slurp("$dir/Interface_FrameXML_OctoLocale_OctoLocale_$lang.lua"); my (%n, %of, $none);
  while ($s =~ /^([A-Za-z_0-9]+)\s*=\s*$STR/gm) { my ($k, $v) = ($1, $2); next if $k =~ $SKIP;
    my $e = $en{$k}; if (!defined $e) { $none++; next }
    next if $e eq $v || $v eq '' || $e !~ /[A-Za-z]{2}/ || $e =~ /\]\]/ || $v =~ /\]\]/;
    # the holes of both must fit (a translation may leave some out, never add)
    my $a = () = $e =~ /%\d*\$?[-\d.]*[sdfiugxc]/g; my $b = () = $v =~ /%\d*\$?[-\d.]*[sdfiugxc]/g; next if $b > $a;
    $n{$e}{$v}++; $of{$e} //= $k }
  open my $o, '>:utf8', "env/game_$lang.lua" or die;
  print $o qq{if UpsiUI_Skip then return end pfUI_LangFile("$lang", "text", [[ -- (read as plain text; run only when this language is used: pfUI.lua)\n};
  print $o "-- UpsiUI: the game's own texts, $lang. Made by tools\\MakeGameWords.pl from OctoWoW's client, do not edit.\n";
  print $o qq{local T = pfUI_translation and pfUI_translation["$lang"]\nif not T then return end\n};
  print $o "local function add(words)\n  for k, v in pairs(words) do if rawget(T, k) == nil then T[k] = v end end\nend\n";
  my ($i, @k) = (0, sort keys %n);
  while (my @part = splice @k, 0, 500) { print $o "add({\n";
    for my $e (@part) { my ($v) = sort { $n{$e}{$b} <=> $n{$e}{$a} || length $a <=> length $b || $a cmp $b } keys %{$n{$e}}; print $o qq{["$e"] = "$v",\n}; $i++ }
    print $o "})\n" }
  print $o "]])\n"; close $o; print "$lang: $i texts (", $none // 0, " without an English one)\n";
}
# ---- the names of the client's own texts and buttons
my (%tpl, %names);
sub walk { my ($s, $addon) = @_; $s =~ s/<!--.*?-->//gs; my @st = ({ name => '', kids => [] });
  while ($s =~ m{<(/?)([A-Za-z]+)((?:\s+[\w:]+\s*=\s*"[^"]*")*)\s*(/?)>}g) { my ($close, $tag, $at, $self) = ($1, $2, $3, $4);
    next unless $tag =~ /^(?:.*Frame|.*Button|FontString|EditBox|Slider|StatusBar|Model|Minimap|SimpleHTML|GameTooltip|NormalText|ButtonText)$/ && $tag !~ /^(?:HighlightText|DisabledText)$/;
    if ($close) { my $w = pop @st if @st > 1; next }
    my %a = $at =~ /(\w+)\s*=\s*"([^"]*)"/g; my $w = { tag => $tag, name => $a{name} // '', from => $a{inherits}, kids => [] };
    push @{$st[-1]{kids}}, $w; $w->{virtual} = 1 if ($a{virtual} // '') eq 'true';
    $tpl{$w->{name}} = $w if $w->{virtual}; push @st, $w unless $self }
  return $st[0] }
sub put { my ($w, $parent, $addon, $deep) = @_; return if $deep > 12; (my $n = $w->{name}) =~ s/\$parent/$parent/;
  $names{$addon}{$n} = 1 if $n ne '' && $n !~ /\$/ && $w->{tag} =~ /Button$|^FontString$/;
  my $me = $n ne '' ? $n : $parent; my @kids = @{$w->{kids}}; my $t = $w->{from};
  while (defined $t && $tpl{$t}) { push @kids, @{$tpl{$t}{kids}}; $t = $tpl{$t}{from} }
  put($_, $me, $addon, $deep + 1) for @kids }
my %tree; for my $f (sort glob "$dir/*.xml") { my ($b) = $f =~ /Interface_AddOns_((?:Blizzard|Turtle)_[A-Za-z]+?)_/; $b //= ''; push @{$tree{$b}}, walk(slurp($f), $b) }
for my $b (keys %tree) { for my $t (@{$tree{$b}}) { for my $w (@{$t->{kids}}) { next if $w->{virtual}; put($w, '', $b, 0) } } }
open my $o, '>:utf8', "env/game_names.lua" or die;
print $o "if UpsiUI_Skip then return end -- UpsiUI: the names of the game's own texts and buttons (pfUI.lang.GameTexts, api\\translate.lua). Made by\n-- tools\\MakeGameWords.pl, do not edit. One text per part of the client; read only when another language than English is used.\npfUI.lang.game = {\n";
for my $b (sort keys %names) { my @n = grep { !/(?:Count|HotKey|Stock|Border|Cooldown|MoneyFrame.*|CopperButton\w*|SilverButton\w*|GoldButton\w*|IconTexture|DropDownButton|ScrollUpButton|ScrollDownButton|CloseButton|(?:Next|Prev)PageButton)$/ } sort keys %{$names{$b}};
  my ($line, @l) = (''); for (@n) { if (length($line) + length > 116) { push @l, $line; $line = '' } $line .= ($line eq '' ? '' : ' ') . $_ } push @l, $line;
  print $o qq{["$b"] = [[\n}, join("\n", @l), "\n]],\n"; print "names $b: ", scalar(@n), "\n" }
print $o "}\n"; close $o;
