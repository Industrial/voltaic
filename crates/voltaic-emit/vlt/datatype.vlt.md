# `data`, classes and instances

`emit_class` writes a `class` as a trait, with its superclasses and members.

```voltaic
import crate::binding::member_word
import crate::expr::{emit_expr, field_value, unparen}
import crate::item::{emit_clauses, generics, signature}
import crate::sink::{RUST_INDENT, emit_trivia, pad}

pub(crate) emit_class : &mut Sink<'_> -> &ClassDecl -> usize -> ()
emit_class out c indent =
  out.unmark ()
  emit_trivia out (&c.leading) indent
  out.mark c.span
  pad out indent
  vis = c.visibility.rust_text ()
  marker =
    | c.is_unsafe = "unsafe "
    | _           = ""
  out.push_str (&format! \-> "{vis}{marker}trait {(voltaic_ast::rust_word (&c.name.text))}")
  | !c.params.is_empty () =
    params : Vec String = (c.params.iter ().map (\p -> TypeApp::rust_name $ &p.text)).collect ()
    joined = params.join ", "
    out.push_str (&format! \-> "<{joined}>")

  | !c.supers.is_empty () =
    names : Vec (&str) = (c.supers.iter ().map (\s -> s.text.as_str ())).collect ()
    joined             = names.join " + "
    out.push_str (&format! \-> ": {joined}")
  out.push_str " {{\n"
  mut it = (&c.members).into_iter ()
  loop
    Some m = it.next () else break
    emit_member out m $ indent + RUST_INDENT
  out.unmark ()
  pad out indent
  out.push_str "}}\n"
  ()
```

`ALL_DERIVES` lists the derives Voltaic computes when a declaration writes none, and
`supported` the ones a `derive` attribute may name. The derive functions below choose a
declaration's derives: the written ones, or those its field types allow, and `is_copy`
says whether a type is `Copy`.

```voltaic
pub(crate) const ALL_DERIVES : &[&str] = &["Debug", "Clone", "Copy", "PartialEq", "Eq", "PartialOrd", "Ord", "Hash"]

pub(crate) supported : &str -> Option (Vec (&'static str))
supported text =
  shown = text.trim ()
  | shown is "u8" or "u16" or "u32" or "u64" or "u128" or "usize" or "i8" or "i16" or "i32" or "i64" or "i128" or "isize" or "bool" or "char" or "()" = Some $ ALL_DERIVES.to_vec ()
  | shown is "&str" or "&'static str"                                                                                                                 = Some $ ALL_DERIVES.to_vec ()
  | shown is "f32" or "f64"                                                                                                                           = Some $ vec! \-> "Debug" \-> "Clone" \-> "Copy" \-> "PartialEq" \-> "PartialOrd"
  | shown is "String"                                                                                                                                 = Some $ vec! \-> "Debug" \-> "Clone" \-> "PartialEq" \-> "Eq" \-> "PartialOrd" \-> "Ord" \-> "Hash"
  | shown.strip_prefix "Option<" is Some rest && rest.strip_suffix ">" is Some body                                                                   = supported body
  | shown.strip_prefix "Vec<" is Some rest && rest.strip_suffix ">" is Some body                                                                      =
    inner = supported body
    inner.map (\names -> (names.into_iter ().filter (\n -> *n != "Copy")).collect ())
  | _                                                                                                                                                 = None

pub(crate) field_types : &DataDecl -> Vec String
field_types d =
  mut found = Vec::new ()
  mut it = d.constructors.iter ()
  loop
    Some c = it.next () else break
    | &c.fields is ConstructorFields::Unit          = ()
    | &c.fields is ConstructorFields::Tuple types   =
      mut it1 = types.into_iter ()
      loop
        Some t = it1.next () else break
        found.push (t.text.clone ())
      ()
    | &c.fields is ConstructorFields::Record fields =
      mut it1 = fields.into_iter ()
      loop
        Some f = it1.next () else break
        found.push (f.ty.text.clone ())
      ()
  found

pub(crate) writes_its_own_derives : &DataDecl -> bool
writes_its_own_derives d = d.leading.iter ().any (\t -> t.text.as_str ().trim ().starts_with "derive(" && (voltaic_ast::via_derive t).is_none ())

pub(crate) writes_derive : &DataDecl -> &str -> bool
writes_derive d name =
  mut found = false
  mut it = (&d.leading).into_iter ()
  loop
    Some t = it.next () else break
    | (voltaic_ast::via_derive t).is_none () && t.text.as_str ().trim ().strip_prefix "derive(" is Some list && (list.split ',').any (\n -> (n.trim_end_matches ')').trim () == name) =
      found := true
  found

pub(crate) error_derives : &DataDecl -> Vec (&str)
error_derives d =
  mut names : Vec (&str) = Vec::new ()
  | !writes_derive d "Debug" = names.push "Debug"
  mut it = (&d.derives).into_iter ()
  loop
    Some i = it.next () else break
    name = i.text.as_str ()
    | !names.contains (&name) && !writes_derive d name = names.push name
  names

pub(crate) computed_derives : &DataDecl -> Vec (&'static str)
computed_derives d =
  | d.is_union || writes_its_own_derives d =
    return Vec::new ()
  mut kept : Vec (&'static str) = ALL_DERIVES.to_vec ()
  mut it = (field_types d).into_iter ()
  loop
    Some text = it.next () else break
    Some allowed = supported $ text.as_str () else return Vec::new ()
    kept.retain (\name -> allowed.contains name)
  | d.no_copy = kept.retain (\name -> *name != "Copy")
  delegated = crate::via::delegated d
  kept.retain (\name -> !delegated.iter ().any (\c -> c == name))
  kept

pub is_copy : &DataDecl -> bool
is_copy d = d.derives.iter ().any (\i -> i.text == "Copy") || writes_derive d "Copy" || (computed_derives d).contains (&"Copy")
```

