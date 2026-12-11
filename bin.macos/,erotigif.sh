#!/opt/homebrew/bin/zsh

require_host SaintVitusDance

set -euo pipefail
setopt extendedglob

print -- ${(l:$(tput cols)::*:)${:-}}

# Dit script voegt alleen toe. Lokaal staat maar een deel van de videos,
# dus --delete zou de CDN leeghalen.
if (( ${@[(I)--delete]} )); then
  echo "--delete is hier niet toegestaan"
  exit 1
fi

echo "Syncing erotigifs to the cdn and updating index"

src=~/Downloads/erotigif      # werkmap, wordt opgeruimd
icloud=~/Documents/erotigif   # complete collectie
thumbs=$src/thumbs
out=$src/erotigif.json

mkdir -p $icloud $thumbs
cd $src

# Staat het veilig in iCloud? Evicted placeholder = al geüpload,
# anders moet de kopie even groot zijn als het origineel.
safe_in_icloud() {
  [[ -e $icloud/${1:h}/.${1:t}.icloud ]] && return 0
  [[ -f $icloud/$1 && $(stat -f %z -- $1) == $(stat -f %z -- $icloud/$1) ]]
}

#
# 1. Nieuwe videos naar iCloud (nooit overschrijven)
#
copied=0
for f in (^*\ <->).(#i)mp4(N.); do
  safe_in_icloud $f && continue
  cp -n "$f" "$icloud/$f" && ((++copied))
done
echo "$copied new videos copied to iCloud"

#
# 2. Index uit iCloud bouwen, inclusief evicted placeholders
#
files=( $icloud/(^*\ <->).(#i)mp4(|.icloud)(N.D:t) )
files=( ${(ou)${${files#.}%.icloud}} )   # .abc.mp4.icloud → abc.mp4, sorteren, uniek
jq -n '$ARGS.positional' --args $files > $out.tmp && mv $out.tmp $out
echo "${#files} videos in $out"

#
# 3. Thumbnails voor wat lokaal staat
#
echo "Creating thumbnails in $thumbs"
width=256
height=360
pos=0.10           # frame op 10% van de duur
made=0 skipped=0 failed=0

for f in (^*\ <->).(#i)mp4(N.); do
  jpeg="$thumbs/${f:r}.jpg"
  if [[ -f $jpeg ]]; then ((++skipped)); continue; fi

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

#
# 4. Naar de eigen CDN (geen --delete: alleen toevoegen)
#
rsync -avz --exclude='.DS_Store' --chmod=D755,F644 \
  $src janpaul@home.elidon.net:/home/www/cdn

#
# 5. Naar Vercel Blob. scanLocal is recursief, dus thumbs/ en de json gaan mee.
#
sync_dir=~/code/vercel-blob-sync
node --env-file=$sync_dir/.env.local $sync_dir/blob-sync.ts $src --prefix=erotigif "$@"

#
# 6. Downloads opruimen: alleen wat veilig in iCloud staat en een thumb heeft.
#    Thumbs blijven lokaal staan (klein, en de enige kopie buiten de CDN's).
#
removed=0 kept=0
for f in (^*\ <->).(#i)mp4(N.); do
  if ! safe_in_icloud $f; then ((++kept)); continue; fi
  [[ -f $thumbs/${f:r}.jpg ]] || { ((++kept)); continue }
  rm -- $f && ((++removed))
done
rm -f $out
echo "Cleanup: $removed removed, $kept kept"

echo