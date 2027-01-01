# Instance headers become blocks under their type

[#523](<../../../../docs/141 - Names, Records and Declarations.md#45-the-migrator-rewrite>)
retires `instance` for a type the file declares: the block moves under `data T`, headed by
what the 3.x header said without the word and without the type, so
`instance std::fmt::Display Square` becomes a `std::fmt::Display` block and
`instance Scale f64 Meters` a `Scale f64` block. A constrained header keeps its bound
clause, `instance given <A: Display> Display (Shouted A)` becoming `Display a => Display`
under `data Shouted a`; an attributed inherent block becomes a `Self` block carrying the
attribute. The `impl` is the one `instance` emitted, written after its type instead of
where the header stood, so the gate is `ItemSet`
([doc 142 §2.3](<../../../../docs/142 - 142 - The Turn to Voltaic 4.md#23-gate-shapes>)):
the Rust byte for byte, with a file whose blocks would emit their impls in another order
refused as manual, `keeps the impl order` (#698). No 4.0 arrangement restores such an
order, so those `instance` headers stay.

An instance for a type this file does not declare (another file's type, a foreign type, or
a type constructor such as `Monad Option`) has its home at the top level since
[#530](<../../../../docs/141 - Names, Records and Declarations.md#41-the-40-spelling>), as
`instance` with the word deleted, and so does an instance of a `* -> *` class of this file
over a type it declares, `Monad Parser`, whose type fills the class's constructor parameter
where a block under `data Parser` could not say it (#779): the rewrite deletes the word and
leaves the block where it stands (#789, #793). A header that no longer starts with the word
is such a block already, and is passed over.

**Manual**, refused by name: a top-level block with no class, a blanket instance over a
type variable, or a `given` header; an instance of a class this file declares below the
type, since a block under the type reads only the classes above it and its members would
read as the type's methods; a header whose type arguments are not the type's own
parameters; a `given` bound with type arguments; a bound on an inherent block,
`instance given <T: Clone, U> (Pair T U)`, since 4.0 has no constrained `Self` block and the
header writing `Self` dropped the bound; and an instance of a class that carries an
attribute (`@cfg test instance CacheReporter Collect` in `driver/cache`), whose attribute a
block under the type does not pass to its `impl` (doc 142 §6.4, found by the dry run). A
member of a class this file declares
that binds its receiver by another name than `it` is left as it is, and the gate refuses
the file if that changes the Rust. `unsafe instance` is #524's, and an instance with no
members has no block to write under the type, so both are left as they are. A block already
under its type, whose header line is indented (`nested`), is 4.0 already and stays where it
is: moving it again put it after the next top-level item and reordered the impls (#700).

`HEADERS` is the registry's entry and `headers_rewrite` its run. It reads the syntax tree
for what each instance implements and for the types the file declares, and lines for where
they sit: `block_end` is the last line indented under a header. `moved_block` writes one
instance as its block, `header_of` its header, and `member_line_of` one member line,
which loses its `it` binder when the class is this file's, because a class block's members
take the receiver implicitly. `worded` asks whether a header still starts with `instance`,
`top_level` whether its block's home is the top level, and `foreign_refusal` names the
top-level shapes it leaves for a hand edit.

```voltaic
import voltaic_ast.{InstanceDecl, Item}

import crate.migrate4.page.{GateShape, Reads, Refusal, Rewrite, Rewritten}

pub HEADERS : Rewrite = Rewrite
  name: "headers"
  ticket: 523
  reads: Reads.Syntax
  gate: GateShape.ItemSet
  admits: &[]
  run: headers_rewrite

headers_rewrite : &Path -> &str -> Result Rewritten Refusal
headers_rewrite _path text = 'done
  | voltaic_parser.parse_source_accepting_self text is Ok program =
    lines : Vec (&str) = (text.split '\n').collect!
    classes : Vec String = (program.items.iter!.filter_map class_name_of).collect!
    declared : Vec (String, usize) = (program.items.iter!.filter_map class_at).collect!
    removed : Vec (usize, usize) = Vec.new!
    placed : Vec (usize, Vec String) = Vec.new!
    respelled : Vec usize = Vec.new!
    it = program.items.iter!
    loop
      Some item = it.next! else break
      | item is Item.Instance decl =
        at = header_line text decl.span.0
        | decl.is_unsafe or decl.members.is_empty! or nested lines.as_slice! at or not worded lines.as_slice! at = ()
        | top_level program.items.as_slice! decl                                                                 =
          | foreign_refusal decl at is Some refusal =
            break 'done Err refusal
          respelled.push at
        | _                                                                                                      =
          Some owner = owning_data program.items.as_slice! decl else break 'done Err $ manual at "this instance's type is not declared in this file"
          later = decl.r#class.as_ref!.is_some_and (c -> declared.iter!.any (d -> d.0 == c.head.text and d.1 > owner.span.0))
          | later =
            break 'done Err $ manual at "this instance's class is declared below its type, and a block under the type reads only the classes above it, so its members would read as methods of the type; move the class above the type by hand, which moves its trait ahead of the type in the Rust"
          start = leading_start lines.as_slice! at
          end   = block_end lines.as_slice! at
          block = moved_block lines.as_slice! decl owner classes.as_slice! start at end
          removed.push (start, end)
          placed.push (block_end lines.as_slice! $ header_line text owner.span.0, block)
    | removed.is_empty! and respelled.is_empty! = Ok (Rewritten text: text.to_string! renames: Vec.new! dropped: Vec.new! manual: Vec.new!)
    | _                                         = Ok (Rewritten
      text: rebuilt lines.as_slice! removed.as_slice! placed.as_slice! $ respelled.as_slice!
      renames: Vec.new!
      dropped: Vec.new!
      manual: Vec.new!)
  | _                                                             = Err (Refusal line: None reason: "the file does not parse, so its instances cannot be found".to_string!)

nested : &[&str] -> usize -> bool
nested lines at = at < lines.len! and indent_of lines[at] > 0

worded : &[&str] -> usize -> bool
worded lines at = at < lines.len! and lines[at].starts_with "instance "

top_level : &[Item] -> &InstanceDecl -> bool
top_level items decl =
  | owning_data items decl is None = true
  | _                              = decl.r#class.as_ref!.is_some_and (c -> items.iter!.any (item -> kinded_named item $ &c.head.text))

kinded_named : &Item -> &str -> bool
kinded_named (Item.Class c) name = c.name.text == name and voltaic_lattice.is_higher_kinded c
kinded_named _ _ = false

foreign_refusal : &InstanceDecl -> usize -> Option Refusal
foreign_refusal decl at =
  | decl.r#class.is_none!                                                 = Some $ manual at "an inherent block for a type this file does not declare has no `impl` Rust accepts"
  | decl.target.head.text.chars!.next!.is_some_and (c -> c.is_lowercase!) = Some $ manual at "a blanket instance over a type variable: delete the word `instance` by hand and read the `impl` it builds (#782)"
  | decl.r#given.is_some!                                                 = Some $ manual at "a `given` header on a top-level block: write its bounds as a `=>` clause and delete the word `instance` by hand"
  | _                                                                     = None

manual : usize -> &str -> Refusal
manual at reason = Refusal
  line: Some $ at + 1
  reason: format "manual: {reason}"

header_line : &str -> usize -> usize
header_line text offset = (text[0..offset.min text.len!].matches '\n').count!

indent_of : &str -> usize
indent_of line = line.len! - line.trim_start!.len!

leading_start : &[&str] -> usize -> usize
leading_start lines at = 'done
  start = at
  loop
    | start == 0 =
      break 'done start
    above = lines[start - 1].trim!
    | not (above.starts_with '@' or above.starts_with "--") or indent_of lines[start - 1] != indent_of lines[at] =
      break 'done start
    start -= 1

block_end : &[&str] -> usize -> usize
block_end lines at = 'done
  margin = indent_of lines[at]
  end    = at
  i      = at + 1
  loop
    | not (i < lines.len!) =
      break 'done end
    line = lines[i]
    | line.trim!.is_empty! =
      i += 1
      ()
    | _                    =
      | indent_of line <= margin =
        break 'done end
      end = i
      i += 1

class_name_of : &Item -> Option String
class_name_of (Item.Class c) = Some $ c.name.text.clone!
class_name_of _ = None

class_at : &Item -> Option (String, usize)
class_at (Item.Class c) = Some (c.name.text.clone!, c.span.0)
class_at _ = None

owning_data : &'a [Item] -> &InstanceDecl -> Option (&'a voltaic_ast.DataDecl)
owning_data items decl = 'done
  it = items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Data d and d.name.text == decl.target.head.text =
      break 'done Some d
  None
```

`moved_block` checks that the header can be written under the type, then writes the
attribute and comment lines above it, the header, and the members, each two columns
deeper than they stood. `header_of` turns a `given` list of simple bounds into the clause,
`given <A: Display>` into `Display a =>`, and keeps a written `=>` clause as it is. It
writes every path in the header with `.`: the syntax tree keeps a path as `std::fmt::Display`
whichever way the source spelled it, and `headers` runs after `dotted`, so a `::` written
here would be the one `::` left in a migrated file, which the compiler refuses.
`rebuilt` deletes the old blocks and the blank line after each, then inserts each new block
after the last line of its type, behind a blank line.

```voltaic
moved_block : &[&str] -> &InstanceDecl -> &voltaic_ast.DataDecl -> &[String] -> usize -> usize -> usize -> Result (Vec String) Refusal
moved_block lines decl owner classes start at end =
  written : Vec String = (decl.target.args.iter!.map (a -> a.text.to_uppercase!)).collect!
  | written != owner.generics                                                                 = Err $ manual at "this header's type arguments are not the type's own parameters, so a block under the type cannot say them"
  | decl.r#class.is_some! and lines[start..at].iter!.any (l -> l.trim_start!.starts_with '@') = Err $ manual at "this instance of a class carries an attribute, which a block under the type does not pass to its `impl` (doc 142 §6.4)"
  | _                                                                                         =
    header = header_of decl at
    local = decl.r#class.as_ref!.is_some_and (c -> classes.contains (&c.head.text))
    out : Vec String = Vec.new!
    i = start
    loop
      | not (i < at) =
        break
      out.push $ format "  {(lines[i].trim_start!)}"
      i += 1
    out.push $ format "  {header}"
    j = at + 1
    loop
      | not (j <= end) =
        break
      out.push (member_line_of lines[j] local at)
      j += 1
    Ok out

header_of : &InstanceDecl -> usize -> Result String Refusal
header_of decl at = 'done
  | &decl.r#class is Some implemented =
    args : Vec String = (implemented.args.iter!.map (a -> a.text.replace "::" ".")).collect!
    named             = implemented.head.text.replace "::" "."
    | not args.is_empty! =
      named = format "{named} {(args.join " ")}"
    clause : Vec String = (decl.constraints.iter!.map (c -> format "{(c.trait_name.text.replace "::" ".")} {c.var.text}")).collect!
    | &decl.r#given is Some list = clause.extend (given_clause list at)
    | clause.is_empty!           =
      break 'done Ok named
    Ok $ format "{(clause.join ", ")} => {named}"
  | bounded decl                      = Err $ manual at "a bound on an inherent block: 4.0 has no constrained `Self` block, and a bound moved onto each member would change the `impl`, so the `instance` header stays"
  | _                                 = Ok $ String.from "Self"

bounded : &InstanceDecl -> bool
bounded decl = not decl.constraints.is_empty! or decl.r#given.as_ref!.is_some_and (list -> list.contains ':')

given_clause : &str -> usize -> Result (Vec String) Refusal
given_clause list at = 'done
  inner            = list.trim!.trim_start_matches '<'
  body             = (inner.strip_suffix '>').unwrap_or inner
  out : Vec String = Vec.new!
  it = body.split ','
  loop
    Some param = it.next! else break
    | param.split_once ':' is Some pair =
      var = pair.0.trim!.to_lowercase!
      bounds = pair.1.split '+'
      loop
        Some bound = bounds.next! else break
        shown = bound.trim!
        | shown.contains '<' or shown.contains '(' or shown.is_empty! =
          break 'done Err $ manual at "this `given` bound has type arguments; write it as a clause entry with the variable last, `Into String a =>`"
        out.push $ format "{(shown.replace "::" ".")} {var}"
  Ok out

member_line_of : &str -> bool -> usize -> Result String Refusal
member_line_of line local _at =
  | line.trim!.is_empty! = Ok $ String.new!
  | _                    =
    margin  = &line[0..indent_of line]
    trimmed = line.trim_start!
    | not local or trimmed.starts_with "--" or trimmed.starts_with '@' = Ok $ format "  {line}"
    | _                                                                =
      words : Vec (&str) = (trimmed.splitn 3 ' ').collect!
      equation           = words.len! >= 2 and words[0].chars!.next!.is_some_and (c -> c.is_lowercase! or c == '_') and words[1] != ":" and (trimmed.contains " = " or trimmed.ends_with " =") and indent_of line <= 2
      | not equation or words[1] != "it" = Ok $ format "  {line}"
      | _                                =
        rest =
          | words.len! > 2 = format " {words[2]}"
          | _              = String.new!
        Ok $ format "  {margin}{words[0]}{rest}"

rebuilt : &[&str] -> &[(usize, usize)] -> &[(usize, Vec String)] -> &[usize] -> String
rebuilt lines removed placed respelled =
  out : Vec String = Vec.new!
  i = 0
  loop
    | not (i < lines.len!)                             =
      break
    | removed.iter!.find (r -> r.0 == i) is Some range =
      i = range.1 + 1
      | i < lines.len! and lines[i].trim!.is_empty! = i += 1
      ()
    | _                                                =
      | respelled.contains (&i) = out.push (lines[i].trim_start_matches "instance ").to_string!
      | _                       = out.push lines[i].to_string!
      it = placed.iter!.filter (p -> p.0 == i)
      loop
        Some block = it.next! else break
        out.push $ String.new!
        out.extend (block.1.iter!.cloned!)
      i += 1
  out.join "\n"
```
