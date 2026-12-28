#!/usr/bin/env python3
"""Lift coverage: how much of a dependency `voltaic lift` turns into Voltaic (doc 144 §6).

Industrial/voltaic#533 leaf 1. Each crate's `src/**/*.rs` is copied under OUT, and every
file is lifted with `voltaic lift --json --out <file>.vlt`. The tables are then read from
the lift's own JSON report and from the lifted `.vlt`:

    python3 scripts/lift_coverage.py --voltaic target/debug/voltaic --out .tmp/lift \\
        ~/.cargo/registry/src/<index>/itoa-1.0.19 ...

Columns:
  items              top-level items of the input, as `syn` counts them
  kept whole         items kept verbatim in a `rust` block
  statements kept    statements inside a lifted function kept in a `rust` block
  round trip         files whose lifted `.vlt` builds back to the same Rust
  lines in rust      non-blank, non-comment lines of the `.vlt` inside a `rust` block
  clean / hatched    lifted definitions (a signature line) with no `rust` block in their
                     body, and with one; the second kind's row cannot see the block
  fns kept whole     `fn` items inside the top-level `rust` blocks

The definition count reads the `.vlt`'s layout, not a parse, so it is an estimate.
"""
import argparse
import collections
import json
import re
import shutil
import subprocess
import sys
from pathlib import Path

FN = re.compile(r'^\s*(pub(\([^)]*\))?\s+)?(default\s+)?(const\s+)?(unsafe\s+)?(async\s+)?(extern\s+"[^"]*"\s+)?fn\s+\w')
SIG = re.compile(r"^(\s*)(?:pub(?:\([^)]*\))?\s+)?([a-z_][A-Za-z0-9_']*)\s+:\s")


def indent(line):
    return len(line) - len(line.lstrip(" "))


def analyse(vlt):
    """Lines, lines in `rust` blocks, clean and hatched definitions, `fn`s kept whole."""
    total = in_rust = clean = hatched = fns_kept = 0
    rust_at = None
    current = None  # [indent, name, hatched]

    def close():
        nonlocal clean, hatched, current
        if current is not None:
            if current[2]:
                hatched += 1
            else:
                clean += 1
        current = None

    for line in vlt.read_text().split("\n"):
        text = line.strip()
        if not text or text.startswith("--"):
            continue
        total += 1
        at = indent(line)
        if rust_at is not None and at > rust_at:
            in_rust += 1
            if rust_at == 0 and FN.match(line):
                fns_kept += 1
            continue
        rust_at = None
        if current is not None and at <= current[0] and not text.startswith(current[1] + " "):
            close()
        if text == "rust":
            rust_at = at
            in_rust += 1
            if current is not None:
                current[2] = True
            continue
        signature = SIG.match(line)
        if signature and not text.startswith("import"):
            close()
            current = [at, signature.group(2), False]
    close()
    return total, in_rust, clean, hatched, fns_kept


def bucket(message):
    """The reason a construct was kept, grouped."""
    if message.startswith("kept macro") or "macro call" in message:
        return "macro definition or call"
    if "`where` clause" in message:
        return "impl or type with a `where` clause"
    if "attribute" in message:
        return "attribute (`cfg`, `inline`, `cfg_attr`, …)"
    if message.startswith("kept trait"):
        return "trait"
    if message.startswith("kept mod"):
        return "module"
    if "derives nothing" in message:
        return "type with no `#[derive]`"
    if "does not build" in message:
        return "lifted form does not build, or not to the same Rust"
    if message.startswith("kept statement"):
        return "statement: path, expression or pattern with no lifted form"
    if any(k in message for k in ("lifetime or a const parameter", "type parameter", "type argument", "not a path")):
        return "generics the surface cannot spell"
    return "other"


def lift(voltaic, out, crate):
    """Copy one crate's sources under OUT and lift every file."""
    target = out / crate.name
    if target.exists():
        shutil.rmtree(target)
    shutil.copytree(crate / "src", target / "src")
    for rs in sorted(target.rglob("*.rs")):
        report = subprocess.run(
            [voltaic, "lift", "--json", "--out", str(rs.with_suffix(".vlt")), str(rs)],
            capture_output=True, text=True, check=False,
        )
        rs.with_suffix(".json").write_text(report.stdout)
    return target


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--voltaic", required=True)
    parser.add_argument("--out", required=True, type=Path)
    parser.add_argument("crates", nargs="+", type=Path)
    args = parser.parse_args()
    args.out.mkdir(parents=True, exist_ok=True)

    rows, reasons, per_crate = [], collections.Counter(), {}
    for crate in args.crates:
        target = lift(args.voltaic, args.out, crate)
        totals, kept_for = collections.Counter(), collections.Counter()
        for rs in sorted(target.rglob("*.rs")):
            report = json.loads(rs.with_suffix(".json").read_text() or "{}")
            totals["files"] += 1
            totals["rs_lines"] += sum(1 for line in rs.read_text().split("\n") if line.strip())
            totals["items"] += report.get("items", 0)
            totals["kept"] += report.get("kept", 0)
            totals["verified"] += 1 if report.get("verified") else 0
            for d in report.get("diagnostics", []):
                if d["code"] != "VLT0197":
                    continue
                totals["statements"] += d["message"].startswith("kept statement")
                kept_for[bucket(d["message"])] += 1
                reasons[bucket(d["message"])] += 1
            vlt = rs.with_suffix(".vlt")
            if vlt.exists():
                lines, rust, clean, hatched, fns = analyse(vlt)
                totals.update(vlt_lines=lines, in_rust=rust, clean=clean, hatched=hatched, fns_kept=fns)
        rows.append((crate.name, totals))
        per_crate[crate.name] = kept_for

    def row(name, t, bold=""):
        cells = [
            name, t["files"], t["rs_lines"], t["items"],
            f"{t['kept']} ({100 * t['kept'] / max(t['items'], 1):.0f}%)", t["statements"],
            f"{t['verified']}/{t['files']}", f"{100 * t['in_rust'] / max(t['vlt_lines'], 1):.0f}%",
            t["clean"], t["hatched"], t["fns_kept"],
        ]
        return "| " + " | ".join(f"{bold}{c}{bold}" for c in cells) + " |"

    print("| Crate | Files | Rust lines | Items | Kept whole | Statements kept | Round trip "
          "| Lines in `rust` | Definitions clean | Definitions with `rust` | `fn`s kept whole |")
    print("|---|" + "---:|" * 10)
    everything = collections.Counter()
    for name, t in rows:
        everything.update(t)
        print(row(f"`{name}`", t))
    print(row("total", everything, "**"))
    print()
    print("| Why kept | " + " | ".join(f"`{n}`" for n, _ in rows) + " | total |")
    print("|---|" + "---:|" * (len(rows) + 1))
    for why, n in reasons.most_common():
        print(f"| {why} | " + " | ".join(str(per_crate[c][why]) for c, _ in rows) + f" | {n} |")
    return 0


if __name__ == "__main__":
    sys.exit(main())
