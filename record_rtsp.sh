#!/usr/bin/env bash
set -euo pipefail

# record_rtsp.sh
# Configure RTSP_URL, OUT_DIR and VIDEOS_DIR directly inside this script (no positional arguments).
# Records an RTSP stream into 2-minute MP4 chunks inside the configured "progress" folder.
# Uses ffmpeg's segment muxer with timestamped names and copy-mode by default (no re-encode).


# Segment length in seconds (default 2 minutes)
SEGMENT_TIME=${SEGMENT_TIME:-120}


# Define RTSP URL and output folders here (edit these values directly) or
# override by exporting RTSP_URL in the environment before running.
# Example: RTSP_URL="rtsp://user:pass@camera/path"
# Note: this script honors an externally set $RTSP_URL; if not present it falls
# back to the default value below.
RTSP_URL="${RTSP_URL:-rtsp://YOUR_USERNAME:YOUR_PASSWORD@YOUR_CAMERA_IP:554/stream1}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUT_DIR="$SCRIPT_DIR/progress"
VIDEOS_DIR="$SCRIPT_DIR/videos"

# Audio handling: many cameras use pcm_alaw or other codecs that are not allowed
# inside an MP4 container. Set AUDIO_CODEC to "aac" to re-encode audio to AAC
# which is MP4-compatible. If your camera already provides MP4-friendly audio,
# set AUDIO_CODEC="copy" to avoid re-encoding.
AUDIO_CODEC=${AUDIO_CODEC:-aac}
AUDIO_BITRATE=${AUDIO_BITRATE:-128k}

mkdir -p "$OUT_DIR" "$VIDEOS_DIR"

echo "Recording from: $RTSP_URL"
echo "Chunks -> $OUT_DIR (segment time: ${SEGMENT_TIME}s)"

FFMPEG_ARGS=(
  -hide_banner
  -loglevel info
  -rtsp_transport tcp
  -i "$RTSP_URL"
  # copy video stream, re-encode or copy audio depending on AUDIO_CODEC
  -c:v copy
  -c:a "$AUDIO_CODEC"
  -b:a "$AUDIO_BITRATE"
  -map 0
  -f segment
  -segment_time "$SEGMENT_TIME"
  -segment_format mp4
  -reset_timestamps 1
  -strftime 1
  "$OUT_DIR/%Y%m%d_%H%M%S.mp4"
)

ffmpeg "${FFMPEG_ARGS[@]}" &
FFPID=$!

# Start the mover in background to continuously move completed files.
"$SCRIPT_DIR/move_processed.sh" "$OUT_DIR" "$VIDEOS_DIR" &
MOVER_PID=$!

trap 'echo "Stopping..."; kill "$FFPID" 2>/dev/null || true; kill "$MOVER_PID" 2>/dev/null || true; wait "$FFPID" 2>/dev/null || true; wait "$MOVER_PID" 2>/dev/null || true; exit 0' INT TERM

wait "$FFPID"
