#!/usr/bin/env python3
"""Burrows's Delta authorship stylometry over the metzdowd Cryptography list.
Ranks list authors by stylistic distance to Satoshi Nakamoto using the
relative frequencies of the most-frequent (function) words. Function words are
used unconsciously and resist topic/dialect confounds far better than spelling.

CAVEATS (printed at end too): Satoshi's sample is small (~5k words); Delta ranks
*relative* similarity, never identity; results are suggestive, not proof.
"""
import re, glob, sys
import numpy as np

CORPUS = sorted(glob.glob("bitcoin-genesis/cryptography-list/*.txt"))
MIN_WORDS = 3000          # authors below this are too small to profile
N_MFW     = 150           # number of most-frequent words (the Delta feature set)
TARGET    = "satoshi at vistomail.com"

DELIM = re.compile(r'^From .+\s(19|20)\d\d$')
ADDR  = re.compile(r'([^\s<(]+ at [^\s>)]+)')
WORD  = re.compile(r"[a-z]+(?:'[a-z]+)?")

def author_key(fromline):
    m = ADDR.search(fromline)
    return m.group(1).lower().strip() if m else None

# ---- parse messages, accumulate tokens per author ----
authors = {}   # key -> list of tokens
def flush(key, body):
    if not key or not body: return
    toks = WORD.findall(" ".join(body).lower())
    if toks: authors.setdefault(key, []).extend(toks)

for path in CORPUS:
    key, body, inhdr, insig, inpgp = None, [], False, False, False
    with open(path, encoding="latin-1") as fh:
        for raw in fh:
            line = raw.rstrip("\r\n")
            if DELIM.match(line):
                flush(key, body); key, body, inhdr, insig, inpgp = None, [], True, False, False
                continue
            if inhdr:
                if line.lower().startswith("from:"): key = author_key(line[5:])
                elif line == "": inhdr = False
                continue
            if line.startswith(">"): continue                       # quoted
            if line.strip() == "--": insig = True; continue          # sig start
            if insig: continue
            if "BEGIN PGP" in line: inpgp = True; continue
            if "END PGP" in line: inpgp = False; continue
            if inpgp: continue
            if "Cryptography Mailing List" in line: continue
            if line.startswith("-----") or "unsubscribe" in line.lower(): continue
            body.append(line)
    flush(key, body)

# ---- drop remailer / role addresses (aggregate traffic, not authors) ----
ROLE = re.compile(r'nobody|anon|remailer|mixmaster|\bmix\b|dizum|replay|cypherpunks at|owner-|majordomo|mailman|postmaster|daemon|listmaster|bounce')
authors = {a: t for a, t in authors.items() if a == TARGET or not ROLE.search(a)}

# ---- keep authors with enough text (always keep target) ----
cand = {a: t for a, t in authors.items() if len(t) >= MIN_WORDS or a == TARGET}
# Override the target with Satoshi's FULL corpus (emails + forum posts) if present.
import os
FULL = sys.argv[1] if len(sys.argv) > 1 else "satoshi/satoshi_full_corpus.txt"
if os.path.exists(FULL):
    txt = open(FULL, encoding="latin-1").read()
    txt = "\n".join(l for l in txt.splitlines() if not l.lstrip().startswith((">", "|")))  # drop quotes
    cand[TARGET] = WORD.findall(txt.lower())
    print(f"[using Satoshi FULL corpus: {len(cand[TARGET])} words]")
if TARGET not in cand:
    sys.exit(f"target {TARGET} not found / too little text ({len(authors.get(TARGET,[]))} words)")
print(f"corpus: {len(CORPUS)} months | authors profiled (>= {MIN_WORDS} words, remailers dropped): {len(cand)}")
print(f"target: {TARGET} ({len(cand[TARGET])} words)\n")

