#!/usr/bin/perl
# UpsiUI :: MakeToc.pl (24 Dec 2026). UpsiUI.toc = pfUI.toc for a folder called UpsiUI (see folder.lua). Edit pfUI.toc, run
# this from the add-on's folder; the Sync scripts and tests\folder.lua (fails when they differ) know it too.
use strict; use warnings;
open my $h, '<:raw', 'pfUI.toc' or die; local $/; my $t = <$h>; close $h;
$t =~ s/^start-pfUI\.lua/start-UpsiUI.lua/m or die "start-pfUI.lua";
$t =~ s/^## OptionalDeps: /## OptionalDeps: pfUI, /m or die "OptionalDeps"; # the old folder first, it holds the old settings
open $h, '>:raw', 'UpsiUI.toc' or die; print $h $t; close $h; print "UpsiUI.toc written\n";
