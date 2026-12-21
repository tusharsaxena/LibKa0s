#!/usr/bin/env python3
"""tools/seeds/recipes.py -- generate LibKa0s-Recipes-1.0's WoW Forever recipe table from a pinned wago.tools build.

WHAT THIS IS
    LibKa0s-Recipes-1.0 answers, for WoW Forever, what each recipe needs and makes: its reagents,
    the item it makes and how many (madeMin..madeMax), its skill ranks and the item that teaches it,
    with the reverse indexes ByReagent and ByMade built from them. ForeverDB has no reagent lists,
    so the table comes from the WoW Forever client's own DB2 data on wago.tools (product `wowf`,
    always with `?build=`, clients-10). It moved here from Ka0s Item Search (which had it from Ka0s
    Drop Watcher, DropWatcher#17 and #19) for Ka0s TradeCraft's plan, Task 0b, so both addons read
    one copy. It is GENERATED, not curated: no candidate, flag or ruling. A re-run on the same
    bundle writes the same bytes, and the gate test (tools/seeds/test_recipes.py) fails when the
    shipped file differs from the generator's output for its recorded bundle, so a hand edit is
    caught.

    The join, per recipe spell:
        SkillLineAbility   Spell, SkillLine, MinSkillLineRank, TrivialSkillLineRankLow (yellow),
                           TrivialSkillLineRankHigh (gray); the PROFESSIONS lines only (crafting, and
                           the gathering lines' recipes)
        SpellReagents      Reagent_0..7 and ReagentCount_0..7
        SpellEffect        Effect 24 (CREATE_ITEM): EffectItemType, the item the recipe makes, and
                           EffectBasePointsF and Variance, how many (the yield, below)
        SpellName          Name_lang, the recipe's name
        SkillLine          DisplayName_lang: the coverage gate's profession names
        ItemEffect         an item's spell: TriggerType 6 (LEARN_SPELL_ID) with SpellID the recipe spell,
                           or any trigger whose SpellID has a SpellEffect Effect 36 (LEARN_SPELL) whose
                           EffectTriggerSpell is the recipe spell
        ItemXItemEffect    ItemEffectID -> ItemID: the teaching item (the recipe item)
    A recipe the build gives no SpellReagents row is left out (it can use no reagent); a host's
    profession window learns such a recipe in game. A recipe no item teaches is a trainer's.

    The yield. The wowf DB2 carries no EffectBasePoints or EffectDieSides column: a CREATE_ITEM
    effect has EffectBasePointsF (the mean count) and Variance (the spread as a fraction of it).
    madeMin = round(base * (1 - Variance / 2)) and madeMax = round(base * (1 + Variance / 2)),
    each at least 1 (a base of 0 creates one item: the enchanting oils, the wands). On 1.60.1 the
    classic ranges come back exactly: Coarse Dynamite base 2, Variance 1 -> 1..3; Heavy Dynamite
    base 3, Variance 1.33 -> 1..5; Large Copper Bomb base 3, Variance 0.67 -> 2..4. A host's craft
    maths reads madeMin, so a count is never optimistic.

THE STEPS
    python3 tools/seeds/recipes.py status
    python3 tools/seeds/recipes.py derive --bundle docs/seed-research/<date>-forever-recipes --date <date> [--build <build>] [--replay]
    python3 tools/seeds/recipes.py apply  --bundle docs/seed-research/<date>-forever-recipes
    python3 tools/seeds/recipes.py check
    python3 tools/seeds/recipes.py crosscheck --bundle B --foreverdb <cache>/foreverdb.json   (dev time)

    `derive` downloads the seven tables whole into ${XDG_CACHE_HOME:-~/.cache}/ka0s-seeds/wago/
    (outside the checkout, as classseeds.py's cache is), runs the coverage gate, and freezes the
    EXTRACT into the bundle's raw/: the rows of the profession skill lines and of their spells only
    (the whole SpellEffect table is ~4 MB, the extract ~0.1 MB), each table's header kept.
    MANIFEST.json and SOURCES.md record the build, the date, every whole table's sha256 and row
    count as served, and the extract's digest. `--replay` re-derives the manifest from raw/ alone,
    with no network. `apply` writes LibKa0s/RecipesForever.lua from the bundle, and bumps the file's
    DATA_MINOR (its header's `Minor:` line) whenever the bytes it writes change, so a regenerated
    table always ships under a new minor (docs/releasing.md); `check` exits 1 unless that file
    equals the generator's output for the bundle and minor its own header names. `crosscheck` (dev
    time only) counts how many recipes' yellow and gray agree with ForeverDB's `sla` positions 3 and
    4 and prints counts and spell ids, never a ForeverDB value (GPL-3.0, clients-10). The date is
    always an argument; the tool never reads the clock.

    Like classseeds.py and libseeds.py, it imports nothing from the other seed tools (no shared
    helper, docs/validate-seeds.md -> Notes): the build pin, the cache and the CRLF writer are
    copied in below.

Python 3.8+ and its standard library only.
"""

from __future__ import annotations

import argparse
import csv
import gzip
import hashlib
import io
import json
import os
import re
import shutil
import sys
import urllib.error
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = HERE.parent.parent
RESEARCH = REPO / "docs" / "seed-research"

BUILDS_URL = "https://wago.tools/api/builds"
CSV_URL = "https://wago.tools/db2/{table}/csv?build={build}"
# wago.tools answers HTTP 403 to urllib's default agent (clients-10): identify the tool.
USER_AGENT = "LibKa0s-seed-check"
DOWNLOAD_CHUNK = 1 << 20
DATE_RE = re.compile(r"^\d{4}-\d{2}-\d{2}$")
NEWLINE = "\r\n"  # .gitattributes pins the working tree CRLF (`* text=auto eol=crlf`)
CACHE = Path(os.environ.get("XDG_CACHE_HOME") or Path.home() / ".cache") / "ka0s-seeds" / "wago"


