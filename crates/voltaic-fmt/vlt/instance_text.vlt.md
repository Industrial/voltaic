# Laying out items

This file prints runs of items and members and decides the blank lines between them.
`owned_signature` writes a member's signature with its owner, `Type::name`, and
`instance_text` prints an instance with its head and members; `target_text` prints the
head's type.

```voltaic
import voltaic_ast.ConstructorFields
import voltaic_lexer.{Trivia, TriviaKind}

import crate.expr_text.expr_text
import crate.format.{ArityScope, dotted, import_group}
import crate.item_text.{fn_text, item_text_led}
import crate.stmt_text.{indent_text, trivia_text}
import crate.type_text.{signature_spacing, signature_types, tree_text, type_text, type_words}

pub(crate) owned_signature : &FnDecl -> String -> String
owned_signature decl signature =
  | &decl.owner is Some owner =
    named = format "{owner.text}::{decl.name.text}"
    | signature.contains (&named) or signature.contains (&format "{owner.text}.{decl.name.text}") = signature
    | _                                                                                           =
      bare = format "{decl.name.text} :"
      | signature.find (&bare) is Some at =
        before = &signature[0..at]
        after  = &signature[at..signature.len!]
        format "{before}{owner.text}::{after}"
      | _                                 = signature
  | _                         = signature

pub(crate) instance_text : &InstanceDecl -> usize -> &str -> String
instance_text decl indent source =
  | unwritten decl source and not indented decl source =
    mut bare = decl.clone!
    bare.leading = Vec.new!
    class_block_text (&bare) indent source
  | _                                                  =
    constraints =
      | decl.constraints.is_empty! = String.new!
      | _                          =
        printed : Vec String = (decl.constraints.iter!.map (c -> format "{c.trait_name.text} {c.var.text}")).collect!
        format "{(.join ", " printed)} => "
    r#class =
      | &decl.r#class is Some r#class = format "{(target_text r#class)} "
      | &decl.r#class is None         = String.new!
    target =
      | decl.target.args.is_empty! = target_text $ &decl.target
      | _                          = format "({(target_text (&decl.target))})"
    binder =
      | &decl.r#given is Some text = format "given {text} "
      | &decl.r#given is None      = String.new!
    marker =
      | decl.is_unsafe = "unsafe "
      | _              = ""
    header = format "{marker}instance {binder}{constraints}{r#class}{target}"
    | decl.members.is_empty! = header
    | _                      = format "{header}\n{(members_text (&decl.members) (indent + 1) source)}"

pub(crate) target_text : &TypeApp -> String
target_text target =
  out = dotted (&target.head.text) target.head.span
  it = (&target.args).into_iter!
  loop
    Some arg = it.next! else break
    out.push ' '
    out.push_str (&dotted (&arg.text) arg.span)
  out
```

`leading_lines` prints the comments and attributes above an item, and `settled_leading`
normalises their blank lines: runs of blank lines become one, a blank line is kept only
where the source had one after a comment that stands apart from the item, and inner
documentation is always followed by one.

```voltaic
pub(crate) leading_lines : &[Trivia] -> usize -> String
leading_lines lead indent =
  out = String.new!
  it = lead.iter!
  loop
    Some trivium = it.next! else break
    out.push_str (&trivia_text trivium indent)
    out.push '\n'
  out

pub(crate) blank_trivium : usize -> Trivia
blank_trivium _at = Trivia kind: TriviaKind.BlankLines text: String.new! span: (0, 0)

pub(crate) is_inner : &Trivia -> bool
is_inner trivium =
  | trivium.kind is TriviaKind.InnerAttribute or TriviaKind.InnerDocComment = true
  | _                                                                       = false

pub(crate) is_detaching : &Trivia -> bool
is_detaching trivium =
  | trivium.kind is TriviaKind.LineComment or TriviaKind.DocComment or TriviaKind.InnerDocComment or TriviaKind.FencedComment or TriviaKind.InnerAttribute = true
  | _                                                                                                                                                      = false

pub(crate) settled_leading : &[Trivia] -> Vec Trivia
settled_leading lead =
  out : Vec Trivia = Vec.new!
  pending          = false
  it = lead.iter!
  loop
    Some trivium = it.next! else break
    | trivium.kind is TriviaKind.BlankLines =
      pending = true
    | _                                     =
      | out.last!.is_some_and (prev -> pending and is_detaching prev or is_inner prev and not is_inner trivium) = out.push $ blank_trivium 0
      pending = false
      out.push trivium.clone!
  | out.last!.is_some_and (prev -> pending and is_detaching prev or is_inner prev) = out.push $ blank_trivium 0
  out
```

