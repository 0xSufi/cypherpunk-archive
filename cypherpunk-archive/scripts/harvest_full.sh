#!/bin/bash
# Harvest gems from the full plain-text cypherpunks corpus.
cd /data4/ex-cc/toy-AI-idea/cypherpunk-archive
DUMPS=dumps
OUT=harvest
mkdir -p "$OUT"
echo "### Corpus: $(cat $DUMPS/*.txt 2>/dev/null | wc -l) lines across $(ls $DUMPS/*.txt 2>/dev/null | wc -l) year-dumps"

# noise: mail infra, generic providers, the list's own hosts (keep toad.com though - it IS a gem)
EXCL='w3\.org|example\.(com|org)|localhost|\.(gif|jpg|jpeg|png|css|js|ico)([?#]|$)'

# 1) URLs (http/https/ftp/gopher)
grep -hoiE '(https?|ftp|gopher)://[a-z0-9._~%:/?#@!$&()*+,;=-]+' $DUMPS/*.txt 2>/dev/null \
  | sed -E 's/[).,;:"'\''<>]+$//' | grep -viE "$EXCL" > "$OUT/urls_raw.txt"
sed -E 's#^(https?|ftp|gopher)://([^/:]+).*#\2#' "$OUT/urls_raw.txt" | tr 'A-Z' 'a-z' \
  | sort | uniq -c | sort -rn > "$OUT/url_hosts.txt"

# 2) FTP/gopher hosts (era archive sites)
grep -hoiE '(ftp|gopher)://[a-z0-9.-]+' "$OUT/urls_raw.txt" | sed -E 's#^(ftp|gopher)://##' \
  | tr 'A-Z' 'a-z' | sort | uniq -c | sort -rn > "$OUT/ftp_gopher_hosts.txt"

# 3) Email domains
grep -hoiE '[a-z0-9._%+-]+@[a-z0-9.-]+\.[a-z]{2,}' $DUMPS/*.txt 2>/dev/null \
  | sed -E 's/.*@//' | tr 'A-Z' 'a-z' | grep -viE "$EXCL" \
  | sort | uniq -c | sort -rn > "$OUT/email_domains.txt"

# 4) Registered-domain rollup (urls + emails)
cat <(sed -E 's#^(https?|ftp|gopher)://([^/:]+).*#\2#' "$OUT/urls_raw.txt") \
    <(grep -hoiE '[a-z0-9._%+-]+@[a-z0-9.-]+\.[a-z]{2,}' $DUMPS/*.txt 2>/dev/null | sed -E 's/.*@//') \
  | tr 'A-Z' 'a-z' | grep -viE "$EXCL" \
  | awk -F. 'NF>=2{print $(NF-1)"."$NF}' | sort | uniq -c | sort -rn > "$OUT/registered_domains.txt"

# 5) Remailer/nym signal
cat "$OUT/email_domains.txt" "$OUT/url_hosts.txt" \
  | grep -iE 'remail|mix|anon|nym|alias\.net|hacktic|replay|obscura|gondolin|penet|cyberpass|infonex|jpunix|hacktic|cracker|winston|middle' \
  | awk '{print $2"\t"$1}' | sort -u > "$OUT/remailer_signal.txt"

echo "HARVEST-FULL-DONE"
echo "  url hosts:       $(wc -l < $OUT/url_hosts.txt)"
echo "  ftp/gopher:      $(wc -l < $OUT/ftp_gopher_hosts.txt)"
echo "  email domains:   $(wc -l < $OUT/email_domains.txt)"
echo "  registered doms: $(wc -l < $OUT/registered_domains.txt)"
