#!/bin/zsh
# usage: multi <url> [count]
# Each run opens a new batch of Chrome windows and leaves earlier batches running.
# Profile directories already in use are skipped, so a second run does not attach
# to the first round or open a second window in the same profile.
URL="$1"; N="${2:-4}"

if [[ -z $URL || ! $N == <-> || $N -lt 1 ]]; then
  print -u2 'usage: multi <url> [count]'
  exit 1
fi

# Profile numbers already held by a running Chrome (or anything launched the same way).
typeset -A in_use
for dir in ${(f)"$(ps -axww -o command= | grep -oE '/tmp/chrome-profile-[0-9]+' | sort -u)"}; do
  [[ -n $dir ]] || continue
  name=${dir:t}
  in_use[${name#chrome-profile-}]=1
done

typeset -a picks
next=1
while (( ${#picks} < N )); do
  if [[ -z ${in_use[$next]} ]]; then
    picks+=($next)
  fi
  (( next++ ))
done

# Desktop bounds are left, top, right, bottom. Convert to origin + size.
read -r X0 Y0 X1 Y1 <<< "$(osascript -e 'tell application "Finder" to get bounds of window of desktop' | tr -d ',')"
SW=$(( X1 - X0 ))
SH=$(( Y1 - Y0 ))

# Grid: columns = ceil(sqrt(N)), rows = ceil(N / columns)
COLS=$(awk -v n="$N" 'BEGIN{c=int(sqrt(n)); if(c*c<n)c++; print c}')
ROWS=$(( (N + COLS - 1) / COLS ))
TOP=25   # leave room for the macOS menu bar
W=$(( SW / COLS ))
H=$(( (SH - TOP) / ROWS ))

slot=0
for profile in $picks; do
  col=$(( slot % COLS ))
  row=$(( slot / COLS ))
  open -na "Google Chrome" --args \
    --user-data-dir="/tmp/chrome-profile-$profile" \
    --no-first-run --no-default-browser-check \
    --window-position=$(( X0 + col * W )),$(( Y0 + TOP + row * H )) \
    --window-size=$W,$H \
    --new-window "$URL"
  (( slot++ ))
  sleep 0.5
done

print -r -- "opened profiles: ${picks[*]}"
