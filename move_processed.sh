#!/usr/bin/env bash
set -euo pipefail

# move_processed.sh
# Usage: move_processed.sh [--once] [progress_dir] [videos_dir]
# Moves MP4 files from progress to videos when they are no longer being written.
# Modes:
#  --once : check files once and exit (useful for one-shot invocation)
#  (no flag) : run as a watcher loop and continuously move stable files.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODE="loop"
if [ "${1:-}" = "--once" ]; then
  MODE="once"
  shift
fi

OUT_DIR="${1:-$SCRIPT_DIR/progress}"
VIDEOS_DIR="${2:-$SCRIPT_DIR/videos}"
SLEEP_SECS=${SLEEP_SECS:-5}

mkdir -p "$OUT_DIR" "$VIDEOS_DIR"

process_files() {
  shopt -s nullglob
  for f in "$OUT_DIR"/*.mp4; do
    [ -e "$f" ] || continue
    size1=$(stat -c%s "$f" 2>/dev/null || echo 0)
    sleep "$SLEEP_SECS"
    size2=$(stat -c%s "$f" 2>/dev/null || echo 0)
    if [ "$size1" -eq "$size2" ] && [ "$size1" -gt 0 ]; then
      base=$(basename "$f")
      dest="$VIDEOS_DIR/$base"
      echo "Moving $base -> $dest"
      if mv -n "$f" "$dest"; then
        echo "Moved $base -> $dest"
        echo "File available in videos: $dest"
      else
        echo "Failed to move $f"
      fi
    fi
  done
}

echo "Mover mode: $MODE; progress=$OUT_DIR videos=$VIDEOS_DIR"

if [ "$MODE" = "once" ]; then
  process_files
  exit 0
fi

while true; do
  process_files
  sleep 1
done
