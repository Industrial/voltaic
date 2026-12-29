# Patterns

`pattern_text` writes a pattern after expanding its synonyms. A binary pattern is written as
a slice pattern over bytes followed by `let`s computing its fields, which `binary_of` and
`field_lets` produce. `arm_pattern_text` writes an arm's pattern, breaking a wide one.

```voltaic
import std.cell.RefCell

import voltaic_ast.binary_lowering

import crate.sink.RUST_INDENT

pub(crate) pattern_text : &Pattern -> String
pattern_text pattern = (expanded pattern 0).rust_text!

pub(crate) binary_of : &Pattern -> Option BinaryLowering
binary_of pattern =
  | expanded pattern 0 is Pattern.Binary { fields, tail, .. } = (binary_lowering (&fields) tail.as_deref!).ok!
  | _                                                         = None

pub(crate) field_lets : &Pattern -> Vec String
field_lets pattern =
  | binary_of pattern is Some lowered = (lowered.fields.iter!.map (f -> format "let {f.0} = {f.1};")).collect!
  | _                                 = Vec.new!

pub(crate) arm_pattern_text : &Pattern -> usize -> usize -> String
arm_pattern_text pattern indent after =
  flat = pattern_text pattern
  | binary_of pattern is Some lowered =
    | indent + flat.len! + after <= RUST_MAX_WIDTH and flat.len! <= RUST_ARRAY_WIDTH + 2 = flat
    | _                                                                                  =
      inner = " ".repeat (indent + RUST_INDENT)
      out   = String.from "[\n"
      it = lowered.items.iter!
      loop
        Some item = it.next! else break
        out.push_str (&inner)
        out.push_str item
        out.push_str ",\n"
      out.push_str (&" ".repeat indent)
      out.push ']'
      out
  | _                                 = flat

pub(crate) const RUST_MAX_WIDTH : usize = 100
pub(crate) const RUST_ARRAY_WIDTH : usize = 60
```

`expanded` replaces a named pattern by its body with the arguments substituted, to a depth
of sixteen, and `rebuilt` expands inside the parts of a pattern. `substituted` puts an
argument in place of a synonym's parameter.

```voltaic
pub(crate) expanded : &Pattern -> usize -> Pattern
expanded pattern depth =
  | depth >= 16 = pattern.clone!
  | _           =
    | pattern is Pattern.Binding name             =
      | (SynonymScope.lookup $ &name.text) is Some decl =
        | not decl.params.is_empty! = pattern.clone!
        | _                         = expanded (&decl.body) $ depth + 1
      | _                                               = pattern.clone!
    | pattern is Pattern.Apply { path, args, .. } =
      | SynonymScope.lookup path is Some decl =
        | decl.params.len! != args.len! = rebuilt pattern depth
        | _                             =
          body = decl.body.clone!
          it = decl.params.iter!.enumerate!
          loop
            Some pair = it.next! else break
            body = substituted (&body) (&pair.1.text) $ &args[pair.0]
          expanded (&body) $ depth + 1
      | _                                     = rebuilt pattern depth
    | _                                           = rebuilt pattern depth

pub(crate) rebuilt : &Pattern -> usize -> Pattern
rebuilt pattern depth =
  | pattern is Pattern.Apply { path, args, span }          =
    grown : Vec Pattern = (args.iter!.map (a -> expanded a $ depth + 1)).collect!
    Pattern.Apply {
      path = path.clone!,
      args = grown,
      span = *span,
    }
  | pattern is Pattern.Tuple { items, span }               =
    grown : Vec Pattern = (items.iter!.map (i -> expanded i $ depth + 1)).collect!
    Pattern.Tuple {
      items = grown,
      span = *span,
    }
  | pattern is Pattern.Slice { items, span }               =
    grown : Vec Pattern = (items.iter!.map (i -> expanded i $ depth + 1)).collect!
    Pattern.Slice {
      items = grown,
      span = *span,
    }
  | pattern is Pattern.Or alts                             =
    grown : Vec Pattern = (alts.iter!.map (a -> expanded a $ depth + 1)).collect!
    Pattern.Or grown
  | pattern is Pattern.As { name, inner, span }            = Pattern.As {
    name = name.clone!,
    inner = Box.new $ expanded inner $ depth + 1,
    span = *span,
  }
  | pattern is Pattern.Record { path, fields, rest, span } = Pattern.Record {
    path = path.clone!,
    fields = fields.clone!,
    rest = *rest or not (PhantomScope.fields_of path).is_empty!,
    span = *span,
  }
  | _                                                      = pattern.clone!

substituted_field : &BitField -> &str -> &Pattern -> BitField
substituted_field field param actual = BitField {
  value = substituted (&field.value) param actual,
  width = field.width,
  order = field.order,
  span = field.span,
}

substituted_tail : &Pattern -> &str -> &Pattern -> Pattern
substituted_tail tail param actual =
  | tail is Pattern.NamedRest { name, span } and name.text == param and actual is Pattern.Binding renamed = Pattern.NamedRest {
    name = renamed.clone!,
    span = *span,
  }
  | tail is Pattern.NamedRest { name, span } and name.text == param and actual is Pattern.Wildcard _      = Pattern.Rest $ *span
  | _                                                                                                     = tail.clone!

pub(crate) substituted : &Pattern -> &str -> &Pattern -> Pattern
substituted body param actual =
  | body is Pattern.Binding name                  =
    | name.text == param = actual.clone!
    | _                  = body.clone!
  | body is Pattern.Apply { path, args, span }    =
    grown : Vec Pattern = (args.iter!.map (a -> substituted a param actual)).collect!
    Pattern.Apply {
      path = path.clone!,
      args = grown,
      span = *span,
    }
  | body is Pattern.Tuple { items, span }         =
    grown : Vec Pattern = (items.iter!.map (i -> substituted i param actual)).collect!
    Pattern.Tuple {
      items = grown,
      span = *span,
    }
  | body is Pattern.Slice { items, span }         =
    grown : Vec Pattern = (items.iter!.map (i -> substituted i param actual)).collect!
    Pattern.Slice {
      items = grown,
      span = *span,
    }
  | body is Pattern.Or alts                       =
    grown : Vec Pattern = (alts.iter!.map (a -> substituted a param actual)).collect!
    Pattern.Or grown
  | body is Pattern.As { name, inner, span }      = Pattern.As {
    name = name.clone!,
    inner = Box.new $ substituted inner param actual,
    span = *span,
  }
  | body is Pattern.Binary { fields, tail, span } = Pattern.Binary {
    fields = (fields.iter!.map (f -> substituted_field f param actual)).collect!,
    tail = tail.as_ref!.map (t -> Box.new $ substituted_tail t param actual),
    span = *span,
  }
  | _                                             = body.clone!

rust """
  thread_local! {{
    /// The synonym table in scope, empty outside a [`SynonymScope`].
    ///
    /// Empty is the safe default: a name no table knows is left exactly as the
    /// author wrote it, which for a pattern means rustc sees an unresolved
    /// constructor and says so. Silence would be the unsafe default here.
    static IN_SCOPE: RefCell<SynonymTable> = RefCell::new(SynonymTable::default());
  }}
"""
```

