# perl tools/PutWords.pl <lang> <env/file.lua> <folder> <first> <last>  (25 Dec 2026): a language's word file from numbered lists.
#   <folder>/in<n>.tsv      number <TAB> source line <TAB> sink <TAB> English     (tools\Texts.pl's texts, numbered)
#   <folder>/out<n><x>.tsv  number <TAB> translation, "-" = stays English
# Every line is checked: the same holes (%s, %d), colour codes, line breaks and outer spaces. What fails is listed and left out.
use strict; use warnings; use utf8; use open qw(:std :utf8);
my ($lang, $file, $dir, $from, $to) = @ARGV;
my (%en, %at, %ru, %pair, @bad, @none, @keep, $dash);
for my $n ($from .. $to) {
  open my $h, '<', "$dir/in$n.tsv" or die "in$n.tsv: $!";
  while (<$h>) { s/\r?\n//; my ($i, $at, $s, $t) = split /\t/, $_, 4; $en{"$n:$i"} = $t; $at{"$n:$i"} = $at }
  for my $o (sort glob "$dir/out${n}[a-z]*.tsv") {
    open my $h, '<', $o or die; 
    while (<$h>) { s/\r?\n//; s/^\x{FEFF}//; next if /^\s*$/; my ($i, $t) = split /\t/, $_, 2; 
      if (!defined $t || !exists $en{"$n:$i"}) { push @bad, "$o line $.: no such number"; next } $ru{"$n:$i"} = $t }
  }
}
sub holes { my ($s) = @_; my (@h, $k); $s =~ s/%%//g; $k = 0;
  while ($s =~ /%(?:(\d+)\$)?([-+ #0]*\d*\.?\d*)([sdfiugxc])/g) { my $at = $1 ? $1 + 0 : ++$k; $h[$at - 1] = $3 } return join '', map { $_ // '?' } @h }
sub count { my ($s, $re) = @_; my $n = () = $s =~ /$re/g; return $n }
for my $k (sort { my ($a1, $a2) = split /:/, $a; my ($b1, $b2) = split /:/, $b; $a1 <=> $b1 || $a2 <=> $b2 } keys %en) {
  my ($e, $r) = ($en{$k}, $ru{$k});
  if (!defined $r) { push @none, "$k $e"; next }
  if ($r eq "-" || $r eq $e) { $dash++; push @keep, $e; next }
  my $why = '';
  my ($eh, $rh) = (holes($e), holes($r));
  $why = "holes $eh / $rh" if $eh ne $rh && !($e =~ /% / && $eh =~ /^\Q$rh\E/);
  $why = 'numbered and plain holes mixed' if !$why && $r =~ /%\d\$/ && do { (my $x = $r) =~ s/%%//g; $x =~ /%[-+#0]*\d*\.?\d*[sdf]/ };
  $why ||= 'colour codes' if count($e, qr/\|c[0-9a-fA-F]{8}/) != count($r, qr/\|c[0-9a-fA-F]{8}/) || count($e, qr/\|r/) != count($r, qr/\|r/);
  $why ||= "raw quote" if $r !~ /^(?:[^"\\]|\\[n"\\tr])*$/;
  if (!$why) { my ($a) = $e =~ /^(\s*)/; my ($b) = $e =~ /(\s*)$/; $r =~ s/^\s+|\s+$//g; $r = "$a$r$b" }
  if ($why) { push @bad, "$k $at{$k} [$why]\n    $e\n    $r"; next }
  # (the file is one [[ ]] text, which nests in Lua 5.0)
  s{\[(?=\[)}{\\91}g, s{\](?=\])}{\\93}g for $e, $r;
  $pair{$e} //= $r;
}
open my $o, '>:raw:utf8', $file or die "$file: $!";
print $o qq{if UpsiUI_Skip then return end pfUI_LangFile("$lang", "text", [[ -- (read as plain text; run only when this language is used: pfUI.lua)\n}
  . qq{-- UpsiUI: $lang text, every text the add-on shows that the files before it lack. Made by tools\\PutWords.pl.\n}
  . qq{local T = pfUI_translation and pfUI_translation["$lang"]\nif not T then return end\nlocal function add(words)\n}
  . qq{  for k, v in pairs(words) do local h = rawget(T, k) if h == nil or h == k then T[k] = v end end\nend\n\n};
my @k = sort keys %pair;
while (my @p = splice @k, 0, 2000) { print $o "add({\n", (map { qq{["$_"] = "$pair{$_}",\n} } @p), "})\n" }
print $o "]])\n"; close $o;
# what stays English (names, code words): docs\english-only.txt, for tests\russian.lua and tools\Missing.ps1
if (@keep) {
  my %k; my $f = $lang eq "ruRU" ? "docs/english-only.txt" : "docs/english-only-$lang.txt"; # (another language: its own list)
  if (open my $h, "<", $f) { while (<$h>) { s/\r?\n//; $k{$_} = 1 } }
  $k{$_} = 1 for @keep; delete $k{$_} for keys %pair;
  open my $h, ">:raw:utf8", $f or die; print $h "$_\n" for sort keys %k;
}
printf "%s: %d words, %d stay English, %d wrong, %d not done\n", $file, scalar(keys %pair), $dash // 0, scalar @bad, scalar @none;
print "$_\n" for @bad; print "not done: $_\n" for @none[0 .. ($#none > 9 ? 9 : $#none)];