def log(msg: str) -> None:
    print(msg, file=sys.stderr, flush=True)


def write_repo_text(path: Path, text: str) -> None:
    """Write a text file with CRLF terminators, as bytes (the repo is pinned eol=crlf)."""
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(text.replace("\r\n", "\n").replace("\n", NEWLINE).encode("utf-8"))


def write_json(path: Path, doc) -> None:
    write_repo_text(path, json.dumps(doc, indent=1, sort_keys=True, ensure_ascii=False) + "\n")


def http_get(url: str, accept: str = "*/*"):
    req = urllib.request.Request(url, headers={"User-Agent": USER_AGENT, "Accept": accept})
    try:
        return urllib.request.urlopen(req, timeout=300)
    except urllib.error.HTTPError as err:
        raise SystemExit("HTTP %s fetching %s: %s" % (err.code, url, err.reason))
    except urllib.error.URLError as err:
        raise SystemExit("Could not reach %s: %s (a new run needs network access)" % (url, err.reason))


def live_build(product: str) -> str:
    """The newest build of `product` on the builds API (newest first per product)."""
    data = json.load(http_get(BUILDS_URL, accept="application/json"))
    builds = data.get(product) or []
    if not builds:
        raise SystemExit("The builds API lists no '%s' build; pass --build." % product)
    return builds[0]["version"]


def fetch_table(table: str, build: str, cache_dir: Path) -> tuple[Path, str]:
    """`(cached CSV, provenance)`: the table of `build`, streamed into the cache once. Always with
    `?build=`: without it the site serves the PTR (clients-10)."""
    cache_dir.mkdir(parents=True, exist_ok=True)
    dest = cache_dir / ("%s-%s.csv" % (table, build))
    if dest.exists():
        return dest, "cache"
    url = CSV_URL.format(table=table, build=build)
    tmp = dest.with_suffix(".csv.part")
    log("  %-22s fetching %s" % (table, url))
    with http_get(url, accept="text/csv") as response, tmp.open("wb") as handle:
        served = response.headers.get("Date", "")
        shutil.copyfileobj(response, handle, DOWNLOAD_CHUNK)
    tmp.replace(dest)
    return dest, served


def as_int(value) -> int:
    try:
        return int(value or 0)
    except ValueError:
        return int(float(value))


def as_float(value) -> float:
    return float(value or 0)


PRODUCT = "wowf"
OUTPUT = "LibKa0s/RecipesForever.lua"
CREATE_ITEM = 24
LEARN_SPELL = 36
TRIGGER_LEARN = 6
MAX_REAGENTS = 8

# The tables read, in digest order, and why.
TABLES = (
    ("SkillLine", "the crafting professions' names (the coverage gate)"),
    ("SkillLineAbility", "recipe spell x skill line: MinSkillLineRank, TrivialSkillLineRankLow (yellow), "
                         "TrivialSkillLineRankHigh (gray)"),
    ("SpellReagents", "a recipe's reagents and counts (Reagent_0..7, ReagentCount_0..7)"),
    ("SpellEffect", "Effect 24 (CREATE_ITEM): EffectItemType, the item a recipe makes, and EffectBasePointsF and "
                    "Variance, how many; Effect 36 (LEARN_SPELL): "
                    "EffectTriggerSpell, the recipe a learning spell teaches"),
    ("SpellName", "a recipe's name (Name_lang)"),
    ("ItemEffect", "an item's spell and TriggerType: 6 (LEARN_SPELL_ID) teaches SpellID, or SpellID is a learning spell"),
    ("ItemXItemEffect", "ItemEffectID -> ItemID: the item that teaches a recipe"),
)

# The professions the table carries -> (the build's DisplayName_lang, required). Jewelcrafting is kept
# only when the build has it. The gathering lines (Drop Watcher's round 4, R4-DW-03) are kept
# when the build has them: WoW Forever gives Herbalism, Mining (smelting) and Fishing craftable
# recipes (Incense Candle is Herbalism's), and Skinning too if a build adds any. A gathering line's
# gathering spells have no reagent row, so only its recipes reach the table.
PROFESSIONS = {
    171: ("Alchemy", True),
    164: ("Blacksmithing", True),
    333: ("Enchanting", True),
    202: ("Engineering", True),
    165: ("Leatherworking", True),
    197: ("Tailoring", True),
    185: ("Cooking", True),
    129: ("First Aid", True),
    755: ("Jewelcrafting", False),
    182: ("Herbalism", False),
    186: ("Mining", False),
    356: ("Fishing", False),
    393: ("Skinning", False),
}
# Lua rows packed per line up to this width: the file ships in the payload, so the 1500-line cap binds it
# (layout-1), and one recipe per line would be ~2,500 lines. 400 keeps it under the 1000-line band.
WRAP = 400
# The builder is written in parts of at most PART_SIZE recipes (LibKa0s#158, IR-LK-158): the whole
# builder measured over the owner's 5 ms step budget offline, so LibKa0s-Recipes-1.0 runs one part a
# step. A part of 250 is some 0.15 ms in a fresh process and under 1 ms in a worn heap.
PART_SIZE = 250
HEADER_RE = re.compile(r"^-- (Build|Date|Inputs|Bundle|Minor): +(\S+)")


# ---------------------------------------------------------------------------
# The extract
# ---------------------------------------------------------------------------

