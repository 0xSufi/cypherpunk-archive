#!/bin/bash
# Fill the post-1998 gap: recover the cypherpunks-list messages the venona MHonArc
# archive preserved for 1999-2000 (cryptome cyp-YYYY dumps stop at 1998; 2001 is
# unrecoverable from venona; mail-archive's minder.net node only begins 2002).
#  - 2000-January (~996 msgs): from the Famicoman GitHub mirror (fast, no throttle)
#  - 1999 (~83) + 2000 Feb/Apr leftovers: from the Wayback Machine (gentle)
# Output: dumps/cyp-1999.txt, dumps/cyp-2000.txt (same format as the year dumps).
set -u
cd /data4/ex-cc/toy-AI-idea/cypherpunk-archive
RAW=content/venona-1999-2000/raw
mkdir -p "$RAW"
WB="http://web.archive.org"
GH_API="https://api.github.com/repos/Famicoman/cypherpunks-mailing-list-archives/contents/cypherpunks.venona.com/date"
GH_RAW="https://raw.githubusercontent.com/Famicoman/cypherpunks-mailing-list-archives/master/cypherpunks.venona.com/date"

# ---------- Part A: 2000-January from GitHub mirror ----------
echo "== 2000/01: listing GitHub mirror =="
: > "$RAW/gh_2000_01.list"
for pg in 1 2 3 4 5 6 7 8 9 10 11; do
  curl -sSL -m 30 "$GH_API/2000/01?per_page=100&page=$pg" 2>/dev/null \
    | grep -oE 'msg[0-9]+\.html' | sort -u >> "$RAW/gh_2000_01.list"
done
sort -u "$RAW/gh_2000_01.list" -o "$RAW/gh_2000_01.list"
echo "   files: $(wc -l < "$RAW/gh_2000_01.list")"
gh_fetch(){ f="$1"; o="content/venona-1999-2000/raw/date-2000-01-$f"
  [ -s "$o" ] && grep -q X-Body-of-Message "$o" && return 0
  curl -sSL -m 30 --retry 2 "https://raw.githubusercontent.com/Famicoman/cypherpunks-mailing-list-archives/master/cypherpunks.venona.com/date/2000/01/$f" -o "$o" 2>/dev/null
  grep -q X-Body-of-Message "$o" 2>/dev/null || rm -f "$o"; }
export -f gh_fetch
echo "== 2000/01: fetching from GitHub (-P8) =="
xargs -P 8 -I {} bash -c 'gh_fetch "$@"' _ {} < "$RAW/gh_2000_01.list"
echo "   stored: $(ls "$RAW"/date-2000-01-*.html 2>/dev/null | wc -l)"

# ---------- Part B: 1999 + 2000 leftovers from Wayback (gentle) ----------
wb_fetch(){ url="$1" ts="$2" out="$3"
  [ -s "$out" ] && grep -q X-Body-of-Message "$out" 2>/dev/null && return 0
  for a in 1 2 3 4; do
    code=$(curl -sSL -m 40 -A "Mozilla/5.0 (archive-research)" -w '%{http_code}' \
           "http://web.archive.org/web/${ts}id_/${url}" -o "$out" 2>/dev/null)
    grep -q X-Body-of-Message "$out" 2>/dev/null && { sleep 1; return 0; }
    sleep $((a*a*2))            # 2,8,18,32s backoff on throttle (HTTP 000/429)
  done
  rm -f "$out"; return 1; }
export -f wb_fetch

for SPEC in "1999:" "2000:01"; do
  Y="${SPEC%%:*}"; SKIP="${SPEC##*:}"
  echo "== $Y: Wayback CDX (skip month '$SKIP') =="
  curl -sSL -m 90 "$WB/cdx/search/cdx?url=cypherpunks.venona.com/date/$Y*&output=text&fl=original,timestamp,statuscode&collapse=urlkey&limit=50000" 2>/dev/null \
    | gawk -v skip="$SKIP" '$1 ~ /msg[0-9]+\.html$/ {
        m=""; if (match($1,/date\/[0-9]{4}\/([0-9]{2})\//,a)) m=a[1];
        if (skip!="" && m==skip) next; print $1"\t"$2"\t"m }' > "$RAW/wb_$Y.tsv"
  echo "   to fetch: $(wc -l < "$RAW/wb_$Y.tsv")"
  while IFS=$'\t' read -r url ts m; do
    n=$(echo "$url" | grep -oE 'msg[0-9]+'); echo "$url"$'\t'"$ts"$'\t'"$RAW/date-$Y-$m-$n.html"
  done < "$RAW/wb_$Y.tsv" \
  | xargs -P 3 -d '\n' -I {} bash -c 'IFS=$'"'"'\t'"'"' read -r u t o <<< "{}"; wb_fetch "$u" "$t" "$o"'
done
echo "   total raw stored: $(ls "$RAW"/date-*.html 2>/dev/null | wc -l)"

# ---------- convert ----------
echo "== converting MHonArc HTML -> plain-text dumps =="
python3 scripts/venona_to_text.py "$RAW" 1999 > dumps/cyp-1999.txt
python3 scripts/venona_to_text.py "$RAW" 2000 > dumps/cyp-2000.txt
echo "cyp-1999.txt: $(grep -c '^From cypherpunks@MHonArc' dumps/cyp-1999.txt) msgs"
echo "cyp-2000.txt: $(grep -c '^From cypherpunks@MHonArc' dumps/cyp-2000.txt) msgs"
echo "VENONA-9900-DONE"
