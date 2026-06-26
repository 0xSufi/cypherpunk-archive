#!/bin/bash
# Reflow-aware attributed lookup: given a regex, print every matching whole
# sentence from the dumps with its posting year / date / author. No noise
# filters (use for confirming specific known quotes).
# usage: aphorism_lookup.sh 'regex' [maxperyear]
cd /data4/ex-cc/toy-AI-idea/cypherpunk-archive
PAT="$1"
for f in dumps/cyp-[0-9][0-9][0-9][0-9].txt; do
  yr=$(echo "$f" | grep -oE '(19|20)[0-9][0-9]')
  sed 's/\r$//' "$f" | gawk -v YR="$yr" -v PAT="$PAT" '
    function flush(   b,parts,n,i,s) {
      if (buf=="") return
      b=buf; buf=""; gsub(/[ \t]+/," ",b)
      b=gensub(/([.!?]["'"'"')]?)[ ]+/, "\\1\x01", "g", b)
      n=split(b,parts,"\x01")
      for(i=1;i<=n;i++){ s=parts[i]; gsub(/^ +| +$/,"",s)
        if (s ~ PAT) print YR "\t" date "\t" author "\t" s
      }
    }
    /^From cypherpunks@MHonArc\.venona/ { flush(); author=""; date=""; inhdr=1; inbody=0; next }
    inhdr {
      if (tolower($0) ~ /^from:/)      { a=$0; sub(/^[Ff]rom:[ \t]*/,"",a); author=a }
      else if (tolower($0) ~ /^date:/) { d=$0; sub(/^[Dd]ate:[ \t]*/,"",d); date=d }
      else if ($0 ~ /^$/)              { inhdr=0; inbody=1 }
      next
    }
    inbody { if ($0 ~ /^>/) next; buf = buf " " $0 }
    END { flush() }
  '
done