def read_rows(path: Path) -> tuple[list[str], list[dict]]:
    """`(header, rows)` of a CSV (gzip or plain)."""
    opener = gzip.open if path.suffix == ".gz" else open
    with opener(path, "rt", encoding="utf-8", newline="") as handle:
        reader = csv.DictReader(handle)
        rows = list(reader)
        return list(reader.fieldnames or []), rows


def read_rows_text(text: str) -> tuple[list[str], list[dict]]:
    """`(header, rows)` of CSV text."""
    reader = csv.DictReader(io.StringIO(text, newline=""))
    rows = list(reader)
    return list(reader.fieldnames or []), rows


def csv_text(header: list[str], rows: list[dict]) -> str:
    out = io.StringIO()
    writer = csv.DictWriter(out, fieldnames=header, lineterminator="\n")
    writer.writeheader()
    for row in rows:
        writer.writerow(row)
    return out.getvalue()


def extract(full: dict[str, tuple[list[str], list[dict]]]) -> dict[str, str]:
    """`{table: CSV text}`: the professions' rows of each whole table, in the source's row order."""
    lines = set(PROFESSIONS)
    out = {}
    header, rows = full["SkillLine"]
    out["SkillLine"] = csv_text(header, [r for r in rows if as_int(r["ID"]) in lines])
    header, rows = full["SkillLineAbility"]
    sla = [r for r in rows if as_int(r["SkillLine"]) in lines]
    out["SkillLineAbility"] = csv_text(header, sla)
    spells = {as_int(r["Spell"]) for r in sla}
    header, rows = full["SpellReagents"]
    out["SpellReagents"] = csv_text(header, [r for r in rows if as_int(r["SpellID"]) in spells])
    header, rows = full["SpellEffect"]
    effects = [r for r in rows if (as_int(r["Effect"]) == CREATE_ITEM and as_int(r["SpellID"]) in spells)
               or (as_int(r["Effect"]) == LEARN_SPELL and as_int(r["EffectTriggerSpell"]) in spells)]
    out["SpellEffect"] = csv_text(header, effects)
    learners = {as_int(r["SpellID"]) for r in effects if as_int(r["Effect"]) == LEARN_SPELL}
    header, rows = full["SpellName"]
    out["SpellName"] = csv_text(header, [r for r in rows if as_int(r["ID"]) in spells])
    header, rows = full["ItemEffect"]
    item_effects = [r for r in rows if as_int(r["SpellID"]) in spells | learners]
    out["ItemEffect"] = csv_text(header, item_effects)
    ids = {as_int(r["ID"]) for r in item_effects}
    header, rows = full["ItemXItemEffect"]
    out["ItemXItemEffect"] = csv_text(header, [r for r in rows if as_int(r["ItemEffectID"]) in ids])
    return out


def digest(texts: dict[str, str]) -> str:
    """The sha256 of the extract: each table's name, a newline, then its CSV text, in TABLES order."""
    h = hashlib.sha256()
    for table, _why in TABLES:
        h.update(table.encode("utf-8") + b"\n" + texts[table].encode("utf-8"))
    return h.hexdigest()


def freeze_text(text: str, member: Path) -> None:
    """Gzip `text` into raw/ (mtime 0, so a re-freeze of one build is byte-stable)."""
    member.parent.mkdir(parents=True, exist_ok=True)
    with member.open("wb") as raw:
        with gzip.GzipFile(filename="", mode="wb", fileobj=raw, compresslevel=9, mtime=0) as dst:
            dst.write(text.encode("utf-8"))


def read_extract(bundle: Path) -> dict[str, str]:
    texts = {}
    for table, _why in TABLES:
        member = bundle / "raw" / ("%s.csv.gz" % table)
        if not member.exists():
            raise SystemExit("%s is missing raw/%s.csv.gz." % (bundle, table))
        with gzip.open(member, "rt", encoding="utf-8", newline="") as handle:
            texts[table] = handle.read()
    return texts


def parse_extract(texts: dict[str, str]) -> dict[str, list[dict]]:
    return {t: list(csv.DictReader(io.StringIO(texts[t], newline=""))) for t, _why in TABLES}


# ---------------------------------------------------------------------------
# The model
# ---------------------------------------------------------------------------

def coverage(rows: dict[str, list[dict]]) -> dict:
    """The coverage gate: every required profession is in SkillLine under its name and has a
    recipe. A failure is a SystemExit, never a quiet empty profession: fix the tool's map."""
    names = {as_int(r["ID"]): r["DisplayName_lang"] for r in rows["SkillLine"]}
    with_rows = {as_int(r["SkillLine"]) for r in rows["SkillLineAbility"]}
    present, absent = [], []
    for line, (name, required) in sorted(PROFESSIONS.items()):
        if line not in names:
            if required:
                raise SystemExit("Coverage gate: skill line %d (%s) is not in SkillLine." % (line, name))
            absent.append(line)
            continue
        if names[line] != name:
            raise SystemExit("Coverage gate: skill line %d is named %r, not %r." % (line, names[line], name))
        if line not in with_rows:
            if required:
                raise SystemExit("Coverage gate: skill line %d (%s) has no SkillLineAbility row." % (line, name))
            absent.append(line)
            continue
        present.append(line)
    return {"present": present, "absent": absent}


def reagents_of(row: dict, spell: int) -> dict[int, int]:
    out: dict[int, int] = {}
    for i in range(MAX_REAGENTS):
        item = as_int(row.get("Reagent_%d" % i))
        if item == 0:
            continue
        count = as_int(row.get("ReagentCount_%d" % i))
        if count <= 0 or item < 0 or item in out:
            raise SystemExit("Spell %d's reagent slot %d is %d x %d: the join needs a rule for it." % (spell, i, item, count))
        out[item] = count
    return out


