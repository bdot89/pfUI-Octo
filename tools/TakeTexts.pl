# perl tools/TakeTexts.pl <lang> <folder with the lists of TodoTexts.pl> <folder with the answers, same file names>   (30 Dec 2026)
# Checks every line (all there, the same $ codes and %s, no stray signs) and writes lang\<lang>\<list>.tsv, English <tab> translation;
# then `perl tools/MakeLangPack.pl <lang> own`. Lines that fail are listed and left out: those stay English.
use strict; use warnings; my ($lang, $in, $back) = @ARGV; die "usage" unless $back; my (%o, %n, $bad);
sub codes { my $s = shift; my %c; $c{lc $1}++ while $s =~ /(\$[ncr](?![a-z])|%[sd])/gi; $s =~ s/\$[gG][^;]*;//g; if ($_[0]) { $c{lc $1}++ while $s =~ /(\$(?:[\/*]-?\d+;)?\d*[a-z]\d?)/gi } join ' ', sort keys %c }
for my $f (sort glob "$back/*.tsv") { my ($name) = $f =~ m{([^/\\]+)$}; (my $list = $name) =~ s/_\d+\.tsv$//; open my $h, '<:raw', "$in/$name" or do { print "$name: no such list\n"; next }; my %e;
  while (<$h>) { s/[\r\n]+$//; my ($i, undef, $e) = split /\t/, $_, 3; $e{$i} = $e } open $h, '<:raw', $f or die; my %t;
  while (<$h>) { s/^\xef\xbb\xbf//; s/[\r\n]+$//; my @v = split /\t/; next if @v < 2; $t{$v[0]} = $v[-1] }
  for my $i (sort { $a <=> $b } keys %e) { my ($e, $t) = ($e{$i}, $t{$i}); if (!defined $t || $t eq '') { $n{"$list: missing"}++; next } if ($t eq '-' || $t eq $e) { $n{"$list: stays English"}++; next }
    my $sp = $list eq 'spells'; my ($a, $b) = (codes($e, $sp), codes($t, $sp)); if ($a ne $b) { $n{"$list: codes"}++; print "$name $i: codes [$a] / [$b]\n   $e\n   $t\n" if $bad++ < 40; next }
    push @{ $o{$list} }, "$e\t$t\n"; $n{"$list: good"}++ } }
for (sort keys %o) { open my $h, '>:raw', "lang/$lang/$_.tsv" or die; print $h @{ $o{$_} } } print "$_ $n{$_}\n" for sort keys %n;
