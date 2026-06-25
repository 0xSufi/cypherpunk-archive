#!/bin/bash
# Extract every complete list message whose From: header matches a regex.
# Single awk pass over ALL dump files (OUT truncated once, then appended) so
# multi-year extractions are NOT clobbered per-year.
#
# Usage: extract_posts.sh OUT_FILE  FROM_REGEX  dump1.txt [dump2.txt ...]
#   e.g. extract_posts.sh threads/assange.txt 'proff@|assange' dumps/cyp-19{95,96,97,98}.txt
#        extract_posts.sh threads/gmx.txt     '@gmx\.net'      dumps/cyp-1997.txt dumps/cyp-1998.txt
set -e
OUT="$1"; RX="$2"; shift 2
awk -v RX="$RX" '
  function flush(){ if(isA && nb>0){ for(i=0;i<nb;i++) print buf[i] > OUT; print "" > OUT } }
  { sub(/\r$/,"") }
  /^From cypherpunks@MHonArc\.venona/ { flush(); nb=0; isA=0; buf[nb++]=$0; next }
  { buf[nb++]=$0; if ($0 ~ /^From:/ && tolower($0) ~ RX) isA=1 }
  END { flush() }
' OUT="$OUT" "$@"
echo "extracted $(grep -c '^From cypherpunks@MHonArc' "$OUT") messages -> $OUT"
