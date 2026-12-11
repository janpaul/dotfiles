#!/opt/homebrew/bin/zsh

require_host SaintVitusDance

set -euo pipefail
setopt extendedglob

zparseopts -D -E n:=opt_n     # -n <aantal>: max thumbnails per run
limit=${opt_n[2]:-0}          # 0 = no no, no no no no, no no there's no limit

print -- ${(l:$(tput cols)::*:)${:-}}
echo "Doing xvideos"

src=~/Downloads/xvideos       # werkmap, mag je opruimen
icloud=~/Documents/xvideos    # complete collectie
thumbs=$src/thumbs
out=$src/xvideos.json

mkdir -p $thumbs $icloud/thumbs
cd $src

# Staat het in iCloud? Ook als evicted placeholder (.naam.icloud)
in_icloud() { [[ -e $icloud/$1 || -e $icloud/${1:h}/.${1:t}.icloud ]] }

#
# 1. Renamen naar md5-hash (alleen bestanden die >2 min niet gewijzigd zijn)
#
for f in (#i)*.(gif|mp4|mov|webm)(N.mm+2); do
  [[ $f =~ '^[0-9a-f]{24}\.(gif|mp4|mov|webm)$' ]] && continue

  hash=$(md5 -q "$f")
  new=${hash[1,24]}.${${f:e}:l}

  if [[ -e $new ]]; then
    if cmp -s -- "$f" "$new"; then
      echo "Duplicate → removed: $f"; rm -- "$f"
    else
      echo "⚠️  Hash collision, nothing done: $f vs $new" >&2
    fi
  else
    echo "Renamed: $f -> $new"; mv -n -- "$f" "$new"
  fi
done

#
# 2. Nieuwe videos naar iCloud (nooit overschrijven, nooit iets downloaden)
#
copied=0 known=0
for f in [0-9a-f](#c24).(gif|mp4|mov|webm)(N.); do
  if in_icloud $f; then ((++known)); continue; fi
  cp -n -- "$f" "$icloud/$f" && ((++copied))
done
echo "iCloud: $copied copied, $known already there"

#
# 3. Thumbnails voor wat lokaal staat
#
echo
echo "Creating thumbnails in $thumbs"
width=640
height=360
pos=0.10           # frame op 10% van de duur
made=0 skipped=0 failed=0

for f in (^*\ <->).(#i)mp4(N); do
  jpeg="$thumbs/${f:r}.jpg"
  if [[ -f $jpeg ]]; then ((++skipped)); continue; fi
  (( limit && made + failed >= limit )) && break

  dur=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$f" 2>/dev/null)
  [[ $dur == [0-9.]## ]] || dur=0
  ss=$(( dur > 0 ? dur * pos : 5 ))

  if ffmpeg -nostdin -v error -ss "$ss" -i "$f" -frames:v 1 \
       -vf "split[a][b];[a]scale=${width}:${height}:force_original_aspect_ratio=increase,crop=${width}:${height},boxblur=20:2,eq=brightness=-0.15[bg];[b]scale=${width}:${height}:force_original_aspect_ratio=decrease[fg];[bg][fg]overlay=(W-w)/2:(H-h)/2" \
       "$jpeg"; then
    echo "✓ $jpeg"; ((++made))
  else
    echo "✗ $f"; rm -f "$jpeg"; ((++failed))
  fi
done
echo "Done: $made made, $skipped skipped, $failed failed"

# Thumbs ook naar iCloud, zodat die de complete set blijft
for j in $thumbs/*.jpg(N:t); do
  in_icloud thumbs/$j || cp -- "$thumbs/$j" "$icloud/thumbs/"
done

#
# 5. Index uit iCloud, inclusief evicted placeholders, nieuwste eerst
#
echo
echo "Syncing xvideos to the cdn and updating index"
files=( $icloud/(#i)*.mp4(|.icloud)(N.D.om:t) )
files=( ${(u)${${files#.}%.icloud}} )   # .abc.mp4.icloud → abc.mp4
jq -n '$ARGS.positional' --args $files > $out.tmp && mv $out.tmp $out
echo "${#files} videos in $out"

#
# 6. Naar de CDN (geen --delete: alleen toevoegen)
#
rsync -avz --exclude='.DS_Store' --chmod=D755,F644 \
  $src janpaul@home.elidon.net:/home/www/cdn

#
# 7. Downloads opruimen: alleen wat veilig in iCloud staat en een thumb heeft
#
safe_in_icloud() {
  [[ -e $icloud/${1:h}/.${1:t}.icloud ]] && return 0      # evicted = al geüpload
  [[ -f $icloud/$1 && $(stat -f %z -- $1) == $(stat -f %z -- $icloud/$1) ]]
}

removed=0 kept=0
for f in [0-9a-f](#c24).(gif|mp4|mov|webm)(N.); do
  if ! safe_in_icloud $f; then ((++kept)); continue; fi
  if [[ $f == *.mp4 && ! -f $thumbs/${f:r}.jpg ]]; then ((++kept)); continue; fi
  rm -- $f && ((++removed))
done

 # Thumbs alleen weg als de video weg is en de thumb in iCloud staat
for j in $thumbs/*.jpg(N); do
  [[ -e ${j:t:r}.mp4 ]] && continue
  safe_in_icloud thumbs/${j:t} && rm -- $j
done
rm $out
echo "Cleanup: $removed removed, $kept kept"

echo