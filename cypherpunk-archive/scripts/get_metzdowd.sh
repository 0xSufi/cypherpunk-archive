#!/bin/bash
# Pull the full metzdowd Cryptography list archive (where Satoshi announced Bitcoin).
cd /data4/ex-cc/toy-AI-idea/cypherpunk-archive/bitcoin-genesis
mkdir -p cryptography-list
BASE="https://www.metzdowd.com/pipermail/cryptography"
curl -sS -m 60 -A "Mozilla/5.0" "$BASE/" 2>/dev/null \
  | grep -oE '[0-9]{4}-[A-Za-z]+\.txt\.gz' | sort -u > months.txt
echo "months to fetch: $(wc -l < months.txt)"
dl(){ f="$1"; o="cryptography-list/$f"; [ -s "$o" ] && return
  curl -sSL -m 60 --retry 3 --retry-delay 2 -A "Mozilla/5.0" "https://www.metzdowd.com/pipermail/cryptography/$f" -o "$o" 2>/dev/null
  [ -s "$o" ] || rm -f "$o"; }
export -f dl
cat months.txt | xargs -P 6 -I {} bash -c 'dl "$@"' _ {}
echo "downloaded: $(ls cryptography-list/*.txt.gz 2>/dev/null | wc -l)"
gunzip -kf cryptography-list/*.txt.gz 2>/dev/null
echo "gunzipped txt: $(ls cryptography-list/*.txt 2>/dev/null | wc -l), size: $(du -sh cryptography-list | cut -f1)"
echo "METZDOWD-DONE"
