#!/bin/bash
cd /tmp/claude-1000/-data4-ex-cc-toy-AI-idea/5c051d32-b1e4-4265-9e82-b6c5df9fb9ce/scratchpad
export -f dl 2>/dev/null
dl() {
  url="$1"
  f="msgs/$(echo "$url" | md5sum | cut -c1-12).html"
  [ -s "$f" ] && return 0
  curl -sS -m 30 --retry 4 --retry-delay 3 --retry-all-errors \
    -A "Mozilla/5.0 (research; cypherpunk-archive-curation)" "$url" -o "$f" 2>/dev/null
  # delete if we got an error page / empty
  [ -s "$f" ] || rm -f "$f"
}
export -f dl
cat fetch_list.txt | xargs -P 4 -I {} bash -c 'dl "$@"' _ {}
echo "DONE. Non-empty files: $(find msgs -type f -size +0c | wc -l)"