The keying functions decide which neighbouring items belong together. An item's keys say
which signature it opens or continues, so a signature and its equations, or consecutive
one-line items of the same shape, print with no blank line between them. `spaced` joins the
printed pieces, putting a blank line between two that do not share a key.

```voltaic
pub(crate) split_visibility : &str -> (String, String)
split_visibility text = 'done
  word =
    | text.starts_with "pub " or text.starts_with "pub(" = 3
    | _                                                  =
      break 'done ~(String.new!, text.to_string!)
  end =
    | text[word..text.len!].starts_with "(" = (text.find ") ").map_or (word + 1) (at -> at + 2)
    | _                                     = word + 1
  (text[0..end].to_string!, text[end..text.len!].to_string!)

pub(crate) tight_word : &str -> Option String
tight_word text =
  trimmed = text.trim_start!
  parts   = split_visibility trimmed
  word    = parts.1.split_whitespace!.next!.unwrap_or ""
  | ["type", "const", "data", "newtype", "infixl", "infixr", "infix", "module", "unit"].contains (&word) = Some $ format "{word} {parts.0}"
  | _                                                                                                    = None

pub(crate) signature_key : &str -> String
signature_key text =
  parts = split_visibility $ text.trim_start!
  format "sig {parts.0}"

pub(crate) tight_shape : &[Trivia] -> &str -> bool
tight_shape lead text =
  detached = lead.last!.is_none_or (t -> t.kind == TriviaKind.BlankLines)
  detached and text.lines!.count! == lead.len! + 1

pub(crate) body_line : &str -> String
body_line text = text.lines!.last!.map_or String.new! (l -> l.to_string!)

pub(crate) keyed : Option String -> &[Trivia] -> (Option String, Option String)
keyed key lead =
  | lead.is_empty! = (key.clone!, key)
  | _              = (None, key)

pub(crate) item_keys : &Item -> &[Trivia] -> &str -> (Option String, Option String)
item_keys item lead text =
  | item is Item.Import decl                            =
    key = Some $ format "import {(import_group decl)}"
    (key.clone!, key)
  | not tight_shape lead text                           = (None, None)
  | item is Item.Fn decl and not decl.clauses.is_empty! = (None, None)
  | item is Item.Fn _                                   = keyed (Some $ signature_key $ &body_line text) lead
  | item is Item.Const decl and decl.inferred           = keyed (Some $ format "const {(visibility_text (&decl.visibility))}") lead
  | _                                                   = keyed (tight_word $ &body_line text) lead

pub(crate) member_keys : &ClassMember -> &[Trivia] -> &str -> (Option String, Option String)
member_keys member lead text =
  | not tight_shape lead text                                        = (None, None)
  | member is ClassMember.Method decl and not decl.clauses.is_empty! = (None, None)
  | member is ClassMember.Method _                                   = keyed (Some $ signature_key $ &body_line text) lead
  | _                                                                = keyed (tight_word $ &body_line text) lead

pub(crate) spaced : Vec (String, Option String, Option String) -> String
spaced pieces =
  out = String.new!
  previous : Option String = None
  it = pieces.into_iter!
  loop
    Some piece = it.next! else break
    | not out.is_empty! =
      out.push '\n'
      | not (piece.1.is_some! and piece.1 == previous) = out.push '\n'
    out.push_str (&piece.0)
    previous = piece.2
  out

flush_group : &mut Vec (String, Option String, Option String) -> &mut Vec (String, Option String, Option String) -> &Option String -> usize -> ()
flush_group owned group open indent =
  | group.is_empty! = ()
  | _               =
    taken = std.mem.take group
    | open is Some name =
      pad = "  ".repeat (indent + 1)
      owned.push $ (format "{pad}{(voltaic_parser.juxtaposed name)}\n{(spaced taken)}", None, None)
      ()
    | _                 =
      owned.extend taken
      ()
    ()
```

`items_text` prints a run of items. `field_names` lists a record's fields.

