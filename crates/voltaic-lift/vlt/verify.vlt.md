# Verifying the round trip

`build` compiles lifted text back to Rust in process, through the parser, the driver and
the emitter, and answers the byte offset of the first error when it fails. It parses through
the driver's `parse_at`, the entry point every other command reads a file through, which
refuses each spelling Voltaic 4 retired (`VLT0118`), so a retired spelling in lift's output
fails the round trip at its offset and is kept as Rust rather than written. `tokens` reads an
item as a token string, and `is_constructor_import` recognises the `use Enum::*` line the
emitter adds after a `data`, which has no counterpart in the input.

```voltaic
import quote.ToTokens
import syn.spanned.Spanned
import syn.{ImplItem, Item}
import voltaic_parser.ParseFailure

pub build : &str -> &Path -> Result String usize
build text path =
  parsed = ~voltaic_driver.parse_at path text
  | parsed is Ok p                           =
    program  = p
    analysis = voltaic_driver.analyse_with (&mut program) path false
    | analysis.open.first! is Some open = Err open.span.0
    | _                                 =
      scope    = voltaic_emit.MethodScope.enter $ voltaic_emit.MethodTable.from_spans $ analysis.methods.as_slice!
      rendered = voltaic_emit.emit $ &program
      drop scope
      Ok rendered
  | parsed is Err (ParseFailure.Lex e)       = Err e.span.0
  | parsed is Err (ParseFailure.Parse found) = Err $ (found.first!.map (e -> e.span.0)).unwrap_or 0

pub tokens : &syn.Item -> String
tokens item = item.to_token_stream!.to_string!

pub is_constructor_import : &str -> bool
is_constructor_import text =
  squeezed = text.replace " " ""
  squeezed.starts_with "#[allow(unused_imports)]use" and squeezed.ends_with "::*;"
```

`compare` matches the input's items against the generated ones by tokens and answers the
items that differ and how many were added. `refine` narrows a differing item to the
statements that differ, through `members` and `statements`, so only they are withdrawn.

```voltaic
pub compare : &syn.File -> &syn.File -> (Vec usize, usize)
compare original emitted =
  left : Vec String   = (emitted.items.iter!.map tokens).collect!
  missing : Vec usize = Vec.new!
  it = original.items.iter!.enumerate!
  loop
    Some pair = it.next! else break
    wanted = tokens pair.1
    | left.iter!.position (one -> *one == wanted) is Some at =
      left.remove at
      ()
    | _                                                      = missing.push pair.0
  extra = (left.iter!.filter (one -> not is_constructor_import one)).count!
  before : Vec String = (original.attrs.iter!.map (a -> a.to_token_stream!.to_string!)).collect!
  after : Vec String = (emitted.attrs.iter!.map (a -> a.to_token_stream!.to_string!)).collect!
  | before != after =
    extra += 1

  (missing, extra)

pub refine : &syn.Item -> &syn.File -> Vec usize
refine item emitted =
  | item is Item.Fn f   =
    | emitted.items.iter!.find (other -> same_fn other f) is Some (Item.Fn g) = statements (&f.sig) (&f.block) (&g.sig) $ &g.block
    | _                                                                       = Vec.new!
  | item is Item.Impl i =
    wanted = crate.impls.impl_header i
    | emitted.items.iter!.find (other -> same_impl other $ &wanted) is Some (Item.Impl j) = members i j
    | _                                                                                   = Vec.new!
  | _                   = Vec.new!

same_fn : &syn.Item -> &syn.ItemFn -> bool
same_fn (Item.Fn g) f = g.sig.ident == f.sig.ident
same_fn _ _           = false

same_impl : &syn.Item -> &str -> bool
same_impl (Item.Impl j) wanted = crate.impls.impl_header j == wanted
same_impl _ _ = false

members : &syn.ItemImpl -> &syn.ItemImpl -> Vec usize
members original emitted =
  | original.items.len! != emitted.items.len! = Vec.new!
  | _                                         =
    found : Option (Vec (Vec usize)) = ((original.items.iter!.zip emitted.items.iter!).map (pair -> member pair.0 pair.1)).collect!
    | found is Some lists = lists.concat!
    | _                   = Vec.new!

member : &syn.ImplItem -> &syn.ImplItem -> Option (Vec usize)
member left right =
  | left is ImplItem.Fn a and right is ImplItem.Fn b =
    found = statements (&a.sig) (&a.block) (&b.sig) $ &b.block
    | found.is_empty! and a.to_token_stream!.to_string! != b.to_token_stream!.to_string! = None
    | _                                                                                  = Some found
  | _                                                = None

statements : &syn.Signature -> &syn.Block -> &syn.Signature -> &syn.Block -> Vec usize
statements a_sig a b_sig b =
  | a_sig.to_token_stream!.to_string! != b_sig.to_token_stream!.to_string! or a.stmts.len! != b.stmts.len! = Vec.new!
  | _                                                                                                      =
    out : Vec usize = Vec.new!
    it = a.stmts.iter!.zip b.stmts.iter!
    loop
      Some pair = it.next! else break
      | pair.0.to_token_stream!.to_string! != pair.1.to_token_stream!.to_string! = out.push (pair.0.span!.byte_range!.start)

    out
```

`canonical` formats the lifted text and keeps the formatted version only when it builds to
the same Rust.

`respelled` is the post-pass. What lift writes directly is every Voltaic 4 spelling it can
read off the Rust alone; what depends on inference it writes the explicit way the window
still reads, and then runs `voltaic migrate`'s rewrites for those over the result, in
`POST_PASS`'s order, which is theirs in the default pass
([MIGRATION §3.12](<../../../docs/MIGRATION.md#the-rewrites>)): `bang_call` writes `f!` for a
bare function the file defines, `unit_tail` deletes `main : ()` and a closing `()`,
`headers` moves an `instance` under its type, `propagate` deletes a `?` the compiler
supplies (marking the file `@!voltaic::propagate`, which `propagate_default` then deletes),
and `mut` deletes the `mut` inference writes. `async` and `const` need no pass: lift writes
`@async` and no `const` to begin with ([`item`](item.vlt.md)). Each is gated by the
migrator, and lift keeps its result only when the text still builds to the same Rust as the
round trip verified. A rewrite that refuses leaves the text as it was, still a spelling the
window reads.

```voltaic
pub canonical : &str -> &str -> &Path -> Option String
canonical text generated path =
  | voltaic_parser.parse_source text is Ok program =
    pretty = voltaic_fmt.format (&program) text
    | build pretty path is Ok again =
      | again == generated = Some pretty
      | _                  = None
    | _                             = None
  | _                                              = None

pub POST_PASS : &[&str] = &["bang_call", "unit_tail", "headers", "propagate", "propagate_default", "mut"]

pub respelled : &str -> &str -> &Path -> String
respelled text generated path =
  out = text.to_string!
  it = POST_PASS.iter!.copied!
  loop
    Some name = it.next! else break
    | voltaic_driver.selected (Some name) None is Ok rewrites =
      outcome = voltaic_driver.migrate_text path (&out) rewrites.as_slice! no_sidecar
      | outcome.text != out =
        again = ~build (&outcome.text) path
        | again == Ok generated.to_string! =
          out = outcome.text
  out

no_sidecar : &Path -> &str -> Result String String
no_sidecar _ _ = Ok String.new!
```
