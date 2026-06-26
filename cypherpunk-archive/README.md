# Cypherpunk Archive

A curated, recoverability-scored archive of the pre-2000 cypherpunk internet —
the mailing list, the remailers, the people, and the ideas — mined from
Len Sassaman's `cypherpunks.venona.com` archive (via the cryptome/Famicoman mirror)
and the Wayback Machine.

## Layout

| path | what | in git? |
|---|---|---|
| `dumps/` | cypherpunks list as plain text, `cyp-1992.txt … cyp-2000.txt` (1992–98 cryptome mirror; 1999–2000 spliced from venona) | no (re-fetch: `scripts/get_dumps.sh` + `scripts/get_venona_9900.sh`) |
| `content/` | real Wayback snapshots of gem sites (penet.fi, obscura.com, alias.net…) | no (re-fetch: `scripts/content_dl.sh`) |
| `messages/YYYY/MM/` | 1,193 list messages pulled from Wayback (HTML) | yes |
| `threads/` | extracted primary-source threads (Hal Finney digital-cash 1993; all Julian Assange posts) | yes |
| `sassaman/` | Len Sassaman collection — his papers + notes (see its README) | yes |
| `harvest/` | full-corpus gem harvest (URLs, FTP/gopher hosts, email/registered domains) + `bitcoin-signal/` | yes |
| `bitcoin-precursors.md` | Bitcoin's conceptual DNA traced across the corpus (hashcash, b-money, double-spend…) | yes |
| `master_seed.tsv` | curated gems × recoverability tier | yes |
| `recoverability.tsv` / `cdx_scored_full.tsv` | all 229 candidate domains, CDX-scored & tiered | yes |
| `cypherpunk_gems.csv` / `candidates_*.txt` | curated + raw harvested domain lists | yes |
| `venona_cdx.txt` | Wayback index of all 5,149 archived list-message pages | yes |
| `scripts/` | the full pipeline (fetch → harvest → verify → extract) | yes |

## Highlights found

- **Bitcoin precursors in primary-source form**: Adam Back's hashcash announcement
  (28 Mar 1997) and Wei Dai's b-money announcement (27 Nov 1998) — both cited in the
  Bitcoin whitepaper. See `bitcoin-precursors.md`.
- **Hal Finney's "Crypto trading cards"** (17 Jan 1993) and its full thread — digital
  cash pitched as collectible tokens, ~25 years before NFTs. See `threads/`.
- **104 Julian Assange posts** (1995–98), pre-WikiLeaks, incl. his Rubberhose deniable
  filesystem announcement. See `threads/julian-assange_*`.
- **Endangered gems rescued**: `anon.penet.fi` was at only 21 Wayback captures; its
  content (incl. the anonymous-remailer-case injunction) is now in `content/`.

## Reproduce

```sh
scripts/get_dumps.sh        # download the 7 plain-text year dumps
scripts/harvest_full.sh     # harvest URLs / hosts / domains across the corpus
scripts/bitcoin_signal.sh   # Bitcoin-precursor concept timeline
scripts/cdx_verify.sh       # score every candidate domain's Wayback recoverability
scripts/content_dl.sh DOM…  # download a domain's deduped Wayback snapshots
```

## Source & credit

The list corpus descends from `cypherpunks.venona.com`, the archive built and
maintained by **Len Sassaman (1980–2011)**. This project is, in effect, a reading of
his library.
