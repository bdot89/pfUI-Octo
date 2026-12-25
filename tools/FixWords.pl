# perl tools/FixWords.pl <lang> <fixes.tsv>  (25 Dec 2026): corrects translations in env\*_<lang>.lua where they stand.
#   fixes.tsv: English <TAB> new translation (escapes \n \" \\ as in Lua). Lists what it did not find.
use strict; use warnings; use utf8; use open qw(:std :utf8);
my ($lang, $fix) = @ARGV; my %new;
open my $h, '<', $fix or die; while (<$h>) { s/\r?\n//; my ($a, $b) = split /\t/, $_, 2; $new{$a} = $b if defined $b } close $h;
my %done;
for my $f (glob "env/*_$lang.lua ondemand/UpsiUI_$lang/*_$lang.lua") {
  next if $f =~ /locales_|game_/;
  open $h, '<:raw:utf8', $f or die; local $/; my $s = <$h>; close $h; my $n = 0;
  $s =~ s{^(\s*\[")((?:[^"\\]|\\.)*)("\]\s*=\s*")((?:[^"\\]|\\.)*)(")}{ my ($a, $k, $b, $v, $c) = ($1, $2, $3, $4, $5); (my $p = $k) =~ s/\\'/'/g;
    if (defined $new{$p}) { $done{$p} = 1; $n++ if $new{$p} ne $v; $v = $new{$p} } "$a$k$b$v$c" }gem;
  next unless $n; open $h, '>:raw:utf8', $f or die; print $h $s; close $h; print "$f: $n\n";
}
print "not found: $_\n" for grep { !$done{$_} } sort keys %new;
