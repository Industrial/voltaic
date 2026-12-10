#!/usr/bin/env python3
"""Rewrite canonical.vlt into variants.vlt, one non-canonical layout per decision.

Each rewrite names a decision of Industrial/voltaic#21, finds one canonical
snippet (it must occur exactly once) and replaces it with the layout `voltaic
fmt` must fold back. `variants.vlt` therefore formats to `canonical.vlt` byte
for byte. Run with `--check` to fail when the committed file is out of date.
"""
import pathlib
import sys

HERE = pathlib.Path(__file__).resolve().parent

REWRITES = [
    ("F1 signature spacing", "add : u32 -> u32 -> u32\n", "add   :   u32->u32  ->  u32\n"),
    ("F2 one-expression body on the = line", "add a b = a + b\n", "add a b =\n  a + b\n"),
    ("F3 guard equals signs aligned", "  | _     = 0\n", "  | _ = 0\n"),
    ("F5 dollar for the final compound argument", "twice f x = f $ f x\n", "twice f x = f (f x)\n"),
    ("E2 one record field per line", "origin = Point {\n  x = 0,\n  y = 0,\n}\n", "origin = Point { x = 0, y = 0 }\n"),
    ("A1 aligned fields", "  id       u32,\n  label    String,\n  mut_flag bool,\n", "  id u32,\n  label String,\n  mut_flag bool,\n"),
    ("A2 aligned equations", "align_name 0             = \"none\"\nalign_name 1             = \"one\"\n", "align_name 0 = \"none\"\nalign_name 1 = \"one\"\n"),
    ("A3 aligned bindings", "  a         = 1\n  total     = 2\n  mut third = 3\n", "  a = 1\n  total = 2\n  mut third = 3\n"),
    ("E3 record pattern", "corner (Point { x = 0, y, .. }) = *y\n", "corner (Point {x = 0, y, ..}) = *y\n"),
    ("E4 receiver first", "std::cmp::max 1 $ xs.len ()\n", "std::cmp::max 1 $ .len xs\n"),
    ("E5 tight comprehension brackets", "[x * 2 | x in xs, x > 1]", "[ x * 2 | x in xs, x > 1 ]"),
    ("E6 tight ranges", "[i | i in 0..n]", "[i | i in 0 .. n]"),
    ("E6 tight inclusive ranges", "[i | i in 0..=n]", "[i | i in 0 ..= n]"),
    ("C3 else tail on the binding's line", "  Ok n = s.parse () else return 0\n", "  Ok n = s.parse () else\n    return 0\n"),
    ("C4 trailing comments aligned", "  first  = m.get \"a\"   -- the first key\n  second = m.get \"bb\"  -- the second key\n  third  = 3           -- a constant\n", "  first = m.get \"a\" -- the first key\n  second = m.get \"bb\"      -- the second key\n  third = 3 -- a constant\n"),
    ("D5 imports merged into one brace group", "import std::collections::{BTreeMap, HashMap}\nimport std::fmt::{Display, Write}\n", "import std::fmt::Write\nimport std::collections::HashMap\nimport std::fmt::Display\nimport std::collections::BTreeMap\n"),
    ("D6.4 imports in std, external and crate groups", "\nimport serde::Serialize\nimport voltaic_ast::{Expr, Item}\n\nimport crate::shapes::Shape\nimport super::Helper\n", "import super::Helper\nimport voltaic_ast::Item\nimport crate::shapes::Shape\nimport serde::Serialize\nimport voltaic_ast::Expr\n"),
    ("D6.1 a tight run broken by blank lines", "type Grid = Vec (Vec u8)\ntype Depth = f64\n", "type Grid = Vec (Vec u8)\n\n\ntype Depth = f64\n"),
    ("D6.1 no blank line between functions", "\n\ntwice :", "\ntwice :"),
    ("D6.1 several blank lines in a row", "data Marker = Marker\n\n", "data Marker = Marker\n\n\n\n"),
    ("D6.2 a comment directly above an item belongs to it", "describe x = x.show ()\n\n-- Guard rows align their equals signs\nsign", "describe x = x.show ()\n-- Guard rows align their equals signs\nsign"),
    ("D6.3 class members in a tight run", "  type Item\n  type Pair<T>\n\n  first", "  type Item\n\n  type Pair<T>\n  first"),
]


def variants(text):
    for name, old, new in REWRITES:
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
