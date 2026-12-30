# perl tools/TodoTexts.pl <lang> <sql folder> <out folder> [<folder with DBFilesClient_Spell.dbc>]   (30 Dec 2026)
# What lang\<lang>\*.tsv has no translation of yet, as numbered lists for a translator: number <tab> kind <tab> English, about 60,000 letters
# a file. They come back as number <tab> translation; tools\TakeTexts.pl puts them into lang\<lang>\.
use strict; use warnings; my ($lang, $sql, $out, $dbc) = @ARGV; die "usage" unless $out; mkdir $out;
sub bare { my $s = lc shift; $s =~ s/\$b//g; $s =~ s/\$[ncr]/\$/g; $s =~ s/\\n//g; $s =~ s/[^a-z0-9\$]//g; $s }
sub rows { my ($t, @want) = @_; my (@col, @r); open my $h, '<:raw', "$sql/$t.sql" or die $t;
  while (<$h>) { if (/^  `(\w+)`/) { push @col, $1; next } next unless /^\(|^INSERT INTO .*?VALUES \(/; s/^INSERT INTO .*?VALUES //;
    while (/\G[\s,;]*\(/gc) { my @v; while (1) { if (/\G'((?:[^'\\]|\\.|'')*)'/gcs) { push @v, $1 } elsif (/\G([^,)]*)/gc) { push @v, $1 eq 'NULL' ? '' : $1 } last if /\G\)/gc; /\G,/gc or last }
      my %x; @x{@col} = @v; push @r, [map { my $s = $x{$_} // ''; $s =~ s/''/'/g; $s =~ s/\\(.)/$1 eq 'n' ? "\n" : $1 eq 'r' ? '' : $1/ges; $s } @want] } } @r }
my %seen; for my $f (glob "lang/$lang/*.tsv") { open my $h, '<:raw', $f or die; while (<$h>) { my ($e) = split /\t/; $seen{ bare($e) } = 1 } }
my %n;
sub list { my ($file, $kind, @t) = @_; my ($c, $got, $id, $all, $o) = (0, 1e9, 0, 0);
  for (@t) { my $e = $_; $e =~ s/\s+$//; $e =~ s/^\s+//; $e =~ s/\r//g; $e =~ s/\$[bB]|\n/\\n/g; $e =~ s/\t/ /g; my $k = bare($e); if ($file eq "spells") { $k =~ s{\$(?:[\/*]\d+)?\d*[a-z]\d?}{}g; $k =~ s{[^a-z]}{}g; $k = "spell$k" }
    next if length $k < 3 || $e !~ /[A-Za-z]{2}/ || $seen{$k}++ || $e =~ /\bGM\b|\(OLD\)|\bDEPRECATED\b|\bUNUSED\b|<NYI>|^test\b/i;
    if ($got > 60000) { $c++; $got = 0; open $o, '>:raw', sprintf('%s/%s_%02d.tsv', $out, $file, $c) or die } $id++; print $o "$id\t$kind\t$e\n"; $got += length $e; $all += length $e }
  printf "%-18s %6d texts %9d letters %3d files\n", $file, $id, $all, $c }
my @q = rows('quest_template', qw(RequestItemsText OfferRewardText ObjectiveText1 ObjectiveText2 ObjectiveText3 ObjectiveText4 EndText));
list('names_goals', 'short goal in the quest log', map { my $r = $_; grep { !/[\$\n]/ && length $_ <= 80 } @$r[2 .. 6] } @q);
list('names_menu', 'line you click when talking to somebody', grep { !/[\$\n]/ && length $_ <= 80 } map { $_->[0] } rows('gossip_menu_option', 'option_text'));
list('texts_handin', 'quest: what they say when you come back / hand it in', map { ($_->[0], $_->[1]) } @q);
list('texts_talk', 'talk', (map { @$_ } rows('quest_greeting', 'content_default')), (map { @$_ } rows('broadcast_text', 'male_text', 'female_text')), (map { @$_ } rows('script_texts', 'content_default')), map { @$_ } rows('gossip_menu_option', 'option_text', 'box_text'));
list('texts_books', 'page of a book or letter', map { @$_ } rows('page_text', 'text'));
if ($dbc) { open my $h, '<:raw', "$dbc/DBFilesClient_Spell.dbc" or die; local $/; my $d = <$h>; my ($m, $n, $cc, $rs) = unpack 'a4V4', $d; my $st = 20 + $n * $rs; my @s;
  for my $i (0 .. $n - 1) { my @r = unpack 'V*', substr $d, 20 + $i * $rs, $rs; for (138, 147) { my $e = index $d, "\0", $st + $r[$_]; push @s, substr $d, $st + $r[$_], $e - $st - $r[$_] } }
  list('spells', 'what a spell or item does', grep { !/\$[zZ<{?]/ } @s) }