A `data` whose constructors carry messages is an error type. `payload_types`, `as_variant`
and `as_errors` turn it into an `errors` declaration so it is written the same way.

```voltaic
pub(crate) is_error_type : &DataDecl -> bool
is_error_type d = d.constructors.iter ().any (\c -> c.message.is_some ())

pub(crate) payload_types : &ConstructorFields -> Vec TypeExpr
payload_types (ConstructorFields::Tuple types) = types.as_slice ().to_vec ()
payload_types _ = Vec::new ()

pub(crate) as_variant : &Constructor -> voltaic_ast::ErrorVariant
as_variant c =
  shown = c.message.as_ref ().cloned ().unwrap_or_default ()
  voltaic_ast::ErrorVariant {
    name = c.name.clone (),
    fields = payload_types $ &c.fields,
    from = c.from,
    message = shown,
    leading = c.leading.clone (),
    span = c.span,
  }

pub(crate) as_errors : &DataDecl -> ErrorsDecl
as_errors d =
  variants : Vec voltaic_ast::ErrorVariant = (d.constructors.iter ().map as_variant).collect ()
  ErrorsDecl {
    name = d.name.clone (),
    variants,
    visibility = d.visibility.clone (),
    inferred = false,
    span = d.span,
    leading = d.leading.clone (),
  }
```

