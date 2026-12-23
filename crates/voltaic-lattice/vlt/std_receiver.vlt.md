# Methods of `std` that take `&mut self`

A method whose receiver has no written mode gets its mode from what its body does to it.
Calling a method of `std` that takes `&mut self` on one of the receiver's fields mutates the
receiver, so this page raises such a method's `self` to `unique`
([doc 94 §10.12](<../../../docs/94 - 96 - Mode Inference.md#1012-a-mut-self-method-of-std-called-on-a-field-industrialvoltaic647>)).

```voltaic
import crate::declarations::Declarations
import crate::mode::Mode
import crate::ty::Ty
```

`STD_ROOTS` are the crate prefixes that mark a path as the standard library, `PRELUDED` the
std types in scope without an import, and `SEQUENCES` the types whose index reaches an
element. `STD_UNIQUE` lists, for each std collection, the methods it declares with
`&mut self`.

```voltaic
pub const STD_ROOTS : &[&str] = &["std::", "alloc::", "core::"]
pub const PRELUDED : &[&str] = &["Vec", "String", "Option"]
pub const SEQUENCES : &[&str] = &["Vec", "VecDeque"]
pub const STD_UNIQUE : &[(&str, &[&str])] = &[("Vec", &["push", "pop", "clear", "insert", "remove", "swap_remove", "truncate", "retain", "retain_mut", "dedup", "dedup_by", "dedup_by_key", "append", "extend", "extend_from_slice", "extend_from_within", "drain", "splice", "split_off", "resize", "resize_with", "reserve", "reserve_exact", "shrink_to_fit", "shrink_to", "sort", "sort_by", "sort_by_key", "sort_by_cached_key", "sort_unstable", "sort_unstable_by", "sort_unstable_by_key", "reverse", "swap", "fill", "fill_with", "rotate_left", "rotate_right", "iter_mut", "first_mut", "last_mut", "get_mut", "as_mut_slice", "chunks_mut", "split_at_mut", "split_first_mut", "split_last_mut", "copy_from_slice", "clone_from_slice", "swap_with_slice", "clone_from"]), ("String", &["push", "push_str", "pop", "clear", "insert", "insert_str", "remove", "truncate", "retain", "drain", "extend", "replace_range", "split_off", "reserve", "reserve_exact", "shrink_to_fit", "shrink_to", "make_ascii_uppercase", "make_ascii_lowercase", "as_mut_str", "clone_from"]), ("VecDeque", &["push_back", "push_front", "pop_back", "pop_front", "clear", "insert", "remove", "swap_remove_back", "swap_remove_front", "truncate", "retain", "retain_mut", "drain", "extend", "append", "split_off", "resize", "resize_with", "reserve", "reserve_exact", "shrink_to_fit", "shrink_to", "swap", "rotate_left", "rotate_right", "make_contiguous", "iter_mut", "range_mut", "front_mut", "back_mut", "get_mut", "as_mut_slices", "clone_from"]), ("HashMap", &["insert", "remove", "remove_entry", "clear", "entry", "get_mut", "retain", "drain", "extend", "iter_mut", "values_mut", "reserve", "shrink_to_fit", "shrink_to", "clone_from"]), ("BTreeMap", &["insert", "remove", "remove_entry", "clear", "entry", "get_mut", "retain", "extend", "append", "split_off", "iter_mut", "values_mut", "range_mut", "pop_first", "pop_last", "first_entry", "last_entry", "clone_from"]), ("HashSet", &["insert", "remove", "take", "replace", "clear", "retain", "drain", "extend", "reserve", "shrink_to_fit", "shrink_to", "clone_from"]), ("BTreeSet", &["insert", "remove", "take", "replace", "clear", "retain", "extend", "append", "split_off", "pop_first", "pop_last", "clone_from"]), ("BinaryHeap", &["push", "pop", "clear", "peek_mut", "drain", "extend", "append", "retain", "reserve", "reserve_exact", "shrink_to_fit", "shrink_to", "clone_from"]), ("Option", &["take", "take_if", "replace", "insert", "get_or_insert", "get_or_insert_with", "get_or_insert_default", "as_mut", "as_deref_mut", "iter_mut", "clone_from"])]
```

`takes_unique` looks a method up in that table.

```voltaic
pub takes_unique : &str -> &str -> bool
takes_unique head method = STD_UNIQUE.iter ().any (\row -> row.0 == head && row.1.contains (&method))
```

`raise_std_receivers` walks every instance member whose receiver is inferred, and raises it
when `mutates_field` finds a call on a field that takes `&mut self`.

```voltaic
pub(crate) raise_std_receivers : &mut [Inferred] -> &Program -> &Declarations -> ()
raise_std_receivers definitions program known =
  imports = crate::infer_row::imported_leaves program
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    | item is Item::Instance block =
      owner = block.target.head.text.clone ()
      mut it1 = block.members.iter ()
      loop
        Some member = it1.next () else break
        | member is ClassMember::Method f && inferred_receiver f && mutates_field f (&owner) program known (imports.as_slice ()) = raise_one definitions (&f.name.text) $ &owner
  ()

inferred_receiver : &FnDecl -> bool
inferred_receiver f = f.sig.params.iter ().any (\p -> p.ty.is_none () && p.name.text == "self")
```

`mutates_field` checks each call the body reaches through `self`: the path after `self` must
lead, by `reached_head`, to a std type whose method is in the table, and the method must not
be shadowed by an instance of the same name. `reached_head` follows the path one field or
index at a time through the declarations, and `std_head` says whether the type it lands on
is std's, by its path, an import, or the prelude.

```voltaic
mutates_field : &FnDecl -> &str -> &Program -> &Declarations -> &[(String, String)] -> bool
mutates_field f owner program known imports =
  mut it = (crate::infer_mode::reached_on $ f.clauses.as_slice ()).into_iter ()
  loop
    Some call = it.next () else break
    | call.1.len () > 1 && call.1[0] == "self" && reached_head (&call.1[1..call.1.len ()]) owner known imports is Some head && takes_unique (&head) (&call.0) && !shadowed program known (&head) (&call.0) =
      return true
  false

reached_head : &[String] -> &str -> &Declarations -> &[(String, String)] -> Option String
reached_head path owner known imports =
  mut at = Ty::named owner
  mut it = path.iter ()
  loop
    Some step = it.next () else break
    Ty::Con {
      name,
      args,
    } = known.expand (&at) else return None
    | step == crate::infer_mode::INDEXED =
      head = (std_head (&name) known imports)?
      | !SEQUENCES.contains (&head.as_str ()) || args.len () != 1 =
        return None
      at := args[0].clone ()
    | _                                  =
      | !known.is_field (&name) step =
        return None
      declared = (known.member (&name) step)?
      at := declared.clone ()
  Ty::Con {
    name,
    ..
  } = known.expand (&at) else return None
  std_head (&name) known imports

std_head : &str -> &Declarations -> &[(String, String)] -> Option String
std_head name known imports =
  | known.knows name =
    return None
  last = ((name.rsplit "::").next ().unwrap_or name).to_string ()
  | name.contains "::" =
    | STD_ROOTS.iter ().any (\root -> name.starts_with root) =
      return Some last
    return None

  | imports.iter ().find (\leaf -> leaf.0 == name) is Some leaf =
    | STD_ROOTS.iter ().any (\root -> leaf.1.starts_with root) =
      return Some $ ((leaf.1.rsplit "::").next ().unwrap_or name).to_string ()
    return None

  | PRELUDED.contains (&name) =
    return Some last
  None
```

`shadowed` is true when the file or a dependency implements a class requirement of that
name for the type, which `implements_here` and `names_method` check item by item.

```voltaic
shadowed : &Program -> &Declarations -> &str -> &str -> bool
shadowed program known head method =
  local = program.items.iter ().any (\item -> implements_here item head method)
  local || known.requirements.iter ().any (\r -> r.name == method && known.implements.iter ().any (\pair -> pair.1 == r.class_name && (pair.0.rsplit "::").next ().unwrap_or (&pair.0) == head))

implements_here : &Item -> &str -> &str -> bool
implements_here item head method =
  | item is Item::Instance block && block.target.head.text == head =
    return block.members.iter ().any (\member -> names_method member method)
  false

names_method : &ClassMember -> &str -> bool
names_method (ClassMember::Method f) method = f.name.text == method
names_method _ _ = false
```

`raise_one` sets the receiver of the named method of that owner to `unique`, when the method
has no written signature and its receiver is below it.

```voltaic
raise_one : &mut [Inferred] -> &str -> &str -> ()
raise_one definitions name owner =
  mut it = definitions.iter_mut ()
  loop
    Some definition = it.next () else break
    | definition.name == name && definition.owner.as_deref () == Some owner && definition.written.is_none () =
      mut it1 = definition.modes.iter_mut ()
      loop
        Some pair = it1.next () else break
        | pair.0 == "self" && pair.1 < Mode::Unique =
          pair.1 := Mode::Unique
  ()

test "a method std declares with `&mut self` is in its type's row and no other"
  assert! \-> takes_unique "Vec" "push"
  assert! \-> takes_unique "HashMap" "insert"
  assert! \-> takes_unique "Option" "take"
  assert! \-> !takes_unique "Vec" "len"
  assert! \-> !takes_unique "Vec" "iter"
  assert! \-> !takes_unique "HashMap" "get"
  assert! \-> !takes_unique "Vec" "push_str"
  assert! \-> !takes_unique "Cell" "set"
```
