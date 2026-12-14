# tools

Small scripts I use day to day.

## yt-playlist-defuddle.sh

Bulk-extracts every video in a YouTube playlist to Markdown notes. Each note is made by `yt-note.sh` (below) from a [Knap](https://knap.md) template: frontmatter (title, author, published date, source), the video's description and a timestamped `## Transcript` section from [defuddle](https://github.com/kepano/defuddle). Works well for dropping a playlist into an Obsidian vault.

### Requirements

- [yt-dlp](https://github.com/yt-dlp/yt-dlp) — `brew install yt-dlp`
- Node.js (defuddle and knap run via `npx`, no install needed)

### Usage

```bash
./yt-playlist-defuddle.sh <playlist-url> [output-dir] [lang]
```

| Argument | Default | Description |
| --- | --- | --- |
| `playlist-url` | required | Any YouTube playlist URL |
| `output-dir` | `./<playlist title>` | Where the notes are written |
| `lang` | `en` | Preferred transcript language (BCP 47, e.g. `fr`, `ja`) |

Set `DELAY` to change the pause between videos (default 2 seconds):

```bash
DELAY=5 ./yt-playlist-defuddle.sh "https://www.youtube.com/playlist?list=..." "Notes/My Course"
```

### Behaviour

- Files are named `NNN - Video Title.md`, keeping playlist order.
- Safe to re-run: videos that already have a non-empty note are skipped, so an interrupted run picks up where it left off.
- Deleted and private videos are skipped.
- A failed video doesn't stop the run; any partial file is removed and the failure is counted in the summary.
- Set `TEMPLATE` to render the notes with another template.

## yt-note.sh

Makes one note for a YouTube video by rendering a Knap template with defuddle's data (title, author, transcript) plus yt-dlp's full description and upload date.

```bash
./yt-note.sh "https://www.youtube.com/watch?v=..." note.md
TEMPLATE=templates/other.md LANG_CODE=fr ./yt-note.sh "https://www.youtube.com/watch?v=..." note.md
```

The default template, [templates/wildberger.md](templates/wildberger.md), is for NJ Wildberger's lectures: it keeps the description's summary and timestamps and cuts it at the line of asterisks (or the first link) where his block of links begins. Check a template with `npx knap validate templates/wildberger.md`.

## yt-add-description.sh

Adds the video's description to existing notes (made before `yt-note.sh` existed): the summary and timestamps/chapters, without the block of links many channels put at the end. The description is cut at the first line of asterisks (`*******`) or the first line containing a link, and goes in a `## Description` section before `## Transcript`. Its first paragraph also replaces defuddle's truncated `description:` in the frontmatter.

```bash
./yt-add-description.sh ~/notes/My-Course          # every .md in a folder
./yt-add-description.sh -f "001 - Some video.md"   # -f: redo a note that already has one
```

Notes that already have a `## Description` are skipped unless you pass `-f`. Needs `yt-dlp`.

## grep-paragraphs.sh

Pulls every paragraph that mentions any of the given words out of a folder of Markdown files and writes them to one new Markdown file, grouped by source file. See [grep-paragraphs.md](grep-paragraphs.md) for options and examples.

```bash
./grep-paragraphs.sh -d ~/notes slice slicing
```

## spotify-podcast-transcript.js

A DevTools console snippet that saves the transcript of a Spotify podcast episode as a `.txt` file. Open the episode on open.spotify.com, show the transcript panel, and paste the script into the console. See [spotify-podcast-transcript.md](spotify-podcast-transcript.md) for a copy-to-clipboard variant, and [cleaning-transcripts-in-vim.md](cleaning-transcripts-in-vim.md) for four vim commands that strip the timestamps and join each speaker's lines into paragraphs.