A written `@repr transparent` on a one-field `data` is the layout promise `newtype` makes:
the parser marks such a `data` a newtype, and the attribute is then written where `newtype`
writes it, on the line after the derives, rather than above them
([#522](<../../../docs/141 - Names, Records and Declarations.md#33-the-lowering>)).
`written_transparent` finds it among the attributes.

```voltaic
written_transparent : &voltaic_ast::Trivia -> bool
written_transparent t = t.kind == voltaic_ast::TriviaKind::Attribute && t.text.replace " " "" == "repr(transparent)"
```

`emit_data` writes a `data` as a `struct` when it has one constructor named after itself
and as an `enum` otherwise, with its derives and the `use` of its constructors that lets
them be named bare. A ranged integer, a state-indexed type and a `via` derive add their
expansions.

```voltaic
pub(crate) emit_data : &mut Sink<'_> -> &DataDecl -> usize -> ()
emit_data out d indent =
  | is_error_type d =
    emit_errors out (&as_errors d) ((error_derives d).as_slice ()) indent
    return ()
  | d.is_states ()  =
    crate::typestate::emit_states out d indent
    return ()
  out.mark d.span
  written : Vec voltaic_ast::Trivia = (d.leading.iter ().filter (\t -> (voltaic_ast::via_derive t).is_none () && !(d.is_newtype && written_transparent t))).cloned ().collect ()
  emit_trivia out (&written) indent
  computed = computed_derives d
  builtin : Vec (&str) =
    | d.derives.is_empty () = computed.as_slice ().to_vec ()
    | _                     = (d.derives.iter ().map (\i -> i.text.as_str ())).collect ()
  | !builtin.is_empty () =
    joined = builtin.join ", "
    pad out indent
    out.push_str (&format! \-> "\#[derive({joined})]\n")
  as_struct =
    | d.constructors.as_slice () is [only] = only.name.text == d.name.text
    | d.constructors.as_slice () is []     = true
    | _                                    = false
  params = crate::typestate::bounded_generics d
  | as_struct =
    marked = crate::typestate::with_markers d
    fields = marked.as_ref ().unwrap_or (d.constructors.first ().map_or (&ConstructorFields::Unit) (\c -> &c.fields))
    | d.is_newtype =
      | crate::int_range::checked_deserialize d is Some width =
        pad out indent
        out.push_str (&format! \-> "\#[serde(try_from = \"{width}\")]\n")
      pad out indent
      out.push_str "#[repr(transparent)]\n"
    pad out indent
    vis = d.visibility.rust_text ()
    keyword =
      | d.is_union = "union"
      | _          = "struct"
    out.push_str (&format! \-> "{vis}{keyword} {(voltaic_ast::rust_word (&d.name.text))}{params}")
    shown : &[Visibility] =
      | d.constructors.first () is Some c = c.field_visibility.as_slice ()
      | d.constructors.first () is None   = &[]
    emit_fields out fields shown indent true
    crate::via::emit_via out d indent
    crate::int_range::emit_int_range out d indent
    return ()
  pad out indent
  vis       = d.visibility.rust_text ()
  type_name = voltaic_ast::rust_word $ &d.name.text
  out.push_str (&format! \-> "{vis}enum {type_name}{params} {{\n")
  mut it = (&d.constructors).into_iter ()
  loop
    Some c = it.next () else break
    out.mark c.span
    emit_trivia out (&c.leading) (indent + RUST_INDENT)
    pad out (indent + RUST_INDENT)
    variant = voltaic_ast::rust_word $ &c.name.text
    out.push_str (&variant)
    emit_fields out (&c.fields) (c.field_visibility.as_slice ()) (indent + RUST_INDENT) false
  out.unmark ()
  pad out indent
  out.push_str "}}\n"
  pad out indent
  out.push_str "#[allow(unused_imports)]\n"
  pad out indent
  out.push_str (&format! \-> "use {type_name}::*;\n")
  ()
```

`error_message` splits an error message into a format string and the fields it names, and
`emit_errors` writes an `errors` declaration as an `enum` with `Display`, `Error` and the
`From` conversions its variants ask for.

```voltaic
pub(crate) error_message : &str -> (String, Vec String)
error_message raw =
  text             = raw.trim_matches '"'
  mut template     = String::with_capacity $ text.len ()
  mut args         = Vec::new ()
  chars : Vec char = text.chars ().collect ()
  mut i            = 0
  loop
    | !(i < chars.len ()) =
      break

    | chars[i] == '{' && chars.get (i + 1) == Some (&'{') =
      template.push_str "{{{{"
      i += 2
      continue

    | chars[i] == '}' && chars.get (i + 1) == Some (&'}') =
      template.push_str "}}}}"
      i += 2
      continue

    | chars[i] == '{' =
      mut j      = i + 1
      mut digits = String::new ()
      loop
        | !(j < chars.len () && chars[j].is_ascii_digit ()) =
          break
        digits.push chars[j]
        j += 1
      | !digits.is_empty () && chars.get j == Some (&'}') =
        template.push_str "{{}}"
        args.push (format! \-> "_{digits}")
        i := j + 1
        continue

    | chars[i] == '{' || chars[i] == '}' = template.push chars[i]
    template.push chars[i]
    i += 1
  (template, args)

pub(crate) emit_errors : &mut Sink<'_> -> &ErrorsDecl -> &[&str] -> usize -> ()
emit_errors out d derives indent =
  out.unmark ()
  emit_trivia out (&d.leading) indent
  out.mark d.span
  name = voltaic_ast::rust_word $ &d.name.text
  | !derives.is_empty () =
    joined = derives.join ", "
    pad out indent
    out.push_str (&format! \-> "\#[derive({joined})]\n")
  pad out indent
  vis = d.visibility.rust_text ()
  out.push_str (&format! \-> "{vis}enum {name} {{\n")
  mut it = (&d.variants).into_iter ()
  loop
    Some v = it.next () else break
    out.mark v.span
    emit_trivia out (&v.leading) (indent + RUST_INDENT)
    pad out (indent + RUST_INDENT)
    variant = voltaic_ast::rust_word $ &v.name.text
    out.push_str (&variant)
    | !v.fields.is_empty () =
      texts : Vec (&str) = (v.fields.iter ().map (\t -> t.text.as_str ())).collect ()
      joined             = texts.join ", "
      out.push_str (&format! \-> "({joined})")
    out.push_str ",\n"
  out.unmark ()
  pad out indent
  out.push_str "}}\n\n"
  | !d.inferred =
    pad out indent
    out.push_str "#[allow(unused_imports)]\n"
    pad out indent
    out.push_str (&format! \-> "use {name}::*;\n\n")
  pad out indent
  out.push_str (&format! \-> "impl std::fmt::Display for {name} {{\n")
  pad out (indent + RUST_INDENT)
  out.push_str "fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {{\n"
  pad out (indent + RUST_INDENT * 2)
  out.push_str "match self {{\n"
  mut it = (&d.variants).into_iter ()
  loop
    Some v = it.next () else break
    out.mark v.span
    built = error_message $ &v.message
    count = v.fields.len ()
    binders : Vec String = ((0..count).map (\i -> format! \-> "_{i}")).collect ()
    pad out (indent + RUST_INDENT * 3)
    out.push_str (&format! \-> "{name}::{(voltaic_ast::rust_word (&v.name.text))}")
    | !binders.is_empty () =
      joined = binders.join ", "
      out.push_str (&format! \-> "({joined})")
    out.push_str (&format! \-> " => write!(f, \"{built.0}\"")
    mut it1 = (&built.1).into_iter ()
    loop
      Some arg = it1.next () else break
      out.push_str (&format! \-> ", {arg}")
    out.push_str "),\n"
  out.unmark ()
  pad out (indent + RUST_INDENT * 2)
  out.push_str "}}\n"
  pad out (indent + RUST_INDENT)
  out.push_str "}}\n"
  pad out indent
  out.push_str "}}\n\n"
  pad out indent
  out.push_str (&format! \-> "impl std::error::Error for {name} {{}}\n")
  mut it = (&d.variants).into_iter ()
  loop
    Some v = it.next () else break
    | !v.from =
      continue
    ty = &v.fields[0].text
    out.mark v.span
    out.push '\n'
    pad out indent
    out.push_str (&format! \-> "impl From<{ty}> for {name} {{\n")
    pad out (indent + RUST_INDENT)
    out.push_str (&format! \-> "fn from(e: {ty}) -> Self {{\n")
    pad out (indent + RUST_INDENT * 2)
    out.push_str (&format! \-> "{name}::{(voltaic_ast::rust_word (&v.name.text))}(e)\n")
    pad out (indent + RUST_INDENT)
    out.push_str "}}\n"
    pad out indent
    out.push_str "}}\n"
  out.unmark ()
  ()
```

`emit_fields` writes a constructor's fields.

```voltaic
pub(crate) unparenthesised : &str -> &str
unparenthesised text =
  Some rest = text.strip_prefix "(" else return text
  Some inner = rest.strip_suffix ")" else return text
  | inner.trim ().is_empty () =
    return text
  mut depth : i32 = 0
  mut it = inner.chars ()
  loop
    Some ch = it.next () else break
    | ch is '(' or '<' or '['            =
      depth += 1
    | ch is ')' or '>' or ']'            =
      depth -= 1
      | depth < 0 =
        return text
    | ch is _ && ch == ',' && depth == 0 =
      return text
    | _                                  = ()
  inner

pub(crate) emit_fields : &mut Sink<'_> -> &ConstructorFields -> &[Visibility] -> usize -> bool -> ()
emit_fields out fields visibilities indent top =
  | fields is ConstructorFields::Unit         =
    closer =
      | top = ";\n"
      | _   = ",\n"
    out.push_str closer
  | fields is ConstructorFields::Tuple types  =
    texts : Vec String = (types.iter ().enumerate ().map (\pair ->
      vis = (visibilities.get pair.0).map_or (String::new ()) Visibility::rust_text
      format! \-> "{vis}{(unparenthesised (&pair.1.text))}")).collect ()
    joined = texts.join ", "
    out.push_str (&format! \-> "({joined})")
    closer =
      | top = ";\n"
      | _   = ",\n"
    out.push_str closer
  | fields is ConstructorFields::Record decls =
    texts : Vec String = (decls.iter ().map (\f ->
      vis = f.visibility.rust_text ()
      format! \-> "{vis}{(member_word (&f.name.text))}: {f.ty.text}")).collect ()
    joined     = texts.join ", "
    documented = decls.iter ().any (\f -> !f.leading.is_empty ())
    | !top && !documented && joined.len () <= STRUCT_VARIANT_WIDTH =
      out.push_str (&format! \-> " {{ {joined} }},\n")
      return ()
    out.push_str " {{\n"
    mut it = decls.into_iter ()
    loop
      Some f = it.next () else break
      out.mark f.span
      emit_trivia out (&f.leading) (indent + RUST_INDENT)
      pad out (indent + RUST_INDENT)
      vis = f.visibility.rust_text ()
      out.push_str (&format! \-> "{vis}{(member_word (&f.name.text))}: {f.ty.text},\n")
    out.unmark ()
    pad out indent
    closer =
      | top = "}}\n"
      | _   = "}},\n"
    out.push_str closer
  ()
```

`emit_instance` writes an instance as an `impl`, a trait implementation or an inherent one,
and `emit_member` one of its members.

```voltaic
pub(crate) emit_instance : &mut Sink<'_> -> &InstanceDecl -> usize -> ()
emit_instance out i indent =
  out.unmark ()
  emit_trivia out (&i.leading) indent
  out.mark i.span
  pad out indent
  | i.is_unsafe = out.push_str "unsafe "
  out.push_str "impl"
  | &i.r#given is Some text = out.push_str text
  | _                       = out.push_str (&generics (&i.target) (&i.constraints))
  out.push ' '
  | &i.r#class is Some named =
    lowered = named.rust_text ()
    out.push_str (&format! \-> "{lowered} for ")
  out.push_str (&i.target.rust_text ())
  out.push_str " {{\n"
  mut it = (&i.members).into_iter ()
  loop
    Some m = it.next () else break
    emit_member out m $ indent + RUST_INDENT
  out.unmark ()
  pad out indent
  out.push_str "}}\n"
  ()

pub(crate) emit_member : &mut Sink<'_> -> &ClassMember -> usize -> ()
emit_member out m indent =
  | m is ClassMember::AssocType { name, generics, value, leading }        =
    out.unmark ()
    emit_trivia out leading indent
    out.mark name.span
    pad out indent
    params = generics.as_ref ().map_or "" String::as_str
    out.push_str (&format! \-> "type {(voltaic_ast::rust_word (&name.text))}{params}")
    | value is Some ty = out.push_str (&format! \-> " = {ty.text}")
    out.push_str ";\n"
  | m is ClassMember::AssocConst { name, ty, value, visibility, leading } =
    out.unmark ()
    emit_trivia out leading indent
    out.mark name.span
    pad out indent
    vis = visibility.rust_text ()
    out.push_str (&format! \-> "{vis}const {(voltaic_ast::rust_word (&name.text))}: {ty.text}")
    | value is Some v = out.push_str (&format! \-> " = {emit_expr v indent}")
    out.push_str ";\n"
  | m is ClassMember::Method f                                            =
    out.unmark ()
    emit_trivia out (&f.leading) indent
    out.mark f.span
    pad out indent
    sig = signature (&f.sig) indent
    vis = f.visibility.rust_text ()
    const_marker =
      | f.sig.is_const = "const "
      | _              = ""
    async_marker =
      | f.sig.is_async = "async "
      | _              = ""
    out.push_str (&format! \-> "{vis}{const_marker}{async_marker}fn {(member_word (&f.name.text))}{sig}")
    | f.clauses.is_empty () =
      out.push_str ";\n"
      return ()

    | sig.contains '\n' =
      out.push '\n'
      pad out indent
    | _                 = out.push ' '
    out.push_str "{{\n"
    emit_clauses out f indent
    out.unmark ()
    pad out indent
    out.push_str "}}\n"
  ()
```

`emit_record` writes a record literal, on one line when it is short. Brackets around the
spread are dropped, as Rust needs none after `..`: the labelled form brackets a spread that
is not one operand, `Point x: 1 ...(base ())`, and the Rust is the braced form's.

```voltaic
pub(crate) names_a_constructor : &Expr -> bool
names_a_constructor head =
  name =
    | head is Expr::Ident i           = i.text.as_str ()
    | head is Expr::Path { text, .. } = (text.rsplit "::").next ().unwrap_or text
    | _                               =
      return false
  name.chars ().next ().is_some_and char::is_uppercase || name.starts_with "__vlt_at"

pub(crate) one_field : &FieldInit -> usize -> String
one_field f indent =
  | &f.value is Some _ = format! \-> "{(member_word (&f.name.text))}: {field_value f indent}"
  | &f.value is None   = member_word $ &f.name.text

pub(crate) emit_record : &Expr -> &[FieldInit] -> Option (&Expr) -> usize -> String
emit_record head fields rest indent =
  inner_pad = " ".repeat (indent + RUST_INDENT)
  close_pad = " ".repeat indent
  | !names_a_constructor head && rest.is_none () =
    base        = emit_expr (unparen head) (indent + RUST_INDENT)
    mut updated = format! \-> "{{\n{inner_pad}let mut __vlt_r = {base};\n"
    mut it = fields.into_iter ()
    loop
      Some f = it.next () else break
      value = field_value f (indent + RUST_INDENT)
      updated.push_str (&format! \-> "{inner_pad}__vlt_r.{(member_word (&f.name.text))} = {value};\n")
    updated.push_str (&format! \-> "{inner_pad}__vlt_r\n{close_pad}}}")
    return updated
  head_text = emit_expr (unparen head) indent
  markers : Vec String =
    | rest.is_none () = ((crate::pattern::PhantomScope::fields_of $ &head_text).iter ().map (\m -> format! \-> "{m}: std::marker::PhantomData")).collect ()
    | _               = Vec::new ()
  | fields.is_empty () && rest.is_none () && markers.is_empty () =
    return head_text
  mut texts : Vec String = (fields.iter ().map (\f -> one_field f indent)).collect ()
  texts.extend (markers.iter ().cloned ())
  | rest is Some spread = texts.push (format! \-> "..{(emit_expr (unparen spread) indent)}")
  joined = texts.join ", "
  | joined.len () <= STRUCT_LIT_WIDTH && !joined.contains '\n' =
    return format! \-> "{head_text} {{ {joined} }}"
  mut text = format! \-> "{head_text} {{\n"
  mut it = fields.into_iter ()
  loop
    Some f = it.next () else break
    one = one_field f $ indent + RUST_INDENT
    text.push_str (&format! \-> "{inner_pad}{one},\n")
  mut each = markers.iter ()
  loop
    Some m = each.next () else break
    text.push_str (&format! \-> "{inner_pad}{m},\n")
  | rest is Some spread = text.push_str (&format! \-> "{inner_pad}..{(emit_expr (unparen spread) (indent + RUST_INDENT))}\n")
  text.push_str (&format! \-> "{close_pad}}}")
  text

pub(crate) const STRUCT_LIT_WIDTH : usize = 18
pub(crate) const STRUCT_VARIANT_WIDTH : usize = 34
```
