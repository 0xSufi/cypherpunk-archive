#!/bin/bash
# Pull the Free Haven Anonymity Bibliography (the academic descendant of the remailer work).
cd /data4/ex-cc/toy-AI-idea/cypherpunk-archive/anonbib
mkdir -p cache
BASE="https://www.freehaven.net/anonbib"
# bibliography pages
for p in date.html bib.html author.html topic.html anonbib.bib; do
  curl -sSL -m 60 --retry 2 -A "Mozilla/5.0" "$BASE/$p" -o "$p" 2>/dev/null
done
# every cached PDF linked from the date-ordered index
grep -oiE 'cache/[a-z0-9:._-]+\.pdf' date.html | sort -u > pdf_list.txt
echo "PDFs to fetch: $(wc -l < pdf_list.txt)"
dl(){ p="$1"; [ -s "$p" ] && return
  curl -sSL -m 90 --retry 2 --retry-delay 2 -A "Mozilla/5.0" "https://www.freehaven.net/anonbib/$p" -o "$p" 2>/dev/null
  head -c4 "$p" 2>/dev/null | grep -q '%PDF' || rm -f "$p"; }
export -f dl
cat pdf_list.txt | xargs -P 5 -I {} bash -c 'dl "$@"' _ {}
echo "PDFs stored: $(ls cache/*.pdf 2>/dev/null | wc -l), size: $(du -sh cache 2>/dev/null | cut -f1)"
echo "ANONBIB-DONE"