```voltaic
pub(crate) items_text : &[Item] -> usize -> &str -> String
items_text items indent source =
  pieces : Vec (String, Option String, Option String) = Vec.new!
  at : usize = 0
  loop
    Some item = items.get at else break
    at += 1
    lead     = settled_leading $ voltaic_ast.leading item
    mut text = item_text_led item (&lead) indent source
    keys     = item_keys item (&lead) $ &text
    | item is Item.Data decl =
      names = field_names decl
      mut owned : Vec (String, Option String, Option String) = Vec.new!
      mut group : Vec (String, Option String, Option String) = Vec.new!
      mut open : Option String = None
      loop
        Some next = items.get at else break
        | next is Item.Instance block and class_block_instance block source =
          flush_group (&mut owned) (&mut group) (&open) indent
          open = None
          owned.push $ (class_block_text block (indent + 1) source, None, None)
          at += 1
          ()
        | _                                                                 =
          Item.Fn found = next else break
          | not found.member          =
            break
          | found.class_block != open =
            flush_group (&mut owned) (&mut group) (&open) indent
            open = found.class_block.clone!
          inner   = settled_leading $ voltaic_ast.leading next
          depth   = indent + 1 + open.is_some! as usize
          printed = item_text_led next (&inner) depth source
          group.push $ (unqualify (&printed) (&decl.name.text) $ &names, None, None)
          at += 1
      flush_group (&mut owned) (&mut group) (&open) indent
      | not owned.is_empty! =
        text.push_str "\n\n"
        text.push_str (&spaced owned)
    pieces.push $ (text, keys.0, keys.1)
  spaced pieces

pub(crate) field_names : &DataDecl -> Vec String
field_names decl =
  | decl.is_union = Vec.new!
  | _             =
    | decl.constructors.first! is Some only =
      | &only.fields is ConstructorFields.Record fields = (fields.iter!.map (f -> f.name.text.clone!)).collect!
      | _                                               = Vec.new!
    | _                                     = Vec.new!
```

