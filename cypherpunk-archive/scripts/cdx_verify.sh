#!/bin/bash
cd /tmp/claude-1000/-data4-ex-cc-toy-AI-idea/5c051d32-b1e4-4265-9e82-b6c5df9fb9ce/scratchpad
awk '{print $2}' candidates_registered_domains.txt | grep -E '\.[a-z]{2,}$' | sort -u > cand_domains.txt
echo "Candidate domains to verify: $(wc -l < cand_domains.txt)"

verify() {
  d="$1"
  url="http://web.archive.org/cdx/search/cdx?url=$d&matchType=domain&fl=timestamp,statuscode&collapse=urlkey&limit=4000"
  resp=$(curl -sS -m 30 --retry 5 --retry-delay 3 --retry-all-errors -w $'\nHTTPCODE:%{http_code}' "$url" 2>/dev/null)
  rc=$?
  code=$(printf '%s' "$resp" | sed -n 's/^HTTPCODE://p' | tail -1)
  body=$(printf '%s' "$resp" | sed '/^HTTPCODE:/d')
  if [ "$rc" -ne 0 ] || [ "$code" != "200" ]; then
    printf '%s\tERR\t-\t-\t-\n' "$d"; return
  fi
  n=$(printf '%s' "$body" | grep -c .)
  if [ "$n" -gt 0 ]; then
    ts=$(printf '%s' "$body" | cut -c1-8 | sort)
    first=$(printf '%s' "$ts" | head -1)
    last=$(printf '%s' "$ts" | tail -1)
    ok=$(printf '%s' "$body" | awk '$2==200' | grep -c .)
    printf '%s\t%s\t%s\t%s\t%s\n' "$d" "$n" "$ok" "$first" "$last"
  else
    printf '%s\t0\t0\tNONE\tNONE\n' "$d"
  fi
}
export -f verify
echo -e "domain\tcaptures_capped\thttp200\tfirst\tlast" > cdx_scored.tsv
cat cand_domains.txt | xargs -P 3 -I {} bash -c 'verify "$@"' _ {} >> cdx_scored.tsv
echo "CDX-VERIFY-DONE."
echo "  archived: $(awk -F'\t' 'NR>1 && $2 ~ /^[0-9]+$/ && $2>0' cdx_scored.tsv | wc -l)"
echo "  truly-absent(NONE): $(awk -F'\t' 'NR>1 && $2==0' cdx_scored.tsv | wc -l)"
echo "  errored(retry): $(awk -F'\t' 'NR>1 && $2=="ERR"' cdx_scored.tsv | wc -l)"
