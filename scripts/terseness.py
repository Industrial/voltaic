#!/usr/bin/env python3
"""Terseness: Voltaic source against the Rust it generates (doc 144).

Doc 86 section 1.1's method, reproduced for the literate tree: code against code,
comments stripped from both sides, every crate in seed/GENERATION, plus the example
corpus against its goldens. Run from the repository root of a bootstrapped tree
(./bootstrap.sh has generated each crate's src/):

    python3 scripts/terseness.py            # the table, as markdown
    python3 scripts/terseness.py --json     # the same numbers as JSON

Source side: the contents of the counted fences (an info string of `voltaic` or `vlt`,
with backticks or tildes, and not marked `ignore`) of every `vlt/**/*.vlt.md` of a crate,
or a whole plain `*.vlt`; prose is not code and is not counted, and `--` comment lines are
dropped. Rust side: every `src/**/*.rs` of the crate, with `//`, `///`, `//!` and `/* */`
comments removed. Blank lines are dropped on both sides.

Three measures, each a ratio of Rust to Voltaic:
  lines       non-blank lines
  tokens      identifiers, numbers, string and char literals, and each punctuation
              character, by one regex applied identically to both sides
  characters  every character of a non-blank line, indentation included, newline not

"""
import json
import re
import sys
from pathlib import Path

TOKEN = re.compile(
    r"""[A-Za-z_][A-Za-z0-9_]*|[0-9][0-9A-Za-z_.]*|"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])'|->|=>|::|\S""",
    re.S,
)
FENCE = re.compile(r"^( {0,3})(`{3,}|~{3,})\s*(.*)$")


def fenced_code(text):
    out, fence = [], None
    for line in text.split("\n"):
        m = FENCE.match(line)
        if fence is None:
            if m:
                info = m.group(3).split()
                counted = bool(info) and info[0] in ("voltaic", "vlt") and "ignore" not in info
                fence = (m.group(2)[0], len(m.group(2)), counted)
            continue
        if m and m.group(2)[0] == fence[0] and len(m.group(2)) >= fence[1] and not m.group(3).strip():
            fence = None
            continue
        if fence[2]:
            out.append(line)
    return "\n".join(out)


def strip_rust_comments(src):
    out, i, n = [], 0, len(src)
    while i < n:
        c = src[i]
        if src.startswith("//", i):
            while i < n and src[i] != "\n":
                i += 1
        elif src.startswith("/*", i):
            depth = 1
            i += 2
            while i < n and depth:
                if src.startswith("/*", i):
                    depth += 1
                    i += 2
                elif src.startswith("*/", i):
                    depth -= 1
                    i += 2
                else:
                    i += 1
        elif c == "r" and re.match(r'r#*"', src[i:i + 8]) and (i == 0 or not (src[i - 1].isalnum() or src[i - 1] == "_")):
            hashes = len(re.match(r"r(#*)", src[i:]).group(1))
            end = src.find('"' + "#" * hashes, i + 2 + hashes)
            end = n if end < 0 else end + 1 + hashes
            out.append(src[i:end])
            i = end
        elif c == '"':
            j = i + 1
            while j < n and src[j] != '"':
                j += 2 if src[j] == "\\" else 1
            out.append(src[i:j + 1])
            i = j + 1
        elif c == "'":
            m = re.match(r"'(?:\\.[^']*|[^\\'])'", src[i:])
            if m:
                out.append(m.group(0))
                i += len(m.group(0))
            else:
                out.append(c)
                i += 1
        else:
            out.append(c)
            i += 1
    return "".join(out)


def measure(text):
    lines = [l.rstrip() for l in text.split("\n") if l.strip()]
    body = "\n".join(lines)
    return {
        "lines": len(lines),
        "tokens": len(TOKEN.findall(body)),
        "characters": sum(len(l) for l in lines),
    }


def add(a, b):
    return {k: a[k] + b[k] for k in a}


ZERO = {"lines": 0, "tokens": 0, "characters": 0}


def crates(root):
    for line in (root / "seed/GENERATION").read_text().splitlines():
        line = line.strip()
        if line and not line.startswith("#"):
            yield line.split()[0]


def source_of(path):
    text = path.read_text()
    if path.name.endswith(".md"):
        text = fenced_code(text)
    return "\n".join(l for l in text.split("\n") if not l.lstrip().startswith("--"))


def tree(root):
    vlt, rs, per = ZERO, ZERO, {}
    for crate in crates(root):
        c = root / "crates" / crate
        files = sorted(p for p in (c / "vlt").rglob("*") if p.name.endswith((".vlt", ".vlt.md")))
        v = ZERO
        for p in files:
            v = add(v, measure(source_of(p)))
        r = ZERO
        for p in sorted((c / "src").rglob("*.rs")):
            r = add(r, measure(strip_rust_comments(p.read_text())))
        per[crate] = (v, r)
        vlt, rs = add(vlt, v), add(rs, r)
    return vlt, rs, per


def examples(root):
    v, r = ZERO, ZERO
    for p in sorted((root / "examples").glob("*.vlt*")):
        if not p.name.endswith((".vlt", ".vlt.md")):
            continue
        stem = p.name.split(".vlt")[0]
        if not (root / "tests/golden" / f"{stem}.vrs").exists():
            continue
        v = add(v, measure(source_of(p)))
        r = add(r, measure(strip_rust_comments((root / "tests/golden" / f"{stem}.vrs").read_text())))
    return v, r


def ratio(r, v, k):
    return r[k] / v[k]


def main():
    root = Path.cwd()
    vlt, rs, per = tree(root)
    ev, er = examples(root)
    if "--json" in sys.argv:
        print(json.dumps({"compiler": {"vlt": vlt, "rs": rs}, "examples": {"vlt": ev, "rs": er},
                          "crates": {k: {"vlt": a, "rs": b} for k, (a, b) in per.items()}}, indent=1))
        return
    print(f"| Corpus | Measure | Voltaic source | Generated Rust | Ratio |\n|---|---|---:|---:|---:|")
    for name, v, r in (("compiler, %d crates" % len(per), vlt, rs), ("examples", ev, er)):
        for k in ("lines", "tokens", "characters"):
            print(f"| {name} | {k} | {v[k]:,} | {r[k]:,} | **{ratio(r, v, k):.3f}x** |")
    print("\n| Crate | lines | tokens | characters |\n|---|---:|---:|---:|")
    for k, (v, r) in per.items():
        print(f"| {k} | {ratio(r, v, 'lines'):.3f}x | {ratio(r, v, 'tokens'):.3f}x | {ratio(r, v, 'characters'):.3f}x |")
    print("\n| Crate | Voltaic lines | Rust lines | Voltaic characters | Rust characters |\n|---|---:|---:|---:|---:|")
    for k, (v, r) in per.items():
        print(f"| {k} | {v['lines']:,} | {r['lines']:,} | {v['characters']:,} | {r['characters']:,} |")


main()
