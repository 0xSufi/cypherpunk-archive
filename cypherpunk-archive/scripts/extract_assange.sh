#!/bin/bash
cd /data4/ex-cc/toy-AI-idea/cypherpunk-archive
mkdir -p threads
OUT=threads/julian-assange_all-posts.txt
IDX=threads/julian-assange_index.txt
: > "$OUT"

for y in 1995 1996 1997 1998; do
  awk '
    function flush() {
      if (isA && nb>0) { for(i=0;i<nb;i++) print buf[i] > OUT; print "" > OUT; cnt++ }
    }
    { sub(/\r$/,"") }
    /^From cypherpunks@MHonArc\.venona/ { flush(); nb=0; isA=0; buf[nb++]=$0; next }
    { buf[nb++]=$0; if ($0 ~ /^From:/ && tolower($0) ~ /proff@|assange/) isA=1 }
    END { flush(); print cnt }
  ' OUT="$OUT" dumps/cyp-$y.txt
done | awk '{s+=$1} END{print "  total messages extracted: " s}'

# Build a chronological index: Date | Subject
awk '
  function emit() { if (isA && d!="" ) printf "%-40s | %s\n", d, s }
  { sub(/\r$/,"") }
  /^From cypherpunks@MHonArc\.venona/ { emit(); isA=0; d=""; s=""; next }
  /^From:/ { if (tolower($0) ~ /proff@|assange/) isA=1 }
  /^Date:/ && d=="" { d=substr($0,7) }
  /^Subject:/ && s=="" { s=substr($0,10) }
  END { emit() }
' dumps/cyp-1995.txt dumps/cyp-1996.txt dumps/cyp-1997.txt dumps/cyp-1998.txt > "$IDX"

echo "  index entries: $(wc -l < "$IDX")"
echo "  output size:   $(du -h "$OUT" | cut -f1)"
echo "saved: $OUT"
echo "       $IDX"
