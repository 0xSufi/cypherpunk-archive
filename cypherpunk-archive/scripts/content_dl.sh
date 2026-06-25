#!/bin/bash
# Usage: content_dl.sh domain1 domain2 ...
# Downloads all deduped 200/text-html Wayback snapshots of each domain into the project.
ROOT=/data4/ex-cc/toy-AI-idea/cypherpunk-archive/content
SCR=/tmp/claude-1000/-data4-ex-cc-toy-AI-idea/5c051d32-b1e4-4265-9e82-b6c5df9fb9ce/scratchpad
mkdir -p "$ROOT"

dlsnap() {
  line="$1"; ddir="$2"
  ts=${line%%$'\t'*}; orig=${line#*$'\t'}
  h=$(printf '%s' "$orig" | md5sum | cut -c1-10)
  dest="$ddir/${ts}_${h}.html"
  [ -s "$dest" ] && return 0
  curl -sS -m 40 --retry 4 --retry-delay 3 --retry-all-errors \
    -A "Mozilla/5.0 (cypherpunk-archive)" "https://web.archive.org/web/${ts}id_/${orig}" -o "$dest" 2>/dev/null
  [ -s "$dest" ] || rm -f "$dest"
  printf '%s\t%s\t%s\n' "$ts" "$orig" "${ts}_${h}.html"
}
export -f dlsnap

for d in "$@"; do
  ddir="$ROOT/$d"; mkdir -p "$ddir"
  echo "### $d : listing captures..."
  curl -sS -m 60 --retry 4 --retry-delay 3 \
    "http://web.archive.org/cdx/search/cdx?url=$d&matchType=domain&output=text&fl=timestamp,original&filter=statuscode:200&filter=mimetype:text/html&collapse=digest&limit=6000" \
    2>/dev/null | sed $'s/ /\t/' > "$ddir/_captures.tsv"
  ncap=$(grep -c . "$ddir/_captures.tsv")
  echo "    $ncap unique snapshots -> fetching"
  # gentle concurrency
  cat "$ddir/_captures.tsv" | xargs -P 3 -I {} bash -c 'dlsnap "$@"' _ {} "$ddir" > "$ddir/_manifest.tsv" 2>/dev/null
  got=$(find "$ddir" -name '*.html' | wc -l)
  echo "    stored $got files, $(du -sh "$ddir" 2>/dev/null | cut -f1)"
done
echo "CONTENT-DL-DONE"
