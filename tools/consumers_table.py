#!/usr/bin/env python3
"""consumers_table.py: keep the Consumers table of docs/releasing.md equal to the addons' source.

Reads every roster addon (WowAddonStandards standards/ADDONS.md) at its checked-out commit, finds each
LibKa0s major its own Lua looks up, and compares that with the table: the Consumers cell, and the
"Lookups at ..." sentence that opens the third cell. The prose after that sentence is a record and is
never touched.

A lookup is one of these, outside a comment, libs/ and tests/:
  LibStub("LibKa0s-X-1.0", true)      the plain form
  lib("LibKa0s-X-1.0")                a host's own helper, called with the name
  local X_MAJOR = "LibKa0s-X-1.0"     a file-level constant holding the name
A name in a diagnostics list, or one that is only printed, is not a lookup.

Usage, from the LibKa0s root with the addons beside it:
  python3 tools/consumers_table.py                    compare; exit 1 and list each difference
  python3 tools/consumers_table.py --write "LABEL"    rewrite both parts of each row, the sentence
                                                      reading "Lookups at LABEL"

A major the addons use that has no row is reported, never added: a new row is written by hand first.
"""
import argparse
import re
import subprocess
import sys
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DOC = ROOT / "docs" / "releasing.md"
ROSTER = ROOT.parent / "WowAddonStandards" / "standards" / "ADDONS.md"
MAJOR = r'"(LibKa0s-[A-Za-z]+-1\.0)"'
LOOKUP = re.compile(r"\w\(\s*" + MAJOR + r"|^\s*local\s+\w+\s*=\s*" + MAJOR)
PLACE = r"`[^`]+` (?:in every host in the Consumers cell|\([^)]*\))"
LEAD = re.compile(r"\*\*Lookups at [^*]*:\*\* " + PLACE + r"(?:; " + PLACE + r")*\.")
ROW = re.compile(r"^\| `(LibKa0s-[A-Za-z]+-1\.0)` \| ([^|]*?) \| (.*)$")


def roster():
    text = ROSTER.read_text(encoding="utf-8")
    section = text.split("## In-scope addons", 1)[1].split("\n## ", 1)[0]
    names = re.findall(r"^\|[^|]*\| `\.\./\.\./(\w+)/`", section, re.M)
    if not names:
        sys.exit("no addon found in " + str(ROSTER))
    return names


def lookups(addons):
    """{major: {path: set of hosts}} at each addon's HEAD."""
    found = defaultdict(lambda: defaultdict(set))
    for addon in addons:
        run = subprocess.run(
            ["git", "-C", str(ROOT.parent / addon), "grep", "-I", "-E", MAJOR, "HEAD", "--",
             "*.lua", ":!libs", ":!tests"], capture_output=True, text=True, encoding="utf-8")
        if run.returncode > 1:
            sys.exit(addon + ": " + run.stderr.strip())
        for line in run.stdout.splitlines():
            _, path, code = line.split(":", 2)
            for match in LOOKUP.finditer(code.split("--", 1)[0]):
                found[match.group(1) or match.group(2)][path].add(addon)
    return found


def cells(paths, label):
    """The Consumers cell and the opening sentence for one major."""
    hosts = sorted(set().union(*paths.values()))
    places = []
    for path, where in sorted(paths.items(), key=lambda item: (-len(item[1]), item[0])):
        every = len(where) == len(hosts) and len(hosts) > 1
        places.append("`%s` %s" % (path, "in every host in the Consumers cell" if every
                                   else "(" + ", ".join(sorted(where)) + ")"))
    return ", ".join(hosts), "**Lookups at %s:** %s." % (label, "; ".join(places))


def body(sentence):
    return sentence.split(":** ", 1)[1]


def main():
    args = argparse.ArgumentParser(description="Compare or rewrite the Consumers table.")
    args.add_argument("--write", metavar="LABEL")
    label = args.parse_args().write
    found = lookups(roster())
    text = DOC.read_bytes().decode("utf-8")
    end = "\r\n" if "\r\n" in text else "\n"
    lines, rows, drift = text.split(end), set(), []
    for at, line in enumerate(lines):
        row = ROW.match(line)
        if not row:
            continue
        major, hosts, rest = row.groups()
        rows.add(major)
        lead = LEAD.match(rest)
        if not lead:
            sys.exit(major + ": the third cell does not open with a readable Lookups sentence")
        if major not in found:
            drift.append(major + ": no addon looks it up any more")
            continue
        want_hosts, want = cells(found[major], label or "")
        if hosts != want_hosts:
            drift.append("%s: Consumers should read %s" % (major, want_hosts))
        if body(lead.group(0)) != body(want):
            drift.append("%s: lookups should read %s" % (major, body(want)))
        if label:
            lines[at] = "| `%s` | %s | %s%s" % (major, want_hosts, want, rest[lead.end():])
    missing = sorted(set(found) - rows)
    drift += [major + ": has no row" for major in missing]
    if label:
        DOC.write_bytes(end.join(lines).encode("utf-8"))
        print("%d rows written" % len(rows & set(found)))
        for item in missing:
            print(item + ": has no row, add it by hand")
        return 1 if missing else 0
    print("\n".join(drift) if drift else "the Consumers table matches the addons (%d majors)" % len(rows))
    return 1 if drift else 0


if __name__ == "__main__":
    sys.exit(main())
