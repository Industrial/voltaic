# Deleting a `&` inference supplies

[#514](<../../../../docs/140 - 141 - What Is Implicit.md#64-the-migrator>) borrows an
argument written bare from the callee's parameter type, so a `&x` or `&mut x` written at a
call where the inference would write the same can go, with the parentheses it leaves
redundant: `head (&ys)` becomes `head ys`. The inference marks each such argument
([`written_borrows`](../borrow.vlt.md#what-the-migrator-may-delete)), so the rewrite deletes
exactly those and the page's gate proves the Rust unchanged. A `&` before a generic or
unknown parameter stays written and is legal 4.0: `std::fs::read_to_string (&path)` keeps
its `&`, because the parameter is `P: AsRef<Path>`.

`BORROW` is the registry's entry, gated `Identical`, and `borrow_rewrite` its run.
`bare_arguments` replaces each written borrow by its operand's text, from the last to the
first, skipping one that lies inside another already replaced, and the result is
reformatted as [`mutable`](mutable.vlt.md) does.

```voltaic
import crate::migrate4::page::{GateShape, Reads, Refusal, Rewrite, Rewritten}

pub const BORROW : Rewrite = Rewrite {
  name = "borrow",
  ticket = 514,
  reads = Reads::Lattice,
  gate = GateShape::Identical,
  admits = &[],
  run = borrow_rewrite,
}

borrow_rewrite : &Path -> &str -> Result Rewritten Refusal
borrow_rewrite path text =
  Some inferred = crate::borrow::inferring path text else return Err (Refusal {
    line = None,
    reason = "the file does not parse, so no `&` can be held to an inference".to_string (),
  })
  mut program = inferred.0
  found       = crate::borrow::written_borrows (&mut program) path $ &inferred.1
  | found.is_empty () =
    return Ok (Rewritten {
      text = text.to_string (),
      renames = Vec::new (),
      dropped = Vec::new (),
    })
  Ok (Rewritten {
    text = crate::migrate4::mutable::formatted text $ bare_arguments text $ found.as_slice (),
    renames = Vec::new (),
    dropped = Vec::new (),
  })

bare_arguments : &str -> &[(voltaic_ast::Span, voltaic_ast::Span)] -> String
bare_arguments text found =
  mut sites = found.to_vec ()
  sites.sort ()
  sites.dedup ()
  mut out   = text.to_string ()
  mut floor = text.len ()
  mut it = sites.into_iter ().rev ()
  loop
    Some site = it.next () else break
    | site.0.1 > floor =
      continue
    operand = text[site.1.0..site.1.1].to_string ()
    out.replace_range (site.0.0..site.0.1) (&operand)
    floor := site.0.0
  out

test "a parenthesised borrow loses its parentheses with its `&`"
  text = "main = head (&ys)"
  assert_eq! \-> bare_arguments text $ &[((12, 17), (14, 16))] \-> "main = head ys"

test "a borrow inside one already replaced is skipped"
  text = "f (&a) (&b)"
  assert_eq! \-> bare_arguments text $ &[((2, 6), (4, 5)), ((7, 11), (9, 10))] \-> "f a b"
```