A class block under its type that the class machinery cannot attach, a foreign or a
constrained class or a `Self` block with an attribute, is parsed as the `instance` 3.x
wrote by hand ([doc 141 §4](<../../../docs/141 - Names, Records and Declarations.md#41-the-40-spelling>)),
whose span starts at the block's own header. `class_block_instance` tells such an instance
from one written with `instance` by the text there, and `class_block_text` prints it back
under its type: the header as written, then its members a level deeper. A block with no
`instance` that starts at the left margin is a top-level class block for a type declared
elsewhere (#530): `indented` tells it from one under a type, so it stays where it is and
`instance_text` prints it the same way, without the keyword; its attributes are printed
above it with every item's, so the copy it prints from has none.

```voltaic
pub(crate) class_block_instance : &InstanceDecl -> &str -> bool
class_block_instance decl source = unwritten decl source and indented decl source

unwritten : &InstanceDecl -> &str -> bool
unwritten decl source =
  line = block_header decl source
  not line.is_empty! and not line.starts_with "instance" and not line.starts_with "unsafe instance"

indented : &InstanceDecl -> &str -> bool
indented decl source =
  before = (source.get (0..decl.span.0)).unwrap_or ""
  before.ends_with ' '

block_header : &InstanceDecl -> &str -> String
block_header decl source =
  rest = (source.get (decl.span.0..source.len!)).unwrap_or ""
  first = (rest.split '\n').next!.unwrap_or ""
  words : Vec (&str) = first.split_whitespace!.collect!
  words.join " "

pub(crate) class_block_text : &InstanceDecl -> usize -> &str -> String
class_block_text decl indent source =
  lead = settled_leading $ &decl.leading
  head = format "{(leading_lines lead indent)}{(indent_text indent)}{(block_header decl source)}"
  | decl.members.is_empty! = head
  | _                      =
    outer   = ArityScope.block true
    members = members_text (&decl.members) (indent + 1) source
    _inner  = ArityScope.block outer
    format "{head}\n{members}"
```

The functions after it respell a receiver equation's body: `unqualify` renames the
receiver binder to the implicit receiver and drops the owner's name from field reads, and
`itify` writes the receiver as `it`.

```voltaic
char_quote : &[char] -> usize -> bool
char_quote chars at = at > 0 and chars[at - 1] == '\'' and (chars.get (at + 1)).is_some_and (n -> *n == '\'')

ident_char : char -> bool
ident_char c = c.is_alphanumeric! or c == '_'

bare_use : &str -> &str -> bool
bare_use text word =
  chars : Vec char = text.chars!.collect!
  quoted           = false
  at : usize       = 0
  'done
    loop
      Some c = chars.get at else break
      | quoted                                =
        | *c == '"' and chars[at - 1] != '\\' =
          quoted = false
      | *c == '"' and not char_quote chars at =
        quoted = true
      | spells chars at word                  =
        before = chars[0..at].last!
        after  = chars.get (at + word.len!)
        joined = before.is_some_and (b -> ident_char (*b) or *b == '.') or after.is_some_and (n -> ident_char $ *n)
        | not joined =
          break 'done true
      at += 1
    false

receiver_name : &str -> &str -> Option String
receiver_name text owner =
  chars : Vec char = text.chars!.collect!
  at : usize       = 0
  'done
    loop
      Some c = chars.get at else break
      at += 1
      | *c != ' ' or not (chars.get at).is_some_and (n -> *n == '(') = ()
      | _                                                            =
        mut end = at + 1
        loop
          Some d = chars.get end else break
          | not ident_char (*d) =
            break
          end += 1
        | end == at + 1 or not (chars.get end).is_some_and (n -> *n == ' ') or not spells chars (end + 1) owner = ()
        | _                                                                                                     =
          after = ~chars.get (end + 1 + owner.len!)
          | after.is_some_and (n -> *n == ')' or *n == '<' or *n == ' ') =
            break 'done Some $ chars[at + 1..end].iter!.collect!
    None

renamed_to_self : &str -> &str -> String
renamed_to_self text name =
  chars : Vec char = text.chars!.collect!
  out = String.new!
  quoted = false
  at : usize = 0
  loop
    Some c = chars.get at else break
    swap = not quoted and spells chars at name and (at == 0 or not (ident_char chars[at - 1] or chars[at - 1] == '.')) and not (chars.get (at + name.len!)).is_some_and (n -> ident_char $ *n)
    | swap =
      out.push_str "self"
      at += name.len!
    | _    =
      | *c == '"' and not char_quote chars at and (at == 0 or chars[at - 1] != '\\') =
        quoted = not quoted
      out.push (*c)
      at += 1
  out

pub(crate) unqualify : &str -> &str -> &[String] -> String
unqualify written owner fields =
  text = written.to_string!
  | receiver_name written owner is Some name and name != "self" =
    text = renamed_to_self written $ &name
  marker       = format " (self {owner}"
  out : String = text.clone!
  | text.find (&marker) is Some from =
    tail  = &text[from + marker.len!..text.len!]
    glued = tail.starts_with ')' or tail.starts_with '<' or tail.starts_with ' '
    | glued and tail.find ')' is Some close =
      out = format "{(&text[0..from])}{(&tail[close + 1..tail.len!])}"
  open : Vec String = (fields.iter!.filter (f -> not bare_use out f)).cloned!.collect!
  mut done          = String.new!
  rest : &str       = &out
  loop
    Some at = rest.find "self." else break
    done.push_str (&rest[0..at])
    after         = &rest[at + 5..rest.len!]
    word : String = (after.chars!.take_while (c -> c.is_alphanumeric! or *c == '_')).collect!
    glued         = done.chars!.last!.is_some_and (c -> c.is_alphanumeric! or c == '_' or c == '.')
    | not glued and open.contains (&word) = ()
    | _                                   = done.push_str "self."
    rest = after
  done.push_str rest
  itify $ &done

spells : &[char] -> usize -> &str -> bool
spells chars at word = chars.len! >= at + word.len! and word.chars!.enumerate!.all (p -> chars[at + p.0] == p.1)

signature_row : &[char] -> usize -> bool
signature_row chars at =
  line : String = (chars[at..chars.len!].iter!.take_while (x -> **x != '\n')).collect!
  line.contains " : " and not line.contains " = "

itify : &str -> String
itify text =
  | bare_use text "it" = text.to_string!
  | _                  =
    chars : Vec char = text.chars!.collect!
    out = String.new!
    quoted = false
    commented = false
    signed = false
    at : usize = 0
    loop
      Some c = chars.get at else break
      | at == 0 or chars[at - 1] == '\n' =
        signed = signature_row chars at
      read  = (chars.get (at + 4)).is_some_and (n -> *n == '.')
      range = at > 1 and chars[at - 1] == '.' and chars[at - 2] == '.'
      swap  = not signed and not quoted and not commented and *c == 's' and spells chars at "self" and (at == 0 or not (ident_char chars[at - 1] or chars[at - 1] == '.' and not range or chars[at - 1] == '&' and not read or at > 4 and spells chars (at - 4) "mut " and not (read and chars[at - 5] == '&'))) and not (chars.get (at + 4)).is_some_and (n -> ident_char $ *n)
      | swap = out.push_str "it"
      | _    = out.push (*c)
      step =
        | swap = 4
        | _    = 1
      ahead = at + 1 < chars.len! and chars[at + 1] == '-'
      | commented                             =
        | *c == '\n' =
          commented = false
      | quoted                                =
        | *c == '"' and chars[at - 1] != '\\' =
          quoted = false
      | *c == '"' and not char_quote chars at =
        quoted = true
      | *c == '-' and ahead                   =
        commented = true
      at += step
    out
```

`members_text` prints the members of a class or instance, each with its comments by
`member_text_led`. `same_line` and `continues_its_line` read the source to keep a member
on one line where it was, `signature_line` finds a function's signature text, and
`visibility_text` spells a visibility.

```voltaic
pub(crate) members_text : &[ClassMember] -> usize -> &str -> String
members_text members indent source =
  pieces : Vec (String, Option String, Option String) = Vec.new!
  it = members.iter!
  loop
    Some member = it.next! else break
    lead = settled_leading $ member_leading member
    text = member_text_led member (&lead) indent source
    keys = member_keys member (&lead) $ &text
    pieces.push $ (text, keys.0, keys.1)
  spaced pieces

pub(crate) member_leading : &ClassMember -> &[Trivia]
member_leading member =
  | member is ClassMember.AssocType { leading, .. }  = leading
  | member is ClassMember.AssocConst { leading, .. } = leading
  | member is ClassMember.Method decl                = &decl.leading

pub(crate) member_text_led : &ClassMember -> &[Trivia] -> usize -> &str -> String
member_text_led member lead indent source =
  pad = indent_text indent
  out = leading_lines lead indent
  | member is ClassMember.AssocType { name, generics, value, .. }        =
    params = generics.as_ref!.map_or "" String.as_str
    defined =
      | value is Some ty = format " = {(type_words (&tree_text ty))}"
      | value is None    = String.new!
    format "{out}{pad}type {name.text}{params}{defined}"
  | member is ClassMember.AssocConst { name, ty, value, visibility, .. } =
    assigned =
      | value is Some v = format " = {(expr_text v 0 indent source)}"
      | value is None   = String.new!
    format "{out}{pad}{(visibility_text visibility)}const {name.text} : {(type_text ty source)}{assigned}"
  | member is ClassMember.Method decl                                    = format "{out}{pad}{(fn_text decl indent source)}"

pub(crate) same_line : &str -> usize -> usize -> bool
same_line source left right =
  lo = right.min left
  hi = right.max left
  n  = source.len!
  not source[n.min lo..n.min hi].contains '\n'

pub(crate) continues_its_line : &str -> usize -> bool
continues_its_line source at =
  before = source[0..source.len!.min at].trim_end_matches ' '
  not before.is_empty! and not before.ends_with '\n'

pub(crate) signature_line : &FnDecl -> &str -> Option String
signature_line decl source =
  start = decl.span.0
  n     = source.len!
  end   = (source[start..n].find '\n').map_or n (at -> start + at)
  line  = source[start..end].trim_end!.to_string!
  | decl.clauses.first! is Some clause =
    | clause.span.0 <= end = None
    | _                    = Some $ signature_types $ &(signature_spacing $ &line)
  | _                                  = Some $ signature_types $ &line

pub(crate) visibility_text : &Visibility -> String
visibility_text visibility =
  | visibility is Visibility.Private = String.new!
  | visibility is Visibility.Public  = "pub ".to_string!
  | visibility is Visibility.Crate   = "pub(crate) ".to_string!
  | visibility is Visibility.Super   = "pub(super) ".to_string!
  | visibility is Visibility.In path = format "pub(in {path}) "
```
