# Patterns

`Pattern` is every pattern form: a binding, a literal, `_`, a range, a constructor applied
to patterns, a tuple, a slice, a record, `name @ pattern`, the rests `..` and `name @ ..`,
a `ref` binding, alternatives, a typed receiver, and a binary pattern `<<a:4, b:4>>`.
`span` covers the whole pattern, `is_irrefutable` is true for a plain binding and `_`,
`rust_text` writes it in Rust, and `binders` lists the names it binds.

```voltaic
import crate::Ident
import crate::rust_word::rust_word

@derive Debug Clone PartialEq Eq
pub data Pattern
  = Binding crate::Ident
  | Literal
    text String
    span Span
  | Wildcard Span
  | Range
    lo        String
    hi        String
    inclusive bool
    span      Span
  | Apply
    path String
    args (Vec Pattern)
    span Span
  | Tuple
    items (Vec Pattern)
    span  Span
  | Slice
    items (Vec Pattern)
    span  Span
  | Record
    path   String
    fields (Vec crate::RecordPatternField)
    rest   bool
    span   Span
  | As
    name  crate::Ident
    inner (Box Pattern)
    span  Span
  | Rest Span
  | NamedRest
    name crate::Ident
    span Span
  | RefBinding
    name    crate::Ident
    mutable bool
    span    Span
  | Or (Vec Pattern)
  | Receiver
    binder crate::Ident
    ty     crate::TypeExpr
    span   Span
  | Binary
    fields (Vec crate::BitField)
    tail   (Option (Box Pattern))
    span   Span

  pub span : Span
  span =
    | it is Binding ident                                                                                                                                                                                                                                                                             = ident.span
    | it is Literal { span, .. } or Wildcard span or Range { span, .. } or Apply { span, .. } or Tuple { span, .. } or Slice { span, .. } or Record { span, .. } or As { span, .. } or Rest span or NamedRest { span, .. } or RefBinding { span, .. } or Receiver { span, .. } or Binary { span, .. } = *span
    | it is Or alts                                                                                                                                                                                                                                                                                   =
      lo = alts.first ().map_or 0 (\a -> a.span ().0)
      hi = alts.last ().map_or 0 (\a -> a.span ().1)
      (lo, hi)

  pub is_irrefutable : bool
  is_irrefutable =
    | it is Binding _ or Wildcard _ = true
    | _                               = false

  pub rust_text : String
  rust_text =
    | it is Binding ident                     = rust_word $ &ident.text
    | it is Literal { text, .. }              = text.clone ()
    | it is Wildcard _                        = "_".to_string ()
    | it is Range { lo, hi, inclusive, .. }   =
      marker =
        | *inclusive = "..="
        | _          = ".."
      format! \-> "{lo}{marker}{hi}"
    | it is Tuple { items, .. }               =
      inner = (((items.iter ().map (\p -> p.rust_text ())).collect () : Vec String)).join ", "
      | items.len () == 1 = format! \-> "({inner},)"
      | _                 = format! \-> "({inner})"
    | it is Slice { items, .. }               =
      inner = (((items.iter ().map (\p -> p.rust_text ())).collect () : Vec String)).join ", "
      format! \-> "[{inner}]"
    | it is Record { path, fields, rest, .. } =
      mut parts : Vec String = (fields.iter ().map (\p -> p.rust_text ())).collect ()
      | *rest = parts.push ("..".to_string ())
      format! \-> "{path} {{ {(.join ", " parts)} }}"
    | it is As { name, inner, .. }            = format! \-> "{(rust_word (&name.text))} @ {(.rust_text inner)}"
    | it is Rest _                            = "..".to_string ()
    | it is NamedRest { name, .. }            = format! \-> "{(rust_word (&name.text))} @ .."
    | it is RefBinding { name, mutable, .. }  =
      | *mutable = format! \-> "ref mut {(rust_word (&name.text))}"
      | _        = format! \-> "ref {(rust_word (&name.text))}"
    | it is Apply { path, args, .. }          =
      inner = (((args.iter ().map (\p -> p.rust_text ())).collect () : Vec String)).join ", "
      format! \-> "{path}({inner})"
    | it is Or alts                           = (((alts.iter ().map (\p -> p.rust_text ())).collect () : Vec String)).join " | "
    | it is Receiver { .. }                   = "self".to_string ()
    | it is Binary { fields, tail, .. }       =
      | binary_lowering fields (tail.as_deref ()) is Ok lowered  = lowered.slice
      | binary_lowering fields (tail.as_deref ()) is Err refused = format! \-> "compile_error!({refused.0 | ?})"

  pub binders : Vec String
  binders =
    mut names = Vec::new ()
    it.collect_binders (&mut names)
    names

  collect_binders : &Self -> &mut Vec String -> ()
  collect_binders into =
    | it is Binding name or NamedRest { name, .. } or RefBinding { name, .. } or Receiver { binder = name, .. } = into.push (name.text.clone ())
    | it is As { name, inner, .. }                                                                              =
      into.push (name.text.clone ())
      inner.collect_binders into
    | it is Apply { args, .. }                                                                                  =
      mut each = args.into_iter ()
      loop
        Some arg = each.next () else break
        arg.collect_binders into
    | it is Tuple { items, .. } or Slice { items, .. }                                                          =
      mut each = items.into_iter ()
      loop
        Some item = each.next () else break
        item.collect_binders into
    | it is Or items                                                                                            =
      mut each = items.into_iter ()
      loop
        Some item = each.next () else break
        item.collect_binders into
    | it is Record { fields, .. }                                                                               =
      mut each = fields.into_iter ()
      loop
        Some field = each.next () else break
        | &field.pattern is Some pattern = pattern.collect_binders into
        | &field.pattern is None         = into.push (field.name.text.clone ())
    | it is Binary { fields, tail, .. }                                                                         =
      mut each = fields.into_iter ()
      loop
        Some field = each.next () else break
        field.value.collect_binders into
      | tail is Some rest = rest.collect_binders into
    | it is Literal { .. } or Wildcard _ or Range { .. } or Rest _                                              = ()
    ()
```

