#!/bin/bash
cd /tmp/claude-1000/-data4-ex-cc-toy-AI-idea/5c051d32-b1e4-4265-9e82-b6c5df9fb9ce/scratchpad
# Errored domains from last pass
awk -F'\t' 'NR>1 && $2=="ERR"{print $1}' cdx_scored.tsv > err_domains.txt
echo "Re-checking $(wc -l < err_domains.txt) errored domains sequentially (throttled)..."

> reverify.tsv
while read -r d; do
  [ -z "$d" ] && continue
  url="http://web.archive.org/cdx/search/cdx?url=$d&matchType=domain&fl=timestamp,statuscode&collapse=urlkey&limit=4000"
  resp=$(curl -sS -m 40 --retry 6 --retry-delay 4 --retry-all-errors -w $'\nHTTPCODE:%{http_code}' "$url" 2>/dev/null)
  rc=$?
  code=$(printf '%s' "$resp" | sed -n 's/^HTTPCODE://p' | tail -1)
  body=$(printf '%s' "$resp" | sed '/^HTTPCODE:/d')
  if [ "$rc" -ne 0 ] || [ "$code" != "200" ]; then
    printf '%s\tERR\t-\t-\t-\n' "$d" >> reverify.tsv
  else
    n=$(printf '%s' "$body" | grep -c .)
    if [ "$n" -gt 0 ]; then
      ts=$(printf '%s' "$body" | cut -c1-8 | sort)
      printf '%s\t%s\t%s\t%s\t%s\n' "$d" "$n" "$(printf '%s' "$body" | awk '$2==200' | grep -c .)" "$(printf '%s' "$ts" | head -1)" "$(printf '%s' "$ts" | tail -1)" >> reverify.tsv
    else
      printf '%s\t0\t0\tNONE\tNONE\n' "$d" >> reverify.tsv
    fi
  fi
  sleep 1.5
done < err_domains.txt

# Merge: drop ERR rows from main, append reverified
{ head -1 cdx_scored.tsv; awk -F'\t' 'NR>1 && $2!="ERR"' cdx_scored.tsv; cat reverify.tsv; } > cdx_scored_merged.tsv
mv cdx_scored_merged.tsv cdx_scored.tsv
echo "REVERIFY-DONE."
awk -F'\t' 'NR>1{ if($2=="ERR")e++; else if($2==0)z++; else a++ } END{printf "  archived=%d  absent=%d  still-errored=%d\n",a,z,e}' cdx_scored.tsv
