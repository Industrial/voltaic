#!/usr/bin/env python3
"""Derive `variants.vlt` from `canonical.vlt` by un-canonicalising it.

`canonical.vlt` is the owner's reference corpus (Industrial/voltaic#118),
migrated to the Voltaic 2 surface. Each rewrite below is one spelling
`voltaic fmt` must fold back into the canonical one, named by the decision of
Industrial/voltaic#21 it checks. `check.sh` formats the result and requires it
to equal `canonical.vlt` byte for byte, so a rewrite that stops folding fails
loudly.

A rewrite is `(decision, line prefix, old, new)`: the one line that starts with
the prefix has `old` (which occurs once in it) replaced by `new`. A `None` old
squeezes the runs of spaces after the first word. `(decision, text, new)`
rewrites a multi-line snippet that occurs once in the file.

Run with `--check` to fail when the committed file is out of date.
"""
import pathlib
import re
import sys

HERE = pathlib.Path(__file__).resolve().parent

LINES = [
    ("D5 imports merged into one brace group", "import std::fmt::{Display", "{Display, Write}", "{Display,Write}"),
    ("F2 operator spacing", "add a b =", "a + b", "a+b"),
    ("F2 a redundant parenthesis goes", "  grouped  ", "(1 + 2) * 3", "((1+2))*3"),
    ("F2 a redundant parenthesis goes", "  loose ", "1 * 2 + 3", "(1 * 2) + 3"),
    ("F2 unary minus is tight", "  negated ", "-1", "- 1"),
    ("E6 tight ranges", "  ranged ", "0..10", "0 .. 10"),
    ("E6 tight inclusive ranges", "  inclusive ", "0..=10", "0 ..= 10"),
    ("F2 list spacing", "  list ", "[1, 2, 3]", "[1,2 ,  3]"),
    ("F2 tuple spacing", "  pair ", "(1, 2)", "( 1 , 2 )"),
    ("F2 one-tuple spacing", "  single ", "(1,)", "( 1 , )"),
    ("F2 repeat spacing", "  repeated ", "[0; 4]", "[0;4]"),
    ("E4 receiver first", "  receiver_first ", "xs.len ()", "xs.len ( )"),
    ("F5 the last of several arguments takes $", "  dollar ", "add n $ add n 1", "add n (add n 1)"),
    ("F2 a redundant parenthesis goes", "  ascribed ", "s.parse () :", "(s.parse ()) :"),
    ("F2 lambda spacing", "  one ", "\\x -> x + 1", "\\x->x+1"),
    ("F2 lambda spacing", "  two ", "\\x y -> x * y", "\\ x y  ->  x*y"),
    ("E5 tight comprehension brackets", "comprehension xs =", "[x * 2 | x in xs, x > 1]", "[ x * 2 | x in xs, x > 1 ]"),
    ("F2 a verbatim macro body keeps its bracket", "  m = matches!", "matches!(n, 1 | 2)", "matches! (n, 1 | 2)"),
    ("C4 trailing comments keep two spaces", "  counter  --", "counter  --", "counter        --"),
    ("A2 errors rows aligned", "  Empty ", None, None),
    ("A2 errors rows aligned", "  BadDigit ", None, None),
    ("A2 errors rows aligned", "  from std::num::ParseIntError ", None, None),
    ("F1 signature spacing", "add : ", "u32 -> u32 -> u32", "  u32->u32  ->  u32"),
    ("F3 guard equals signs aligned", "  | _     = 0", "| _     = 0", "| _ = 0"),
    ("F3 ladder equals signs aligned", "    | _     = 2", "| _     = 2", "| _ = 2"),
    ("F1 arrows in type text", "type Step ", "fn(u32) -> u32", "fn(u32)->u32"),
    ("F1 commas in type text", "pub const ORIGIN ", "(i32, i32) =", "(i32 ,i32) ="),
    ("F1 commas in type text", "type Pair<T> Square ", "(T, T)", "(T,T)"),
]

SNIPPETS = [
    ("F3 a ladder row's one-expression body moves onto the row", "    | n > 100 = 100\n    | _       = n\n", "    | n > 100 =\n      100\n    | _ =\n      n\n"),
    ("D6.1 several blank lines collapse", "\n\nmain : ()", "\n\n\n\nmain : ()"),
    ("A1 aligned enum rows", "data Color\n  = Red\n  | Green\n  | Blue\n", "data Color = Red | Green | Blue\n"),
]


def squeeze(line):
    head, _, rest = line.lstrip().partition(" ")
    indent = line[: len(line) - len(line.lstrip())]
    return indent + head + " " + re.sub(r" {2,}", " ", rest)


def variants(text):
    lines = text.split("\n")
    for name, prefix, old, new in LINES:
        hits = [i for i, l in enumerate(lines) if l.startswith(prefix) and (old is None or old in l)]
        if len(hits) != 1:
            sys.exit("rewrite %r (%r): expected one line, found %d" % (name, prefix, len(hits)))
        i = hits[0]
        if old is None:
            lines[i] = squeeze(lines[i])
            continue
        if lines[i].count(old) != 1:
            sys.exit("rewrite %r: %r not once in %r" % (name, old, lines[i]))
        lines[i] = lines[i].replace(old, new)
    text = "\n".join(lines)
    for name, old, new in SNIPPETS:
        if text.count(old) != 1:
            sys.exit("rewrite %r: expected one occurrence, found %d" % (name, text.count(old)))
        text = text.replace(old, new)
    return text


def main():
    out = variants((HERE / "canonical.vlt").read_text())
    target = HERE / "variants.vlt"
    if "--check" in sys.argv:
        if target.read_text() != out:
            sys.exit("variants.vlt is out of date: run make_variants.py")
        return
    target.write_text(out)


main()
