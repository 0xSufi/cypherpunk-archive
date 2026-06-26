#!/usr/bin/env python3
"""Convert venona MHonArc message HTML -> plain text in the cyp-YYYY.txt format.
Usage: venona_to_text.py <raw_dir> <year>
MHonArc brackets headers with <!--X-Head-of-Message--> .. <!--X-Head-of-Message-End-->
and the body with <!--X-Body-of-Message--> .. <!--X-Body-of-Message-End-->.
Emits one record per message, chronologically (by date dir / msg number)."""
import sys, os, re, glob, html

raw_dir, year = sys.argv[1], sys.argv[2]
TAG = re.compile(r'<[^>]+>')
HEAD = re.compile(r'<!--X-Head-of-Message-->(.*?)<!--X-Head-of-Message-End-->', re.S)
BODY = re.compile(r'<!--X-Body-of-Message-->(.*?)<!--X-Body-of-Message-End-->', re.S)

def clean(s):
    s = TAG.sub('', s)
    s = html.unescape(s)
    return s

def grab(region, name):
    for line in clean(region).splitlines():
        if line.lower().startswith(name.lower() + ":"):
            return line.split(":", 1)[1].strip()
    return ""

files = sorted(glob.glob(os.path.join(raw_dir, f"date-{year}-*-msg*.html")),
               key=lambda p: (re.search(r'date-\d+-(\d+)', p).group(1),
                              int(re.search(r'msg(\d+)', p).group(1))))
n = 0
for path in files:
    txt = open(path, encoding="latin-1").read()
    mh, mb = HEAD.search(txt), BODY.search(txt)
    if not mh or not mb:
        continue
    frm  = grab(mh.group(1), "From")
    date = grab(mh.group(1), "Date")
    to   = grab(mh.group(1), "To")
    subj = grab(mh.group(1), "Subject")
    body = clean(mb.group(1))
    body = "\n".join(body.splitlines())                 # normalise newlines
    body = re.sub(r'\n{3,}', '\n\n', body).strip("\n")
    if not frm and not body:
        continue
    # venona-style record delimiter (matches the existing dumps so the harvesters work)
    print("From cypherpunks@MHonArc.venona  Wed Dec 17 23:17:14 2003")
    if frm:  print(f"From: {frm}")
    if date: print(f"Date: {date}")
    if to:   print(f"To: {to}")
    if subj: print(f"Subject: {subj}")
    print()
    print(body)
    print("\n")
    n += 1
sys.stderr.write(f"[{year}] wrote {n} messages from {len(files)} html files\n")
