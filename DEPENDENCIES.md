# DEPENDENCIES

Everything needed to work on LibKa0s, with install commands for **WSL2 / Ubuntu** — the collection's
development environment. Every entry names what needs it and how that is known, so nothing here is
speculative: a list that asks you to install three things you did not need is a list you stop
trusting before you reach the one that mattered.

`DEPENDENCIES.md` answers *what to install*. [`docs/automated-tests/README.md`](docs/automated-tests/README.md)
answers *how to verify*, and [`docs/releasing.md`](docs/releasing.md) answers *how to release*.

Required by `documentation-§7`, which binds this repo unchanged (`library-stack-§7`).

## Runtime (in-game)

**Nothing.** LibKa0s is a **library, not an addon**: it has no `.toc`, it is never installed by a
player, and it never appears in the addon list. It is vendored whole-folder into each host addon's
`libs/LibKa0s/` (all but `media/icons/` and `media/sounds/`, which carry only the icons and voice packs the addon declares) and loaded through that addon's TOC — see
[README.md → Installing](README.md#installing). A player who has a Ka0s addon already has every copy
of this library they will ever need.

The only runtime requirement is therefore World of Warcraft (Retail or WoW Forever), by way of whichever host addon
vendored the code.

`LibKa0s-Glow-1.0` drives LibCustomGlow-1.0 but does not carry it: the consumer vendors
LibCustomGlow-1.0 in its own `libs/`, and Glow resolves it with `LibStub` at every call, drawing
nothing when it is absent, so there is nothing to install here (the suite uses a fake,
`tests/test_glow.lua`).

`LibKa0s-Callout-1.0` speaks with the voice packs this payload carries (`media/sounds/callout/`,
Ogg Vorbis, played with `PlaySoundFile`) or with the client's own text to speech
(`C_VoiceChat.SpeakText`, through the voices installed with the operating system). Neither is
installed by a player or a developer: a host that pruned a pack away gets silence, logged once,
and a client with no installed voice offers none (the suite fakes both, `tests/test_callout_voice.lua`).

`LibKa0s-ForeverDB-1.0` reads ForeverDB, WoW Forever's optional LoadOnDemand data addon (and
ForeverDB_Full, only when a host asks for it), but does not carry it: a host lists it in its own
`## OptionalDeps` (`LibKa0s/ForeverDB.lua`'s header, *ForeverDB is an OPTIONAL runtime dependency*), the major loads it on its first lookup, and every
lookup answers nil or an empty list on Retail and when it is absent, so there is nothing to install
here (the suites use the kit's fake, `testkit/mock_foreverdb.lua`, in `tests/test_foreverdb.lua`,
`tests/test_foreverdb_lookups.lua` and `tests/test_foreverdb_spots.lua`). `LibKa0s-Verdict-1.0`'s
Pawn scorer is the same shape: Pawn is an optional addon reached only through the instance's reads
(`LibKa0s/VerdictScore.lua`'s header, the Pawn adapter), and without it the scorer falls back to the player's weights or none.

## Development

Four tools. Only the first has a version that matters.

| Tool | Version | Verified with | Why it is needed |
|---|---|---|---|
| `lua5.1` | **5.1 exactly — a hard requirement** | Lua 5.1.5 | The headless harness sets each chunk's environment with **`setfenv`** (`testkit/loader.lua`, in `Loader.load` and `Loader.loadSource`), which exists only in Lua 5.1. |
| `luacheck` | any recent | 1.2.0 | The `lint` suite — `ka0s-bounded luacheck .`, the gating half of the green gate. |
| `~/.claude/dev-copilot/bin/ka0s-bounded` | any recent | installed dev-copilot plugin | The bounded runner from the dev-copilot plugin. `luacheck` loads no kit, so the bounded-runs hook refuses it bare; long batteries go through it too. It exits 124 at its time limit and 137 when killed. |
| `lizard` | 1.24.0 | 1.24.0 | The `complexity` suite. Recorded on every run; at the tag it gates (`automated-tests-§3`). The kit's sighted shadow (`testkit/lizard_sighted.lua`, kit revision 35) is written against 1.24.0's Lua reader; another version still runs, and its own blind spots surface as parity failures rather than as a quiet undercount. |

The "verified with" column is the toolchain of the last recorded run,
[`docs/automated-tests/20261201-093231/manifest.json`](docs/automated-tests/20261201-093231/manifest.json)
→ `host` — evidence, not a pin. `luacheck` is pinned nowhere and pinning it would be false precision;
`lizard` is named rather than pinned (see its row); `lua5.1` is not a preference. "5.2 will probably work" is **false**, and it costs an
hour to disprove: 5.2 removed `setfenv`, and the loader is the first thing every suite touches.

Also assumed present, and not installed separately on any normal WSL2 / Ubuntu box:

| Tool | Why it is needed |
|---|---|
| `git` | `tests/test_kitsync.lua` shells out to `git ls-files -s` to assert the runner's `100755` mode in **both** kit copies. The exec bit is not in a file's bytes, so no byte-identity check can ever see it. The kit's line-ending and layout-cap gates list the tracked set with `git ls-files -z` (`testkit/test_eol.lua`'s `trackedAttrs`, `testkit/test_layout_cap.lua`'s `trackedFiles`), and `tests/test_kit_eol.lua` builds throwaway `git init` repositories as fixtures. |
| POSIX `ls` | `Kit.assertSuiteInventory` lists `tests/` with `ls -A` via `io.popen` (`testkit/inventory.lua`'s `listDir`, where kit revision 28 moved the suite inventory), falling back to `dir /b` under cmd.exe. When neither is available the gate **fails** rather than reporting a pass — an empty listing means "could not look", never "empty directory". |
| POSIX `mktemp`, `mkdir`, `rm`, `pwd` | The kit's own inventory and line-ending suites build scratch repositories on disk through `io.popen` / `os.execute` (`tests/test_kit_inventory.lua`'s `tempRoot`, `fixture` and `withFixture`; `tests/test_kit_eol.lua`'s `cwd`, `tempRoot` and `gateVerdict`). |
| `bash` | `testkit/run-automated-tests.sh` is `#!/usr/bin/env bash` and uses `set -uo pipefail` and arrays. |
| POSIX `find`, `cp` | `testkit/vendor_sync.lua` lists a vendored copy with `find . -type f` (its `localNames`), and so does `tools/prune-icons.lua`, which reuses it; `tests/test_kit_vendor_sync.lua` builds a tagged fixture library and a consumer with `git init`, `cp -r` and `mktemp`. |

### Install

```sh
sudo apt update
sudo apt install -y lua5.1 git

# luacheck comes from LuaRocks, built against the 5.1 headers
sudo apt install -y luarocks liblua5.1-0-dev
sudo luarocks install luacheck

# lizard is a Python tool. Ubuntu 24.04 marks its Python EXTERNALLY-MANAGED (PEP 668), so a plain
# `pip install lizard` FAILS with an error that looks like a broken system rather than a policy.
# pipx is the instruction that works.
sudo apt install -y pipx
pipx install lizard
pipx ensurepath        # then reopen the shell, or `source ~/.bashrc`
```

### Verify

```sh
lua5.1 -v            # Lua 5.1.5
luacheck --version    # 1.2.0
lizard --version      # 1.24.0
git --version
```

If `lua` on your `PATH` is not 5.1, either invoke `lua5.1` explicitly — every command in this repo's
docs written as `lua …` means "a 5.1 interpreter" — or point `lua` at it:

```sh
sudo update-alternatives --install /usr/bin/lua lua /usr/bin/lua5.1 100
```

## Release / assets

**Nothing extra to cut a release.** There is no packaging step and no CurseForge upload: `packaging`
does not bind a library repo (`library-stack-§7`), and releasing is git plus the commands in
[`docs/releasing.md`](docs/releasing.md).

**Re-vendoring needs nothing extra either.** `tools/prune-icons.lua`, which cuts a consumer's copied
`media/icons/` down to its `LibKa0s icons:` declaration and its `media/sounds/` down to its
`LibKa0s sounds:` declaration (no line: none), is pure Lua 5.1 with no dependencies beyond
the `lua5.1` and POSIX `find` above: `lua tools/prune-icons.lua <Addon>`.

**Regenerating the shipped art is the one thing that needs more**, and only when the art itself
changes. `tools/artwork/icon_cleaner.py` rebuilds `LibKa0s/media/icons/` and the generated
`LibKa0s/MediaIcons.lua` from three sets — Open Iconic, Phosphor and Game-icons — and is the
provenance record for that art, not a build step: the TGAs and the catalog it produces are committed.
You need it to add or replace an icon; you do not need it to fix a typo, run the suite, or cut a
release that does not touch the art. Its sibling `tools/artwork/bar_textures.py` synthesizes the
statusbars in `LibKa0s/media/textures/` from named constants — no network and no input files — and
needs Python 3, Pillow and NumPy only; `tools/artwork/glass_textures.py` does the same for the Glass
skin's border and fill, and `tools/artwork/dash_icon.py` the library's own `dash` icon. `tools/artwork/fonts.py` is the provenance record for the skin faces in
`LibKa0s/media/fonts/`, and for the Callout's two display faces beside them (Bebas Neue and Russo
One, SIL OFL 1.1, google/fonts' static files shipped unchanged with their `-OFL.txt` texts): `--fetch` downloads them from google/fonts at pinned commits, and Prototype
and Expressway's EULA from their authors' archives on dafont.com, and Expressway and the 2026-10-31
faces from the owner's WoW install, checking each SHA-256, into `tools/artwork/.cache/fonts/`, and `--build`
copies them in and cuts static weights from the five variable ones (Nunito, Vollkorn, Bitter, Inter,
Oxanium) with fontTools. `tools/skin_gallery.py`
crops in-game skin screenshots and builds the showcases in `media/screenshots/skins/`; it needs
Python 3, Pillow and NumPy only, and labels the showcases in the bundled Fira Sans SemiBold.

| Tool | Why | Install |
|---|---|---|
| Python 3 | The artwork tools are Python scripts (`tools/artwork/icon_cleaner.py`, `bar_textures.py`, `glass_textures.py`, `dash_icon.py`, `fonts.py`, `tools/skin_gallery.py` and `tools/glyph_safe_set.py`), `tools/consumers_table.py` is one too (standard library and git only), and so are the seed tools, `tools/seeds/libseeds.py` and `tools/seeds/classseeds.py` (standard library only; `docs/validate-seeds.md`; a new class-list run reads wago.tools, a `--replay` needs no network) | `sudo apt install python3` |
| pytest | Runs the seed tools' cases, `python3 -m pytest -q tools/seeds`, a line of the green gate in `CLAUDE.md`. Optional: without it, `python3 -m unittest discover -s tools/seeds` runs the same cases | `sudo apt install python3-pytest` |
| Pillow | Reads the source PNGs and writes the TGAs (`from PIL import Image`, in `icon_cleaner.py`, `bar_textures.py` and `glass_textures.py`); `skin_gallery.py` crops the screenshots and draws the showcase with it | `sudo apt install python3-pil` |
| NumPy | The recolor, solidify and normalize stages, the bar gradients and the Glass coverage are array work (`import numpy as np`, in `icon_cleaner.py`, `bar_textures.py` and `glass_textures.py`), as is `skin_gallery.py`'s edge search | `sudo apt install python3-numpy` |
| fontTools | `fonts.py --build`: cuts the static weights of Nunito, Vollkorn, Bitter, Inter and Oxanium from upstream's variable fonts (`fontTools.varLib.instancer`, inside `instance`); and `tools/glyph_safe_set.py`, which reads every shipped face's cmap to regenerate the kit's display-glyph safe set (`--check` reports a stale block). The suite never needs it | `sudo apt install python3-fonttools` |
| GitHub CLI | Fetches the upstream PNGs through `gh api`, which the script uses in place of raw.githubusercontent.com because that host times out from here often enough to be useless in a script; refreshing the kit's generated client name sets uses it too, by hand: `tools/client_globals_data.lua`'s header fetches Ketho/BlizzardInterfaceResources' `GlobalAPI.lua` and `FrameXML.lua` with `gh api` (the header comment of `tools/client_globals_data.lua`), and the script itself is pure Lua 5.1; `tools/seeds/libseeds.py freeze` reads the same files from raw.githubusercontent.com and falls back to `gh api` when that host fails | `sudo apt install gh && gh auth login` |
| resvg-py | `icon_cleaner.py` only: renders the Phosphor and Game-icons SVGs to 64×64 (`import resvg_py`, inside `render_svg`). No distro package exists, so it lives in a venv with its own Pillow and NumPy (below) | `python3 -m venv tools/artwork/.venv && tools/artwork/.venv/bin/pip install resvg-py pillow numpy` |
| `git` | `icon_cleaner.py --fetch` clones Phosphor and Game-icons shallowly at the commits pinned in the script, into `tools/artwork/.cache/src/` | already present (see above) |

**Ubuntu 24.04 trap:** `pip install pillow` fails on PEP 668's `EXTERNALLY-MANAGED` marker, and
`pipx` is no way round it here: Pillow and NumPy are libraries with no command to expose, so `pipx`
refuses them, and even forced in they land in a venv the system `python3` running these scripts never
sees. Use the distro packages above.

**The icon tool runs from its venv**, `tools/artwork/.venv` (gitignored, like the `.cache` beside
it), because resvg-py is pip-only — the PEP 668 trap above is exactly why it is a venv rather than a
system install. `bar_textures.py`, `glass_textures.py` and `fonts.py` keep using the system `python3`; run `fonts.py`
with `-I` too, since its cache holds downloaded fonts. Run the icon tool with `-I`: the
cache holds other people's repositories, read as data and never executed, and `-I` keeps the
interpreter from importing anything out of the working directory.

Verify:

```sh
python3 -c "import PIL, numpy; print(PIL.__version__, numpy.__version__)"
tools/artwork/.venv/bin/python -c "import resvg_py, PIL, numpy"
gh --version
tools/artwork/.venv/bin/python -I tools/artwork/icon_cleaner.py --fetch   # network: gh + git
tools/artwork/.venv/bin/python -I tools/artwork/icon_cleaner.py --build   # from the cache; no network
python3 tools/artwork/glass_textures.py                                    # no network
python3 -I tools/artwork/fonts.py --fetch --build                          # network: raw.githubusercontent.com, dl.dafont.com; reads the owner's WoW install
```

A clean rebuild must leave `git status` clean — the committed TGAs are what the tool produces.

**The voice packs are build-time art too, and the text-to-speech models never ship.** The 344 clips
in `LibKa0s/media/sounds/callout/` (43 lines in each of eight packs, 362 files with the credits and
license files, about 2.7 MB) were synthesized once, two packs on 2026-11-13 and six on 2026-11-14,
and are committed; nothing in the suite, a re-vendor or a release reads a model. No
generator script is committed: each pack's `CREDITS.md` is the recipe, naming the model and its
SHA-256, the synthesis settings, the text of each line, the trim and normalize step and the
encoding. Regenerating a pack, which only a changed line or a new voice needs, takes:

| Tool | Why | Where |
|---|---|---|
| piper-tts 1.8.0 (Python) | Synthesizes each line ([OHF-Voice/piper1-gpl](https://github.com/OHF-Voice/piper1-gpl); GPL-3.0, a build tool only, so none of its code is in the payload) | `pip install piper-tts==1.8.0` in a venv (the PEP 668 trap below applies) |
| The Piper voice models `en_US-kathleen-medium`, `en_US-joe-medium`, `en_US-kristin-medium`, `en_GB-cori-high`, `en_US-john-medium` and `en_US-norman-medium` (`.onnx` and `.onnx.json`) | The Piper voices, from [rhasspy/piper-voices](https://huggingface.co/rhasspy/piper-voices) (MIT); the SHA-256 of each `.onnx` is in its pack's `CREDITS.md` | downloaded beside the script, never committed |
| kokoro-onnx 0.6.1, with `kokoro-v1.0.onnx` and `voices-v1.0.bin` | Synthesizes `female-bella` ([thewh1teagle/kokoro-onnx](https://github.com/thewh1teagle/kokoro-onnx), MIT; the Kokoro-82M weights, Apache 2.0; its espeak-ng phonemizer is GPL-3.0, a build tool only); the two files' SHA-256 are in the pack's `CREDITS.md` | `pip install kokoro-onnx==0.6.1` in the same venv; the model files downloaded beside the script, never committed |
| ffmpeg (the imageio-ffmpeg build, 9.0.2), with rubberband and soxr | `female-bella`'s resample from 24,000 Hz, and `male-arena-john`'s pitch shift and filter chain (EQ, compressor, soft clip, limiter); the hall reverb is NumPy | `pip install imageio-ffmpeg` in the same venv |
| python-soundfile over libsndfile 1.2.2, and NumPy | The silence trim, the peak normalize and the Ogg Vorbis encode | in the same venv: `pip install soundfile numpy` |

What ships, and under what terms (the texts beside each pack). **The shape of a pack's license
files:** a `LICENSE-<id>.txt` is the verbatim text of a license that covers a source of the pack
(`LICENSE-CC0-1.0.txt`, `LICENSE-CC-BY-4.0.txt`, `LICENSE-Apache-2.0.txt`). A public-domain source
has no license text to carry, so its pack carries `LICENSE-PUBLIC-DOMAIN.txt` in that place: a
status note, not a license, naming the source, why it is in the public domain, and where its author
says so. Either way the file sits in the pack's folder beside its `CREDITS.md`, so it travels with
the pack under `library-stack-§7`'s sound subset, which keeps each pack whole. A license that lets
its URI stand in for its text (CC BY 3.0 §4(a): "a copy of, or the Uniform Resource Identifier
(URI) for, this License") is credited by that URI in `CREDITS.md`, and no text ships for it.

| Pack | Model | Licenses shipped | Attribution |
|---|---|---|---|
| `callout/female-kathleen/` | Piper `en_US-kathleen-medium`, fine-tuned from `en_US-hifi_tts_92-medium` | CC0 1.0 (the Nabu Casa kathleen dataset, `LICENSE-CC0-1.0.txt`); CC BY 4.0 (the Hi-Fi Multi-Speaker English TTS Dataset the base model was trained on, NVIDIA, `LICENSE-CC-BY-4.0.txt`) | **Required** by CC BY 4.0: `CREDITS.md`, this repo's README *Credits*, and the README of every consumer that ships the pack |
| `callout/male-joe/` | Piper `en_US-joe-medium`, fine-tuned from `nl_BE-rdh-medium` | CC0 1.0 (the Nabu Casa joe dataset and the base model's data, `LICENSE-CC0-1.0.txt`) | Not required; credited anyway in `CREDITS.md` and this repo's README |
| `callout/male-arena-john/` (the default voice) | Piper `en_US-john-medium` (as `male-john`), processed into an arena-announcer sound | Public domain (LibriVox, `LICENSE-PUBLIC-DOMAIN.txt`); the processing is own work and adds no terms | Not required; credited anyway in `CREDITS.md` and this repo's README |
| `callout/female-kristin/` | Piper `en_US-kristin-medium`, trained from scratch | Public domain (LibriVox, `LICENSE-PUBLIC-DOMAIN.txt`) | Not required; credited anyway |
| `callout/female-cori/` | Piper `en_GB-cori-high`, trained from scratch | Public domain (LibriVox, `LICENSE-PUBLIC-DOMAIN.txt`) | Not required; credited anyway |
| `callout/female-bella/` | Kokoro-82M v1.0, voice `af_bella` | Apache 2.0 (the model weights, `LICENSE-Apache-2.0.txt`); CC BY 4.0 (the SIWIS French Speech Synthesis Database in its training data, `LICENSE-CC-BY-4.0.txt`); CC BY 3.0 (Koniwa `tnc` in its training data, by its license's URI) | **Required** by CC BY 4.0 and CC BY 3.0: `CREDITS.md`, this repo's README *Credits*, and the README of every consumer that ships the pack. The rest of the training data is undisclosed (in part synthetic audio from closed commercial TTS); `CREDITS.md` records the caveat and the owner's acceptance of the risk on 2026-11-14 |
| `callout/male-john/` | Piper `en_US-john-medium`, fine-tuned from `en_US-kristin-medium` | Public domain (LibriVox, `LICENSE-PUBLIC-DOMAIN.txt`) | Not required; credited anyway |
| `callout/male-norman/` | Piper `en_US-norman-medium`, trained from scratch | Public domain (LibriVox, `LICENSE-PUBLIC-DOMAIN.txt`) | Not required; credited anyway |

## What this repo is verified with

From the repo root, with the development set installed:

```sh
lua5.1 tests/run.lua                                # the headless suite — 0 failed
~/.claude/dev-copilot/bin/ka0s-bounded luacheck .   # 0 warnings / 0 errors (file count: RESULTS.md)
lua5.1 tests/perf.lua                               # offline perf scenarios; exits 1 on a breach (not the green gate)
tests/_kit/run-automated-tests.sh --no-bundle --suite complexity   # sighted lizard; 0 functions above CCN 15
tests/_kit/run-automated-tests.sh                   # all of the above, frozen into a bundle
```

The first two are the **green gate**: no commit without both clean. The `luacheck` count is scoped by
`.luacheckrc`'s `exclude_files` — everything but `tests/_kit/`, which is a byte copy of `testkit/`
and would report every finding twice (`.luacheckrc:4`). 0/0 only means something if what you changed
is inside that set.

`tests/perf.lua` (from v1.137.0, LibKa0s#147) measures the creature index builds over a large
invented database generated in code (`tests/fixture_fdb_large.lua`); it needs nothing beyond Lua 5.1
and holds some 120 MB of heap at its peak, which the bounded runner allows. Its timings are for
orientation within one run; its row counts and byte ceilings are what fail it — see
[`docs/automated-tests/README.md`](docs/automated-tests/README.md).

## Keeping this file honest

`documentation-§7`: this file is checked at release alongside the rest of the doc set. A new tool a
test shells out to, a new import, or a dropped dependency changes this file **in the same commit**. A
dependency list that is wrong is the one defect that makes a new contributor's first hour their last.
