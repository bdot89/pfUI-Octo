#!/usr/bin/perl
# UpsiUI :: what our copy of the ranking engine leaves out and does differently (24 Dec 2026).
# octorank\ is made from the OctoRank add-on by tools\Sync-OctoRank.ps1; this runs at its end, in the pfUI folder:
#   perl tools/OwnRank.pl cut     takes out the parts nothing in UpsiUI can ever call (kill banter, the rival watch, chat
#                                 posts, WhoDidIt's list of fight mechanics): from one line up to another line, both exact
#   perl tools/OwnRank.pl patch   puts our own changes back in: tools\octorank.patch (or the patch named after it:
#                                 tools\Sync-SCRM.ps1 uses it with tools\scrm.patch)
# After changing a file in octorank\ by hand: tools\Sync-OctoRank.ps1 -MakePatch writes tools\octorank.patch again
# (tests\octorank.lua fails when a change is missing from it).
use strict;
use warnings;

my $what = shift || '';
sub slurp { my $f = shift; open my $h, '<:raw', $f or die "cannot read $f\n"; local $/; my $t = <$h>; close $h; return $t }
sub spew { my ($f, $t) = @_; open my $h, '>:raw', $f or die "cannot write $f\n"; print $h $t; close $h }
my $RULE = '-' x 66;

my @CUTS = (
  [ 'octorank/Board.lua',
    # WhoDidIt's fight tracker records raid kills; without it (Tweaks.lua) there is no raid run and nobody to announce
    [ "-- the raid's majority guild (>= half the raid) and raid size",
      "-- the timed raid a zone text is (Data.lua D.clears), or nil. A zone text two raids" ],
    [ "-- a run starts with the first combat inside a raid instance we can time",
      "-- where a time would rank on your realm's board if it were uploaded to Chronicle:" ],
    [ "local function announce(text)", "$RULE realms" ],
    [ "-- the fastest guild on every other realm for one board: { guild, rec, realm }, fastest first",
      "local function ago(epoch)" ],
    [ "local function boardTitle(kind, key)", "-- the instance a board key belongs to" ],      # + posting once per raid, the rival watch's list
    [ "local function allKeys(kind)", "$RULE sharing (hidden realm channel)" ],                # rival watch, banter, posting the boards, OnFight
  ],
  [ 'octorank/Data.lua',
    [ "$RULE avoidable damage", undef ],                                                       # to the end: fight mechanics
  ],
);

if ($what eq 'cut') {
  for my $c (@CUTS) {
    my ($file, @rules) = @$c;
    my $t = slurp($file);
    my $before = length $t;
    for my $r (@rules) {
      my ($from, $to) = @$r;
      my @a; push @a, $-[1] while $t =~ /^(\Q$from\E)\r?$/mg;
      die "$file: '$from' is there " . scalar(@a) . " times: the OctoRank add-on changed, look at tools/OwnRank.pl\n" if @a != 1;
      my $end = length $t;
      if (defined $to) {
        pos($t) = $a[0];
        $t =~ /^(\Q$to\E)\r?$/mg or die "$file: '$to' not found after '$from': the OctoRank add-on changed, look at tools/OwnRank.pl\n";
        $end = $-[1];
      }
      substr($t, $a[0], $end - $a[0]) = '';
    }
    $t =~ s/(\r?\n)[\r\n]+\z/$1/;
    spew($file, $t);
    printf "%s: %d KB of %d KB kept\n", $file, length($t) / 1024, $before / 1024;
  }
} elsif ($what eq 'patch') {
  # line ends as in the files (git may have given the patch others)
  my $patch = shift || 'tools/octorank.patch';
  my $p = slurp($patch);
  $p =~ s/\r\n/\n/g;
  my %crlf;
  my @files = $p =~ m{^\+\+\+ b/(\S+)}mg;
  for my $f (@files) { my $t = slurp($f); $crlf{$f} = $t =~ /\r\n/; $t =~ s/\r\n/\n/g; spew($f, $t) }
  spew("$patch.tmp", $p);
  my $bad = system('git', '-c', 'core.autocrlf=false', 'apply', '--whitespace=nowarn', "$patch.tmp");
  unlink "$patch.tmp";
  for my $f (@files) { my $t = slurp($f); $t =~ s/\r?\n/\r\n/g if $crlf{$f}; spew($f, $t) }
  die "$patch does not fit any more: the add-on changed the same lines. Put our changes in by hand, then make the patch again (see the Sync script)\n" if $bad;
  print scalar(@files), " files changed as in $patch\n";
} else {
  die "usage: perl tools/OwnRank.pl cut | patch\n";
}
