# Early Signs of Bitcoin in the Cypherpunks Archive (1992–1998)

Harvested from the complete plain-text list dumps (`dumps/cyp-1992.txt … cyp-1998.txt`,
~7 years, sourced from cryptome.org via the Famicoman mirror of cypherpunks.venona.com).
All counts are case-insensitive match counts across each year's dump.

## Concept timeline — Bitcoin's ingredients assembling

| concept | '92 | '93 | '94 | '95 | '96 | '97 | '98 | total |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| digital cash / ecash | 213 | 1099 | 2547 | 2431 | 3525 | 2298 | 718 | **12831** |
| DigiCash / Magic Money / Mark Twain | 9 | 267 | 1141 | 930 | 1001 | 440 | 390 | **4178** |
| reputation / pseudonymous economy | 36 | 438 | 496 | 439 | 922 | 1051 | 177 | **3559** |
| blind signatures / Chaum | 102 | 394 | 597 | 571 | 343 | 243 | 150 | **2400** |
| timestamping / Haber-Stornetta | 30 | 136 | 321 | 151 | 187 | 166 | 56 | **1047** |
| **proof of work** (clean: hashcash etc.) | 0 | 1 | 0 | 1 | 0 | **590** | 43 | **634** |
| double-spend problem | 0 | 68 | 232 | 145 | 50 | 65 | 7 | **567** |
| Merkle trees | 9 | 59 | 25 | 66 | 34 | 21 | 5 | **219** |
| **b-money** (Wei Dai) | 0 | 0 | 0 | 0 | 0 | 0 | **87** | **87** |

(An earlier pass over-counted "proof of work" in 1996–97 because the regex `dwork`
matched `plaidworks.com` — a hockey site in a list member's `.sig` — and the surname
"Dworkin." Corrected figures shown above; the real PoW signal is ~97% the literal word
"hashcash" in 1997.)

## The reading

- **Digital cash was the list's obsession** (12,831 hits) — but almost entirely the
  *centralized, blinded* Chaumian model (DigiCash / Magic Money / Mark Twain Bank).
  That model needed a trusted issuer, and DigiCash went bankrupt in 1998.
- **The double-spend problem was understood early** — Hal Finney lays it out plainly in
  Jan 1993 (the "Poor Man's Cash" thread). It's the obstacle every later design fights.
- **Proof of work was the missing primitive.** Essentially absent until **Adam Back's
  hashcash announcement, 28 Mar 1997** — after which the term appears 590× in one year.
- **b-money is the synthesis, and it appears at the very end of the corpus** — 87 hits,
  *all* from late Nov–Dec 1998, introduced by **Wei Dai on 27 Nov 1998**. A *decentralized*
  currency where money is minted via computational work and tracked by a distributed set
  of bookkeepers. No trusted issuer. That is the conceptual leap Bitcoin would complete.

Both **hashcash** and **b-money** are cited by name in the 2008 Bitcoin whitepaper.
Both were born here, in primary-source form, in this archive.

## Primary sources (locations in the dumps)

### Proof of work — hashcash
`dumps/cyp-1997.txt`
```
From: Adam Back <aba@dcs.ex.ac.uk>
Date: Fri, 28 Mar 1997 08:57:18 -0800 (PST)
Subject: [ANNOUNCE] hash cash postage implementation
  "A partial hash collision based postage scheme"
  — includes a working "hashcash mint" + PGP-signed hashcash.tgz
```

### Decentralized currency — b-money
`dumps/cyp-1998.txt`
```
From: Wei Dai <weidai@eskimo.com>
Date: Fri, 27 Nov 1998 08:07:43 +0800
To: cypherpunks@cyberpass.net          (note: not toad.com — list had gone distributed)
Subject: PipeNet 1.1 and b-money
Message-ID: <19981126153349.A12001@eskimo.com>
  "a description of b-money, a new protocol for monetary exchange and
   contract enforcement for pseudonyms."
  paper: http://www.eskimo.com/~weidai/bmoney.txt
Follow-ups: "Wei Dei's b-money protocol", thread "alternative b-money creation"
```

### The double-spend problem (the question b-money/Bitcoin answer)
`dumps/cyp-1993.txt` — Hal Finney, 17 Jan 1993, "Poor Man's Cash." / "Crypto trading cards."
(full thread saved at `threads/1993-01-17_hal-finney_digital-cash-thread.txt`)

## The convergence moment

The **b-money discussion thread (Nov–Dec 1998)** draws in, among others:
- **Adam Back** (`aba@dcs.ex.ac.uk`) — author of hashcash / proof of work
- **Tim May** (`tcmay@got.net`) — "Crypto Anarchist Manifesto"
- **Robert Hettinga** (`rah@shipwright.com`) — digital bearer settlement evangelist
- **Wei Dai** (`weidai@eskimo.com`) — b-money

i.e. the proof-of-work inventor and the digital-cash visionaries, in one thread,
discussing a decentralized currency — ten years before Satoshi assembled the same
ingredients into Bitcoin.
