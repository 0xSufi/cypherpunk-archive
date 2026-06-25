#!/bin/bash
cd /tmp/claude-1000/-data4-ex-cc-toy-AI-idea/5c051d32-b1e4-4265-9e82-b6c5df9fb9ce/scratchpad
OUT=/data4/ex-cc/toy-AI-idea/cypherpunk-archive/messages
mkdir -p "$OUT"

# Build md5(URL) -> relative venona path, replicating fetch.sh's "echo \"$url\" | md5sum | cut -c1-12"
awk '/msg[0-9]+\.html/{print "https://web.archive.org/web/" $1 "id_/" $2}' venona_cdx.txt > all_urls.txt
> md5map.txt
while IFS= read -r u; do
  m=$(echo "$u" | md5sum | cut -c1-12)
  rel=$(echo "$u" | sed -E 's#.*/archive/##')
  printf '%s\t%s\n' "$m" "$rel"
done < all_urls.txt > md5map.txt
echo "Mapping entries: $(wc -l < md5map.txt)"

# Emit src<TAB>dest for every cached file that maps, via single awk pass
ls msgs/*.html 2>/dev/null | sed 's#.*/##; s#\.html$##' > have_md5.txt
awk -F'\t' 'NR==FNR{rel[$1]=$2; next} ($1 in rel){print "msgs/"$1".html\t"rel[$1]}' md5map.txt have_md5.txt > copyplan.txt
echo "Files to copy: $(wc -l < copyplan.txt)  (unmapped: $(($(wc -l < have_md5.txt)-$(wc -l < copyplan.txt))))"

copied=0
while IFS=$'\t' read -r src rel; do
  d="$OUT/$(dirname "$rel")"
  mkdir -p "$d"
  cp "$src" "$OUT/$rel" && copied=$((copied+1))
done < copyplan.txt
echo "Copied: $copied"
echo "=== resulting tree (months) ==="
find "$OUT" -mindepth 2 -maxdepth 2 -type d | sort | while read m; do
  echo "  ${m#$OUT/}: $(find "$m" -name '*.html' | wc -l) messages"
done
echo "Total in project: $(find "$OUT" -name '*.html' | wc -l) messages, $(du -sh "$OUT" | cut -f1)"
