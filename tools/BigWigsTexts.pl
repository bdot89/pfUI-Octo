# perl tools/BigWigsTexts.pl   (1 Jan 2027; from the add-on's folder, Git Bash; after every BigWigs update)
# What our BigWigs pages show is BigWigs' own text. This writes all of it to docs\bigwigs-texts.txt (one a line, \n and \\ for
# a new line and a backslash) and says what is new. New ones: put "English"] = "..." lines into env\octo8_ruRU.lua and
# env\octo8_huHU.lua, then perl tools/MakeLangPack.pl <lang> words. tests\bigwigs-words.lua fails until both languages have them.
use strict; use warnings; use File::Find;
my $bw = '../BigWigs'; -d $bw or die "no $bw\n";
my $tmp = ($ENV{TEMP} || '/tmp') . "/upsi-bwt-$$"; $tmp =~ s{\\}{/}g; mkdir $tmp or die $!;
my @f; find({ no_chdir => 1, wanted => sub { push @f, $_ if /\.lua$/ && !m{/(?:Libs?|libs)/} } }, grep { -d } map { "$bw/$_" } qw(Plugins Raids Battlegrounds)); @f = sort @f;
open my $h, '>:raw', "$tmp/list.txt" or die; print $h "$_\n" for @f; close $h;
$ENV{BWT_DIR} = $tmp; system('../DmorphOcto/tools/LuaHost/bin/LuaHost.exe', 'tools/BigWigsTexts.lua') == 0 or die "BigWigsTexts.lua failed";
my %t; my $put = sub { my ($s, $file) = @_; return if $s !~ /[A-Za-z]{2}/ || $s =~ /[\x80-\xff]|^_(?:name|desc)$/; $t{$s} //= $file };
open $h, '<:raw', "$tmp/all.tsv" or die; while (<$h>) { s/\r?\n//; my ($k, $f, $s) = split /\t/, $_, 3; $put->($s, $f) } close $h;
# the files of its top folder and the few that do not run alone: the texts as written, English part only
open $h, "<:raw", "$tmp/errs.txt" or die; my @e = map { s{\s+$}{}r } <$h>; close $h;
for my $f ((map { "$bw/$_.lua" } qw(Core LoadOnDemand Options Roles Rejoin Reload Abilities)), @e) { open $h, '<:raw', $f or next; my $on = 1;
  while (<$h>) { $on = $1 eq "enUS" if /RegisterTranslations\("(\w+)"/; $on = 1 if /^[\s}]*end\s*\)/; next unless $on;
    if (/^\s*(?:name|desc|usage|\w+_(?:name|desc)) = (?:L\[|string\.format\((?:L\[)?)?"((?:[^"\\]|\\.)*)"/) { (my $s = $1) =~ s/\\"/"/g; $put->($s, $f) } } close $h }
$put->($_, 'zone') for 'Outdoor Raid Bosses Zone', 'The Black Morass', 'Tower of Karazhan', 'Molten Core', 'Emerald Sanctum', 'Blackrock Spire', 'The Rock of Desolation', 'Duskwood',
  "Onyxia's Lair", 'Timbermaw Hold', 'Dire Maul', "Zul'Gurub", 'Naxxramas', 'Blackwing Lair', "Ahn'Qiraj", "Ruins of Ahn'Qiraj";
unlink glob "$tmp/*"; rmdir $tmp;
my %had; if (open $h, '<:raw', 'docs/bigwigs-texts.txt') { while (<$h>) { s/\r?\n//; $had{$_} = 1 } close $h }
open $h, '>:raw', 'docs/bigwigs-texts.txt' or die; print $h "$_\n" for sort keys %t; close $h;
my @new = grep { !$had{$_} } sort keys %t; my $gone = grep { !exists $t{$_} } keys %had;
if (%had) { print "new: $_   ($t{$_})\n" for @new } print scalar(keys %t), " texts, ", scalar(@new), " new, $gone gone\n";
