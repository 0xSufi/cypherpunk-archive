#!/bin/bash
cd /data4/ex-cc/toy-AI-idea/cypherpunk-archive
mkdir -p dumps
BASE="https://raw.githubusercontent.com/Famicoman/cypherpunks-mailing-list-archives/master/cryptome.org"
for y in 1992 1993 1994 1995 1996 1997 1998; do
  f="dumps/cyp-$y.txt"
  if [ -s "$f" ]; then echo "have $y ($(du -h "$f"|cut -f1))"; continue; fi
  echo "fetching $y ..."
  curl -sSL -m 900 --retry 4 --retry-delay 5 "$BASE/cyp-$y.txt" -o "$f"
  echo "  $y -> $(du -h "$f" 2>/dev/null | cut -f1)"
done
echo "DUMPS-READY"
echo "total: $(du -sh dumps | cut -f1), $(cat dumps/*.txt | wc -l) lines across $(ls dumps/*.txt | wc -l) years"