def round_half_up(x: float) -> int:
    return int(x + 0.5)


def yield_of(row: dict, spell: int) -> tuple[int, int]:
    """`(madeMin, madeMax)` of a CREATE_ITEM effect: EffectBasePointsF is the mean count and Variance
    its spread as a fraction of it, each end rounded and at least 1 (a base of 0 creates one item).
    The build carries no EffectBasePoints / EffectDieSides; a build without these two columns, or
    with a negative value in one, is refused: the join needs a rule for it."""
    if "EffectBasePointsF" not in row or "Variance" not in row:
        raise SystemExit("Spell %d's CREATE_ITEM effect has no EffectBasePointsF or Variance column: "
                         "the yield needs a rule for this build." % spell)
    base, var = as_float(row["EffectBasePointsF"]), as_float(row["Variance"])
    if base < 0 or var < 0:
        raise SystemExit("Spell %d's yield is base %r, variance %r: the join needs a rule for it." % (spell, base, var))
    lo = max(1, round_half_up(base * (1 - var / 2)))
    hi = max(lo, round_half_up(base * (1 + var / 2)))
    return lo, hi


def teachers(rows: dict[str, list[dict]]) -> dict[int, list[int]]:
    """`{recipe spell: [item, ...]}`, ascending: the items that teach each spell. An item teaches a
    spell when one of its ItemEffect rows has TriggerType 6 (LEARN_SPELL_ID) and SpellID the spell,
    or (any trigger) a SpellID whose SpellEffect Effect 36 (LEARN_SPELL) has EffectTriggerSpell the
    spell (an item teaching several recipes at once)."""
    learns: dict[int, set] = {}
    for r in rows["SpellEffect"]:
        if as_int(r["Effect"]) == LEARN_SPELL:
            learns.setdefault(as_int(r["SpellID"]), set()).add(as_int(r["EffectTriggerSpell"]))
    items_of: dict[int, list[int]] = {}
    for r in rows["ItemXItemEffect"]:
        items_of.setdefault(as_int(r["ItemEffectID"]), []).append(as_int(r["ItemID"]))
    out: dict[int, set] = {}
    for r in rows["ItemEffect"]:
        spell, items = as_int(r["SpellID"]), items_of.get(as_int(r["ID"]), [])
        taught = set(learns.get(spell, ()))
        if as_int(r["TriggerType"]) == TRIGGER_LEARN:
            taught.add(spell)
        for s in taught:
            out.setdefault(s, set()).update(i for i in items if i > 0)
    return {s: sorted(v) for s, v in out.items() if v}


def build_model(rows: dict[str, list[dict]]) -> dict:
    """`{recipes: {spell: recipe}, stats: {...}}`. A recipe is `{skillLine, skillLines, min, yellow,
    gray, made, name, taught, reagents: {item: count}}`; `skillLines` lists every line in SkillLineAbility
    order when the spell is in more than one (a recipe two professions share); `taught` the items that
    teach it, ascending (empty: a trainer's recipe)."""
    reagents = {}
    for r in rows["SpellReagents"]:
        spell = as_int(r["SpellID"])
        if spell in reagents:
            raise SystemExit("Spell %d has two SpellReagents rows." % spell)
        reagents[spell] = reagents_of(r, spell)
    made, yields = {}, {}
    for r in sorted(rows["SpellEffect"], key=lambda e: (as_int(e["DifficultyID"]), as_int(e["EffectIndex"]))):
        spell = as_int(r["SpellID"])
        if as_int(r["Effect"]) == CREATE_ITEM and spell not in made and as_int(r["EffectItemType"]) > 0:
            made[spell] = as_int(r["EffectItemType"])
            yields[spell] = yield_of(r, spell)
    names = {as_int(r["ID"]): r["Name_lang"] for r in rows["SpellName"]}
    taught = teachers(rows)
    recipes: dict[int, dict] = {}
    spells, no_reagents = set(), set()
    for r in sorted(rows["SkillLineAbility"], key=lambda a: as_int(a["ID"])):
        spell, line = as_int(r["Spell"]), as_int(r["SkillLine"])
        if line not in PROFESSIONS:
            continue
        spells.add(spell)
        if not reagents.get(spell):
            no_reagents.add(spell)
            continue
        ranks = (as_int(r["MinSkillLineRank"]), as_int(r["TrivialSkillLineRankLow"]),
                 as_int(r["TrivialSkillLineRankHigh"]))
        if spell in recipes:
            have = recipes[spell]
            if (have["min"], have["yellow"], have["gray"]) != ranks:
                raise SystemExit("Spell %d's skill lines rank it differently: the join needs a rule for it." % spell)
            if line not in have["skillLines"]:
                have["skillLines"].append(line)
            continue
        lo, hi = yields.get(spell, (None, None))
        recipes[spell] = {"skillLine": line, "skillLines": [line], "min": ranks[0], "yellow": ranks[1],
                          "gray": ranks[2], "made": made.get(spell), "madeMin": lo, "madeMax": hi,
                          "name": names.get(spell),
                          "taught": taught.get(spell, []), "reagents": reagents[spell]}
    stats = {"spells": len(spells), "recipes": len(recipes), "noReagents": len(no_reagents),
             "unnamed": sum(1 for r in recipes.values() if r["name"] is None),
             "makesNoItem": sum(1 for r in recipes.values() if r["made"] is None),
             "yields": sum(1 for r in recipes.values() if r["made"] is not None and (r["madeMin"], r["madeMax"]) != (1, 1)),
             "shared": sum(1 for r in recipes.values() if len(r["skillLines"]) > 1),
             "taught": sum(1 for r in recipes.values() if r["taught"]),
             "taughtByMore": sum(1 for r in recipes.values() if len(r["taught"]) > 1),
             "perLine": {line: sum(1 for r in recipes.values() if r["skillLine"] == line)
                         for line in sorted(PROFESSIONS)}}
    return {"recipes": recipes, "stats": stats}


