# Verifying the round trip

`build` compiles lifted text back to Rust in process, through the parser, the driver and
the emitter, and answers the byte offset of the first error when it fails. `tokens` reads an
item as a token string, and `is_constructor_import` recognises the `use Enum::*` line the
emitter adds after a `data`, which has no counterpart in the input.

```voltaic
import quote.ToTokens
import syn.spanned.Spanned
import syn.{ImplItem, Item}
import voltaic_parser.ParseFailure

pub build : &str -> &Path -> Result String usize
build text path =
  parsed = ~voltaic_parser.parse_source text
  program =
    | parsed is Ok p                           = p
    | parsed is Err (ParseFailure.Lex e)       =
      return Err e.span.0
    | parsed is Err (ParseFailure.Parse found) =
      return Err $ (found.first!.map (e -> e.span.0)).unwrap_or 0
  analysis = voltaic_driver.analyse_with (&mut program) path false
  | analysis.open.first! is Some open = Err open.span.0
  | _                                 =
    scope    = voltaic_emit.MethodScope.enter $ voltaic_emit.MethodTable.from_spans $ analysis.methods.as_slice!
    rendered = voltaic_emit.emit $ &program
    drop scope
    Ok rendered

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
    it = emitted.items.iter!
    loop
      Some other = it.next! else break
      | other is Item.Fn g and g.sig.ident == f.sig.ident =
        return statements (&f.sig) (&f.block) (&g.sig) $ &g.block

    Vec.new!
  | item is Item.Impl i =
    wanted = crate.impls.impl_header i
    it = emitted.items.iter!
    loop
      Some other = it.next! else break
      | other is Item.Impl j and crate.impls.impl_header j == wanted =
        return members i j

    Vec.new!
  | _                   = Vec.new!

members : &syn.ItemImpl -> &syn.ItemImpl -> Vec usize
members original emitted =
  | original.items.len! != emitted.items.len! = Vec.new!
  | _                                         =
    out : Vec usize = Vec.new!
    it = original.items.iter!.zip emitted.items.iter!
    loop
      Some pair = it.next! else break
      | pair.0 is ImplItem.Fn a and pair.1 is ImplItem.Fn b =
        found = statements (&a.sig) (&a.block) (&b.sig) $ &b.block
        | found.is_empty! and a.to_token_stream!.to_string! != b.to_token_stream!.to_string! =
          return Vec.new!
        out.extend found
      | _                                                   =
        return Vec.new!
    out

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
```
