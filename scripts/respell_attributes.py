#!/usr/bin/env python3
"""Respell whole-line `#[...]` / `#![...]` attributes in Voltaic files as `@...` / `@!...`.

Usage: respell_attributes.py FILE...   (idempotent; skips triple-quoted strings)
"""
import re
import sys

LINE = re.compile(r'^(\s*)#(!?)\[(.*)\]\s*$')
WORD = re.compile(r'^[A-Za-z_][A-Za-z0-9_:]*$')
KV = re.compile(r'^([A-Za-z_][A-Za-z0-9_:]*) = ("(?:[^"\\]|\\.)*")$')


def split_top(s):
    items, depth, cur, instr, i = [], 0, '', False, 0
    while i < len(s):
        c = s[i]
        if instr:
            cur += c
            if c == '\\':
                i += 1
                cur += s[i]
            elif c == '"':
                instr = False
        elif c == '"':
            instr = True
            cur += c
        elif c in '(':
            depth += 1
            cur += c
        elif c == ')':
            depth -= 1
            cur += c
        elif c == ',' and depth == 0:
            items.append(cur.strip())
            cur = ''
        else:
            cur += c
        i += 1
    if cur.strip():
        items.append(cur.strip())
    return items


def spell(body):
    m = re.match(r'^([A-Za-z_][A-Za-z0-9_:]*)(.*)$', body)
    if not m:
        return None
    path, tail = m.groups()
    if tail == '':
        return path
    km = re.match(r'^ = ("(?:[^"\\]|\\.)*")$', tail)
    if km:
        return f'{path} {km.group(1)}'
    if tail.startswith('(') and tail.endswith(')'):
        items = split_top(tail[1:-1])
        parts = []
        for it in items:
            if WORD.match(it):
                parts.append(it)
            elif KV.match(it):
                k, v = KV.match(it).groups()
                parts.append(f'{k} {v}')
            else:
                return f'{path}{tail}'
        if not parts:
            return f'{path}{tail}'
        if len(items) == 1 and KV.match(items[0]) is None and not WORD.match(items[0]):
            return f'{path}{tail}'
        text = f'{path} ' + ' '.join(parts)
        if render(text) != body:
            return f'{path}{tail}'
        return text
    return None


def render(text):
    path, _, rest = text.partition(' ')
    toks = re.findall(r'"(?:[^"\\]|\\.)*"|[A-Za-z0-9_:]+', rest)
    items, i = [], 0
    while i < len(toks):
        t = toks[i]
        if i + 1 < len(toks) and toks[i + 1].startswith('"') and not t.startswith('"'):
            items.append(f'{t} = {toks[i + 1]}')
            i += 2
        else:
            items.append(t)
            i += 1
    if not items:
        return path
    if len(items) == 1 and items[0].startswith('"'):
        return f'{path} = {items[0]}'
    return f'{path}({", ".join(items)})'


def respell(src):
    out, inside = [], False
    for line in src.split('\n'):
        if not inside:
            m = LINE.match(line)
            if m:
                indent, bang, body = m.groups()
                text = spell(body)
                if text is not None:
                    line = f'{indent}@{"!" if bang else ""}{text}'
        if line.count('"""') % 2 == 1:
            inside = not inside
        out.append(line)
    return '\n'.join(out)


def main():
    for path in sys.argv[1:]:
        with open(path) as f:
            src = f.read()
        new = respell(src)
        if new != src:
            with open(path, 'w') as f:
                f.write(new)


if __name__ == '__main__':
    main()
