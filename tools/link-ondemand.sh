#!/bin/sh
# UpsiUI: tools/Link-OnDemand.ps1 for Linux and Mac. The languages and the chat translator are small add-ons inside UpsiUI
# (ondemand/UpsiUI_*); the game only sees direct children of Interface/AddOns, so each gets a link there. A folder of that
# name that is not ours is left alone; where links are not possible (exFAT, NTFS drives) the files are copied.
# Run by the Octo Installer (install-linux.sh) and its "Play OctoWoW.sh"; by hand:  sh tools/link-ondemand.sh
#   --check  only says what would change     --changes  says nothing when all is in place
check=0; changes=0
for a in "$@"; do case "$a" in --check) check=1 ;; --changes) changes=1 ;; esac; done
root=$(cd "$(dirname "$0")/.." && pwd) || exit 1
addons=$(dirname "$root")
bad=0; all=0; new=0
for d in "$root"/ondemand/UpsiUI_*/; do
  d=${d%/}; n=${d##*/}; to="$addons/$n"; link="$(basename "$root")/ondemand/$n"
  [ -f "$d/$n.toc" ] || continue
  all=$((all + 1))
  if [ -L "$to" ]; then
    [ "$(readlink "$to")" = "$link" ] && continue
    new=$((new + 1))
    if [ $check = 1 ]; then echo "$n: the link would be renewed."; continue; fi
    rm "$to" || { bad=1; continue; }   # (only the link goes, never what it points to)
  elif [ -e "$to" ]; then
    if ! grep -q '^## Author: Bdot89' "$to/$n.toc" 2>/dev/null; then echo "$n: another folder has that name - left as it is."; bad=1; continue; fi
    old=0
    for f in "$d"/*; do
      cmp -s "$f" "$to/${f##*/}" && continue
      old=1; [ $check = 1 ] || cp "$f" "$to/" || bad=1
    done
    [ $old = 1 ] && { new=$((new + 1)); [ $check = 1 ] && echo "$n: would be brought up to date." || echo "$n: brought up to date."; }
    continue
  else
    new=$((new + 1))
    if [ $check = 1 ]; then echo "$n: would be added."; continue; fi
  fi
  if ln -s "$link" "$to" 2>/dev/null || { rm -f "$to" 2>/dev/null; mkdir -p "$to" && cp "$d"/* "$to/"; }; then echo "$n: added."
  else echo "$n: could not be added (no room, or no right to write there)."; bad=1; fi
done
[ $new = 0 ] && [ $bad = 0 ] && [ $changes = 0 ] && echo "Languages and chat translator: all $all are in place."
exit $bad