# ---------------------------------------------------------------------------
# The Lua file
# ---------------------------------------------------------------------------

def lua_string(text: str) -> str:
    return '"' + text.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n").replace("\r", "\\r") + '"'


def lua_row(spell: int, r: dict) -> str:
    parts = [str(spell), str(r["skillLine"]), str(r["min"]), str(r["yellow"]), str(r["gray"]),
             "nil" if r["made"] is None else str(r["made"]),
             "nil" if r["name"] is None else lua_string(r["name"]),
             str(r["taught"][0]) if r["taught"] else "nil"]
    for item in sorted(r["reagents"]):
        parts += [str(item), str(r["reagents"][item])]
    return "r(%s)" % ", ".join(parts)


def pack(items: list[str], indent: str) -> list[str]:
    lines, cur = [], ""
    for item in items:
        if cur and len(indent) + len(cur) + 1 + len(item) > WRAP:
            lines.append(indent + cur)
            cur = item
        else:
            cur = item if not cur else cur + " " + item
    if cur:
        lines.append(indent + cur)
    return lines


def yield_row(spell: int, r: dict) -> str | None:
    if r["made"] is None or (r["madeMin"], r["madeMax"]) == (1, 1):
        return None
    return "yields(%d, %d, %d)" % (spell, r["madeMin"], r["madeMax"])


