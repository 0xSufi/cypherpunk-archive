# Satoshi Stylometry — Burrows's Delta over the Cryptography list

**Question:** does Satoshi Nakamoto's writing match any author on the metzdowd
Cryptography list (his own forum)? **Method:** Burrows's Delta on the 150 most
frequent (function) words — unconscious style, resistant to topic/dialect bias.
**Tooling:** `scripts/stylometry.py` (reproducible).

## Inputs
- **Candidate pool:** 303 Cryptography-list authors with ≥3,000 words (remailers/role
  addresses dropped).
- **Target:** Satoshi's **full corpus**, 83,277 words — 39 emails + 543 forum posts,
  pulled from the Satoshi Nakamoto Institute data (`satoshi/raw/*.json`).

## Method validation (does Delta actually work here?)
Split each prolific author's text in half; a working method makes the halves each
other's nearest neighbour at low Delta.

| benchmark | Delta |
|---|--:|
| true same-author, full text (all 6 self-match at rank #1) | **0.221** |
| true same-author, at 83k words (fair, size-matched baseline) | **0.347** |

The method resolves authorship cleanly at this sample size.

## Result

| | Delta |
|---|--:|
| Satoshi's **nearest** neighbour — `bear@sonic.net` (Ray Dillinger) | **0.604** |
| #2 `pgut001@cs.auckland.ac.nz` (Peter Gutmann) | 0.625 |
| #3 `jason@lunkwill.org` | 0.632 |
| #4 `dan@geer.org` (Dan Geer) | 0.644 |
| #5 `jsd@av8n.com` (John Denker) | 0.649 |
| (Adam Back `adam@cypherspace.org` #16) | 0.680 |
| median stranger → Satoshi | 0.850 |

Satoshi's nearest neighbour (0.604) sits roughly **halfway between same-author (0.347)
and median-stranger (0.850)**.

## Verdict

**No Cryptography-list author is a stylometric match for Satoshi.** His closest
neighbours (Dillinger, Gutmann) are firmly in *different-person* territory, nowhere near
the 0.347 same-author line. The data **does not support any list-based candidate** —
Hal Finney, James Donald, and Adam Back are all in the pool and none approach a match.

With the earlier 5.7k-word sample the method was at its noise floor (same-author ≈ 0.875)
and could say nothing. Only the full 83k corpus gives the power to make this statement.

## Same-genre control run (addressing the genre confound)
Re-run with Satoshi's **emails only** (8,932 words, same *email* register as the
candidate pool), removing the forum/email genre mismatch:

| run | target words | same-author baseline | Satoshi's nearest | gap |
|---|--:|--:|--:|--:|
| full corpus (mixed genre) | 83k | 0.347 | 0.604 (Dillinger) | +0.257 |
| **emails only (same genre)** | **9k** | **0.754** | **0.799** (cyphrpunk / Dillinger) | **+0.045** |

Removing the genre confound collapses the sample to ~9k words, where the same-author
noise floor (0.754) ≈ Satoshi's nearest neighbour (0.799). The method loses all
resolution — back to "can't tell."

## The fundamental bind
You **cannot get both adequate power and genre-match** from the available Satoshi text:
- his only *large* sample is forum posts (wrong register vs the candidates → confounded);
- his only *same-register* sample is email (~9k words → underpowered).

Either way there is **no positive identification and no support for any candidate.**
Note a stable "nearest cluster" recurs across both runs — Ray Dillinger, Peter Gutmann,
Dan Geer, Peter Trei — but in the powered run they remain clearly above the same-author
bar: similar *strangers*, not matches.

## Caveats (why this is not "the answer")
1. **Genre confound** (quantified above).
2. **Pool coverage:** only people who wrote ≥3k words to metzdowd are tested; Satoshi's
   true author may never have posted there (e.g. Szabo, Sassaman are absent).
3. **Possible deliberate style masking.**

A powered, validated test finds Satoshi matches no one on his own mailing list, and the
same-genre control is too small to resolve. That irreducible bind — power vs register —
is the real reason list-based Satoshi stylometry cannot settle the question.
