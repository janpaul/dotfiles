#!/opt/homebrew/bin/zsh

setopt extendedglob

VIDEOS_DIR="$HOME/Documents/xvideos"
REJECT_DIR="$HOME/.xvideos-rejected"
MIN_TIME_SECONDS=14
MAX_TIME_SECONDS=120
MIN_RESOLUTION=480
PLAYLIST="$HOME/.xxx-xvideos-playlist.m3u"
WHITELIST="$HOME/.xvideos-whitelist"
CACHE="$HOME/.xxx-xvideos-probe-cache"
ENV_FILE="${0:A:h:h}/.env"

draw_progress() {
  local current=$1 total=$2
  local width=$(( ${COLUMNS:-80} - 10 ))
  local percent=$(( current * 100 / total ))
  local filled=$(( width * current / total ))
  local empty=$(( width - filled ))

  printf "\r[%s%s] %3d%%\e[K" "${(l:filled::#:)}" "${(l:empty::-:)}" "$percent"
}

# print a message on its own line, above the progress bar
log() {
  printf "\r\e[K%s\n" "$1"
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
  mkdir -p "$REJECT_DIR"

  typeset -A whitelisted
  if [ -f "$WHITELIST" ]; then
    for line in ${(f)"$(<$WHITELIST)"}; do
      [[ -z $line || $line == \#* ]] && continue
      whitelisted[${line%% *}]=1
    done
  fi

  typeset -A probe_cache
  if [ -f "$CACHE" ]; then
    for line in ${(f)"$(<$CACHE)"}; do
      probe_cache[${line%% *}]=${line#* }
    done
  fi

  files=( $VIDEOS_DIR/*.(#i)mp4(N) )
  total=${#files}
  (( total )) || { print "no videos found in $VIDEOS_DIR"; exit 1 }

  print "\n doing xvideos"
  count=0
  for filepath in $files; do
    ((count++))
    name=${filepath:t:r}

    if (( ${+whitelisted[$name]} )); then
#      log "📋 $name is whitelisted, skipping filtering"
      print -r -- "$filepath" >> "$PLAYLIST"
      draw_progress $count $total
      continue
    fi

    if (( ${+probe_cache[$name]} )); then
      parts=(${=probe_cache[$name]})
      duration_int=$parts[1] width=$parts[2] height=$parts[3]
    else
      probe=("${(@f)$(ffprobe -v error -select_streams v:0 \
        -show_entries stream=width,height:format=duration -of csv=p=0 "$filepath")}")
      # probe[1] = "1920,1080", probe[2] = "34.56"
      width=${probe[1]%,*}; height=${probe[1]#*,}
      duration_int=${probe[2]%.*}
      : ${duration_int:=0} ${width:=0} ${height:=0}
      print -r -- "$name $duration_int $width $height" >> "$CACHE"
    fi

    if (( duration_int >= MIN_TIME_SECONDS && duration_int <= MAX_TIME_SECONDS &&
          width >= MIN_RESOLUTION && height >= MIN_RESOLUTION )); then
      print -r -- "$filepath" >> "$PLAYLIST"
    else
      log "⚠️  Rejecting $filepath = ${duration_int}s (${width}x${height})"
      mv -- "$filepath" "$REJECT_DIR/"
    fi

    draw_progress $count $total
  done
  print
fi

[ -s "$PLAYLIST" ] || { print "no videos left after filtering"; exit 1 }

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
    --video-filter=adjust:sharpen --contrast=1.15 --brightness=1.05 --gamma=1.1 --sharpen-sigma=0.3 \
    "$PLAYLIST"
fi