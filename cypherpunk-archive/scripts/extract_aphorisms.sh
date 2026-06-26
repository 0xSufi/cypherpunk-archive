#!/bin/bash
# Extract aphoristic sentences about government / power / liberty from the
# cypherpunks list dumps, attributed to the posting author + date.
# Reflows hard-wrapped email bodies into whole sentences first (so quotes
# split across lines aren't truncated), tracks the real From:/Date: headers,
# skips quoted (>) text and PGP/sig noise. Output: TSV  year \t date \t author \t sentence
cd /data4/ex-cc/toy-AI-idea/cypherpunk-archive
OUT="${1:-/tmp/claude-1000/-data4-ex-cc-toy-AI-idea/5c051d32-b1e4-4265-9e82-b6c5df9fb9ce/scratchpad/aphorisms_raw.tsv}"
: > "$OUT"

for f in dumps/cyp-[0-9][0-9][0-9][0-9].txt; do
  yr=$(echo "$f" | grep -oE '(19|20)[0-9][0-9]')
  sed 's/\r$//' "$f" | gawk -v YR="$yr" -v OUT="$OUT" '
    function flush(   b,parts,n,i,s,sl) {
      if (buf=="") { return }
      b=buf; buf=""
      gsub(/[ \t]+/," ",b)
      b=gensub(/([.!?]["'"'"')]?)[ ]+/, "\\1\x01", "g", b)   # mark sentence ends
      n=split(b,parts,"\x01")
      for(i=1;i<=n;i++){
        s=parts[i]; gsub(/^ +| +$/,"",s); sl=length(s)
        if (sl<30 || sl>210) continue
        if (s ~ /[@=|]|http|www\.|\/\/|wrote:|writes:|[A-Za-z0-9._%-]+@/) continue
        if (s ~ /[0-9]{4,}|0x[0-9a-fA-F]/) continue
        ls=tolower(s)
        if (ls ~ /government|governments|the state|statism|tyrann|despot|totalitarian|oppress|surveillance|wiretap|big brother|police state|jackboot|censor|liberty|crypto.?anarch|the people|the citizen|citizens|rulers|coercion|interprets censorship|key escrow|clipper chip|the right to|freedom/)
          print YR "\t" date "\t" author "\t" s >> OUT
      }
    }
    /^From cypherpunks@MHonArc\.venona/ { flush(); author=""; date=""; inhdr=1; inbody=0; next }
    inhdr {
      if (tolower($0) ~ /^from:/)      { a=$0; sub(/^[Ff]rom:[ \t]*/,"",a); author=a }
      else if (tolower($0) ~ /^date:/) { d=$0; sub(/^[Dd]ate:[ \t]*/,"",d); date=d }
      else if ($0 ~ /^$/)              { inhdr=0; inbody=1 }
      next
    }
    inbody {
      if ($0 ~ /^>/) next                          # quoted text
      if ($0 ~ /BEGIN PGP|END PGP|Version: |[A-Za-z0-9+\/]{40,}/) next   # pgp blocks/keys
      buf = buf " " $0
    }
    END { flush() }
  '
done
echo "raw candidates: $(wc -l < "$OUT")  -> $OUT"
