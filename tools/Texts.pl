# perl tools/Texts.pl [-v] <files...>  (25 Dec 2026): every English text written in the code, one per line:
#   file:line <TAB> where it goes <TAB> text        (Lua escapes; a joined text "a" .. x .. "b" comes out as "a%sb")
# Left out: paths, events, setting names, patterns, comparisons, table keys. tests\russian.lua and translators use the list.
use strict; use warnings; use utf8; use open qw(:std :utf8);
my %NO = map { $_ => 1 } qw(SetTexture RegisterEvent UnregisterEvent CreateFrame GetAddOnMetadata IsAddOnLoaded LoadAddOn find gsub gfind
  gmatch match strfind strgfind getglobal setglobal _G SetScript GetScript HookScript UpdateConfig UpdateConfigOptIn SetPoint SetFont
  RegisterModule RegisterSkin CreateTexture CreateFontString SetJustifyH SetJustifyV SetBlendMode SetFrameStrata SetDrawLayer
  SendAddonMessage GetCVar SetCVar RegisterCVar PlaySound PlaySoundFile type hooksecurefunc HookAddonOrVariable RegisterForClicks
  SetAttribute SetBinding SetBindingClick GetBindingKey loadstring date strsplit Split setfenv RunMacroText IsUsable SetNormalTexture
  SetPushedTexture SetHighlightTexture SetDisabledTexture SetBackdrop SetFontObject SetTextFontObject UnitName UnitExists UnitClass
  UnitIsUnit EnableDrawLayer SetOrientation RegisterForDrag GetSpellInfo MigrateConfig Crc rep SetInventoryItem SetStatusBarTexture);
