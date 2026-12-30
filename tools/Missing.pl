# perl tools/Missing.pl <lang> [<folder> [<parts>]]   (25 Dec 2026; from the add-on's folder, Git Bash)
# Every English text written in the code (tools\Texts.pl, eight at a time) that the translator cannot put into <lang> with
# the word files there are. Left out: code words, search patterns, spell / item / creature names and docs\english-only.txt.
# <folder>: in1.tsv ... in<parts>.tsv (number, source line, sink, English) for translators; then tools\PutWords.pl.
use strict; use warnings; use utf8; use open qw(:std :utf8);
my ($lang, $dir, $parts) = @ARGV; die "perl tools/Missing.pl <lang> [<folder> [<parts>]]\n" unless $lang; $parts ||= 1;
my $tmp = ($ENV{TEMP} || '/tmp') . "/upsi-missing-$$"; $tmp =~ s{\\}{/}g; mkdir $tmp or die $!;
my @f = grep { !m{^(tests|tools|docs|env|ondemand/UpsiUI_(?:Client|[a-z]{2}[A-Z]{2}(?:_Texts)?)|pfquest/db|octorank/Locales)/|adverts-words|changelog|search-index|updatenotes|-toc} } split /\n/, `git ls-files -co --exclude-standard "*.lua"`;
my (@w, @p); my $i = 0; push @{ $w[$i++ % 8] }, $_ for @f;
for my $n (0 .. $#w) { my $pid = fork; if (!$pid) { open STDOUT, '>', "$tmp/$n.tsv"; exec 'perl', 'tools/Texts.pl', @{ $w[$n] } } push @p, $pid }
waitpid $_, 0 for @p;
system "cat $tmp/?.tsv > $tmp/all.tsv";
$ENV{MISS_DIR} = $tmp; $ENV{MISS_LANG} = $lang;
system('../DmorphOcto/tools/LuaHost/bin/LuaHost.exe', 'tools/Missing.lua') == 0 or die "Missing.lua failed";
my (%only, @r);
for my $f ('docs/english-only.txt', "docs/english-only-$lang.txt") { if (open my $h, '<', $f) { while (<$h>) { s/\r?\n//; $only{$_} = 1 } } }
open my $n, '<', "$tmp/need.tsv" or die;
while (<$n>) {
  s/\r?\n//; my ($at, $sink, $t) = split /\t/, $_, 3; next if $only{$t};
  (my $p = $t) =~ s/\|c[0-9a-fA-F]{8}|\|r//g; my $shown = $sink =~ /^(\[T|SetText|AddLine|AddDoubleLine|label=|text=|tip=|title=|Chk|Btn|Sld|Say|Print|AddMessage|Note|LF?|\[pfQuest_Loc|Card|Check|Button)$/;
  next if $at =~ m{^(compat/tbc|charstats/Localization|scrm/Localization)\.lua} || $sink eq 'DebugPrint';
  next if !$shown && ($p !~ / / && $p =~ /^[a-z0-9_,.:;%=+\/|^~#*&()?!<>\[\]"'-]*$/ || $p =~ /^[A-Z0-9_%.:]+$/ && $p =~ /_|^\w{9,}$/);
  next if $p !~ / / && $p =~ /[a-z][A-Z]/ || $p !~ / / && $p =~ /^\w*,\w*,/ || $p =~ /\(\.[-+*]\)|%d\+|\(%|\[\^|%[aws][+*]|\.\+/;
  next if $p =~ /\\\\|\.(tga|lua|blp|ttf|mp3|wav|dll|exe|mpq)\b/i && $p !~ / \w+ / || $p =~ m{^/\w+$|^https?:} || $p !~ /[a-zA-Z]{2}/ || $p =~ /^[A-Z][\w' ]+(,[A-Z][\w':() ]+)+$/;
  push @r, "$at\t$sink\t$t";
}
my $size = 0; $size += length for @r; my ($c, $got, $id, $o) = (1, 0, 0);
if ($dir) { open $o, '>', "$dir/in1.tsv" or die "$dir: $!" }
for (@r) {
  $id++; if (!$dir) { print "$_\n"; next }
  if ($got > $size / $parts && $c < $parts) { $c++; $got = 0; open $o, '>', "$dir/in$c.tsv" or die $! } print $o "$id\t$_\n"; $got += length;
}
print STDERR scalar(@r), " texts of the code have no $lang\n"; unlink glob "$tmp/*"; rmdir $tmp;