def render(model: dict, manifest: dict, bundle_rel: str, minor: int) -> str:
    """The whole of LibKa0s/RecipesForever.lua at DATA_MINOR `minor`, LF-terminated (the writer
    makes it CRLF)."""
    recipes, stats = model["recipes"], model["stats"]
    present = ", ".join("%d %s" % (line, PROFESSIONS[line][0]) for line in manifest["professions"]["present"])
    absent = ", ".join("%d %s" % (line, PROFESSIONS[line][0]) for line in manifest["professions"]["absent"]) or "none"
    out = [
        "-- LibKa0s-Recipes-1.0 -- RecipesForever: WoW Forever's recipe table, a secondary file of the major.",
        "--",
        "-- GENERATED by tools/seeds/recipes.py (`recipes.py apply`) from the WoW Forever client's DB2 on",
        "-- wago.tools; never edit it by hand: tools/seeds/test_recipes.py fails when this file differs from",
        "-- the generator's output for the bundle and minor below (docs/validate-seeds.md -> The recipe table).",
        "--",
        "-- Build:   %s" % manifest["build"],
        "-- Date:    %s" % manifest["date"],
        "-- Inputs:  %s" % manifest["extractSha256"],
        "-- Bundle:  %s" % bundle_rel,
        "-- Minor:   %d" % minor,
        "--",
        "-- Inputs is the sha256 of the bundle's frozen extract (SkillLine, SkillLineAbility, SpellReagents,",
        "-- SpellEffect effects 24 and 36, SpellName, ItemEffect, ItemXItemEffect). Minor is DATA_MINOR,",
        "-- which `apply` raises whenever the bytes it writes change.",
        "-- Skill lines: %s." % present,
        "-- Absent: %s." % absent,
        "-- %d recipes; %d of the lines' spells have no reagent row in the build and are left out (a host's" % (
            stats["recipes"], stats["noReagents"]),
        "-- profession window learns those in game).",
        "-- %d recipes are taught by an item (%d by more than one); the other %d are a trainer's." % (
            stats["taught"], stats["taughtByMore"], stats["recipes"] - stats["taught"]),
        "-- %d recipes make more than one item, or a range (the yields() rows); every other recipe that makes" % (
            stats["yields"]),
        "-- an item makes exactly one.",
        "--",
        "-- It registers its minor on every client, and its builder on WoW Forever alone (LibKa0s-Compat-1.0's",
        "-- IsForever, asked once at load): elsewhere the rows below are never kept, and every lookup of the",
        "-- major answers empty. The builder is written in parts of at most %d recipes, and one part for the" % PART_SIZE,
        "-- yields(), shared() and teachers() rows: Recipes.lua runs one part a step when a host steps the",
        "-- build (LibKa0s#158), or every part in one go on a first lookup, builds the indexes from the table",
        "-- they fill and then lets the builder go.",
        "--   recipes[spell] = { skillLine, skillLines?, min, yellow, gray, made?, madeMin?, madeMax?, name?,",
        "--                      taught?, taughtBy?, reagents = { [item] = count } }",
        "-- skillLines is set only on a recipe two professions share. yellow and gray are",
        "-- TrivialSkillLineRankLow and TrivialSkillLineRankHigh; green is floor((yellow + gray) / 2).",
        "-- madeMin and madeMax are set with made: EffectBasePointsF and Variance, each end rounded, at least 1.",
        "-- taught is the item that teaches the recipe (the lowest id; ItemEffect -> ItemXItemEffect), nil for",
        "-- a trainer's recipe; taughtBy lists every such item, set only when more than one teaches it.",
        "",
        "local lib = LibStub and LibStub(\"LibKa0s-Recipes-1.0\", true)",
        "if not lib then return end",
        "",
        "local DATA_MINOR = %d" % minor,
        "-- Paired on the SHELL's minor as well as this file's own, as CorePixel.lua is.",
        "if lib.__dataMinor and lib.__dataMinor >= DATA_MINOR",
        "  and lib.__dataShellMinor == lib.MINOR then return end",
        "lib.__dataMinor      = DATA_MINOR",
        "lib.__dataShellMinor = lib.MINOR",
        "",
        "lib.MODULES = lib.MODULES or {}",
        "lib.MODULES.RecipesForever = DATA_MINOR",
        "",
        "local compat = LibStub(\"LibKa0s-Compat-1.0\", true)",
        "if not (compat and compat.IsForever and compat.IsForever() == true) then return end",
        "",
        "local BUILD = %s" % lua_string(manifest["build"]),
        "",
        "-- The builder, let go once Recipes.lua has run it: each part fills `recipes`, the table part() sets.",
        "local recipes",
        "local function r(spell, skillLine, min, yellow, gray, made, name, taught, ...)",
        "    local reagents = {}",
        "    for i = 1, select(\"#\", ...), 2 do",
        "        local item, count = select(i, ...)",
        "        reagents[item] = count",
        "    end",
        "    local one = made and 1 or nil",
        "    recipes[spell] = { skillLine = skillLine, min = min, yellow = yellow, gray = gray, made = made,",
        "        madeMin = one, madeMax = one, name = name, taught = taught, reagents = reagents }",
        "end",
        "local function yields(spell, lo, hi)",
        "    recipes[spell].madeMin, recipes[spell].madeMax = lo, hi",
        "end",
        "local function shared(spell, ...)",
        "    recipes[spell].skillLines = { ... }",
        "end",
        "local function teachers(spell, ...)",
        "    recipes[spell].taughtBy = { ... }",
        "end",
        "local parts = {",
    ]
    order = sorted(recipes, key=lambda s: (list(PROFESSIONS).index(recipes[s]["skillLine"]), recipes[s]["min"], s))
    # One entry per row: a profession's heading (a comment) or a recipe. A part closes after
    # PART_SIZE recipes; a heading opens the line it names inside whichever part it falls in.
    rows = []
    for line in PROFESSIONS:
        spells = [s for s in order if recipes[s]["skillLine"] == line]
        if spells:
            rows.append(("--", "-- %s (%d): %d recipes" % (PROFESSIONS[line][0], line, len(spells))))
            rows += [("r", lua_row(s, recipes[s])) for s in spells]
    part, n = [], 0

    def close(lines):
        out.append("    function()")
        out.extend(lines)
        out.append("    end,")

    def flush(items):
        return pack(items, "        ") if items else []

    pending = []
    for kind, text in rows:
        if kind == "--":
            part += flush(pending)
            pending = []
            part.append("        " + text)
            continue
        pending.append(text)
        n += 1
        if n == PART_SIZE:
            close(part + flush(pending))
            part, pending, n = [], [], 0
    if n or part:
        close(part + flush(pending))
    tail = []
    yieldRows = [y for y in (yield_row(s, recipes[s]) for s in order) if y]
    if yieldRows:
        tail.append("        -- recipes that make more than one item, or a range (madeMin, madeMax)")
        tail += pack(yieldRows, "        ")
    sharedRows = ["shared(%d, %s)" % (s, ", ".join(str(x) for x in recipes[s]["skillLines"]))
                  for s in order if len(recipes[s]["skillLines"]) > 1]
    if sharedRows:
        tail.append("        -- recipes more than one profession teaches")
        tail += pack(sharedRows, "        ")
    teachRows = ["teachers(%d, %s)" % (s, ", ".join(str(x) for x in recipes[s]["taught"]))
                 for s in order if len(recipes[s]["taught"]) > 1]
    if teachRows:
        tail.append("        -- recipes more than one item teaches")
        tail += pack(teachRows, "        ")
    if tail:
        close(tail)
    out += [
        "}",
        "",
        "-- Part i of the builder into `t`.",
        "local function part(i, t)",
        "    recipes = t",
        "    parts[i]()",
        "end",
        "",
        "-- Every part in one go: the recipe table.",
        "local rows = function()",
        "    local t = {}",
        "    for i = 1, #parts do part(i, t) end",
        "    return t",
        "end",
        "",
        "lib.__data = { build = BUILD, rows = rows, parts = #parts, part = part }",
        "lib.__built = nil   -- a newer table than the one already indexed: index again on the next lookup",
        "",
    ]
    return "\n".join(out)


# ---------------------------------------------------------------------------
# The bundle
# ---------------------------------------------------------------------------

