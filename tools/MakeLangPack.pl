# perl tools/MakeLangPack.pl <lang> <sql folder> <dbc folder> <out folder: AddOns>   (25 Dec 2026)
# Writes the language's own two add-ons, both load on demand, both for one language only:
#   UpsiUI_<lang>        names.lua   names of items, creatures, objects, quests, spells, zones ... and what spells do
#   UpsiUI_<lang>_Texts  texts.lua   what quests, creatures and books say (read when somebody first talks)
# Sources, nothing written by hand:
#   <sql folder>  one <table>.sql each: the world database's locales_* tables and the tables they translate
#   <dbc folder>  DBFilesClient_<Name>.dbc of the client (tools MpqRead.ps1; the newest patch): 8 languages in every text field
# How it is packed (read by api\translate.lua, "names of things"):
#   * a text is found by the key of its ENGLISH (TL.Key), so no English is stored: "\1" .. 5 key characters .. the text
#   * those records lie in blocks of about 2 KB; the key's first two characters say which
#   * the text itself is squeezed: the language's most used pieces of words (up to 3,885) are one or two bytes each
use strict; use warnings;
# After a new text in env\octo6_<lang>.lua only the words: perl tools/MakeLangPack.pl <lang> words   (a second)
# A language nobody but us has (Hungarian): perl tools/MakeLangPack.pl huHU own   (only lang\<lang>\*.tsv; made by tools\QuestTsv.pl)
my ($lang, $sql, $dbc, $out) = @ARGV; $out = "ondemand" if ($sql // "") =~ /^(words|own)$/; die "usage" unless $out;
my %L = (koKR => [1, 1], frFR => [2, 2], deDE => [3, 3], zhCN => [4, 4], esES => [6, 6], ruRU => [8, 5], huHU => [0, 0]);
my %BY = (huHU => 'vibraloop (quests)');
my ($loc, $off) = @{ $L{$lang} or die "language?" };
my %OWN = (ruRU => qr/[\xd0\xd1][\x80-\xbf]/, zhCN => qr/[\xe3-\xe9][\x80-\xbf]{2}/, koKR => qr/[\xea-\xed][\x80-\xbf]{2}/);
my $own = $OWN{$lang} || qr/[A-Za-z]{2}/;
my @D = split //, '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz+-';

if ($sql eq 'words') { words(); exit }
sub key { my ($a, $b) = (7, 11); for (unpack 'C*', $_[0]) { $a = ($a * 31 + $_) % 16777213; $b = ($b * 37 + $_) % 16777199 }
  my $k = ''; for my $h ($a, $b) { for (1 .. 4) { $k .= $D[$h & 63]; $h >>= 6 } } $k }
sub bare { my $s = $_[0]; $s =~ tr/A-Z/a-z/; $s =~ s/[^a-z0-9\$]//g; $s }

# ---- the sources
sub rows { my ($t, $want) = @_; my (@col, @r); open my $h, '<:raw', "$sql/$t.sql" or die $t;
  while (<$h>) { if (/^  `(\w+)`/) { push @col, $1; next } next unless /^\(|^INSERT INTO .*?VALUES \(/; s/^INSERT INTO .*?VALUES //;
    while (/\G[\s,;]*\(/gc) { my @v;
      while (1) { if (/\G'((?:[^'\\]|\\.|'')*)'/gcs) { push @v, $1 } elsif (/\G([^,)]*)/gc) { push @v, $1 eq 'NULL' ? '' : $1 } last if /\G\)/gc; /\G,/gc or last }
      my %x; @x{@col} = @v; my @o; for (@$want) { my $s = $x{$_}; $s = '' unless defined $s; if ($s =~ /[\\']/) { $s =~ s/''/'/g; $s =~ s/\\(.)/$1 eq 'n' ? "\n" : $1 eq 'r' ? '' : $1/ges } push @o, $s } push @r, \@o } }
  \@r }
sub dbc { my ($f, @c) = @_; open my $h, '<:raw', "$dbc/DBFilesClient_$f.dbc" or die $f; local $/; my $d = <$h>; my ($m, $n, $cc, $rs, $ss) = unpack 'a4V4', $d;
  my $st = 20 + $n * $rs; my @o; for my $i (0 .. $n - 1) { my @r = unpack 'V*', substr $d, 20 + $i * $rs, $rs;
    push @o, [map { my $o = $r[$_]; my $e = index $d, "\0", $st + $o; substr $d, $st + $o, $e - $st - $o } map { ($_, $_ + $off) } @c] } \@o }

my (%name, %text, %spell, %n);
sub ok { my ($e, $t) = @_; length $e >= 3 && $e =~ /[A-Za-z]{2}/ && $t ne $e && $t =~ $own }
sub name { my ($kind, $e, $t, $w) = @_; s/^\s+|\s+$//g for $e, $t; return unless ok($e, $t) && $e !~ /\bGM\b|\(OLD\)/ && $t !~ /\(OLD\)|\n/; $name{$e}{$t} += $w || 1; $n{$kind}++ }
sub text { my ($kind, $e, $t) = @_; return unless ok($e, $t) && length $e >= 8; $t =~ s/\$[bB]/\n/g; $t =~ s/\s+$//;
  for my $sex (1, 2) { my $s = $e; my $two = $s =~ s/\$[gG]\s*([^:;]*):([^;]*);/$sex == 1 ? $1 : $2/ge; $s =~ s/\$[bB]//g; $s =~ s/\$[nNcCrR]/\$/g;
    my $k = bare($s); $text{$k} //= $t if length $k >= 6; last unless $two } $n{$kind}++ }
# short and without a name in it: a line of its own; everything else: a text
sub line { my ($kind, $e, $t) = @_; $e =~ /[\$\n]/ || length $e > 80 ? text($kind, $e, $t) : name($kind, $e, $t) }

if ($sql ne 'own') {
for (['creature_template', 'locales_creature', ['name', 'name_loc'], ['subname', 'subname_loc']], ['item_template', 'locales_item', ['name', 'name_loc'], ['description', 'description_loc']],
     ['gameobject_template', 'locales_gameobject', ['name', 'name_loc']],
     ['quest_template', 'locales_quest', ['Title', 'Title_loc'], (map { ["ObjectiveText$_", "ObjectiveText${_}_loc"] } 1 .. 4), ['EndText', 'EndText_loc'], (map { [$_, "${_}_loc", 1] } qw(Details Objectives OfferRewardText RequestItemsText))],
     ['broadcast_text', 'locales_broadcast_text', ['male_text', 'male_text_loc', 1], ['female_text', 'female_text_loc', 1]],
     ['page_text', 'locales_page_text', ['text', 'Text_loc', 1]], ['gossip_menu_option', 'locales_gossip_menu_option', ['option_text', 'option_text_loc'], ['box_text', 'box_text_loc']],
     ['points_of_interest', 'locales_points_of_interest', ['icon_name', 'icon_name_loc']]) {
  my ($t, $lt, @f) = @$_; my @id = $t eq 'gossip_menu_option' ? ('menu_id', 'id') : ('entry'); my %by;
  for my $r (@{ rows($lt, [@id, map { ("$_->[1]0", "$_->[1]$loc") } @f]) }) { $by{ join ',', splice @$r, 0, scalar @id } = $r }
  # what the server says today first; the English the translation was made from second (it may differ in a word)
  for my $r (@{ rows($t, [@id, map { $_->[0] } @f]) }) { my $l = $by{ join ',', splice @$r, 0, scalar @id } or next;
    for my $i (0 .. $#f) { my ($e, $o, $tr) = ($r->[$i], $l->[2 * $i], $l->[2 * $i + 1]);
      if ($f[$i][2]) { text($t, $e, $tr); text("$t (as translated)", $o, $tr) if $o ne $e } else { line($t, $e, $tr) } } } }
for (@{ rows('quest_greeting', ['content_default', "content_loc$loc"]) }, @{ rows('script_texts', ['content_default', "content_loc$loc"]) }) { text('greetings', @$_) }
name('zones', @$_, 3) for @{ rows('locales_area', ['NameLoc0', "NameLoc$loc"]) };
my %DBC = (AreaTable => [11], AreaPOI => [10, 19], CreatureFamily => [8], CreatureType => [1], Faction => [19, 28], ItemClass => [3], ItemRandomProperties => [7], ItemSet => [1],
  ItemSubClass => [10, 19], LFGDungeons => [1], Languages => [1], Map => [4, 20, 29], PetLoyalty => [1], PetPersonality => [1], QuestInfo => [1], QuestSort => [1], SkillLine => [3, 12],
  SkillLineCategory => [1], SpellDispelType => [1], SpellFocusObject => [1], SpellItemEnchantment => [13], SpellMechanic => [1], SpellShapeshiftForm => [2], TalentTab => [1], TaxiNodes => [5],
  WMOAreaTable => [11], WorldSafeLocs => [5], GameTips => [1], LockType => [1, 10, 19], AuctionHouse => [4]);
for my $f (sort keys %DBC) { for my $r (@{ dbc($f, @{ $DBC{$f} }) }) { for (my $i = 0; $i < @$r; $i += 2) { line($f, $r->[$i], $r->[$i + 1]) } } }

}
# ---- second source, only for what has nothing yet: pfQuest's own translations (MIT, Shagu; <sql folder>\..\pfq\*.lua, "enUS"
# beside "<lang>"), then our own (lang\<lang>\*.tsv: English <tab> translation, "\n" for a new line)
my %from; sub more { my ($what, $e, $t, $as) = @_; return if !defined $t || $t eq '_' || $e eq '_';
  if ($as eq 'name') { return if $name{$e} && !$from{$e}; $from{$e} = 1; name($what, $e, $t) } else { text($what, $e, $t) } }
for my $k (qw(items units objects quests)) { my %q; for my $f (glob("$sql/../pfq/{enUS,$lang}/$k*.lua")) { my $l = $f =~ /enUS/ ? 0 : 1; open my $h, '<:raw', $f or next; local $/; my $s = <$h>; $s =~ s/\r//g;
    my $un = sub { my $x = shift; $x =~ s/\\n|\\\n/\n/g; $x =~ s/\\(.)/$1/g; $x };
    if ($k eq 'quests') { while ($s =~ /^  \[(\d+)\] = \{\n(.*?)^  \},/gms) { my ($id, $b) = ($1, $2); while ($b =~ /\["([TOD])"\]\s*=\s*"((?:[^"\\]|\\.)*)"/gs) { $q{$id}{$1}[$l] = $un->($2) } } }
    else { while ($s =~ /^\s*\[(\d+)\] = "((?:[^"\\]|\\.)*)"/gm) { $q{$1}{N}[$l] = $un->($2) } } }
  for my $id (sort { $a <=> $b } keys %q) { for my $p (sort keys %{ $q{$id} }) { my ($e, $t) = @{ $q{$id}{$p} }; next if !defined $e || !defined $t; more("pfQuest $k", $e, $t, $p =~ /[NT]/ ? 'name' : 'text') } } }
for my $f (sort grep { !/spells/ } glob "lang/$lang/*.tsv") { open my $h, '<:raw', $f or next; while (<$h>) { s/[\r\n]+$//; my ($e, $t) = split /\t/; next unless defined $t && length $t; s/\\n/\n/g for $e, $t; more('our own', $e, $t, $f =~ /texts/ || $e =~ /[\$\n]/ || length $e > 110 ? 'text' : 'name') } }

# ---- spells. "causes $s1 Fire damage over $d" is on the screen as "causes 14 to 22 Fire damage over 4 sec": its key is the text
# without its numbers (TL.SpellText does the same to what it sees), and the translation says which number goes where:
# "\2" .. n = the n-th number of the English, "\3" .. n = that with its unit (4 sec)
my $VAR = qr/\$((?:[\/*]-?\d+;)?\d*)([a-zA-Z])(\d?)/;
sub spell { my ($e, $t) = @_; $t =~ s/\s+$//; return unless ok($e, $t) && $e !~ /\$[zZ<{?]/ && $t !~ /\$[zZ<{?]/;
  my (%at, %sort); my $i = 0;
  my $one = sub { my $s = shift; $s =~ s/\$[lLgG]([^:;]*):([^;]*);/$_[0] ? $2 : $1/ge; $s };
  # the order of the numbers
  my $s = $one->($e, 0); while ($s =~ /$VAR|(\d+(?:[.,\d]*\d)?)/g) { my $k = defined $4 ? $4 : lc "$1$2" . ($3 // ''); $k =~ s/([hdxinuqz])\d$/$1/ if !defined $4; $at{$k} //= $i; $i++ }
  my $bad; my $r = $t; $r =~ s/\$[gG]([^:;]*):([^;]*);/$1/g;
  $r =~ s{\$([lL][^;]*;)|$VAR}{ if (defined $1) { "\4$1" } else { my $u = lc $3; my $k = lc "$2$3" . ($4 // ''); $k =~ s/([hdxinuqz])\d$/$1/; my $p = $at{$k};
      if (!defined $p) { my $q = $k; $q =~ s/^m/s/ or $q =~ s/^s/m/; $p = $at{$q} } if (defined $p && $p < 40) { ($u eq 'd' ? "\3" : "\2") . chr(48 + $p) } else { $bad = 1; '' } } }ge;
  if ($bad || $r =~ /\$/) { $n{'spells left out'}++; return }
  # our own word after a number that brings its unit along: "$d sec."
  for my $many (0, 1) { my $s = $one->($e, $many); $s =~ s/$VAR/lc $2 eq 'd' ? '0 sec' : '0'/ge; my $k = shape($s); $spell{$k} //= $r if length $k >= 5; last if $e !~ /\$[lLgG]/ } $n{spells}++ }
sub shape { my $s = $_[0]; $s =~ tr/A-Z/a-z/; $s =~ s/(\d) to (\d)/$1-$2/g; $s =~ s/(\d) (?:sec|min|hrs?|hours?|days?)(?![a-z])/$1/g; $s =~ s/[^a-z]//g; $s }
for my $r (@{ $sql eq 'own' ? [] : dbc('Spell', 120, 129, 138, 147) }) { name('spell names', $r->[0], $r->[1]); name('ranks', $r->[2], $r->[3]); spell($r->[4], $r->[5]); spell($r->[6], $r->[7]) }
# ... and what the client has no translation of (lang\<lang>\spells.tsv, its texts with the $ codes)
if (open my $h, '<:raw', "lang/$lang/spells.tsv") { while (<$h>) { s/[\r\n]+$//; my ($e, $t) = split /\t/; next unless defined $t; s/\\n/\n/g for $e, $t; spell($e, $t) } }
# (what an item's use does: the spell's text again, or a line of its own)

# ---- squeezing
sub squeeze { my ($lists) = @_; my %voc; my $U = qr/[\x02\x03]./s;
  for my $l (@$lists) { for my $t (values %$l) { while ($t =~ /\G(?:$U|\n|( ?[^\s\x02\x03]+)|\s)/gcs) { $voc{$1}++ if defined $1 } } }
  my $CH = qr/[\x00-\x7f]|[\xc0-\xff][\x80-\xbf]*|[\x80-\xbf]/;
  my (%ch); while (my ($w, $c) = each %voc) { while ($w =~ /($CH)/g) { $ch{$1} += $c if length $1 > 1 } }
  my $MAX = 128 + 17 * 221; my %sym; my @base = sort { $ch{$b} <=> $ch{$a} || $a cmp $b } keys %ch; splice @base, 1500 if @base > 1500; $sym{$_} = 1 for @base;
  my $min = keys %voc > 60000 ? 3 : 2; my @w = map { [[/($CH)/g], $voc{$_}] } sort grep { $voc{$_} >= $min } keys %voc;
  while (keys %sym < $MAX) { my %p; for (@w) { my ($s, $c) = @$_; $p{"$s->[$_]\0$s->[$_+1]"} += $c for 0 .. $#$s - 1 }
    my @top = sort { $p{$b} <=> $p{$a} || $a cmp $b } keys %p; my (%take, %used); my $k = 0; my $lim = 20 + int(keys(%sym) / 12);
    for (@top) { my ($a, $b) = split /\0/; next if $used{$a} || $used{$b}; last if $p{$_} < 4; $take{$_} = 1; $used{$a} = $used{$b} = 1; $sym{"$a$b"} = 1; last if ++$k >= $lim || keys %sym >= $MAX }
    last unless $k;
    for (@w) { my $s = $_->[0]; my $i = 0; while ($i < $#$s) { if ($take{"$s->[$i]\0$s->[$i+1]"}) { splice @$s, $i, 2, "$s->[$i]$s->[$i+1]" } $i++ } } @w = grep { @{ $_->[0] } > 1 } @w }
  my $long = 0; for (keys %sym) { $long = length if length > $long }
  my %cut; my $cutit = sub { my $w = shift; $cut{$w} ||= do { my ($i, $n, @o) = (0, length $w); while ($i < $n) { my $l = $long; $l = $n - $i if $l > $n - $i; $l-- while $l > 0 && !$sym{ substr $w, $i, $l };
      if (!$l) { substr($w, $i) =~ /^($CH)/; $l = length $1 } push @o, substr $w, $i, $l; $i += $l } \@o } };
  my %use; while (my ($w, $c) = each %voc) { $use{$_} += $c for grep { $sym{$_} } @{ $cutit->($w) } }
  my @code; for my $l (14 .. 25, 27 .. 31) { push @code, map { chr($l) . chr($_) } grep { $_ != 34 && $_ != 92 && $_ != 127 } 32 .. 255 } unshift @code, map { chr } 128 .. 255;
  my (%code, @dict); for (sort { $use{$b} <=> $use{$a} || $a cmp $b } keys %use) { my $c = shift @code or last; next if length $c >= length; $code{$_} = $c; push @dict, [$c, $_] }
  my $enc = sub { my $t = shift; my $o = ''; while ($t =~ /\G(?:($U)|( ?[^\s\x02\x03]+)|(\s))/gcs) { if (defined $2) { my $w = $2; for (@{ $cutit->($w) }) { $o .= $code{$_} // (/[\x80-\xff]/ ? join '', map { sprintf "\5%02x", $_ } unpack 'C*', $_ : $_) } } else { $o .= $1 // $3 } } $o };
  (\@dict, $enc) }
sub quote { my $s = shift; $s =~ s/([\\"])/\\$1/g; $s =~ s/\n/\\n/g; $s =~ s/\r//g; $s =~ s/\0/\\000/g; qq{"$s"} }
sub blocks { my ($h, $o, $name, $list, $enc) = @_; my ($size, %b, %seen) = (0); my %e = map { $_ => $enc->($list->{$_}) } keys %$list; $size += 6 + length for values %e;
  my $n = 16; $n *= 2 while $n < 4096 && $size / $n > 2300;
  for my $k (sort keys %e) { my $x = key($k); my ($p, $q) = map { index join('', @D), $_ } split //, substr $x, 0, 2; my $i = ($p + $q * 64) % $n; my $id = "$i " . substr $x, 2, 5; if ($seen{$id}++) { $n{'same key'}++; next } $b{$i} .= "\1" . substr($x, 2, 5) . $e{$k} }
  print $h "P=N(\"$name\",$n)\n"; print $h "P[$_]=", quote($b{$_}), "\n" for sort { $a <=> $b } keys %b; printf "  %s: %d, %.2f MB in %d blocks\n", $name, scalar keys %e, $size / 1048576, $n }
sub write_pack { my ($dir, $file, $title, $notes, %l) = @_; mkdir $dir; my ($d, $enc) = squeeze([values %l]);
  open my $h, '>:raw', "$dir/$file" or die; (my $a = $dir) =~ s/.*\///;
  print $h "-- UpsiUI: $lang. Made by UpsiUI\\tools\\MakeLangPack.pl from OctoWoW's own texts - do not edit.\nlocal N, P = pfUI and pfUI.lang and pfUI.lang.NewPack and pfUI.lang.NewPack(\"$lang\", \"$file\")\nif not N then return end\n";
  # the pieces of words, by their first byte
  my %by; push @{ $by{ length $_->[0] == 1 ? '' : ord $_->[0] } }, $_ for @$d;
  for my $k (sort keys %by) { print $h 'N(', $k eq '' ? 0 : $k, ', ', quote(join '', map { substr($_->[0], -1) . "$_->[1]\1" } @{ $by{$k} }), ")\n" }
  blocks($h, $dir, $_, $l{$_}, $enc) for sort keys %l; close $h; printf "%s/%s %.2f MB\n", $a, $file, (-s "$dir/$file") / 1048576;
  $notes = "The $lang texts for UpsiUI, quests translated by vibraloop. Read only when that language is picked in UpsiUI." if $sql eq "own"; (my $own = $title) =~ s/%s/$lang/; open $h, '>:raw', "$dir/$a.toc" or die; print $h "## Interface: 11200\r\n## Title: |cff33b3ffUpsi|cffffffffUI|r $own\r\n## Notes: $notes\r\n## Author: Bdot89\r\n", $BY{$lang} ? "## X-Translation: $BY{$lang}\r\n" : '', "## Version: 1.0.0\r\n## LoadOnDemand: 1\r\n\r\n", (map { (my $f = $_) =~ s/.*\///; "$f\r\n" } grep { -e } map { "$dir/$_.lua" } "translations_$lang", (map { "octo${_}_$lang" } '', 2 .. 5), 'words'), "$file\r\n" }
# ---- UpsiUI's own texts and the client's in this language, the part that is not in UpsiUI itself: env\octo6.., world, game
# (those files stay the source, tools\PutWords.pl and MakeGameWords.pl write them; the game reads words.lua)
words(); sub words { my (%w, %big); my $n = 0; for my $f (glob("env/octo[6-9]_$lang.lua env/world_$lang.lua env/game_$lang.lua env/emotes_$lang.lua")) { open my $h, '<:raw', $f or next; local $/; my $s = <$h>; $s =~ s/\r//g;
    while ($s =~ /^\[("(?:[^"\\]|\\.)*")\] = ("(?:[^"\\]|\\.)*"),$/gm) { my ($e, $t, $had) = ($1, $2, exists $w{$1}); if ($f =~ /octo8_/) { $big{$e} = 1 if !$had } else { delete $big{$e} }
      next if $had && $f =~ /game_|emotes_/; $w{$e} = $t if !$had || $w{$e} eq $e } }
  if (%w) { mkdir "$out/UpsiUI_$lang"; open my $h, '>:raw', "$out/UpsiUI_$lang/words.lua" or die;
    print $h "-- UpsiUI: $lang, words. Made by UpsiUI\\tools\\MakeLangPack.pl from env\\*_$lang.lua - do not edit.\nlocal add = pfUI and pfUI.lang and pfUI.lang.AddWords\nif not add then return end\n";
    my @k = grep { !$big{$_} } sort keys %w; while (my @p = splice @k, 0, 500) { print $h "add(\"$lang\", {\n", (map { "[$_]=$w{$_},\n" } @p), "})\n"; $n += @p }
    # (1 Jan 2027) env\octo8_<lang>.lua: what the BigWigs pages show. Only for who has BigWigs on, nobody else keeps them
    @k = grep { $big{$_} } sort keys %w; if (@k) { $n += @k; print $h "local _, big\nif GetAddOnInfo then _, _, _, big = GetAddOnInfo(\"BigWigs\") end\nif big then\n";
      while (my @p = splice @k, 0, 500) { print $h "add(\"$lang\", {\n", (map { "[$_]=$w{$_},\n" } @p), "})\n" } print $h "end\n" }
    open my $g, '<:raw', 'env/game_names.lua' or die; local $/; my $s = <$g>; $s =~ s/\r//g; $s =~ s/^.*?(?=pfUI\.lang\.game = )//s; print $h $s; close $h; print "words: $n\n" } }
my %flat; while (my ($e, $h) = each %name) { my ($b) = sort { $h->{$b} <=> $h->{$a} || $a cmp $b } keys %$h; $flat{$e} = $b }
write_pack("$out/UpsiUI_$lang", 'names.lua', '%s', "The $lang names and spells for UpsiUI. Read only when that language is picked in UpsiUI.", names => \%flat, %spell ? (spells => \%spell) : ());
write_pack("$out/UpsiUI_${lang}_Texts", 'texts.lua', '%s: quests and talk', "The $lang quest texts, talk and books for UpsiUI. Read when you first talk to somebody.", texts => \%text);
print join(', ', map { "$_ $n{$_}" } sort keys %n), "\n";
# (for the tests and for looking things up: what went in, English key -> text)
if ($ENV{PACK_DUMP}) { open my $h, '>:raw', $ENV{PACK_DUMP}; for (sort keys %flat) { print $h "N\t$_\t$flat{$_}\n" } for my $p (['S', \%spell], ['T', \%text]) { for (sort keys %{ $p->[1] }) { (my $v = $p->[1]{$_}) =~ s/\n/\\n/g; print $h "$p->[0]\t$_\t$v\n" } } }
