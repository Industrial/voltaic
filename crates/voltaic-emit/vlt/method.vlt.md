# Methods and members

Whether `(.f)` is a method call or a field read depends on whether `f` is a method.
`STD_METHODS` lists the standard methods Voltaic treats as known.

```voltaic
import std::cell::RefCell

import voltaic_ast::Span

rust """
  thread_local! {{
      /// The spans the solver resolved to **method** calls, empty outside a
      /// [`MethodScope`].
      static IN_SCOPE: RefCell<MethodTable> = RefCell::new(MethodTable::default());
  }}
"""

rust """
  thread_local! {{
      /// The member names the program declares, empty outside a [`MemberScope`].
      static DECLARED: RefCell<MemberTable> = RefCell::new(MemberTable::default());
  }}
"""

pub const STD_METHODS : &[&str] = &["len", "to_string", "clone", "is_empty", "iter", "trim", "to_owned", "to_vec", "to_uppercase", "to_lowercase", "is_some", "is_none", "is_ok", "is_err", "unwrap", "abs", "first", "last", "chars", "bytes", "lines", "keys", "values", "as_str", "as_ref", "into_iter", "sqrt", "trim_start", "trim_end"]
```

`MemberTable` records the member names the program declares, and `MemberScope` installs it
while a program is emitted. `MemberScope::is_known` answers for a name: a declared member or
a standard method.

```voltaic
pub data MemberScope
  previous MemberTable

pub MemberScope::enter : MemberTable -> Self
MemberScope::enter table =
  previous = DECLARED.with_borrow_mut (\slot -> std::mem::replace slot table)
  MemberScope {
    previous,
  }

pub(crate) MemberScope::is_known : &str -> bool
MemberScope::is_known name = STD_METHODS.contains (&name) || DECLARED.with_borrow (\table -> table.names.contains name)

instance Drop MemberScope
  drop : &mut Self -> ()
  drop it =
    restored = std::mem::take $ &mut it.previous
    _dropped = DECLARED.with_borrow_mut (\slot -> std::mem::replace slot restored)
    ()

@derive Debug Clone Default
pub data MemberTable
  names (BTreeSet String)

  gather : &mut Self -> &[Item] -> ()
  gather items =
    mut each = items.into_iter ()
    loop
      Some item = each.next () else break
      | item is Item::Fn decl       =
        | decl.owner.is_some () || decl.sig.params.first ().is_some_and (\p -> p.name.text == "self") =
          names.insert (decl.name.text.clone ())
          ()
      | item is Item::Instance decl = it.gather_members (&decl.members)
      | item is Item::Class decl    = it.gather_members (&decl.members)
      | item is Item::Module decl   =
        | &decl.items is Some inner = it.gather inner
      | _                           = ()
    ()

  gather_members : &mut Self -> &[ClassMember] -> ()
  gather_members members =
    mut each = members.into_iter ()
    loop
      Some member = each.next () else break
      | member is ClassMember::Method decl =
        names.insert (decl.name.text.clone ())
        ()
      | _                                  = ()
    ()

pub MemberTable::from_items : &[Item] -> Self
MemberTable::from_items items =
  mut table = MemberTable::default ()
  table.gather items
  table
```

`MethodTable` records the spans the driver resolved to method calls, and `MethodScope`
installs it, so the emitter writes those calls as methods.

```voltaic
pub data MethodScope
  previous MethodTable

pub MethodScope::enter : MethodTable -> Self
MethodScope::enter table =
  previous = IN_SCOPE.with_borrow_mut (\slot -> std::mem::replace slot table)
  MethodScope {
    previous,
  }

pub(crate) MethodScope::is_method : Span -> bool
MethodScope::is_method at = IN_SCOPE.with_borrow (\table -> table.holds at)

instance Drop MethodScope
  drop : &mut Self -> ()
  drop it =
    restored = std::mem::take $ &mut it.previous
    _dropped = IN_SCOPE.with_borrow_mut (\slot -> std::mem::replace slot restored)
    ()

@derive Debug Clone Default
pub data MethodTable
  spans (BTreeSet Span)

  pub(crate) holds : Span -> bool
  holds at = spans.contains (&at)

  pub len : usize
  len = spans.len ()

  pub is_empty : bool
  is_empty = spans.is_empty ()

pub MethodTable::from_spans : &[Span] -> Self
MethodTable::from_spans every = MethodTable {
  spans = every.iter ().copied ().collect (),
}

test "an empty table holds nothing, so a dot stays a field access"
  table = MethodTable::default ()
  assert! \-> table.is_empty ()
  assert! \-> !table.holds (4, 11)

test "a table holds exactly the spans it was given"
  table = MethodTable::from_spans $ &[(4, 11), (20, 24)]
  assert! \-> table.holds (4, 11)
  assert! \-> table.holds (20, 24)
  assert! \-> !table.holds (4, 12)
  assert_eq! \-> table.len () \-> 2

test "outside a scope nothing is a method, which is generation 1's behaviour"
  assert! \-> !MethodScope::is_method (4, 11)

test "a scope is visible while it lives and gone after it drops"
  assert! \-> !MethodScope::is_method (4, 11)
  scope = MethodScope::enter $ MethodTable::from_spans $ &[(4, 11)]
  assert! \-> MethodScope::is_method (4, 11)
  drop scope
  assert! \-> !MethodScope::is_method (4, 11)
```
