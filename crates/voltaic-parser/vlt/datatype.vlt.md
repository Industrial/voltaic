# `data` and `errors`

This file reads `data` and `newtype` declarations and `errors` blocks.

`constructor` reads one alternative of a `data`: its name, fields and an optional message.

```voltaic
import voltaic_lexer.{Span, Trivia}

import crate.ParseError
import crate.class_block.{class_block, class_line, constructor_args, field_args, lower_member, signature_line, synthetic}
import crate.expr.parse_expr
import crate.int_range.{at_int_range, int_range}
import crate.item.{rewritten, visibility}
import crate.signature.{capture_type, field_arrow, rust_generic, starts_a_field_type, type_vars}
import crate.type_class.constraints
import crate.typestate.{owner_args, state_shape}

pub(crate) constructor : &mut Parser -> Vec voltaic_lexer.Trivia -> Result Constructor ParseError
constructor p leading =
  start = p.peek_span!.0
  name  = p.ident "expected a constructor name"
  from  = at_from p
  | from = p.advance!
  shape   = constructor_fields p
  message = trailing_message p
  | from = from_shape p (&name) $ &shape.0
  Ok (Constructor
    name: name
    fields: shape.0
    field_visibility: shape.1
    message: message
    from: from
    leading: leading
    span: (start, p.prev_span!.1))
```