`RecordPatternField` is one `field = pattern` in a record pattern.

```voltaic
@derive Debug Clone PartialEq Eq
pub data RecordPatternField
  pub name    Ident
  pub pattern (Option Pattern)

  pub rust_text : String
  rust_text =
    | &pattern is Some pattern_local = format! \-> "{name.text}: {(.rust_text pattern_local)}"
    | &pattern is None               = name.text.clone ()
```

The rest of the file serves binary patterns. A `BitField` is one field with its width and
`ByteOrder`; a little-endian field must be whole bytes on a byte boundary, which
`little_refusal` checks ([doc 130](<../../../docs/130 - 132 - Little-Endian Binary Fields.md>)).

```voltaic
@derive Debug Clone PartialEq Eq
pub data BitField
  pub value Pattern
  pub width usize
  pub order ByteOrder
  pub span  Span

@derive Debug Clone Copy PartialEq Eq
pub data ByteOrder
  = Unwritten
  | Big
  | Little

  pub suffix : &'static str
  suffix =
    | it is ByteOrder::Unwritten = ""
    | it is ByteOrder::Big       = "/be"
    | it is ByteOrder::Little    = "/le"

pub little_refusal : ByteOrder -> usize -> usize -> Option String
little_refusal order at width =
  | order != ByteOrder::Little || at.is_multiple_of 8 && width.is_multiple_of 8 =
    return None
  Some $ format! \-> "a little-endian field is whole bytes on a byte boundary, and this one is {width} bits starting {(at % 8)} bits into a byte"
```

`BinaryLowering` is what a binary pattern lowers to: a Rust slice pattern, the names its
bytes bind to, and a `let` per field computing the field from those bytes.
`binary_lowering` builds it, and refuses with a message and span what cannot be read.

