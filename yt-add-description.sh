#!/usr/bin/env bash
# Add a YouTube video's description (summary + timestamps, without the trailing
# block of links) to Markdown notes made by yt-playlist-defuddle.sh.
#
# For each note, reads the video URL from the `source:` frontmatter field,
# fetches the description with yt-dlp and keeps it only up to the first line of
# asterisks (*******) or the first line containing a link: on channels like
# Wildberger's that is where the summary/chapters end and the links begin.
# The kept text goes in a "## Description" section just before "## Transcript",
# replacing defuddle's truncated <meta> description, and its first paragraph
# becomes the frontmatter `description:`.
#
# Usage: ./yt-add-description.sh [-f] <note.md | folder>...
#   -f  redo notes that already have a "## Description" section
#
# Requires: yt-dlp.

set -euo pipefail

FORCE=0
if [[ "${1:-}" == "-f" ]]; then FORCE=1; shift; fi
[[ $# -gt 0 ]] || { echo "Usage: $0 [-f] <note.md | folder>..."; exit 1; }
command -v yt-dlp >/dev/null || { echo "yt-dlp not found (brew install yt-dlp)"; exit 1; }
DELAY="${DELAY:-1}"   # seconds between requests, to be gentle with YouTube

# Keep the description up to the separator / first link; drop trailing blanks.
trim_description() {
  awk '
    /^[[:space:]]*\*\*\*+[[:space:]]*$/ || /https?:\/\// { exit }
    { sub(/[[:space:]]+$/, ""); lines[++n] = $0 }
    END {
      while (n > 0 && lines[n] == "") n--
      for (i = 1; i <= n; i++) print lines[i]
    }'
}

# Rewrite one note: frontmatter description = first paragraph (one line,
# <= 200 chars); body between the video embed and "## Transcript" (or an
# existing "## Description" section) = the trimmed description.
add_description() {
  local file="$1" desc="$2" summary
  summary=$(printf '%s\n' "$desc" | awk 'NF == 0 { exit } { print }' \
            | tr '\n\r\t' '   ' | tr -s ' ' | sed 's/^ *//; s/ *$//' | cut -c1-200)
  summary=${summary//\\/\\\\}
  summary=${summary//\"/\\\"}
  DESC="$desc" SUMMARY="$summary" awk '
    BEGIN { desc = ENVIRON["DESC"]; summary = ENVIRON["SUMMARY"] }
    NR == 1 && $0 == "---" { infm = 1; print; next }
    infm && $0 == "---" { infm = 0; print; next }
    infm && /^description:/ { if (summary != "") print "description: \"" summary "\""; next }
    infm { print; next }
    # Body: drop everything between the embed and "## Transcript".
    !embed && /^!\[\]\(/ { embed = 1; print; skip = 1; next }
    $0 == "## Transcript" {
      if (!done) { print "\n## Description\n\n" desc "\n"; done = 1 }
      skip = 0; print; next
    }
    skip { next }
    { print }
    END { if (!done) print "\n## Description\n\n" desc }
  ' "$file" > "$file.tmp" && mv "$file.tmp" "$file"
}

FILES=()
for arg in "$@"; do
  if [[ -d "$arg" ]]; then
    while IFS= read -r f; do FILES+=("$f"); done < <(find "$arg" -maxdepth 1 -name '*.md' | sort)
  else
    FILES+=("$arg")
  fi
done

ok=0; skipped=0; failed=0
for file in "${FILES[@]}"; do
  name=$(basename "$file")
  [[ -f "$file" ]] || { echo "   ! not a file: $file"; ((failed++)) || true; continue; }
  url=$(awk 'NR > 1 && $0 == "---" { exit } /^source:/ { sub(/^source:[[:space:]]*/, ""); gsub(/"/, ""); print; exit }' "$file")
  if [[ "$url" != *youtube.com/* && "$url" != *youtu.be/* ]]; then
    echo "skip (no YouTube source): $name"; ((skipped++)) || true; continue
  fi
  if [[ $FORCE -eq 0 ]] && grep -qx '## Description' "$file"; then
    echo "skip (has description): $name"; ((skipped++)) || true; continue
  fi

  echo "$name"
  if ! raw=$(yt-dlp --no-update --skip-download --print "%(description)s" "$url" 2>/dev/null); then
    echo "   ! failed to fetch: $url"; ((failed++)) || true; continue
  fi
  [[ "$raw" == "NA" ]] && raw=""
  desc=$(printf '%s\n' "$raw" | trim_description)
  if [[ -z "$desc" ]]; then
    echo "   ! empty description"; ((failed++)) || true; continue
  fi
  add_description "$file" "$desc"
  ((ok++)) || true
  sleep "$DELAY"
done

echo "Done. updated=$ok skipped=$skipped failed=$failed"
[[ $failed -eq 0 ]]