`at_from` sees the contextual `from` that makes a variant a conversion,
`| Parse from std.num.ParseIntError "not a number: {0}"`, and `from_shape` refuses one
that does not convert exactly one field, `VLT0147`
([#522](<../../../docs/141 - Names, Records and Declarations.md#36-diagnostics>)).

```voltaic
at_from : &Parser -> bool
at_from p =
  named =
    | &p.peek!.kind is TokenKind.Ident text and text == "from" = true
    | _                                                        = false
  named and (p.peek_at 1).is_some_and (t -> starts_a_field_type $ &t.kind)

from_shape : &mut Parser -> &Ident -> &ConstructorFields -> ()
from_shape p name fields =
  count =
    | fields is ConstructorFields.Tuple types = types.len!
    | fields is ConstructorFields.Record fs   = fs.len! + 2
    | _                                       = 0
  | count == 1 = ()
  | _          =
    p.r#errors.push $ ParseError.with_help Code.FromShape (format "`from` converts one field into the error type, and `{name.text}` does not have exactly one") "a conversion variant names the one type it converts from: `| Parse from std.num.ParseIntError \"not a number: {{0}}\"`, whose `From` impl the emitter writes" name.span
    ()
```

`trailing_message` reads the string after a constructor. `at_record_block` recognises a
record written as indented fields, and `constructor_fields` reads unit, tuple or record
fields with their visibilities.

```voltaic
pub(crate) trailing_message : &mut Parser -> Result (Option String) ParseError
trailing_message p =
  | &p.peek!.kind is TokenKind.Str { raw, .. } =
    owned = raw.clone!
    p.advance!
    Ok $ Some owned
  | _                                          = Ok None

pub(crate) lowercase_name : &TokenKind -> bool
lowercase_name (TokenKind.Ident text) = text.chars!.next!.is_some_and (c -> c.is_lowercase! or c == '_')
lowercase_name _ = false

header_params : &ConstructorFields -> Option (Vec Ident)
header_params (ConstructorFields.Tuple ts) =
  | not ts.is_empty! and ts.iter!.all (t -> t.text.chars!.all (c -> c.is_lowercase! or c == '_')) = Some $ (ts.iter!.map (t -> Ident text: t.text.clone! span: t.span)).collect!
  | _                                                                                             = None
header_params _ = None

pub(crate) at_record_block : &Parser -> bool
at_record_block p =
  opens = p.check (&TokenKind.Newline) and (p.peek_at 1).is_some_and (t -> t.kind == TokenKind.Indent)
  | not opens = false
  | _         =
    marked = (p.peek_at 2).is_some_and (t -> t.kind == TokenKind.Kw Keyword.Pub)
    | marked = true
    | _      = (p.peek_at 2).is_some_and (t -> lowercase_name $ &t.kind) and (p.peek_at 3).is_some_and (t -> starts_a_field_type $ &t.kind)

pub(crate) constructor_fields : &mut Parser -> Result (ConstructorFields, Vec Visibility) ParseError
constructor_fields p =
  | at_record_block p           =
    p.advance!
    p.advance!
    mut fields = Vec.new!
    loop
      p.skip_separators!
      | p.check (&TokenKind.Dedent)                                     =
        break
      | p.member_owner.is_some! and (member_line p or signature_line p) =
        lower_member p (&fields) $ &owner_args p (&field_args (&fields))
        ()
      | p.member_owner.is_some! and class_line p                        =
        class_block p (&fields) (&field_args (&fields))
        ()
      | _                                                               = fields.push (field_decl p)
    (p.expect (&TokenKind.Dedent) "expected the record to end")?
    Ok (ConstructorFields.Record fields, Vec.new!)
  | p.check (&TokenKind.LBrace) =
    p.advance!
    mut fields = Vec.new!
    loop
      p.skip_layout!
      | p.check (&TokenKind.RBrace) =
        break
      fields.push (field_decl p)
      p.skip_layout!
      | not p.check (&TokenKind.Comma) =
        break
      p.advance!
    p.skip_layout!
    (p.expect (&TokenKind.RBrace) "expected `}}` to close the record")?
    Ok (ConstructorFields.Record fields, Vec.new!)
  | _                           =
    mut types        = Vec.new!
    mut visibilities = Vec.new!
    loop
      | not (starts_a_field_type $ &p.peek!.kind) =
        break
      marked = p.check (&TokenKind.LParen) and (p.peek_at 1).is_some_and (t -> t.kind == TokenKind.Kw Keyword.Pub)
      | marked =
        p.advance!
        visibilities.push (visibility p)
        types.push (field_arrow $ capture_type p "expected a field type" TypeStop.Greedy)
        p.expect (&TokenKind.RParen) "expected `)` to close the field"
      | _      =
        visibilities.push Visibility.Private
        types.push (field_arrow $ capture_type p "expected a field type" TypeStop.Atom)
    | types.is_empty! = Ok (ConstructorFields.Unit, visibilities)
    | _               = Ok (ConstructorFields.Tuple types, visibilities)
```

`data_decl` reads the whole declaration: the head with type parameters and bounds, a
refinement or a range, the constructors or the record, the derives, and any member blocks.
A one-field `data` under `@repr transparent` is a newtype (`promises_transparent`), which is
how `newtype` is spelled in Voltaic 4 ([#522](<../../../docs/141 - Names, Records and Declarations.md#31-the-40-spelling>)).
The older braced and `deriving` spellings are refused.

```voltaic
pub(crate) data_decl : &mut Parser -> Vec Trivia -> usize -> Visibility -> Result DataDecl ParseError
data_decl p leading start visibility =
  is_newtype = p.check (&TokenKind.Kw Keyword.Newtype)
  is_union   = p.check (&TokenKind.Kw Keyword.Union)
  p.advance!
  no_copy = p.check (&TokenKind.Bang) and (p.peek_at 1).is_some_and (t -> t.kind == TokenKind.Ident "Copy".to_string!)
  | no_copy =
    p.advance!
    p.advance!
  bounds = constraints p
  name = p.ident "expected a type name after `data`"
  params : Vec Ident = Vec.new!
  loop
    | bounds.is_empty! or not (lowercase_name $ &p.peek!.kind) =
      break
    params.push (p.ident "expected a type parameter")
  p.member_params = (params.iter!.map (v -> v.text.clone!)).collect!
  mut constructors = Vec.new!
  derives          = Vec.new!
  refinement       = None
  depth : usize    = 0
  range            = None
  | at_int_range p =
    found = int_range p
    | found.width! is Some width = constructors.push (Constructor
      name: name.clone!
      fields: ConstructorFields.Tuple $ vec (TypeExpr text: width span: found.span)
      field_visibility: vec Visibility.Private
      message: None
      from: false
      leading: Vec.new!
      span: found.span)
    range = Some found
  loop
    | depth == 0 and not constructors.is_empty! and refinement.is_none! and p.check (&TokenKind.Kw Keyword.Where) =
      at = p.peek_span!
      p.advance!
      predicate = parse_expr p 0
      refinement = Some (Refinement
        param: 0
        name: Ident text: "it".to_string! span: at
        span: (at.0, predicate.span!.1)
        predicate: predicate)
    | depth == 0 and constructors.is_empty! and at_record_block p                                                 =
      p.member_owner = Some $ name.text.clone!
      shape = constructor_fields p
      p.member_owner = None
      constructors.push (Constructor
        name: name.clone!
        fields: shape.0
        field_visibility: shape.1
        message: None
        from: false
        leading: Vec.new!
        span: (start, p.prev_span!.1))
    | _                                                                                                           =
      | depth > 0 = p.skip_separators!
      opens_a_block = p.check (&TokenKind.Newline) and (p.peek_at 1).is_some_and (t -> t.kind == TokenKind.Indent)
      | opens_a_block                                                                    =
        p.advance!
        p.advance!
        depth += 1
        ()
      | depth > 0 and not constructors.is_empty! and (member_line p or signature_line p) =
        p.member_owner = Some $ name.text.clone!
        lower_member p (&Vec.new!) $ &(constructor_args $ &constructors)
        p.member_owner = None
        ()
      | depth > 0 and not constructors.is_empty! and class_line p                        =
        p.member_owner = Some $ name.text.clone!
        class_block p (&Vec.new!) (&constructor_args (&constructors))
        p.member_owner = None
        ()
      | constructors.is_empty! and starts_a_field_type (&p.peek!.kind)                   =
        row_leading = p.peek_leading!
        shape       = constructor_fields p
        | (p.check (&TokenKind.Eq) or p.check (&TokenKind.Or)) and header_params (&shape.0) is Some found =
          params = found
          p.member_params = (params.iter!.map (v -> v.text.clone!)).collect!
        | _                                                                                               = constructors.push (Constructor
          name: name.clone!
          fields: shape.0
          field_visibility: shape.1
          message: None
          from: false
          leading: row_leading
          span: (start, p.prev_span!.1))
        ()
      | p.check (&TokenKind.LBrace) and constructors.is_empty!                           =
        refuse_braced_data p
        row_leading = p.peek_leading!
        shape       = constructor_fields p
        constructors.push (Constructor
          name: name.clone!
          fields: shape.0
          field_visibility: shape.1
          message: None
          from: false
          leading: row_leading
          span: (start, p.prev_span!.1))
        ()
      | p.check (&TokenKind.Eq) or p.check (&TokenKind.Or)                               =
        row_leading = p.peek_leading!
        p.advance!
        constructors.push (constructor p row_leading)
        ()
      | p.check (&TokenKind.Kw Keyword.Deriving)                                         =
        refuse_deriving p
        derives = r#deriving p
        ()
      | _                                                                                =
        break
  it = (0..depth).into_iter!
  loop
    Some _closer = it.next! else break
    p.skip_separators!
    p.expect (&TokenKind.Dedent) "expected the declaration to end"
  ranged = range.is_some! and not constructors.is_empty!
  decl = DataDecl
    name: name
    generics: Vec.new!
    constructors: constructors
    derives: derives
    no_copy: no_copy
    is_newtype: is_newtype or ranged
    is_union: is_union
    visibility: visibility
    span: (start, p.prev_span!.1)
    leading: leading
    refinement: refinement
    params: params
    bounds: bounds
    range: range
  p.member_params = Vec.new!
  | not decl.is_newtype and promises_transparent (&decl) =
    decl.is_newtype = true
  generalise_data $ &mut decl
  (newtype_shape $ &decl)?
  state_shape p (&decl)
  Ok decl

promises_transparent : &DataDecl -> bool
promises_transparent d =
  written = d.leading.iter!.any (t -> t.kind == voltaic_lexer.TriviaKind.Attribute and t.text.replace " " "" == "repr(transparent)")
  | d.constructors.as_slice! is [only] = written and only.name.text == d.name.text and one_field (&only.fields)
  | _                                  = false

one_field : &ConstructorFields -> bool
one_field (ConstructorFields.Tuple types) = types.len! == 1
one_field _ = false

refuse_braced_data : &mut Parser -> ()
refuse_braced_data p =
  | p.legacy_data = ()
  | _             =
    at = p.peek_span!
    p.r#errors.push $ ParseError.with_help Code.RetiredSpelling "a `data` declaration with braces and commas is no longer a spelling" "write one field per line under `data P`, as `name type`; `voltaic migrate` respells it" at
    ()

refuse_deriving : &mut Parser -> ()
refuse_deriving p =
  | p.legacy_data = ()
  | _             =
    at = p.peek_span!
    p.r#errors.push $ ParseError.with_help Code.RetiredSpelling "`deriving` is no longer a data declaration clause" "write `@derive Debug Clone` on the line above the declaration for `deriving (Debug, Clone)`; `voltaic migrate` respells it" at
    ()
```

`deriving` reads a derive list.

```voltaic
pub(crate) r#deriving : &mut Parser -> Result (Vec Ident) ParseError
r#deriving p =
  | not p.check (&TokenKind.Kw Keyword.Deriving) = Ok $ Vec.new!
  | _                                            =
    p.advance!
    (p.expect (&TokenKind.LParen) "expected `(` after `deriving`")?
    mut traits = Vec.new!
    loop
      p.skip_layout!
      | p.check (&TokenKind.RParen) =
        break
      mut name = p.ident "expected a trait name"
      loop
        | not p.check (&TokenKind.ColonColon) =
          break
        p.advance!
        segment = p.ident "expected a name after `::`"
        name.text.push_str "::"
        name.text.push_str (&segment.text)
        name.span.1 = segment.span.1
      traits.push name
      p.skip_layout!
      | not p.check (&TokenKind.Comma) =
        break
      p.advance!
    (p.expect (&TokenKind.RParen) "expected `)` to close the `deriving` list")?
    Ok traits
```

`error_variant` reads one case of an `errors` block with its fields and message, and
`errors_decl` the block. `field_decl` reads one record field.

```voltaic
pub(crate) error_variant : &mut Parser -> Result ErrorVariant ParseError
error_variant p =
  start = p.peek_span!.0
  is_from =
    | &p.peek!.kind is TokenKind.Ident text and text == "from" = true
    | _                                                        = false
  read =
    | is_from =
      p.advance!
      ty = capture_type p "expected a type after `from`" TypeStop.Greedy
      (p.expect (&TokenKind.Kw Keyword.As) "expected `as` between the type and the variant's name")?
      named = p.ident "expected the variant's name after `as`"
      (named, vec ty, true)
    | _       =
      named   = p.ident "expected a variant name"
      payload = Vec.new!
      loop
        | not (starts_a_field_type $ &p.peek!.kind) =
          break
        payload.push (capture_type p "expected a payload type" TypeStop.Atom)
      (named, payload, false)
  'done
    message =
      | &p.peek!.kind is TokenKind.Str { raw, .. } = raw.clone!
      | _                                          =
        break 'done Err $ ParseError.expected "expected the variant's `Display` message, as a string literal" p.peek_span!
    p.advance!
    (p.newline_with_trailing "expected a line break after the variant")?
    Ok (ErrorVariant
      name: read.0
      fields: read.1
      from: read.2
      message: message
      leading: Vec.new!
      span: (start, p.prev_span!.1))

pub(crate) errors_decl : &mut Parser -> Vec Trivia -> usize -> Visibility -> Result ErrorsDecl ParseError
errors_decl p leading start visibility =
  (p.expect (&TokenKind.Kw Keyword.Errors) "expected `errors`")?
  name = p.ident "expected the error type's name"
  (p.newline_with_trailing "expected a line break after the error type's name")?
  (p.expect_with Code.EmptyBody (&TokenKind.Indent) "expected indented error variants")?
  mut variants = Vec.new!
  loop
    p.skip_separators!
    | p.check (&TokenKind.Dedent) or p.at_eof! =
      break
    variants.push (error_variant p)
  (p.expect (&TokenKind.Dedent) "expected the error variants to end")?
  | variants.is_empty! = Err $ ParseError.r#with Code.EmptyBody "an `errors` declaration must have at least one variant" (start, p.prev_span!.1)
  | _                  = Ok (ErrorsDecl
    name: name
    variants: variants
    visibility: visibility
    inferred: false
    span: (start, p.prev_span!.1)
    leading: leading)

pub(crate) field_decl : &mut Parser -> Result FieldDecl ParseError
field_decl p =
  start   = p.peek_span!.0
  leading = p.peek_leading!
  marker  = visibility p
  name    = p.ident "expected a field name"
  | p.check (&TokenKind.Colon) =
    p.advance!
    ty = field_arrow $ capture_type p "expected a field type" TypeStop.Greedy
    Ok (FieldDecl name: name ty: ty visibility: marker leading: leading span: (start, p.prev_span!.1))
  | _                          =
    ty = field_arrow $ capture_type p "expected a field type" TypeStop.Atom
    Ok (FieldDecl name: name ty: ty visibility: marker leading: leading span: (start, p.prev_span!.1))
```

`generalise` turns the lowercase type variables in a signature into generics, carrying the
class bounds, and adds the `const N: usize` parameters the clause synthesized from array
lengths. A signature's `where` names the same variables, so `predicate_text` renames
them there too and writes an arrow bound as the `Fn` trait, `where for<'a> f: &'a str -> &'a str`
being `F: Fn(&'a str) -> &'a str` ([#523](<../../../docs/141 - Names, Records and Declarations.md#41-the-40-spelling>),
[#525](<../../../docs/141 - Names, Records and Declarations.md#61-the-40-spelling>)). `generalise_data` does the same for a declaration's parameters, and
`newtype_shape` checks that a `newtype` has one constructor with one field.

```voltaic
pub(crate) generalise : &mut Signature -> &[Constraint] -> &[String] -> ()
generalise sig constraints reserved =
  | sig.r#given.is_some! = ()
  | _                    =
    texts : Vec (&str) = (sig.params.iter!.filter_map (param -> param.ty.as_ref!.map (t -> t.text.as_str!))).collect!
    | &sig.ret is Some ret = texts.push ret.text.as_str!
    found : Vec String = ((type_vars $ texts).into_iter!.filter (v -> not reserved.contains v)).collect!
    sig.bounds = ((constraints.iter!.filter (c -> not reserved.contains (&c.var.text) and c.trait_name.text != "const")).map (c -> (rust_generic $ &c.var.text, c.trait_name.text.clone!))).collect!
    lengths : Vec String = ((constraints.iter!.filter (c -> c.trait_name.text == "const")).map (c -> format "const {c.var.text}: usize")).collect!
    | &mut sig.predicates is Some text =
      *text = predicate_text text $ found

    | found.is_empty! and lengths.is_empty! = ()
    | _                                     =
      sig.generics = (found.iter!.map (v -> rust_generic v)).collect!
      sig.generics.extend lengths
      it = (&found).into_iter!
      loop
        Some var = it.next! else break
        | var.starts_with '\'' = ()
        | _                    =
          subject = rust_generic var
          it1 = (&mut sig.params).into_iter!
          loop
            Some param = it1.next! else break
            | &mut param.ty is Some ty =
              ty.text = rewritten (&ty.text) var (&subject)
          | &mut sig.ret is Some ret =
            ret.text = rewritten (&ret.text) var (&subject)
      ()
    ()

predicate_text : &str -> &[String] -> String
predicate_text text vars =
  out = text.to_string!
  it = vars.iter!
  loop
    Some var = it.next! else break
    | not var.starts_with '\'' =
      out = rewritten (&out) var $ &rust_generic var
  pieces : Vec String = ((split_top_level $ &out).iter!.map (piece -> arrow_bound piece)).collect!
  pieces.join ", "

split_top_level : &str -> Vec String
split_top_level text =
  out : Vec String = Vec.new!
  piece            = String.new!
  depth : i32      = 0
  prev             = ' '
  it = text.chars!
  loop
    Some c = it.next! else break
    | c == ',' and depth == 0 =
      out.push (piece.trim!.to_string!)
      piece = String.new!
      prev  = c
      ()
    | _                       =
      | c is '(' or '[' or '<'                           =
        depth += 1
      | c == ')' or c == ']' or c == '>' and prev != '-' =
        depth -= 1
      | _                                                = ()
      piece.push c
      prev = c
  out.push (piece.trim!.to_string!)
  out

arrow_bound : &str -> String
arrow_bound piece =
  chars : Vec char = piece.chars!.collect!
  depth : i32 = 0
  i = 0
  'done
    loop
      | not (i < chars.len!) =
        break
      c = chars[i]
      | c == '<'                                                                                             =
        depth += 1
      | c == '>' and not (i > 0 and chars[i - 1] == '-')                                                     =
        depth -= 1
      | c == ':' and depth == 0 and chars.get (i + 1) != Some (&':') and not (i > 0 and chars[i - 1] == ':') =
        head : String = chars[0..i + 1].iter!.collect!
        rest : String = chars[i + 1..chars.len!].iter!.collect!
        bound         = crate.signature.lowered_arrows $ rest.trim!
        | crate.signature.arrow_parts (&bound) is Some parts =
          break 'done ~format "{head} {(crate.signature.rust_arrow "Fn" (&parts))}"
        break 'done ~format "{head} {bound}"
      | _                                                                                                    = ()
      i += 1
    piece.to_string!

pub(crate) generalise_data : &mut DataDecl -> ()
generalise_data d =
  texts : Vec String = Vec.new!
  it = (&d.constructors).into_iter!
  loop
    Some c = it.next! else break
    | &c.fields is ConstructorFields.Unit      = ()
    | &c.fields is ConstructorFields.Tuple ts  = texts.extend (ts.iter!.map (t -> t.text.clone!))
    | &c.fields is ConstructorFields.Record fs = texts.extend (fs.iter!.map (f -> f.ty.text.clone!))
  refs : Vec (&str)  = (texts.iter!.map String.as_str).collect!
  found : Vec String = (d.params.iter!.map (v -> v.text.clone!)).collect!
  vars = (type_vars $ refs).into_iter!
  loop
    Some v = vars.next! else break
    | not found.contains (&v) = found.push v
  | found.is_empty! = ()
  | _               =
    d.generics = (found.iter!.map (v -> rust_generic v)).collect!
    cs = (&mut d.constructors).into_iter!
    loop
      Some c = cs.next! else break
      types : Vec (&mut String) =
        | &mut c.fields is ConstructorFields.Unit      = Vec.new!
        | &mut c.fields is ConstructorFields.Tuple ts  = (ts.iter_mut!.map (t -> &mut t.text)).collect!
        | &mut c.fields is ConstructorFields.Record fs = (fs.iter_mut!.map (f -> &mut f.ty.text)).collect!
      it1 = types.into_iter!
      loop
        Some text = it1.next! else break
        it2 = (&found).into_iter!
        loop
          Some v = it2.next! else break
          *text = rewritten text v (&rust_generic v)
    ()

pub(crate) newtype_shape : &DataDecl -> Result () ParseError
newtype_shape decl =
  | not decl.is_newtype = Ok ()
  | _                   =
    count = decl.constructors.len!
    | count > 1 =
      message = format "a `newtype` has exactly one constructor, and this declaration has {count} — write `data` for a choice between constructors"
      Err $ ParseError.r#with Code.NewtypeShape message decl.constructors[1].span
    | _         =
      shape : (Span, Vec Span) =
        | decl.constructors.first! is None      = (decl.name.span, Vec.new!)
        | decl.constructors.first! is Some only =
          spans =
            | &only.fields is ConstructorFields.Unit               = Vec.new!
            | &only.fields is ConstructorFields.Tuple types        = (types.iter!.map (t -> t.span)).collect!
            | &only.fields is ConstructorFields.Record field_decls = (field_decls.iter!.map (f -> f.span)).collect!
          (only.span, spans)
      blame  = shape.0
      fields = shape.1
      n      = fields.len!
      | n is 1 = Ok ()
      | n is 0 = Err $ ParseError.r#with Code.NewtypeShape "a `newtype` wraps exactly one field, and this declaration wraps none — write `data` for a type with no payload" blame
      | _      =
        message = format "a `newtype` wraps exactly one field, and this declaration wraps {n} — write `data` for a constructor with more than one field"
        Err $ ParseError.r#with Code.NewtypeShape message fields[1]
```

`retired_template` refuses the deleted `deriving template`. The rest are small readers shared with the member rewrite: visibility widths and
splitting, and whether a line is a member line or a name is capitalised.

```voltaic
pub(crate) retired_template : &mut Parser -> ParseError
retired_template p =
  at          = p.peek_span!
  depth : i32 = 0
  loop
    | p.at_eof! =
      break
    kind = p.peek!.kind.clone!
    p.advance!
    | kind is TokenKind.Indent                                                     =
      depth += 1
    | kind is TokenKind.Dedent                                                     =
      depth -= 1
      | depth <= 0 =
        break
    | kind is TokenKind.Newline and depth == 0 and not p.check (&TokenKind.Indent) =
      break
    | _                                                                            = ()
  ParseError.with_help Code.RetiredSpelling "`deriving template` was deleted by plan 98".to_string! "write the `impl` per type with receiver equations, as in `fmt (m Meters) f = Display::fmt (&m.0) f`, or name a class constraint as the receiver, `describe (s impl Display) = …`, for one impl over every type that satisfies it. Forwarding to each declaration's own fields has no replacement (docs/DECLINED.md)" at

pub(crate) vis_width : &Parser -> usize
vis_width p =
  | not p.check (&TokenKind.Kw Keyword.Pub)                         = 0
  | not (p.peek_at 1).is_some_and (t -> t.kind == TokenKind.LParen) = 1
  | _                                                               =
    i : usize = 2
    'done
      loop
        Some t = p.peek_at i else break 'done 1
        i += 1
        | t.kind == TokenKind.RParen =
          break 'done i

pub(crate) split_visibility : &mut Vec Token -> Option (Visibility, usize)
split_visibility toks =
  | not toks.first!.is_some_and (t -> t.kind == TokenKind.Kw Keyword.Pub) = None
  | _                                                                     =
    start         = toks[0].span.0
    width : usize = 1
    | (toks.get 1).is_some_and (t -> t.kind == TokenKind.LParen) =
      i : usize = 2
      loop
        Some t = toks.get i else break
        i += 1
        | t.kind == TokenKind.RParen =
          width = i
          break
    head : Vec Token = (toks.drain (0..width)).collect!
    head.push $ synthetic TokenKind.Eof (start, start) false
    sub   = Parser.new $ &head
    found = (visibility $ &mut sub).unwrap_or Visibility.Public
    Some (found, start)

pub(crate) member_line : &Parser -> bool
member_line p =
  start     = vis_width p
  i : usize = start
  'done
    loop
      Some t = p.peek_at i else break 'done false
      | t.kind == TokenKind.Newline or t.kind == TokenKind.Eof or t.kind == TokenKind.Dedent or t.kind == TokenKind.Indent =
        break 'done false

      | t.kind == TokenKind.Eq =
        break 'done ~(p.peek_at start).is_some_and (t -> lowercase_name $ &t.kind)
      i += 1

pub(crate) upper_name : &TokenKind -> bool
upper_name (TokenKind.Ident text) = text.chars!.next!.is_some_and char.is_uppercase
upper_name _ = false
```