def delta_rank(profiles, target, n_mfw=N_MFW):
    """Burrows's Delta of every profile to `target`. profiles: dict key->tokens."""
    gc = Counter()
    for t in profiles.values(): gc.update(t)
    feat = [w for w, _ in gc.most_common(n_mfw)]
    ks = list(profiles); Mx = np.zeros((len(ks), len(feat)))
    for i, a in enumerate(ks):
        c = Counter(profiles[a]); n = len(profiles[a])
        for j, w in enumerate(feat): Mx[i, j] = c[w] / n
    mu, sd = Mx.mean(0), Mx.std(0); sd[sd == 0] = 1.0
    Zx = (Mx - mu) / sd
    ti = ks.index(target)
    d = np.abs(Zx - Zx[ti]).mean(1)
    return sorted(((d[i], ks[i]) for i in range(len(ks)) if ks[i] != target))

from collections import Counter
# ---- main ranking: every author vs Satoshi ----
ranked = delta_rank(cand, TARGET)
print(f"{'rank':>4}  {'Delta':>6}  {'words':>7}  author")
print("-" * 64)
for r, (d, a) in enumerate(ranked[:25], 1):
    print(f"{r:>4}  {d:6.3f}  {len(cand[a]):7d}  {a}")
sat_nn = ranked[0][0]

# ---- CALIBRATION: what does a TRUE same-author pair score? ----
# Split the most prolific real authors in half; each half is a pseudo-author.
# A working method puts an author's two halves as each other's nearest neighbour
# at a much lower Delta than the gap to anyone else.
print("\n=== calibration: split-half self-test (does the method work?) ===")
prolific = sorted(((len(t), a) for a, t in cand.items() if a != TARGET), reverse=True)[:6]
val = {a: t for a, t in cand.items() if a != TARGET}   # full profiles as reference
within = []
for _, a in prolific:
    toks = cand[a]; h = len(toks) // 2
    probe = dict(val); del probe[a]                    # remove full, add two halves
    probe[a + "#A"] = toks[:h]; probe[a + "#B"] = toks[h:]
    rk = delta_rank(probe, a + "#A")
    sib_d = next(d for d, k in rk if k == a + "#B")
    sib_rank = next(i for i, (d, k) in enumerate(rk, 1) if k == a + "#B")
    within.append(sib_d)
    ok = "OK self-match" if sib_rank == 1 else f"nearest is #{sib_rank}"
    print(f"  {a:38s} half-to-half Delta = {sib_d:.3f}  ({ok})")
import statistics as st
print(f"\n  typical TRUE same-author Delta : {st.mean(within):.3f} (mean of split-halves, FULL text)")

# ---- FAIR calibration: same-author Delta at Satoshi's sample size (~5.7k words) ----
SZ = len(cand[TARGET]); half = SZ // 2
print(f"\n=== fair calibration: same-author Delta at Satoshi's size ({SZ} words) ===")
same_sz = []
for _, a in sorted(((len(t), a) for a, t in cand.items() if a != TARGET and len(t) >= 3*SZ), reverse=True)[:8]:
    toks = cand[a][:SZ]                                  # take a Satoshi-sized slice
    probe = {k: v for k, v in cand.items() if k != a}    # others as reference
    probe[a + "#A"] = toks[:half]; probe[a + "#B"] = toks[half:]
    rk = delta_rank(probe, a + "#A")
    sib_d = next(d for d, k in rk if k == a + "#B")
    same_sz.append(sib_d)
    print(f"  {a:38s} half-to-half Delta = {sib_d:.3f}")
print(f"\n  TRUE same-author Delta @ {SZ} words : {st.mean(same_sz):.3f}  (fair baseline)")
print(f"  Satoshi's NEAREST neighbour        : {sat_nn:.3f} ({ranked[0][1]})")
print(f"  median author-to-Satoshi Delta     : {st.median([d for d,_ in ranked]):.3f}")

print("\n--- reading ---")
print("If same-author halves score MUCH lower than Satoshi's nearest neighbour,")
print("then no profiled author matches Satoshi: his closest is merely a typical")
print("between-different-people distance. That is the rigorous (negative) result.")
print("CAVEAT: Delta ranks relative style; controls for topic/dialect far better")
print("than spelling; powered sample now, but still NOT proof of identity.")
