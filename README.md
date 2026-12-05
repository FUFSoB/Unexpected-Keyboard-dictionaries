# Dictionaries for Unexpected Keyboard

Build and distribute dictionaries for https://github.com/Julow/Unexpected-Keyboard/
The word lists are directly from https://codeberg.org/Helium314/aosp-dictionaries
Dictionaries are built using https://github.com/Julow/cdict

## Bundled dictionaries

`custom/build.sh` builds the dictionaries bundled into the app of this fork.
They differ from the ones built by `build.sh`:

- `ru`: the AOSP word list is completed with the frequent words of
  [FrequencyWords](https://github.com/hermitdave/FrequencyWords) that the
  hunspell dictionary considers valid (`custom/augment.py`).
- `ru`, `en_US`: every emoji of a word is suggested, not only the first one
  (`custom/emoji_multi.py`).

```sh
git submodule update --init
nix develop -c custom/build.sh
```

The dictionaries are written to `custom/out/dictionaries/` and the build is
reproducible. To bundle them into the app, from the Unexpected Keyboard
repository:

```sh
BUNDLED_DICTIONARIES=<this repository>/custom/out nix-shell --run './gradlew assembleDebug'
```
