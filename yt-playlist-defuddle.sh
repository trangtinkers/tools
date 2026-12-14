#!/usr/bin/env bash
# Bulk-extract every video in a YouTube playlist to Markdown notes.
# Each video becomes one note (frontmatter + description + transcript), made by
# yt-note.sh (same folder) from a Knap template: set TEMPLATE to use another.
#
# Usage: ./yt-playlist-defuddle.sh <playlist-url> [output-dir] [lang]
#   output-dir  defaults to ./<playlist title>
#   lang        preferred transcript language, e.g. en (default: en)
#
# Requires: yt-dlp, node/npx (defuddle and knap are run via npx).

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
DELAY="${DELAY:-2}"   # seconds between videos, to be gentle with YouTube

# ---- What the script does ---------------------------------------------------

main() {
  local playlist_url="${1:?Usage: $0 <playlist-url> [output-dir] [lang]}"
  local folder="${2:-./$(playlist_title "$playlist_url")}"
  LANG_CODE="${3:-en}"
  mkdir -p "$folder"

  echo "Fetching playlist entries..."
  local videos total
  videos=$(list_videos "$playlist_url")      # one line per video: position, id, title
  total=$(printf '%s\n' "$videos" | grep -c . || true)
  echo "Found $total videos -> $folder"

  # One note per video: <folder>/<NNN - Title>.md
  while IFS=$'\t' read -r position id title; do
    note="$folder/$(note_name "$position" "$title")"
    make_note "$id" "$title" "$note" "[$position/$total]"
  done <<< "$videos"

  echo "Done. extracted=$ok skipped=$skipped failed=$failed  ($folder)"
}

# ---- The steps --------------------------------------------------------------

# Print "position<TAB>id<TAB>title" for each video in the playlist.
list_videos() {
  yt-dlp --flat-playlist --print "%(playlist_index)s	%(id)s	%(title)s" "$1"
}

# The playlist's title, safe for a folder name.
playlist_title() {
  local title
  title=$(yt-dlp --flat-playlist --playlist-items 0 --print "%(playlist_title)s" "$1" 2>/dev/null | head -1 || true)
  [[ -z "$title" || "$title" == "NA" ]] && title="youtube-playlist"
  sanitize "$title"
}

# "8" + "Inverting 3x3 matrices | ..." -> "008 - Inverting 3x3 matrices ....md"
# (10# because yt-dlp pads positions as "08", which printf would read as octal.)
note_name() {
  printf '%03d - %s.md' "$((10#$1))" "$(sanitize "$2")"
}

# Write one video's note with yt-note.sh, unless the video is unavailable or
# the note already exists. Keeps count in $ok, $skipped and $failed.
ok=0; skipped=0; failed=0
make_note() {
  local id="$1" title="$2" note="$3" progress="$4"
  [[ -n "$id" ]] || return 0
  if [[ "$title" == "[Deleted video]" || "$title" == "[Private video]" ]]; then
    echo "$progress skip (unavailable): $id"; ((skipped++)) || true; return
  fi
  if [[ -s "$note" ]]; then
    echo "$progress exists, skipping: $title"; ((skipped++)) || true; return
  fi

  echo "$progress $title"
  if LANG_CODE="$LANG_CODE" "$SCRIPT_DIR/yt-note.sh" "https://www.youtube.com/watch?v=$id" "$note" 2>/dev/null \
       && [[ -s "$note" ]]; then
    ((ok++)) || true
  else
    echo "   ! failed: $id"; rm -f "$note"; ((failed++)) || true
  fi
  sleep "$DELAY"
}

# Make a string safe for a filename (strip / \ : * ? " < > | and trim).
sanitize() {
  printf '%s' "$1" | tr -d '/\\:*?"<>|' | tr -s ' ' | sed 's/^ *//; s/ *$//' | cut -c1-120
}

# ---- Run --------------------------------------------------------------------

command -v yt-dlp >/dev/null || { echo "yt-dlp not found (brew install yt-dlp)"; exit 1; }
command -v npx    >/dev/null || { echo "npx not found (install Node.js)"; exit 1; }
main "$@"