```voltaic
@derive Debug Clone PartialEq Eq
pub data BinaryLowering
  pub slice  String
  pub items  (Vec String)
  pub fields (Vec (String, String))

pub binary_lowering : &[BitField] -> Option (&Pattern) -> Result BinaryLowering (String, Span)
binary_lowering fields tail =
  widths : Vec (usize, Span) = (fields.iter ().map (\f -> (f.width, f.span))).collect ()
  runs = (bit_runs $ &widths)?
  total = runs.last ().map_or 0 (\r -> r.1)
  bytes = total / 8
  mut needed : Vec bool = (std::iter::repeat_n false bytes).collect ()
  mut exact : Vec (Option String) = (std::iter::repeat_n None bytes).collect ()
  mut ranged : Vec (Option String) = (std::iter::repeat_n None bytes).collect ()
  mut names : Vec String = Vec::new ()
  mut lets : Vec (String, String) = Vec::new ()
  mut at : usize = 0
  mut it = fields.iter ()
  loop
    Some field = it.next () else break
    run = runs[run_index (&runs) at]
    | little_refusal field.order at field.width is Some refused =
      return Err (refused, field.span)
    little = field.order == ByteOrder::Little
    | &field.value is Pattern::Literal { text, span } =
      Some value = literal_value text else return Err (format! \-> "`{text}` is not an integer literal a bit field can match", *span)
      | value >> field.width != 0 =
        return Err (format! \-> "`{text}` does not fit in {field.width} bits", *span)
      first = at / 8
      | at.is_multiple_of 8 && field.width.is_multiple_of 8 =
        n     = field.width / 8
        mut k = 0
        loop
          | k == n =
            break
          shift =
            | little = 8 * k
            | _      = 8 * (n - 1 - k)
          shifted = value >> shift
          byte    = shifted & 0xFF
          | n == 1 =
            exact[first] := Some $ text.clone ()
          | _      =
            exact[first + k] := Some $ format! \-> "0x{byte | 02X}"
          k += 1
      | at.is_multiple_of 8 && field.width < 8              =
        spare = 8 - field.width
        lo    = value << spare
        fill  = (1 << spare) - 1
        hi    = lo | fill
        ranged[first] := Some $ format! \-> "0x{lo | 02X}..=0x{hi | 02X}"
      | _                                                   =
        return Err (format! \-> "the literal `{text}` would need a guard: a literal field must be whole bytes, or the high bits of one byte", *span)
    | &field.value is Pattern::Binding name           =
      | names.contains (&name.text) =
        return Err (format! \-> "`{name.text}` is bound twice in this binary pattern", name.span)
      names.push (name.text.clone ())
      mut b = run.0 / 8
      loop
        | b == run.1 / 8 =
          break
        needed[b] := true
        b += 1
      lets.push (rust_word $ &name.text, field_expr run at field.width little)
    | &field.value is Pattern::Wildcard _             = ()
    | _                                               =
      return Err ("a bit field is a name, `_` or an integer literal".to_string (), field.span)
    at += field.width
  mut items : Vec String = Vec::new ()
  mut b = 0
  loop
    | b == bytes =
      break
    binder = format! \-> "__vlt_b{b}"
    item =
      | &exact[b] is Some text            = text.clone ()
      | needed[b] && ranged[b].is_some () = format! \-> "{binder} @ {(ranged[b].clone ().unwrap_or_default ())}"
      | &ranged[b] is Some range          = range.clone ()
      | needed[b]                         = binder
      | _                                 = "_".to_string ()
    items.push item
    b += 1
  | tail is Some (Pattern::NamedRest { name, .. }) =
    | names.contains (&name.text) =
      return Err (format! \-> "`{name.text}` is bound twice in this binary pattern", name.span)
    items.push (format! \-> "{(rust_word (&name.text))} @ ..")
  | tail.is_some ()                                = items.push ("..".to_string ())
  Ok (BinaryLowering {
    slice = format! \-> "[{(.join ", " items)}]",
    items,
    fields = lets,
  })
```

