#!/usr/bin/perl
# UpsiUI :: Folder.pl (24 Dec 2026). The add-on runs from a folder called pfUI (older launcher installs) or UpsiUI, see
# folder.lua. This puts that into Lua files, again after every tools\Sync-*.ps1 (doing it twice changes nothing):
#   "Interface\\AddOns\\pfUI\\x"            -> pfUI_DIR .. "x"
#   arg1 == "pfUI", GetAddOnMetadata("pfUI" -> UpsiUI_Folder
#   first line: if UpsiUI_Skip then return end   (files of the main .toc; pfquest, scrm and octorank have guards of their own)
#   perl tools/Folder.pl <files>       (from the pfUI folder)
use strict; use warnings;
my $n = 0;
for my $f (@ARGV) {
  (my $rel = $f) =~ s{\\}{/}g; $rel =~ s{^.*?/\.\./}{}; $rel =~ s{^.*/AddOns/pfUI/}{}; $rel =~ s{^\./}{};
  next if $rel =~ m{^(?:start-|folder|wrongfolder|tests/|tools/|docs/)};
  open my $h, '<:raw', $f or die "$f: $!"; local $/; my $t = <$h>; close $h; my $was = $t;
  my @out;
  for my $line (split /(?<=\n)/, $t) {
    unless ($line =~ /^\s*--/) {
      $line =~ s/"Interface\\\\AddOns\\\\pfUI\\\\"/pfUI_DIR/g;
      $line =~ s/"Interface\\\\AddOns\\\\pfUI\\\\(?=[^"\s]*")/pfUI_DIR .. "/g;
      $line =~ s/"Interface\\\\AddOns\\\\pfUI\\\\(?=[^"]*:[^"]*")/pfUI_DIR .. "/g;
      $line =~ s/"Interface\\\\AddOns\\\\" \.\. \(pfUI\.name or "pfUI"\) \.\. "\\\\/pfUI_DIR .. "/g;
      $line =~ s/\b(arg1|addon|addonName|name)( ?[=~]= ?)"pfUI"/$1$2UpsiUI_Folder/g if $rel =~ m{^(?:pfquest|scrm|octorank)/|^modules/perf\.lua};
      $line =~ s/\b(GetAddOnMetadata|ContinueOnAddOnLoaded)\("pfUI"/$1(UpsiUI_Folder/g;
      $line =~ s/"pfUI"/UpsiUI_Folder/g if $rel =~ m{^modules/perf-(?:checkup|window)\.lua};
      $line =~ s/^(BCS\.ADDON_NAME = )"pfUI"/$1UpsiUI_Folder/;
    }
    push @out, $line;
  }
  $t = join '', @out;
  $t = "if UpsiUI_Skip then return end " . $t
    if ($rel =~ m{^(?:modules|api|env|libs|skins|compat|charstats)/.*[.]lua$} or $rel =~ m{^(?:pfUI|profiler)[.]lua$}
      or $rel =~ m{^(?:pfquest|scrm|octorank)/(?:guard|restore|check|Guard)[.]lua$}) and $t !~ /^if UpsiUI_Skip /;
  if ($t ne $was) { open $h, '>:raw', $f or die; print $h $t; close $h; $n++; }
}
print "Folder: $n files\n";
