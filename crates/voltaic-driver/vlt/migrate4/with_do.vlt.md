# `with`, respelled: the handler as `do h`, the callback bind as its lambda

[#526](<../../../../docs/141 - Names, Records and Declarations.md#73-with-culled-q19>)
takes `with` out of Voltaic 4, and it has two meanings, each with its own replacement:

- the **effect handler scope**, `with h` and a block under it
  ([doc 114](<../../../../docs/114 - 116 - User-Declared Effects.md>)), is `do h` and the
  same block, which the parser reads as the same handled block;
- the **callback bind**, `with v = f args` and the rest of its block
  ([doc 30 §3.3](<../../../../docs/30 - Bind.md>)), is the lambda it stood for:
  the rest indented under `f args $ v ->`, in #507's spelling, since `with` runs after
  `lambda` ([doc 142 §3.3](<../../../../docs/142 - 142 - The Turn to Voltaic 4.md#33-commutation-table>))
  and nothing after it would drop a backslash. That is the block form even for one line of
  rest, because the bind emitted its closure with a block, `|v| { v * 2 }`, and the
  one-line `(v -> v * 2)` emits `|v| v * 2`, which the gate would refuse.

Both emit the Rust the `with` form emitted, so the gate is `Identical`, and nothing is
manual. `WITH_DO` is the registry's entry and `with_rewrite` its run. It respells the
handlers line by line, then the binds from the last to the first, so a bind's rest is in
its final form before the bind above it takes it into a lambda.

```voltaic
import std.path.Path

import crate.migrate4.page.{GateShape, Reads, Refusal, Rewrite, Rewritten}

pub WITH_DO : Rewrite = Rewrite
  name: "with"
  ticket: 526
  reads: Reads.Syntax
  gate: GateShape.Identical
  admits: &[]
  run: with_rewrite

with_rewrite : &Path -> &str -> Result Rewritten Refusal
with_rewrite _path text =
  lines : Vec String = ((text.split '\n').map handler_respelled).collect!
  cursor             = lines.len!
  loop
    Some at = last_bind lines.as_slice! cursor else break
    lambda_bind lines at
    cursor = at
  Ok (Rewritten text: (lines.join "\n") renames: Vec.new! dropped: Vec.new! manual: Vec.new!)
```

A handler line is `with` and an expression with no `=` binder after a name: `with Console`,
`with counter`, `with Prefixed {`. `bound_name` reads a bind's head, `with v =`, and
gives its name and the value after the `=`.

```voltaic
handler_respelled : &str -> String
handler_respelled line =
  trimmed = line.trim_start!
  | trimmed.strip_prefix "with " is Some after =
    | (bound_name trimmed).is_some! or after.trim!.is_empty! = line.to_string!
    | _                                                      =
      pad = &line[0..line.len! - trimmed.len!]
      format "{pad}do {after}"
  | _                                          = line.to_string!

bound_name : &str -> Option (String, String)
bound_name trimmed =
  after = trimmed.strip_prefix "with "
  eq    = after.find " = "
  name  = after[0..eq].trim!
  | name.is_empty! or not name.chars!.all (c -> c.is_alphanumeric! or c == '_') = None
  | _                                                                           = Some (name.to_string!, after[eq + 3..after.len!].trim!.to_string!)

last_bind : &[String] -> usize -> Option usize
last_bind lines before = 'done
  at = before
  loop
    | at == 0 =
      break 'done None
    at -= 1
    | (bound_name $ lines[at].trim_start!).is_some! =
      break 'done Some at
```

`lambda_bind` replaces one bind. Its rest is every line after it, to the first line that is
not blank and is shallower than the bind, with trailing blank lines left in place. It goes
under `f args $ \v ->`, two columns in. A bind with no rest is left alone, since there is no
lambda to write.

```voltaic
lambda_bind : &mut Vec String -> usize -> ()
lambda_bind lines at =
  line    = lines[at].clone!
  trimmed = line.trim_start!
  | bound_name trimmed is Some parts =
    depth = line.len! - trimmed.len!
    pad   = &line[0..depth]
    end   = at + 1
    i     = at + 1
    loop
      | i >= lines.len! =
        break

      | lines[i].trim!.is_empty! =
        i += 1
        ()
      | _                        =
        | lines[i].len! - lines[i].trim_start!.len! < depth =
          break
        i += 1
        end = i
    rest : Vec String    = lines[at + 1..end].to_vec!
    code : Vec (&String) = (rest.iter!.filter (l -> not l.trim!.is_empty!)).collect!
    | code.is_empty! = ()
    | _              =
      name = parts.0
      value = parts.1
      replaced : Vec String = [format "{pad}{value} $ {name} ->"].to_vec!
      it = rest.iter!
      loop
        Some l = it.next! else break
        | l.trim!.is_empty! = replaced.push l.clone!
        | _                 = replaced.push (format "  {l}")
      tail = lines.split_off end
      lines.truncate at
      lines.extend replaced
      lines.extend tail
      ()
    ()
  | _                                = ()
```
