#!/opt/homebrew/bin/zsh

setopt extendedglob
zmodload zsh/mathfunc

VIDEOS_DIR="$HOME/Documents/erotigif"
PLAYLIST="$HOME/.xxx-erotigif-playlist.m3u"
CACHE="$HOME/.xxx-erotigif-probe-cache"
MIN_PLAY_SECONDS=10
ENV_FILE="${0:A:h:h}/.env"

draw_progress() {
  local current=$1 total=$2
  local width=$(( ${COLUMNS:-80} - 10 ))
  local percent=$(( current * 100 / total ))
  local filled=$(( width * current / total ))
  local empty=$(( width - filled ))

  printf "\r[%s%s] %3d%%\e[K" "${(l:filled::#:)}" "${(l:empty::-:)}" "$percent"
}

refresh=0
if [[ $1 == refresh ]]; then
  echo "refreshing playlist..."
  rm -f "$PLAYLIST"
  refresh=1
fi

if [ -f "$ENV_FILE" ]; then
  set -a
  # shellcheck disable=SC1090
  source "$ENV_FILE"
  set +a
fi

if [ ! -e "$PLAYLIST" ]; then
  typeset -A probe_cache
  if [ -f "$CACHE" ]; then
    for line in ${(f)"$(<$CACHE)"}; do
      probe_cache[${line%% *}]=${line#* }
    done
  fi

  files=( $VIDEOS_DIR/*.(#i)mp4(N) )
  total=${#files}
  (( total )) || { print "no videos found in $VIDEOS_DIR"; exit 1 }

  print -r -- "#EXTM3U" > "$PLAYLIST"
  print "\n doing erotigif videos"
  count=0

  for filepath in $files; do
    ((count++))
    name=${filepath:t:r}

    if (( ${+probe_cache[$name]} )); then
      duration=${probe_cache[$name]}
    else
      duration=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$filepath")
      : ${duration:=0}
      print -r -- "$name $duration" >> "$CACHE"
    fi

    if (( duration > 0 && duration < MIN_PLAY_SECONDS )); then
      repeats=$(( int(ceil(MIN_PLAY_SECONDS / duration)) - 1 ))
      print -r -- "#EXTVLCOPT:input-repeat=$repeats" >> "$PLAYLIST"
    fi

    print -r -- "$filepath" >> "$PLAYLIST"
    draw_progress $count $total
  done
  print
fi

# only play videos when refresh is not requested, otherwise just refresh the playlist and exit
if (( ! refresh )); then
  # make sure the Mac does not go to sleep while playing videos
  caffeinate -d -i -w $$ &

  open -a VLC --args \
    --fullscreen \
    --random \
    --loop \
    --no-video-title-show --no-osd --no-video-deco --mouse-hide-timeout=0 --video-on-top \
    --avcodec-hw=any \
    --no-audio \
    --video-filter=adjust --contrast=1.15 --brightness=1.05 --gamma=1.1 \
    "$PLAYLIST"
fi