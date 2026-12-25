# Hours of work per add-on (25 Dec 2026). Run before a release, in Git Bash:  perl tools/WorkHours.pl
# Writes CO.HOURS in modules/coffee.lua (UpsiUI) and prints the others, for the coffee panels of OctoBG and DMorph.
# Counted from the times of our saves in git AND of the work logs on this PC (every account that worked here): breaks of
# more than an hour are left out, a stretch starts 15 minutes before its first mark. ALL = one time line for every
# add-on, so two worked on at once count once. Rounded down to 10 hours.
# Old logs get deleted, so the marks found (a time and an add-on's name, nothing else) are kept in .git/work-marks.txt.
use strict; use warnings; use Time::Local;
my $me = $0; $me =~ s{\\}{/}g; $me =~ s{/?tools/[^/]*$}{}; $me = '.' if $me eq '';
my $addons = "$me/..";
my $keep = "$me/.git/work-marks.txt";
my %names = map { (split m{/})[-1] => 1 } grep { -d $_ } glob("'$addons'/*");
delete @names{grep { /^(Blizzard_|_)/ } keys %names};
my %own = map { $_ => 1 } qw(pfUI OctoBG DmorphOcto WhoDidIt OctoArenaFrames EGM OctoOps KillShot shootyepgp UpsiAuras HoryRogue
  HoryTalents OctoKicks OctoPace EPLTowers OctoOmniCC);
my %mark;
if (open my $h, '<', $keep) { while (<$h>) { chomp; $mark{$_} = 1 if /^\d+ \w+$/ } close $h }
for my $f (glob("'$ENV{HOME}/.claude/projects'/*AddOns*/*.jsonl")) {
  open my $h, '<', $f or next;
  while (<$h>) {
    next unless index($_, '"type":"tool_use"') >= 0 && /"timestamp":"(\d+)-(\d+)-(\d+)T(\d+):(\d+)/;
    my $t = timegm(0, $5, $4, $3, $2 - 1, $1);
    s/"cwd":"[^"]*"//g;
    # every add-on's tests borrow these: running them is no work on OctoBG or DMorph
    s{(?:OctoBG|DmorphOcto)[\\/]+(?:tests[\\/]+mock\.lua|tools[\\/]+(?:LuaCheck|LuaHost))}{}g;
    while (m{AddOns[\\/]+(\w+)}g) { $mark{"$t " . ($1 eq 'UpsiUI' ? 'pfUI' : $1)} = 1 if $own{$1} || $1 eq 'UpsiUI' }
  }
  close $h;
}
open my $o, '>', $keep or die "cannot write $keep"; print $o "$_\n" for sort keys %mark; close $o;
my %t; for (keys %mark) { my ($at, $n) = split; push @{$t{$n}}, $at }
for my $n (keys %names) {
  next unless -d "$addons/$n/.git";
  # (the folder was called pfUI until 25 Dec 2026: one add-on)
  push @{$t{$n eq 'UpsiUI' ? 'pfUI' : $n}}, split /\n/, `git -C "$addons/$n" log --author=bdot --since=2026-10-01 --format=%at`;
}
sub Hours {
  my @x = sort { $a <=> $b } @_;
  return (0, 0) unless @x;
  my ($s, $p, %d) = (900, $x[0]);
  for (@x) { $s += ($_ - $p > 3600) ? 900 : $_ - $p; $p = $_; $d{int($_ / 86400)} = 1 }
  return (int($s / 36000) * 10, scalar keys %d);
}
my @all;
for my $n (sort keys %t) {
  push @all, @{$t{$n}};
  my ($h, $d) = Hours(@{$t{$n}});
  printf "%-18s about %4d hours, %3d days\n", $n, $h, $d if $h > 0;
}
printf "%-18s about %4d hours, %3d days\n", 'ALL', Hours(@all);
my ($h) = Hours(@{$t{pfUI} || []});
my $file = "$me/modules/coffee.lua";
open my $i, '<:raw', $file or die; local $/; my $text = <$i>; close $i;
if ($h > 0 && $text =~ s/(CO\.HOURS, CO\.SINCE = )(\d+)/$1$h/ && $2 != $h) {
  open my $w, '>:raw', $file or die; print $w $text; close $w; print "coffee.lua: $h hours\n";
}
