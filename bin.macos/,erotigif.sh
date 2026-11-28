#!/opt/homebrew/bin/zsh
set -euo pipefail
setopt extendedglob

print -- ${(l:$(tput cols)::*:)${:-}}
require_host elvis
echo "Syncing erotigifs to the cdn and updating index"

src=~/Documents/erotigif
out=$src/erotigif.json
thumbs=$src/thumbs

files=( $src/*.mp4(N.on:t) )   # :t = alleen de bestandsnaam
jq -n '$ARGS.positional' --args $files > $out.tmp && mv $out.tmp $out
echo "${#files} videos in $out"

# create thumbnails for erotigifs
echo "Creating thumbnails for erotigifs in $src"
mkdir -p "$thumbs"
width=256          # thumbnail width, height follows aspect ratio
height=360
pos=0.10           # grab frame at 10% of the duration
made=0 skipped=0 failed=0
cd "$src" || { echo "Can't cd to $src"; exit 1; }
for f in (^*\ <->).(#i)mp4(N); do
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

# Sync erotigifs to the local cdn
rsync -avz  --exclude='.DS_Store' --chmod=D755,F644 \
  $src janpaul@home.elidon.net:/home/www/cdn

# Sync to vercel blob storage
sync_dir=~/code/vercel-blob-sync
node --env-file=$sync_dir/.env.local $sync_dir/blob-sync.ts $src --prefix=erotigif "$@"
node --env-file=$sync_dir/.env.local $sync_dir/blob-sync.ts $thumbs --prefix=erotigif/thumbs "$@"

#
# Create m3u playlist
#
~/code/dotfiles/bin.macos/,play-erotigif.sh refresh

echo
