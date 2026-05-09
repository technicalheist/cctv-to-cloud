#!/usr/bin/env bash
LOCAL_DIR="./videos"
REMOTE_BASE="/videos"

inotifywait -m -e close_write,moved_to --format '%w%f' "$LOCAL_DIR" | while read filepath; do
  if [[ -f "$filepath" ]]; then
    datefolder=$(date +"%Y-%m-%d")
    REMOTE_DIR="$REMOTE_BASE/$datefolder"
    mega-mkdir -p "$REMOTE_DIR" >/dev/null 2>&1
    mega-put "$filepath" "$REMOTE_DIR"
    if [[ $? -eq 0 ]]; then
      rm -f "$filepath"
    fi
  fi
done
