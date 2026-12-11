#!/usr/bin/env zsh
# evict-icloud — lokale kopieën weg, bestanden blijven in iCloud

dirs=(
  ~/Documents/AIFF
  ~/Documents/"Dance Classics"
  ~/Documents/xvideos
  ~/Documents/erotigif
)

for dir in $dirs; do
  if [[ ! -d $dir ]]; then
    print -u2 "⚠️  bestaat niet: $dir"
    continue
  fi

  print "→ $dir  ($(du -sh $dir | cut -f1) lokaal)"
  n=0 fail=0

  for f in $dir/**/*(.N); do
    if brctl evict "$f" &>/dev/null; then
      (( n++ ))
    else
      (( fail++ ))
    fi
  done

  print "   $n ge-evict, $fail overgeslagen"
done