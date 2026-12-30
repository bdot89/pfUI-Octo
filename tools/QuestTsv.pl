# perl tools/QuestTsv.pl <lang> <his "Optional AddOns" folder> <pfQuest enUS folder> <sql folder>   (30 Dec 2026)
# A pfQuest quest translation (db\<lang>\quests.lua + quests-turtle.lua) -> lang\<lang>\names.tsv (titles) + texts.tsv, English <tab>
# translation; then `perl tools/MakeLangPack.pl <lang> own`. The files are read as text, never run.
use strict; use warnings; my ($lang, $hu, $en, $sql) = @ARGV; die "usage" unless $sql;
sub quests { my $f = shift; open my $h, '<:raw', $f or die $f; local $/; my $s = <$h>; $s =~ s/\r//g; my (%q, $i);
  while ($s =~ /\[(\d+)\]\s*=\s*\{|\["([TOD])"\]\s*=\s*"((?:[^"\\]|\\.)*)"/gs) { if (defined $1) { $i = $1; next } my ($p, $x) = ($2, $3); $x =~ s/\\n|\\\n/\n/g; $x =~ s/\\(.)/$1/g; $q{$i}{$p} = $x } \%q }
sub bare { my $s = lc shift; $s =~ s/\$b//g; $s =~ s/\$[ncr]/\$/g; $s =~ s/[^a-z0-9\$]//g; $s }
sub rows { my ($t, @want) = @_; my (@col, @r); open my $h, '<:raw', "$sql/$t.sql" or die $t;
  while (<$h>) { if (/^  `(\w+)`/) { push @col, $1; next } next unless /^\(|^INSERT INTO .*?VALUES \(/; s/^INSERT INTO .*?VALUES //;
    while (/\G[\s,;]*\(/gc) { my @v; while (1) { if (/\G'((?:[^'\\]|\\.|'')*)'/gcs) { push @v, $1 } elsif (/\G([^,)]*)/gc) { push @v, $1 } last if /\G\)/gc; /\G,/gc or last }
      my %x; @x{@col} = @v; push @r, [map { my $s = $x{$_} // ''; $s =~ s/''/'/g; $s =~ s/\\(.)/$1 eq 'n' ? "\n" : $1 eq 'r' ? '' : $1/ges; $s } @want] } } \@r }
my (%E, %H, %o, %seen, %n, %taken);
for (['b', 'quests'], ['t', 'quests-turtle']) { $E{$_->[0]} = quests("$en/$_->[1].lua"); my $d = $_->[0] eq 'b' ? 'pfQuest' : 'pfQuest-turtle'; $H{$_->[0]} = quests("$hu/$d/db/$lang/$_->[1].lua") }
# a title that is also a word of the interface, an item, a creature ... stays English: a title is translated wherever it is drawn
for my $f (glob("env/*_ruRU.lua ondemand/UpsiUI_ruRU/{octo,translations}*.lua")) { open my $h, '<:raw', $f or next; while (<$h>) { $taken{lc $1} = 1 while /\["((?:[^"\\]|\\.)*)"\]\s*=/g } }
for (['creature_template', 'name'], ['item_template', 'name'], ['gameobject_template', 'name'], ['locales_area', 'NameLoc0']) { $taken{lc $_->[0]} = 1 for @{ rows(@$_) } }
for (@{ rows('locales_spell', 'name_loc0') }) { $taken{lc $_->[0]} = 1 }
sub put { my ($p, $e, $h) = @_; return if !length $e || !length $h || $e eq $h; my $f = $p eq 'T' ? 'names' : 'texts'; my $k = $p eq 'T' ? $e : bare($e);
  if ($p eq 'T' && $taken{lc $e}) { $n{'titles left English'}++ unless $seen{"x$k"}++; return }
  return if $seen{"$f$k"}++; s/\$[bB]|\n/\\n/g, s/\t/ /g for $e, $h; push @{ $o{$f} }, "$e\t$h\n"; $n{$f}++ }
# (the older list cuts texts at 511 characters: such a one could never be found, and the cut text would be half a story)
for my $s ('t', 'b') { for my $i (sort { $a <=> $b } keys %{ $H{$s} }) { for my $p (qw(T O D)) { my ($e, $h) = ($E{$s}{$i}{$p}, $H{$s}{$i}{$p}); next unless defined $e && defined $h;
  if ($p eq 'D' && length $e >= 509 && length $e <= 512 && $e !~ /[.!?>"']\s*$/) { $n{'cut off'}++; next } put($p, $e, $h) } } }
# the server says it a little differently (a pause, "<...>"): the same quest, nearly the same words
sub words { my %w; $w{$_}++ for lc($_[0]) =~ /[a-z']{3,}/g; \%w }
for (@{ rows('quest_template', qw(entry Title Objectives Details)) }) { my ($i, @t) = @$_; for my $p (0 .. 2) { my $k = (qw(T O D))[$p]; my $s = $t[$p]; next if length bare($s) < 3 || $seen{ $k eq 'T' ? "names$s" : 'texts' . bare($s) };
    $n{"server: other $k"}++; for my $l ('t', 'b') { my ($e, $h) = ($E{$l}{$i}{$k}, $H{$l}{$i}{$k}); next unless defined $e && defined $h && $k ne 'T'; my ($a, $b) = (words($s), words($e)); my ($all, $both) = (0, 0);
      for (keys %$a) { $all += $a->{$_}; $both += $a->{$_} < ($b->{$_} // 0) ? $a->{$_} : $b->{$_} // 0 } my $eb = 0; $eb += $_ for values %$b; next if !$all || !$eb || $both / $all < .9 || $both / $eb < .9; $n{"server: fits $k"}++; put($k, $s, $h); last } } }
mkdir "lang/$lang"; for my $f (sort keys %o) { open my $h, '>:raw', "lang/$lang/$f.tsv" or die; print $h @{ $o{$f} } }
print "$_: $n{$_}\n" for sort keys %n;
