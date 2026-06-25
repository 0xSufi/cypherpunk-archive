# Bitcoin Genesis — where the cypherpunk thread ends

The archive in `../dumps/` ends in 1998 with **hashcash** (Back, 1997) and **b-money**
(Dai, 1998). The story resumes — and Bitcoin is born — on **Perry Metzger's Cryptography
mailing list** (`metzdowd.com`), the direct successor where the same people kept talking.
This folder is the other end of the thread.

## Contents

| file | what |
|---|---|
| `cryptography-list/` | the **full** Cryptography list archive, 272 monthly files, 1992→2026 (`*.txt`) |
| `bitcoin-announcement-thread.txt` | the complete **"Bitcoin P2P e-cash paper"** thread (32 messages) |
| `satoshi-posts.txt` | all **18 posts by Satoshi Nakamoto** (`satoshi at vistomail.com`), Oct 2008–2009 |

## The genesis

**Satoshi Nakamoto, Fri Oct 31 2008** — the original announcement:

> I've been working on a new electronic cash system that's fully peer-to-peer, with
> no trusted third party. The paper is available at: http://www.bitcoin.org/bitcoin.pdf
> The main properties:
>  - Double-spending is prevented with a peer-to-peer network.
>  - No mint or other trusted parties.
>  - Participants can be anonymous.
>  - New coins are made from Hashcash style proof-of-work.

Those five bullets *are* this archive: double-spending (Hal Finney, 1993), no trusted
mint (b-money, 1998), anonymity (the remailers), Hashcash proof-of-work (Adam Back, 1997).

## The loop closes — who replied

The "Bitcoin P2P e-cash paper" thread participants:

| who | posts | also in our 1992–98 corpus? |
|---|---:|---|
| **Satoshi Nakamoto** | 15 | — (the only stranger) |
| **James A. Donald** (`echeque.com`) | 10 | **yes** — the SPARSE-tier gem; *first to reply to Satoshi* |
| **Ray Dillinger** (`bear at sonic.net`) | 3 | cypherpunk; later reviewed Bitcoin's code |
| **Hal Finney** (`hal at finney.org`) | 2 | **yes** — author of the 1993 "Crypto trading cards" post that started this hunt |
| Nicolas Williams, John Levine | 1 each | — |

**Hal Finney, Nov 7 2008**, explicitly tying Bitcoin back to this very archive:

> Bitcoin seems to be a very promising idea ... there is potential value in a form of
> unforgeable token whose production rate is predictable ... Nick Szabo wrote many years
> ago about what he called "bit gold"[1] and this could be an implementation of that
> concept ... [the] node ... finds the hashcash collision ...

The man who pitched digital cash as collectible "trading cards" in January 1993 —
citing **bit gold** and **hashcash** — endorsing Bitcoin in November 2008. Same person,
same community, same ideas, fifteen years apart.

## Source

`https://www.metzdowd.com/pipermail/cryptography/` — full pipermail archive
(re-fetch: `../scripts/get_metzdowd.sh`).
