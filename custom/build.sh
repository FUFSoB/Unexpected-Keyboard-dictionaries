#!/usr/bin/env bash
# Build the dictionaries bundled into the keyboard app, which differ from the
# ones built by ../build.sh:
# - ru: the AOSP word list completed with the frequent words of
#   hermitdave/FrequencyWords that hunspell considers valid.
# - ru, en_US: every emoji of a word is suggested, not only the first one.
# Run from the development shell: nix develop -c custom/build.sh
# Outputs custom/out/dictionaries/*.dict, to bundle into the app with
# BUNDLED_DICTIONARIES=custom/out
set -euo pipefail
cd "$(dirname "$0")/.."

# The 2018 lists from OpenSubtitles, MIT license.
FREQ_COMMIT=525f9b560de45753a5ea01069454e72e9aa541c6
FREQ_RU_SHA256=32dfd94138aea2667ec455dcc8512029e39bd4b8ea70b09410d569b69d511a30
# Words seen less often are ignored.
FREQ_MIN_COUNT=3

: "${HUNSPELL_RU:?Run from the development shell: nix develop}"

WL=aosp-dictionaries/wordlists
OUT=custom/out/dictionaries
TMP=custom/out/tmp
mkdir -p "$OUT" "$TMP"

# Built out of the submodule to keep it clean.
CDICT_BUILD=$PWD/custom/out/cdict-build
(cd cdict/; dune build --root . --build-dir="$CDICT_BUILD" --profile=release ./cdict-tool/main.exe)
cdict_tool () { "$CDICT_BUILD/default/cdict-tool/main.exe" "$@"; }

freq_ru=$TMP/ru_full.txt
if ! echo "$FREQ_RU_SHA256  $freq_ru" | sha256sum -c --quiet 2>/dev/null; then
  curl -fL --retry 3 -o "$freq_ru" \
    "https://raw.githubusercontent.com/hermitdave/FrequencyWords/$FREQ_COMMIT/content/2018/ru/ru_full.txt"
  echo "$FREQ_RU_SHA256  $freq_ru" | sha256sum -c --quiet
fi

# The hunspell dictionary is encoded in KOI8-R.
unmunch "$HUNSPELL_RU.dic" "$HUNSPELL_RU.aff" 2>/dev/null \
  | iconv -f koi8-r -t utf-8 > "$TMP/ru_forms.txt"
python3 custom/augment.py "$WL/main_ru.combined" "$freq_ru" \
  "$TMP/ru_forms.txt" '[а-яё-]+' "$FREQ_MIN_COUNT" "$TMP/main_ru.combined"

for lang in ru en; do
  python3 custom/emoji_multi.py "$WL/emoji_$lang.combined" "$TMP/emoji_$lang.combined"
done

build ()
{
  local out=$OUT/$1.dict; shift
  echo "=> $out"
  cdict_tool build --subst-file=substitutions.json -o "$out" "$@"
}
build ru main:"$TMP/main_ru.combined" emoji:"$TMP/emoji_ru.combined"
build en_US main:"$WL/main_en_US.combined" emoji:"$TMP/emoji_en.combined"

(cd "$OUT"; sha256sum *.dict)
