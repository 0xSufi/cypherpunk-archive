#!/bin/bash
# Trace Bitcoin's conceptual DNA across the cypherpunks corpus, year by year.
cd /data4/ex-cc/toy-AI-idea/cypherpunk-archive
OUT=harvest/bitcoin-signal
mkdir -p "$OUT"
YEARS="1992 1993 1994 1995 1996 1997 1998"

# concept -> regex (case-insensitive, text-mode for CRLF dumps)
declare -A C=(
  [proof_of_work]='proof.of.work|hashcash|hash cash|partial hash collision|pricing via processing|dwork'
  [b_money]='b-money'
  [double_spend]='double.spend|double.spent|spent twice|reus.*coin'
  [digital_cash]='digital cash|e-?cash|electronic cash|digital coin|digital money'
  [blind_sig_chaum]='blind signature|chaum'
  [digicash_co]='digicash|magic money|mark twain'
  [timestamp]='time.?stamp|haber|stornetta'
  [byzantine_consensus]='byzantine|distributed consensus|quorum'
  [merkle]='merkle'
  [mint_issuance]='\bmint|minting|coinage|seigniorage'
  [reputation_pseudonym]='reputation capital|pseudonymous|nym '
  [szabo_contracts]='smart contract|bit gold|szabo'
)

printf "%-22s" "concept"; for y in $YEARS; do printf "%7s" "$y"; done; echo "   TOTAL"
echo "--------------------------------------------------------------------------------"
for k in proof_of_work b_money double_spend digital_cash blind_sig_chaum digicash_co timestamp byzantine_consensus merkle mint_issuance reputation_pseudonym szabo_contracts; do
  printf "%-22s" "$k"; tot=0
  for y in $YEARS; do
    n=$(grep -aoiE "${C[$k]}" dumps/cyp-$y.txt 2>/dev/null | wc -l)
    printf "%7s" "$n"; tot=$((tot+n))
  done
  printf "%8s\n" "$tot"
done

# Save seminal-post locator
{
  echo "# Bitcoin-precursor primary sources in the cypherpunks archive"
  echo
  echo "## hashcash (Adam Back) — proof of work [Bitcoin whitepaper ref]"
  grep -aniE 'Subject:.*hash ?cash' dumps/cyp-1997.txt | head -3
  echo
  echo "## b-money (Wei Dai) — decentralized currency [Bitcoin whitepaper ref #1]"
  grep -aniE 'Subject:.*b-money' dumps/cyp-1998.txt | head -5
  echo
  echo "## RPOW / reusable tokens / Finney digital-cash threads"
  grep -aniE 'Subject:.*(trading cards|poor man.s cash|reusable|proof of work)' dumps/cyp-*.txt | head
} > "$OUT/primary_sources.txt"
echo "BITCOIN-SIGNAL-DONE -> $OUT/"