`bit_runs` groups field widths into runs that add up to whole bytes, each read into one
integer of at most 128 bits. The construction side shares it, so a pattern and a
construction agree on the layout. `run_index` finds the run holding a bit, `unsigned_type`
and `unsigned_bytes` the smallest integer holding a run, and `field_expr` the shift and
mask that extract one field.

```voltaic
pub bit_runs : &[(usize, Span)] -> Result (Vec (usize, usize)) (String, Span)
bit_runs fields =
  mut runs : Vec (usize, usize) = Vec::new ()
  mut start : usize = 0
  mut at : usize = 0
  mut it = fields.iter ()
  loop
    Some field = it.next () else break
    | field.0 == 0 || field.0 > 64 =
      return Err (format! \-> "a bit field is 1 to 64 bits wide, and this one is {field.0}", field.1)
    at += field.0
    | at.is_multiple_of 8 && at - start > 128 =
      return Err (format! \-> "this run of fields is {(at - start)} bits, and a run is read into one integer of at most 128", field.1)
    | at.is_multiple_of 8                     =
      runs.push (start, at)
      start := at
  | at != start =
    last = fields.last ().map_or (0, 0) (\f -> f.1)
    return Err (format! \-> "these fields end {(at % 8)} bits into a byte: a run of fields must add up to whole bytes", last)
  Ok runs

run_index : &[(usize, usize)] -> usize -> usize
run_index runs at = (runs.iter ().position (\r -> r.0 <= at && at < r.1)).unwrap_or 0

pub unsigned_type : usize -> &'static str
unsigned_type bits =
  | bits <= 8  = "u8"
  | bits <= 16 = "u16"
  | bits <= 32 = "u32"
  | bits <= 64 = "u64"
  | _          = "u128"

pub unsigned_bytes : usize -> usize
unsigned_bytes bits =
  | bits <= 8  = 1
  | bits <= 16 = 2
  | bits <= 32 = 4
  | bits <= 64 = 8
  | _          = 16

field_expr : (usize, usize) -> usize -> usize -> bool -> String
field_expr run at width little =
  run_bits = run.1 - run.0
  run_type = unsigned_type run_bits
  read =
    | run_bits == 8 = format! \-> "*__vlt_b{(run.0 / 8)}"
    | little        =
      padding = unsigned_bytes run_bits - run_bits / 8
      mut parts : Vec String = ((run.0 / 8..run.1 / 8).map (\b -> format! \-> "*__vlt_b{b}")).collect ()
      parts.extend (std::iter::repeat_n (String::from "0") padding)
      format! \-> "{run_type}::from_le_bytes([{(.join ", " parts)}])"
    | _             =
      padding = unsigned_bytes run_bits - run_bits / 8
      mut parts : Vec String = (std::iter::repeat_n (String::from "0") padding).collect ()
      parts.extend ((run.0 / 8..run.1 / 8).map (\b -> format! \-> "*__vlt_b{b}"))
      format! \-> "{run_type}::from_be_bytes([{(.join ", " parts)}])"
  | width == run_bits =
    return read
  shift = run.1 - at - width
  mask  = (1u128 << width) - 1
  shaped =
    | at == run.0 = format! \-> "{read} >> {shift}"
    | shift == 0  = format! \-> "{read} & 0x{mask | X}"
    | _           = format! \-> "({read} >> {shift}) & 0x{mask | X}"
  field_type = unsigned_type width
  | field_type == run_type = shaped
  | _                      = format! \-> "({shaped}) as {field_type}"
```

`literal_value` reads an integer literal in any base.

```voltaic
pub literal_value : &str -> Option u128
literal_value text =
  digits : String = (text.chars ().filter (\c -> *c != '_')).collect ()
  | digits.strip_prefix "0x" is Some hex =
    return (u128::from_str_radix hex 16).ok ()
  | digits.strip_prefix "0o" is Some oct =
    return (u128::from_str_radix oct 8).ok ()
  | digits.strip_prefix "0b" is Some bin =
    return (u128::from_str_radix bin 2).ok ()
  digits.parse ().ok ()
```