def format_sources(manifest: dict, bundle_rel: str) -> str:
    rows = "\n".join("| `%s` | %s | %s | %d | %d | `%s` | <%s> |" % (
        t["table"], t["why"], t["served"], t["rows"], t["extractRows"], t["sha256"], t["url"])
        for t in manifest["tables"])
    present = ", ".join("%d %s" % (line, PROFESSIONS[line][0]) for line in manifest["professions"]["present"])
    absent = ", ".join("%d %s" % (line, PROFESSIONS[line][0]) for line in manifest["professions"]["absent"]) or "none"
    s = manifest["stats"]
    return """# Sources — LibKa0s-Recipes-1.0 recipe table, %(date)s (WoW Forever)

Generated by `tools/seeds/recipes.py derive`. Frozen: this directory is never edited after the run, apart from the
hand-written `ANALYSIS.md`.

| Field | Value |
| --- | --- |
| Seed | the recipe table (`%(output)s`, generated) |
| Product | `%(product)s` (WoW Forever) |
| Build | `%(build)s` |
| Date | %(date)s (the run's argument) |
| Extract sha256 | `%(sha)s` (the `Inputs:` line of the generated file's header) |
| Skill lines present | %(present)s |
| Skill lines absent | %(absent)s |
| Recipes | %(recipes)d (%(noReagents)d of the lines' %(spells)d spells have no reagent row and are left out) |
| Recipes making no item | %(makesNoItem)d (enchantments and the like) |
| Recipes making more than one item, or a range | %(yields)d |
| Recipes two professions share | %(shared)d |
| Recipes an item teaches | %(taught)d (%(taughtByMore)d by more than one item); the other %(trainer)d are a trainer's |

## Tables

`Rows` and `sha256` are the whole table as served; `Extract` is the rows frozen into `raw/` (the professions' rows,
each table's header kept).

| Table | Why | Served | Rows | Extract | sha256 | URL |
| --- | --- | --- | --- | --- | --- | --- |
%(rows)s

`recipes.py derive --replay --bundle %(bundle)s --date %(date)s` re-derives this bundle's manifest from `raw/`
offline; `recipes.py apply --bundle %(bundle)s` regenerates `%(output)s` from it.
""" % {"date": manifest["date"], "output": OUTPUT, "product": PRODUCT, "build": manifest["build"],
       "sha": manifest["extractSha256"], "present": present, "absent": absent, "rows": rows, "bundle": bundle_rel,
       "recipes": s["recipes"], "noReagents": s["noReagents"], "spells": s["spells"],
       "makesNoItem": s["makesNoItem"], "yields": s["yields"], "shared": s["shared"], "taught": s["taught"],
       "taughtByMore": s["taughtByMore"], "trainer": s["recipes"] - s["taught"]}


def rel(path: Path, repo: Path) -> str:
    try:
        return path.resolve().relative_to(repo.resolve()).as_posix()
    except ValueError:
        return path.as_posix()


def derive(bundle: Path, date: str, build: str, replay: bool, cache_dir: Path, repo: Path) -> dict:
    tables = []
    if replay:
        texts = read_extract(bundle)
        old = json.loads((bundle / "MANIFEST.json").read_text(encoding="utf-8"))
        if old["build"] != build or old["date"] != date:
            raise SystemExit("--replay: the bundle is %s (%s), not %s (%s)." % (old["build"], old["date"], build, date))
        why = dict(TABLES)
        tables = [dict(t, why=why[t["table"]]) for t in old["tables"]]
    else:
        full = {}
        for table, why in TABLES:
            source, served = fetch_table(table, build, cache_dir)
            full[table] = read_rows(source)
            tables.append({"table": table, "why": why, "served": served or "cache", "rows": len(full[table][1]),
                           "sha256": hashlib.sha256(source.read_bytes()).hexdigest(),
                           "url": CSV_URL.format(table=table, build=build)})
        texts = extract(full)
    rows = parse_extract(texts)
    professions = coverage(rows)
    model = build_model(rows)
    for t in tables:
        t["extractRows"] = len(rows[t["table"]])
    manifest = {"build": build, "date": date, "product": PRODUCT, "extractSha256": digest(texts),
                "professions": professions, "tables": tables,
                "stats": {k: v for k, v in model["stats"].items() if k != "perLine"},
                "perLine": {str(k): v for k, v in model["stats"]["perLine"].items()}}
    if not replay:
        for table, _why in TABLES:
            freeze_text(texts[table], bundle / "raw" / ("%s.csv.gz" % table))
    write_json(bundle / "MANIFEST.json", manifest)
    write_repo_text(bundle / "SOURCES.md", format_sources(manifest, rel(bundle, repo)))
    return manifest


def generate(bundle: Path, repo: Path, minor: int = 1) -> str:
    """The generator's output for `bundle` at DATA_MINOR `minor`: the Lua text, LF-terminated."""
    manifest = json.loads((bundle / "MANIFEST.json").read_text(encoding="utf-8"))
    texts = read_extract(bundle)
    sha = digest(texts)
    if sha != manifest["extractSha256"]:
        raise SystemExit("%s: raw/ digests to %s, the manifest records %s." % (bundle, sha, manifest["extractSha256"]))
    rows = parse_extract(texts)
    if coverage(rows) != manifest["professions"]:
        raise SystemExit("%s: the extract's professions differ from the manifest's." % bundle)
    return render(build_model(rows), manifest, rel(bundle, repo), minor)


def crosscheck(model: dict, sla: dict) -> dict:
    """Dev time only: compare each recipe's min, yellow and gray with ForeverDB's `sla[spell]` rows
    (`{skillLine, min, yellow, gray, ...}`, positions 1-4) and answer COUNTS and spell ids only.
    ForeverDB is GPL-3.0 evidence: nothing it holds is written into the repo (clients-§10)."""
    out = {"recipes": len(model["recipes"]), "inSla": 0, "match": 0, "minMatch": 0, "noLineRow": 0,
           "mismatch": []}
    for spell, r in sorted(model["recipes"].items()):
        rows = sla.get(str(spell)) or sla.get(spell)
        if not rows:
            continue
        out["inSla"] += 1
        row = next((x for x in rows if isinstance(x, list) and len(x) >= 4 and x[0] == r["skillLine"]), None)
        if row is None:
            out["noLineRow"] += 1
            continue
        if (row[2], row[3]) == (r["yellow"], r["gray"]):
            out["match"] += 1
        else:
            out["mismatch"].append(spell)
        if row[1] == r["min"]:
            out["minMatch"] += 1
    return out


def header_fields(text: str) -> dict[str, str]:
    out = {}
    for line in text.splitlines()[:24]:
        m = HEADER_RE.match(line)
        if m:
            out[m.group(1)] = m.group(2)
    return out


