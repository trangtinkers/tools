#!/usr/bin/env bash
# Make a Markdown note for one YouTube video by rendering a Knap template
# (https://knap.md) with defuddle's data (title, transcript, ...) and yt-dlp's
# full description and upload date.
#
# Usage: ./yt-note.sh <video-url> <note.md>
#   TEMPLATE   template to render (default: templates/wildberger.md)
#   LANG_CODE  preferred transcript language (default: en)
#
# Requires: yt-dlp, node/npx (defuddle and knap are run via npx).

set -euo pipefail
url="$1"
out="$2"
template="${TEMPLATE:-$(dirname "$0")/templates/wildberger.md}"

# First line: upload date. The rest: the description.
{ read -r published; description=$(cat); } < <(
  yt-dlp --no-update --skip-download --print "%(upload_date>%Y-%m-%d)s" --print description "$url")

# --set values override defuddle's own (its description is truncated).
npx -y defuddle parse "$url" --markdown --json --lang "${LANG_CODE:-en}" \
  | npx -y knap render "$template" --data - \
      --set source="$url" --set published="$published" --set description="$description" \
      -o "$out"
