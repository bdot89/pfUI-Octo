# UpsiUI :: Rebrand.pl (24 Dec 2026, user: pfUI Octo becomes "UpsiUI").
# Turns the visible name in Lua TEXT (quoted strings only: no code, comments, paths, links) into UpsiUI. What stays "pfUI":
# the folder, the pfUI table, saved variables, add-on messages, and sentences that mean Shagu's original.
# The Sync-*.ps1 scripts run it over the files they copy in; running it twice changes nothing.
#   perl tools/Rebrand.pl check files...    lists what would change (exit 1 if anything)
#   perl tools/Rebrand.pl apply files...
use strict; use warnings;
my $mode = shift @ARGV || 'check';
my (%seen, $changed);
my $FOLDER = qr/(?:[- ]?(?:folder|folders|master)\b|\.zip|\.toc|\.lua|-CustomMedia|-eliteoverlay|-DoTTracker|:RegisterSkin|[_.][A-Za-z])/;

sub Convert {
  my ($s, $env) = @_;
  return $s unless $s =~ /pfUI|33ffccpf|pfQuest|\/pf[a-z]/;
  if ($env && $s eq 'pfUIs') { $seen{$s} = 'UpsiUIs'; return 'UpsiUIs' }
  if ($env && $s =~ /^pfUI-(?:Octo-)?[A-Z][a-z]+$/ && $s !~ /CustomMedia/) { (my $n = $s) =~ s{^pfUI(-Octo)?}{UpsiUI}; $seen{$s} = $n; return $n }
  return $s if $s =~ /^[\w.\-\\\/:%\^\$\(\)\[\]\+\*]*$/;     # an identifier, a path, a pattern
  return $s if $s eq 'pfUI ' || $s =~ /pfQuestOctoSkip|pfUI Octo is now called/;      # "pfUI " .. version .. by Shagu
  return $s if $s =~ /^\^|\/pfui\|r still opens/;                                # a search pattern
  my $o = $s; my @p;
  my $keep = sub { push @p, $_[0]; "\x01$#p\x02" };
  $s =~ s/((?:https?:\/\/|github\.com|octowow\.st|bdot89\/)[^\s"|]*)/$keep->($1)/ge;
  $s =~ s/([^\s"]*\\+pfUI\b[^\s"]*|\bpfUI\\+[^\s"]*)/$keep->($1)/ge;
  # Shagu's original, and the look named after it
  $s =~ s/((?:[Oo]riginal|[Mm]y old|the old|[Cc]lassic|Shagu's|to Shagu for|keep your|your) pfUI(?= \(|[ ,.:]|$)(?! Octo|'s|\.zip)(?= setup| colours|[,.:]| \(|$| as| did))/$keep->($1)/ge;
  # the folder
  $s =~ s/(\|c[0-9a-fA-F]{8}pfUI\|r(?= \((?:the right one|delete)))/$keep->($1)/ge;
  $s =~ s/((?<=must be called )pfUI)/$keep->($1)/ge;
  $s =~ s/((?<![A-Za-z0-9_])pfUI$FOLDER)/$keep->($1)/ge;
  # the quest part (24 Dec 2026, user: "even pfquest could be rebranded ... everything pf"): UpsiQuest. Shagu's add-on of its
  # own (the separate one, the credits, the list of add-ons you can drop) keeps its name
  $s =~ s/((?:separate|standalone|[Oo]riginal|own|old|Shagu's) (?:\|r)?pfQuest(?:-turtle)?)/$keep->($1)/ge;
  $s =~ s/(pfQuest(?:-turtle)?(?= add-on| folder|\|r is the separate|, Questie| and pfQuest-turtle as| as the OctoWoW| \(built in; UpsiUI's copy| \d))/$keep->($1)/ge;
  $s =~ s/((?<=pfQuest and )pfQuest-turtle(?= as)|(?<= and )pfQuest-turtle(?= as the))/$keep->($1)/ge;
  $s =~ s/\|c[fF]{2}33ffccpf\|(r|c[fF]{8})(?=Quest|Misi)/|cff33b3ffUpsi|$1/g;
  $s =~ s/\|c[fF]{2}33ffccpfQuest(?:-turtle)?/|cff33b3ffUpsiQuest/g;
  $s =~ s/(?:(?<![A-Za-z0-9_\\])|(?<=\|c[0-9a-fA-F]{8}))pfQuest(?:-turtle)?(?=s?(?![A-Za-z0-9_\-.]*[A-Za-z0-9_]))/UpsiQuest/g;
  # the commands: /pfperf reads /upsiperf (both work: pfUI.UpsiCommands in pfUI.lua)
  $s =~ s/(?:(?<![\w\/.])|(?<=\|c[0-9a-fA-F]{8}))\/pf(?=[a-z]+)/\/upsi/g;
  # the coloured name
  $s =~ s/\|c[fF]{2}33(?:ffcc|ccff|b3ff)pfUI(?: Octo)?\|r/|cff33b3ffUpsi|cffffffffUI|r/g;
  $s =~ s/\|c[fF]{2}33ffccpf\|(r|c[fF]{8})UI(?: ?\|c[0-9a-fA-F]{8} ?Octo| Octo)?/|cff33b3ffUpsi|$1UI/g;
  $s =~ s/\|c[fF]{2}33(?:ffcc|ccff)pfUI(?: Octo)?/|cff33b3ffUpsiUI/g;
  # the plain name ("pfUIs Fenster", "pfUI-Octo-Spieler", "pfUI-Rahmen" in German)
  $s =~ s/pfUI[ -]Octo/UpsiUI/g;
  $s =~ s/(?:(?<![A-Za-z0-9_])|(?<=\|c[0-9a-fA-F]{8}))pfUI(?=s?(?![A-Za-z0-9_]))/UpsiUI/g;
  1 while $s =~ s/\x01(\d+)\x02/$p[$1]/g;
  $seen{$o} = $s if $s ne $o;
  return $s;
}

sub Walk {
  my ($src, $env) = @_; my $out = '';
  while ($src =~ /\G(?:(--\[\[.*?\]\])|(--[^\n]*)|\[\[(.*?)\]\]|(["'])((?:\\.|(?!\4)[^\\\n]|\\\n)*)\4|(.[^-\["']*))/gs) {
    if (defined $1) { $out .= $1 } elsif (defined $2) { $out .= $2 }
    elsif (defined $3) { my $b = $3; $out .= '[[' . ($env == 1 ? Walk($b, 2) : Convert($b, 0)) . ']]' }
    elsif (defined $4) { my ($q, $b) = ($4, $5); $out .= $q . Convert($b, $env) . $q }
    else { $out .= $6 }
  }
  return $out;
}

for my $f (@ARGV) {
  local $/; open my $h, '<:raw', $f or die "$f: $!"; my $s = <$h>; close $h; $s = '' unless defined $s;
  # (the translations were done once, 24 Dec 2026; their folder / original lines are set by hand, tests\rebrand.lua guards them)
  next if $f =~ m{(^|[\\/])env[\\/]} && $s =~ /UpsiUI/;
  my $n = Walk($s, $f =~ m{(^|[\\/])env[\\/]} ? 1 : 0);
  next if $n eq $s; $changed++;
  if ($mode eq 'apply') { open $h, '>:raw', $f or die "$f: $!"; print $h $n; close $h }
  else { print "$f\n" }
}
if ($mode eq 'check') { binmode STDOUT; print "$_\n   => $seen{$_}\n" for sort keys %seen }
print "Rebrand: ", ($changed || 0), " files, ", scalar(keys %seen), " texts\n";
exit($mode eq 'check' && $changed ? 1 : 0);
