"""Add the words of a frequency list to an AOSP word list.

  augment.py AOSP.combined FREQ.txt FORMS.txt LETTERS MIN_COUNT OUT.combined

FREQ.txt:  "word count" lines, by decreasing count (hermitdave/FrequencyWords).
FORMS.txt: every form of every valid word, one per line (hunspell's unmunch).
LETTERS:   regular expression matching the words to consider.

A word of FREQ.txt seen at least MIN_COUNT times is added if it's missing from
the AOSP list and is a valid form, which excludes typos and slang spellings.
Words are compared ignoring case and 'ё'. Its frequency is the median AOSP
frequency of the words that have about the same count in FREQ.txt."""

import collections
import math
import re
import sys

aosp_f, freq_f, forms_f, letters, min_count, out_f = sys.argv[1:7]
min_count = int(min_count)

def normalize(w):
  return w.lower().replace('ё', 'е')

lines = open(aosp_f).read().split('\n')
known = {}  # Normalized word -> AOSP frequency
for l in lines:
  m = re.match(r' word=([^,]+),f=(\d+)', l)
  if m:
    known.setdefault(normalize(m[1]), int(m[2]))

forms = collections.defaultdict(list)  # Normalized word -> forms
# Sorted for a reproducible output.
for w in sorted(set(x.strip() for x in open(forms_f))):
  if w:
    forms[normalize(w)].append(w)

counts = []
for l in open(freq_f):
  p = l.split()
  if len(p) != 2:
    continue
  w, c = p[0], int(p[1])
  if c < min_count:
    break
  counts.append((w, c))

# Median AOSP frequency of the known words, per power of two of the count.
buckets = collections.defaultdict(list)
for w, c in counts:
  n = w.replace('ё', 'е')
  if n in known:
    buckets[int(math.log2(c))].append(known[n])
calibration = {b: sorted(v)[len(v) // 2] for b, v in buckets.items()
               if len(v) >= 20}
print('calibration', sorted(calibration.items()), file=sys.stderr)

def freq_of_count(c):
  b = int(math.log2(c))
  if b in calibration:
    return calibration[b]
  bs = sorted(calibration)
  return calibration[bs[0]] if b < bs[0] else calibration[bs[-1]]

added = {}  # Normalized word -> (word, freq)
for w, c in counts:
  if not re.fullmatch(letters, w):
    continue
  n = w.replace('ё', 'е')
  if n in known or n in added or n not in forms:
    continue
  # Prefer the lowercase spelling, otherwise it's a proper noun written as in
  # the hunspell dictionary. Prefer the spelling with 'ё'.
  cands = [x for x in forms[n] if x == x.lower()] or forms[n]
  yo = [x for x in cands if 'ё' in x]
  added[n] = (yo[0] if yo else cands[0], freq_of_count(c))

with open(out_f, 'w') as o:
  o.write('\n'.join(l for l in lines if l) + '\n')
  for w, f in added.values():
    o.write(f' word={w},f={f},flags=,originalFreq={f}\n')
print('aosp', len(known), 'added', len(added), file=sys.stderr)
