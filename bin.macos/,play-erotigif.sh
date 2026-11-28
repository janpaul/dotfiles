#!/opt/homebrew/bin/zsh

zmodload zsh/mathfunc

refresh=0

for arg in "$@"; do
  case $arg in
    refresh) refresh=1 ;;
    *)
  esac
done

VIDEOS_DIR="$HOME/Documents/erotigif"
PLAYLIST="$HOME/.erotigif-playlist.m3u"
MIN_PLAY_SECONDS=10
ENV_FILE="${0:A:h:h}/.env"

if (( refresh )); then
  echo "refreshing $source_name playlist..."
  rm -f "$PLAYLIST"
fi

draw_progress() {
  local current=$1
  local total=$2
  local width=$(( $(tput cols) - 10 ))
  local percent=$(( current * 100 / total ))
  local filled=$(( width * current / total ))
  local empty=$(( width - filled ))

  printf "\r["
  printf "%0.s#" $(seq 1 $filled) 2>/dev/null
  printf "%0.s-" $(seq 1 $empty) 2>/dev/null
  printf "] %3d%%" "$percent"
  tput el
}

# Enable the following to re-build the playlist
# rm -f "$PLAYLIST"

if [ -f "$ENV_FILE" ]; then
  set -a
  # shellcheck disable=SC1090
  source "$ENV_FILE"
  set +a
fi


if [ ! -e "$PLAYLIST" ]; then
  touch "$PLAYLIST"
  print -r -- "#EXTM3U" > "$PLAYLIST"

  printf "\n doing erotigif videos"
  files=("${(@f)$(find "$VIDEOS_DIR" -maxdepth 1 -type f -iname "*.mp4")}")
  total=${#files[@]}
  count=0

  for filepath in "${files[@]}"; do
    ((count++))

    duration=$(ffprobe -v error -show_entries format=duration -of default=noprint_wrappers=1:nokey=1 "$filepath")
    [ -z "$duration" ] && duration=0

    if (( duration > 0 && duration < MIN_PLAY_SECONDS )); then
      repeats=$(( int(ceil(MIN_PLAY_SECONDS / duration)) - 1 ))
      print -r -- "#EXTVLCOPT:input-repeat=$repeats" >> "$PLAYLIST"
    fi

    print -r -- "$filepath" >> "$PLAYLIST"
    draw_progress "$count" "$total"
  done
fi

# only play videos when refresh is not requested, otherwise just refresh the playlist and exit
if [ "$refresh" -eq 0 ]; then
  # make sure the Mac does not go to sleep while playing videos
  caffeinate -d -i -w $$ &

  open -a VLC --args  \
    --fullscreen \
    --random \
    --loop \
    --no-video-title-show --no-osd --no-video-deco --mouse-hide-timeout=0 --video-on-top \
    --avcodec-hw=any \
    --no-audio \
    --video-filter=adjust --contrast=1.15 --brightness=1.05 --gamma=1.1 \
    "$PLAYLIST"
  fi