for my $f (@ARGV) {
  open my $h, '<:utf8', $f or die "$f: $!"; local $/; my $s = <$h>; close $h;
  my (@t, $line); $line = 1; pos($s) = 0;
  while (pos($s) < length $s) {
    if ($s =~ /\G\n/gc) { $line++ } elsif ($s =~ /\G[^\S\n]+/gc) {}
    elsif ($s =~ /\G--\[\[(.*?)\]\]/gcs) { $line += () = $1 =~ /\n/g }
    elsif ($s =~ /\G--[^\n]*/gc) {}
    elsif ($s =~ /\G\[\[(.*?)\]\]/gcs) { push @t, ['L', $1, $line]; $line += () = $1 =~ /\n/g }
    elsif ($s =~ /\G"((?:[^"\\]|\\.)*)"/gcs) { push @t, ['S', $1, $line] }
    elsif ($s =~ /\G'((?:[^'\\]|\\.)*)'/gcs) { my $x = $1; $x =~ s/\\'/'/g; $x =~ s/(?<!\\)"/\\"/g; push @t, ['S', $x, $line] }
    elsif ($s =~ /\G([A-Za-z_]\w*)/gc) { push @t, ['N', $1, $line] }
    elsif ($s =~ /\G(\d[\w.]*)/gc) { push @t, ['D', $1, $line] }
    elsif ($s =~ /\G(\.\.\.|\.\.|==|~=|<=|>=|.)/gcs) { push @t, ['P', $1, $line] }
  }
  my %close = ('(' => ')', '[' => ']', '{' => '}');
  my @end; { my @st; for my $i (0 .. $#t) { next if $t[$i][0] ne 'P'; my $p = $t[$i][1];
      if ($close{$p}) { push @st, $i } elsif ($p =~ /^[\)\]\}]$/ && @st) { my $o = pop @st; $end[$o] = $i } } }
  my %kw = map { $_ => 1 } qw(and or not if then else elseif end do while for in return local function repeat until break);
  # one operand from $i: its end (next index), or undef
  my $operand; $operand = sub { my $i = shift; return if $i > $#t; my ($k, $v) = @{$t[$i]};
    $i++, ($k, $v) = @{ $t[$i] || ['P', ''] } while $k eq 'P' && $v eq '-';
    return $i + 1 if $k =~ /[SDL]/;
    if ($k eq 'P' && $v eq '(') { return unless $end[$i]; $i = $end[$i] + 1 }
    elsif ($k eq 'N' && !$kw{$v}) { $i++ } else { return }
    while ($i <= $#t) { my ($a, $b) = @{$t[$i]}; last if $a ne 'P';
      if ($b eq '(' || $b eq '[') { last unless $end[$i]; $i = $end[$i] + 1 }
      elsif ($b eq '.' || $b eq ':') { $i += 2 } else { last } }
    return $i };
  # what a text at token $i belongs to: the function called, or the table field
  my @ctx; { my @st; for my $i (0 .. $#t) { $ctx[$i] = $st[-1] || ''; next if $t[$i][0] ne 'P'; my $p = $t[$i][1];
      if ($close{$p}) { my $n = ''; $n = $t[$i-1][1] if $i && $t[$i-1][0] eq 'N' && $p ne '{'; $n = '' if $kw{$n};
        push @st, ($p eq '{' ? ($ctx[$i] && $ctx[$i] =~ /^(?:SetBackdrop)$/ ? $ctx[$i] : '{') : $p eq '[' ? "[$n" : $n) }
      elsif ($p =~ /^[\)\]\}]$/) { pop @st } } }
  my $upto = -1;
  for my $i (0 .. $#t) { next if $i < $upto; next if $i && $t[$i-1][0] eq 'P' && $t[$i-1][1] =~ /^(?:\.\.|\.|:)$/;
    my ($k, $v, $ln) = @{$t[$i]}; my $c = $ctx[$i];
    my $j = $operand->($i); next unless defined $j;
    my @p = ([$i, $j]);
    while ($j <= $#t && $t[$j][0] eq 'P' && $t[$j][1] eq '..') { my $n = $operand->($j + 1); last unless defined $n; push @p, [$j + 1, $n]; $j = $n }
    next unless grep { $t[$_->[0]][0] eq 'S' && $_->[1] == $_->[0] + 1 } @p;
    my $prev = $i ? $t[$i-1][1] : ''; my $next = $j <= $#t ? $t[$j][1] : '';
    next if $NO{$c} || $prev =~ /^(?:==|~=|<|>)$/ || $next =~ /^(?:==|~=)$/;
    next if $c =~ /^\[/ && $c !~ /^\[(?:T|L|pfQuest_Loc)$/;                       # x["key"], but T["text"]
    my $fmt = $c eq 'format';
    my $x = join '', map { my ($a, $b) = @$_; ($t[$a][0] eq 'S' && $b == $a + 1) ? do { my $q = $t[$a][1]; $q =~ s/%/%%/g if @p > 1 && !$fmt; $q } : '%s' } @p;
    my $w = $prev eq '=' && $i > 1 ? $t[$i-2][1] . '=' : $c;
    next if $w =~ /^(?:config|id|key|icon|tex|texture|event|kind|path|file|parent|page|ver|class|spell|font|sound|anchor|point|cat|slot|bgFile|edgeFile|sub|group)=$/;
    (my $plain = $x) =~ s/\|c[0-9a-fA-F]{8}|\|r|\|H.*?\|h|\\n|%[-\d.]*[a-z]/ /g;
    next unless $plain =~ /[A-Za-z][a-z]/ || $plain =~ /[A-Z]{3}/;
    next if $x =~ /\\\\|\.(?:tga|blp|mp3|wav|ttf|lua|dll)\b|%%[+\-*.()dsw]|\[%|\(\.[+*-]|^\^|\$$|^%[ds]$/ && $x !~ / .* .* /;
    next if $plain =~ /^\s*[A-Z0-9_]+\s*$/ && $plain =~ /_/;                       # EVENT_NAMES
    next if $plain =~ /^\s*[a-z0-9_:]+\s*$/ && $w !~ /^(?:SetText|AddLine|AddDoubleLine|Say|P|Print|AddMessage|\[T|\[L)$/;   # setting names
    next if $plain =~ /^\s*[A-Za-z]+[A-Z_][A-Za-z_0-9]*\s*$/ && $plain !~ / \S/ && $plain =~ /[a-z][A-Z].*[A-Z]|_/; # FrameNames
    print "$f:$ln\t$w\t$x\n";
  }
}