def check(repo: Path) -> tuple[bool, str]:
    """`(ok, message)`: does the shipped file equal the generator's output for its own bundle?"""
    path = repo / OUTPUT
    if not path.exists():
        return False, "%s is missing." % OUTPUT
    shipped = path.read_bytes().decode("utf-8").replace("\r\n", "\n")
    fields = header_fields(shipped)
    if "Bundle" not in fields:
        return False, "%s names no bundle in its header." % OUTPUT
    if "Minor" not in fields or not fields["Minor"].isdigit():
        return False, "%s names no Minor in its header." % OUTPUT
    want = generate(repo / fields["Bundle"], repo, int(fields["Minor"]))
    if shipped != want:
        return False, "%s differs from the generator's output for %s: regenerate it with `recipes apply`." % (
            OUTPUT, fields["Bundle"])
    return True, "OK %s (%s, %s, minor %s)" % (OUTPUT, fields.get("Build"), fields["Bundle"], fields["Minor"])


def apply(bundle: Path, repo: Path) -> tuple[str, int, bool]:
    """Write the Lua file from `bundle`: `(text, minor, changed)`. The shipped file's minor is kept when
    the output is byte-identical at it, and raised by one otherwise (1 for a file not yet written)."""
    path = repo / OUTPUT
    old = path.read_bytes().decode("utf-8").replace("\r\n", "\n") if path.exists() else None
    minor = int(header_fields(old).get("Minor", "0") or 0) if old is not None else 0
    if old is not None and minor >= 1:
        text = generate(bundle, repo, minor)
        if text == old:
            return text, minor, False
    minor += 1
    text = generate(bundle, repo, minor)
    write_repo_text(path, text)
    return text, minor, True


# ---------------------------------------------------------------------------
# The CLI
# ---------------------------------------------------------------------------

def _date(value: str) -> str:
    if not DATE_RE.match(value):
        raise argparse.ArgumentTypeError("a date is YYYY-MM-DD; got %r" % value)
    return value


def bundles(root: Path = RESEARCH) -> list[Path]:
    return sorted(p for p in root.glob("*-forever-recipes*") if (p / "MANIFEST.json").exists())


def parse_args(argv):
    parser = argparse.ArgumentParser(description="Generate LibKa0s-Recipes-1.0's WoW Forever recipe table from a wago.tools build.",
                                     epilog="The procedure is docs/validate-seeds.md (flavor forever-recipes).")
    parser.add_argument("--repo", type=Path, default=REPO, help=argparse.SUPPRESS)
    parser.add_argument("--cache-dir", type=Path, default=CACHE, help="the per-build download cache")
    acts = parser.add_subparsers(dest="action", required=True)
    acts.add_parser("status", help="is the live wowf build newer than the generated file's?")
    der = acts.add_parser("derive", help="freeze the extract and write MANIFEST.json and SOURCES.md")
    der.add_argument("--bundle", type=Path, required=True)
    der.add_argument("--date", type=_date, required=True)
    der.add_argument("--build", help="pin this build instead of the live one")
    der.add_argument("--replay", action="store_true", help="read only the bundle's raw/, no network")
    app = acts.add_parser("apply", help="write the Lua file from the bundle (raising DATA_MINOR when it changes)")
    app.add_argument("--bundle", type=Path, required=True)
    acts.add_parser("check", help="exit 1 unless the Lua file equals the generator's output")
    cross = acts.add_parser("crosscheck", help="dev time: counts of yellow/gray agreeing with ForeverDB's sla")
    cross.add_argument("--bundle", type=Path, required=True)
    cross.add_argument("--foreverdb", type=Path, required=True,
                       help="foreverdb.json from dev-copilot's scripts/foreverdb.py fetch (its cache folder)")
    return parser.parse_args(argv)


def main(argv=None) -> int:
    args = parse_args(argv)
    repo = args.repo
    if args.action == "status":
        live = live_build(PRODUCT)
        path = repo / OUTPUT
        built = header_fields(path.read_text(encoding="utf-8")).get("Build") if path.exists() else None
        print(("CURRENT %s (%s)" if built == live else "NEW %s (generated from %s)") % (live, built or "nothing"))
        return 0
    if args.action == "derive":
        build = args.build
        if not build and args.replay:
            build = json.loads((args.bundle / "MANIFEST.json").read_text(encoding="utf-8"))["build"]
        build = build or live_build(PRODUCT)
        m = derive(args.bundle, args.date, build, args.replay, args.cache_dir, repo)
        s = m["stats"]
        print("derived %s: %d recipes (%d spells without reagents), lines %s, absent %s, extract %s" % (
            build, s["recipes"], s["noReagents"], m["professions"]["present"], m["professions"]["absent"],
            m["extractSha256"]))
        return 0
    if args.action == "apply":
        text, minor, changed = apply(args.bundle, repo)
        print("%s %s at DATA_MINOR %d (%d lines)" % ("wrote" if changed else "unchanged", OUTPUT, minor, text.count("\n")))
        return 0
    if args.action == "crosscheck":
        sla = json.loads(args.foreverdb.read_text(encoding="utf-8")).get("sla") or {}
        model = build_model(parse_extract(read_extract(args.bundle)))
        c = crosscheck(model, sla)
        print("recipes %d, in sla %d, yellow+gray agree %d, min agrees %d, no row for the line %d, disagree %d%s" % (
            c["recipes"], c["inSla"], c["match"], c["minMatch"], c["noLineRow"], len(c["mismatch"]),
            (" (spells %s)" % ", ".join(str(s) for s in c["mismatch"][:20])) if c["mismatch"] else ""))
        return 0
    ok, msg = check(repo)
    print(msg)
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
