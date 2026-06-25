#!/bin/bash
cd /data4/ex-cc/toy-AI-idea/cypherpunk-archive/sassaman
mkdir -p papers
UA="Mozilla/5.0 (research; cypherpunk-archive)"

# try a list of candidate URLs for one paper; keep first that is a real PDF
grab() {
  out="papers/$1"; shift
  [ -s "$out" ] && { echo "  have $out"; return; }
  for u in "$@"; do
    curl -sSL -m 90 --retry 2 -A "$UA" "$u" -o "$out" 2>/dev/null
    if head -c 4 "$out" 2>/dev/null | grep -q '%PDF'; then
      echo "  OK  $out  ($(du -h "$out"|cut -f1))  <- $u"; return
    fi
  done
  rm -f "$out"; echo "  FAIL $out (no candidate returned a PDF)"
}

echo "== Byzantine Postman Problem (Sassaman & Preneel) =="
grab byzantine-postman.pdf \
  "https://www.esat.kuleuven.be/cosic/publications/article-1130.pdf"

echo "== The Pynchon Gate (Sassaman, Cohen, Mathewson, WPES 2005) =="
grab pynchon-gate.pdf \
  "https://www.freehaven.net/anonbib/cache/sassaman:wpes2005.pdf" \
  "https://freehaven.net/anonbib/cache/sassaman:wpes2005.pdf" \
  "https://www.petsymposium.org/2005/... " \
  "https://web.archive.org/web/2020id_/https://www.freehaven.net/anonbib/cache/sassaman:wpes2005.pdf"

echo "== Mixmaster Protocol Version 2 (Moeller, Cottrell, Palfrader, Sassaman) =="
grab mixmaster-protocol-v2.pdf \
  "https://www.freehaven.net/anonbib/cache/sassaman:pet2003.pdf" \
  "https://www.ietf.org/archive/id/draft-sassaman-mixmaster-03.txt" \
  "https://mixmaster.sourceforge.net/mixmaster-spec.txt"

echo "== PKI Layer Cake (Kaminsky, Patterson, Sassaman, FC 2010) =="
grab pki-layer-cake.pdf \
  "https://www.freehaven.net/anonbib/cache/kaminsky2010pki.pdf" \
  "https://eprint.iacr.org/2009/... " \
  "https://web.archive.org/web/2018id_/http://www.cosic.esat.kuleuven.be/publications/article-1432.pdf"

echo
echo "== result =="
ls -lh papers/ 2>/dev/null | awk 'NR>1{print "  "$9, $5}'
echo "SASSAMAN-PAPERS-DONE"
