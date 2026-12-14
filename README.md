# tools

Small scripts I use day to day.

## yt-playlist-defuddle.sh

Bulk-extracts every video in a YouTube playlist to Markdown using [defuddle](https://github.com/kepano/defuddle). Each video becomes one note with YAML frontmatter (title, author, published date, source, description) and a timestamped `## Transcript` section. Works well for dropping a playlist into an Obsidian vault.

### Requirements

- [yt-dlp](https://github.com/yt-dlp/yt-dlp) — `brew install yt-dlp`
- Node.js (defuddle runs via `npx`, no install needed)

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
- Each note gets a `## Description` section from `yt-add-description.sh` (below).

## yt-add-description.sh

Adds the video's description to notes made by `yt-playlist-defuddle.sh`: the summary and timestamps/chapters, without the block of links many channels put at the end. The description is cut at the first line of asterisks (`*******`) or the first line containing a link, and goes in a `## Description` section before `## Transcript`. Its first paragraph also replaces defuddle's truncated `description:` in the frontmatter.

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
