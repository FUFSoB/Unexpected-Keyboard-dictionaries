"""Split the AOSP emoji entries that have several emojis into one entry per
emoji: "word" keeps the first, "word_2", "word_3"... get the others.

  emoji_multi.py IN.combined OUT.combined

cdict keeps only the first shortcut of a word. The others are suggested as
completions of "word"."""

import sys

out = []
cur = None  # (word, attributes, shortcut lines)

def flush():
  if cur is None:
    return
  w, attrs, shortcuts = cur
  if not shortcuts:
    out.append(f' word={w},{attrs}')
    return
  for i, s in enumerate(shortcuts):
    out.append(f' word={w if i == 0 else f"{w}_{i+1}"},{attrs}')
    out.append(s)

for l in open(sys.argv[1]).read().split('\n'):
  if l.startswith(' word='):
    flush()
    w, attrs = l[6:].split(',', 1)
    cur = (w, attrs, [])
  elif l.startswith('  shortcut='):
    cur[2].append(l)
  elif l.strip():
    flush()
    cur = None
    out.append(l)
flush()
open(sys.argv[2], 'w').write('\n'.join(out) + '\n')