The pattern synonyms of the file live in a thread-local `SynonymTable` while a program is
emitted, installed by `SynonymScope::enter`.

```voltaic
pub(crate) data SynonymScope
  previous SynonymTable

pub(crate) SynonymScope.enter : SynonymTable -> Self
SynonymScope.enter table =
  previous = IN_SCOPE.with_borrow_mut (slot -> std.mem.replace slot table)
  SynonymScope {
    previous,
  }

pub(crate) SynonymScope.lookup : &str -> Option voltaic_ast.PatternSynonym
SynonymScope.lookup name = IN_SCOPE.with_borrow (table -> table.get name)

instance Drop SynonymScope
  drop : &mut Self -> ()
  drop it =
    restored = std.mem.take $ &mut it.previous
    _dropped = IN_SCOPE.with_borrow_mut (slot -> std.mem.replace slot restored)

@derive Debug Clone Default
pub(crate) data SynonymTable
  by_name (std.collections.BTreeMap String PatternSynonym)

  pub(crate) get : &str -> Option PatternSynonym
  get name = (by_name.get name).cloned!

pub(crate) SynonymTable.from_items : &[Item] -> Self
SynonymTable.from_items items =
  by_name = std.collections.BTreeMap.new!
  it = items.into_iter!
  loop
    Some item = it.next! else break
    | item is Item.PatternSynonym decl = by_name.insert decl.name.text.clone! decl.clone!
  SynonymTable {
    by_name,
  }

rust """
  thread_local! {{
    /// The state markers of every state-indexed type in scope, empty outside a
    /// [`PhantomScope`].
    static MARKERS: RefCell<PhantomTable> = RefCell::new(PhantomTable::default());
  }}
"""
```

A state-indexed record carries a marker field for each phantom parameter. `PhantomTable`
records those fields by type, so a record literal or pattern can fill them in, and
`PhantomScope` installs it. A type imported from another file or crate has its fields in a
`voltaic::markers Door __vlt_s` attribute the driver put on the import, read from the
sidecar of the file that declares it (#530).

```voltaic
pub(crate) data PhantomScope
  previous PhantomTable

pub(crate) PhantomScope.enter : PhantomTable -> Self
PhantomScope.enter table =
  previous = MARKERS.with_borrow_mut (slot -> std.mem.replace slot table)
  PhantomScope {
    previous,
  }

pub(crate) PhantomScope.fields_of : &str -> Vec String
PhantomScope.fields_of path =
  named = (path.rsplit "::").next!.unwrap_or path
  MARKERS.with_borrow (table -> table.markers_of named)

instance Drop PhantomScope
  drop : &mut Self -> ()
  drop it =
    restored = std.mem.take $ &mut it.previous
    _dropped = MARKERS.with_borrow_mut (slot -> std.mem.replace slot restored)

@derive Debug Clone Default
pub(crate) data PhantomTable
  by_name (std.collections.BTreeMap String (Vec String))

  pub(crate) markers_of : &str -> Vec String
  markers_of name = (by_name.get name).cloned!.unwrap_or_default!

  gather : &mut Self -> &[Item] -> ()
  gather items =
    each = items.iter!
    loop
      Some item = each.next! else break
      | item is Item.Data decl and not decl.phantoms!.is_empty! =
        by_name.insert decl.name.text.clone! (phantom_fields decl)
        ()
      | item is Item.Module decl                                =
        | &decl.items is Some inner = it.gather inner
      | item is Item.Import decl                                =
        marks = decl.leading.iter!
        loop
          Some t = marks.next! else break
          | t.kind == voltaic_ast.TriviaKind.Attribute and t.text.trim!.strip_prefix "voltaic::markers " is Some rest =
            words : Vec String = (rest.split_whitespace!.map (w -> w.to_string!)).collect!
            | words.split_first! is Some (named, fields) =
              by_name.insert named.clone! fields.to_vec!
              ()
      | _                                                       = ()

pub(crate) PhantomTable.from_items : &[Item] -> Self
PhantomTable.from_items items =
  table = PhantomTable.default!
  table.gather items
  table

pub(crate) phantom_fields : &DataDecl -> Vec String
phantom_fields decl = (decl.phantoms!.iter!.map (p -> format "__vlt_{(.to_lowercase p)}")).collect!
```
