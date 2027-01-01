# Methods of `std` that take `&mut self`

A method whose receiver has no written mode gets its mode from what its body does to it.
Calling a method of `std` that takes `&mut self` on one of the receiver's fields mutates the
receiver, so this page raises such a method's `self` to `unique`
([doc 94 §10.12](<../../../docs/94 - 96 - Mode Inference.md#1012-a-mut-self-method-of-std-called-on-a-field-industrialvoltaic647>)).

```voltaic
import crate.declarations.Declarations
import crate.mode.Mode
import crate.ty.Ty
```

`STD_ROOTS` are the crate prefixes that mark a path as the standard library, `PRELUDED` the
std types in scope without an import, and `SEQUENCES` the types whose index reaches an
element. `STD_UNIQUE` lists, for each std collection, for `Pin` (#788) and for `Peekable`, the
methods it declares with `&mut self`; `String`'s row also holds `fmt::Write`'s and `Vec`'s
`io::Write`'s, which `write` and `writeln` call (#518).

```voltaic
pub STD_ROOTS : &[&str] = &["std::", "alloc::", "core::"]
pub PRELUDED : &[&str] = &["Vec", "String", "Option"]
pub SEQUENCES : &[&str] = &["Vec", "VecDeque"]
pub STD_UNIQUE : &[(&str, &[&str])] = &[("Vec", &["push", "pop", "clear", "insert", "remove", "swap_remove", "truncate", "retain", "retain_mut", "dedup", "dedup_by", "dedup_by_key", "append", "extend", "extend_from_slice", "extend_from_within", "drain", "splice", "split_off", "resize", "resize_with", "reserve", "reserve_exact", "shrink_to_fit", "shrink_to", "sort", "sort_by", "sort_by_key", "sort_by_cached_key", "sort_unstable", "sort_unstable_by", "sort_unstable_by_key", "reverse", "swap", "fill", "fill_with", "rotate_left", "rotate_right", "iter_mut", "first_mut", "last_mut", "get_mut", "as_mut_slice", "chunks_mut", "split_at_mut", "split_first_mut", "split_last_mut", "copy_from_slice", "clone_from_slice", "swap_with_slice", "clone_from", "write", "write_all", "write_fmt", "flush"]), ("String", &["push", "push_str", "write_str", "write_char", "write_fmt", "pop", "clear", "insert", "insert_str", "remove", "truncate", "retain", "drain", "extend", "replace_range", "split_off", "reserve", "reserve_exact", "shrink_to_fit", "shrink_to", "make_ascii_uppercase", "make_ascii_lowercase", "as_mut_str", "clone_from"]), ("VecDeque", &["push_back", "push_front", "pop_back", "pop_front", "clear", "insert", "remove", "swap_remove_back", "swap_remove_front", "truncate", "retain", "retain_mut", "drain", "extend", "append", "split_off", "resize", "resize_with", "reserve", "reserve_exact", "shrink_to_fit", "shrink_to", "swap", "rotate_left", "rotate_right", "make_contiguous", "iter_mut", "range_mut", "front_mut", "back_mut", "get_mut", "as_mut_slices", "clone_from"]), ("HashMap", &["insert", "remove", "remove_entry", "clear", "entry", "get_mut", "retain", "drain", "extend", "iter_mut", "values_mut", "reserve", "shrink_to_fit", "shrink_to", "clone_from"]), ("BTreeMap", &["insert", "remove", "remove_entry", "clear", "entry", "get_mut", "retain", "extend", "append", "split_off", "iter_mut", "values_mut", "range_mut", "pop_first", "pop_last", "first_entry", "last_entry", "clone_from"]), ("HashSet", &["insert", "remove", "take", "replace", "clear", "retain", "drain", "extend", "reserve", "shrink_to_fit", "shrink_to", "clone_from"]), ("BTreeSet", &["insert", "remove", "take", "replace", "clear", "retain", "extend", "append", "split_off", "pop_first", "pop_last", "clone_from"]), ("BinaryHeap", &["push", "pop", "clear", "peek_mut", "drain", "extend", "append", "retain", "reserve", "reserve_exact", "shrink_to_fit", "shrink_to", "clone_from"]), ("Option", &["take", "take_if", "replace", "insert", "get_or_insert", "get_or_insert_with", "get_or_insert_default", "as_mut", "as_deref_mut", "iter_mut", "clone_from"]), ("Pin", &["as_mut", "set"]), ("Peekable", &["peek", "peek_mut", "next_if", "next_if_eq"])]
```

`STD_TRAIT_UNIQUE` is the same for std's traits: each row is a trait's path and the methods it
declares with `&mut self` ([#681](https://github.com/Industrial/voltaic/issues/681) item 1). A
method a trait declares with `self`, such as `Iterator::map` or `Iterator::count`, is not in
its row, because it consumes the receiver rather than mutating it.

```voltaic
pub STD_TRAIT_UNIQUE : &[(&str, &[&str])] = &[("std::iter::Iterator", &["next", "next_chunk", "advance_by", "nth", "by_ref", "try_fold", "try_for_each", "all", "any", "find", "find_map", "try_find", "position", "rposition"]), ("std::iter::DoubleEndedIterator", &["next_back", "advance_back_by", "nth_back", "try_rfold", "rfind"]), ("std::io::Read", &["read", "read_vectored", "read_to_end", "read_to_string", "read_exact", "read_buf", "read_buf_exact", "by_ref"]), ("std::io::BufRead", &["fill_buf", "consume", "read_until", "skip_until", "read_line"]), ("std::io::Write", &["write", "write_vectored", "flush", "write_all", "write_all_vectored", "write_fmt", "by_ref"]), ("std::io::Seek", &["seek", "rewind", "stream_position", "seek_relative"]), ("std::fmt::Write", &["write_str", "write_char", "write_fmt"]), ("std::hash::Hasher", &["write", "write_u8", "write_u16", "write_u32", "write_u64", "write_u128", "write_usize", "write_i8", "write_i16", "write_i32", "write_i64", "write_i128", "write_isize", "write_length_prefix", "write_str"])]
```

`takes_unique` looks a method up in the collections' table. `takes_unique_by` also reads the
traits' rows: a type takes the method with `&mut self` when the declarations say it
implements a trait whose row holds the method. Both sides of an `implements` pair are
compared by their last segment as well as whole, so `SplitWhitespace` finds
`std::str::SplitWhitespace implements std::iter::Iterator`. The std import keeps only the
`implements` rows whose trait a program names, so an iterator is also recognised by a std
method `next` of its own (`ITERATOR_WITNESS`), which no std type has unless it iterates;
no other trait has a method that distinctive, so no other trait has a witness. A head that is
a trait's own path stands for some type implementing it, and `std::iter::Peekable` for the
adaptor that is an iterator besides its own row: both are what the driver reads a binding of
`.chars!` or `.peekable!` as when Lattice had no signature to type it with (#518).

```voltaic
pub takes_unique : &str -> &str -> bool
takes_unique head method = STD_UNIQUE.iter!.any (row -> row.0 == head and row.1.contains (&method))

pub takes_unique_by : &str -> &str -> &Declarations -> bool
takes_unique_by head method known =
  | takes_unique (last_segment head) method or STD_TRAIT_UNIQUE.iter!.any (row -> row.0 == head and row.1.contains (&method)) = true
  | head == PEEKABLE                                                                                                          = STD_TRAIT_UNIQUE.iter!.any (row -> row.0 == ITERATOR_WITNESS.0 and row.1.contains (&method))
  | known.knows head                                                                                                          = false
  | _                                                                                                                         =
    short = last_segment head
    STD_TRAIT_UNIQUE.iter!.any (row -> row.1.contains (&method) and (known.implements.iter!.any (pair -> last_segment (&pair.0) == short and pair.1 == row.0) or row.0 == ITERATOR_WITNESS.0 and known.foreign.iter!.any (m -> m.name == ITERATOR_WITNESS.1 and m.kind == crate.declarations.MemberKind.Method and last_segment (&m.owner) == short and STD_ROOTS.iter!.any (root -> m.owner.starts_with root))))

pub ITERATOR_WITNESS : (&str, &str) = ("std::iter::Iterator", "next")
pub PEEKABLE : &str = "std::iter::Peekable"

last_segment : &str -> &str
last_segment path = (path.rsplit "::").next!.unwrap_or path
```

`raise_std_receivers` walks every instance member whose receiver is inferred, and raises it
when `mutates_field` finds a call on a field that takes `&mut self`.

```voltaic
pub(crate) raise_std_receivers : &mut [Inferred] -> &Program -> &Declarations -> ()
raise_std_receivers definitions program known =
  imports = crate.infer_row.imported_leaves program
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Instance block =
      owner = block.target.head.text.clone!
      it1 = block.members.iter!
      loop
        Some member = it1.next! else break
        | member is ClassMember.Method f and inferred_receiver f and mutates_field f (&owner) program known imports.as_slice! = raise_one definitions (&f.name.text) $ &owner

inferred_receiver : &FnDecl -> bool
inferred_receiver f = f.sig.params.iter!.any (p -> p.ty.is_none! and p.name.text == "self")
```

`mutates_field` checks each call the body reaches through `self`: the path after `self` must
lead, by `reached_head`, to a std type whose method is in the table, and the method must not
be shadowed by an instance of the same name. `reached_head` follows the path one field or
index at a time through the declarations, and `std_head` says whether the type it lands on
is std's, by its path, an import, or the prelude.

```voltaic
mutates_field : &FnDecl -> &str -> &Program -> &Declarations -> &[(String, String)] -> bool
mutates_field f owner program known imports = 'done
  it = (crate.infer_mode.reached_on $ f.clauses.as_slice!).into_iter!
  loop
    Some call = it.next! else break
    | call.1.len! > 1 and call.1[0] == "self" and reached_head (&call.1[1..call.1.len!]) owner known imports is Some head and takes_unique_by (&head) (&call.0) known and not shadowed program known (&head) (&call.0) =
      break 'done true
  false

reached_head : &[String] -> &str -> &Declarations -> &[(String, String)] -> Option String
reached_head path owner known imports =
  at = Ty.named owner
  'done
    it = path.iter!
    loop
      Some step = it.next! else break
      Ty.Con {
        name,
        args,
      } = known.expand (&at) else break 'done None
      | step == crate.infer_mode.INDEXED =
        head = std_head (&name) known imports
        | not SEQUENCES.contains (&head.as_str!) or args.len! != 1 =
          break 'done None
        at = args[0].clone!
      | _                                =
        | not known.is_field (&name) step =
          break 'done None
        declared = known.member (&name) step
        at       = declared.clone!
    | known.expand (&at) is Ty.Con { name, .. } = std_head (&name) known imports
    | _                                         = None

std_head : &str -> &Declarations -> &[(String, String)] -> Option String
std_head name known imports =
  | known.knows name = None
  | _                =
    last = ((name.rsplit "::").next!.unwrap_or name).to_string!
    | name.contains "::" =
      | STD_ROOTS.iter!.any (root -> name.starts_with root) = Some last
      | _                                                   = None
    | _                  =
      | imports.iter!.find (leaf -> leaf.0 == name) is Some leaf =
        | STD_ROOTS.iter!.any (root -> leaf.1.starts_with root) = Some $ ((leaf.1.rsplit "::").next!.unwrap_or name).to_string!
        | _                                                     = None
      | _                                                        =
        | PRELUDED.contains (&name) = Some last
        | _                         = None
```

`shadowed` is true when the file or a dependency implements a class requirement of that
name for the type, which `implements_here` and `names_method` check item by item.

```voltaic
shadowed : &Program -> &Declarations -> &str -> &str -> bool
shadowed program known head method =
  local = program.items.iter!.any (item -> implements_here item head method)
  local or known.requirements.iter!.any (r -> r.name == method and known.implements.iter!.any (pair -> pair.1 == r.class_name and (pair.0.rsplit "::").next!.unwrap_or (&pair.0) == head))

implements_here : &Item -> &str -> &str -> bool
implements_here item head method =
  | item is Item.Instance block and block.target.head.text == head = block.members.iter!.any (member -> names_method member method)
  | _                                                              = false

names_method : &ClassMember -> &str -> bool
names_method (ClassMember.Method f) method = f.name.text == method
names_method _ _ = false
```

`raise_one` sets the receiver of the named method of that owner to `unique`, when the method
has no written signature and its receiver is below it.

```voltaic
raise_one : &mut [Inferred] -> &str -> &str -> ()
raise_one definitions name owner =
  it = definitions.iter_mut!
  loop
    Some definition = it.next! else break
    | definition.name == name and definition.owner.as_deref! == Some owner and definition.written.is_none! =
      it1 = definition.modes.iter_mut!
      loop
        Some pair = it1.next! else break
        | pair.0 == "self" and pair.1 < Mode.Unique =
          pair.1 = Mode.Unique

test "a method std declares with `&mut self` is in its type's row and no other"
  assert $ takes_unique "Vec" "push"
  assert $ takes_unique "HashMap" "insert"
  assert $ takes_unique "Option" "take"
  assert $ not takes_unique "Vec" "len"
  assert $ not takes_unique "Vec" "iter"
  assert $ not takes_unique "HashMap" "get"
  assert $ not takes_unique "Vec" "push_str"
  assert $ not takes_unique "Cell" "set"

test "an iterator's `next` takes `&mut self` through the trait's row, and `map` does not"
  mut known = Declarations.empty!
  known.implements.push ("std::str::SplitWhitespace".to_string!, "std::iter::Iterator".to_string!)
  assert $ takes_unique_by "SplitWhitespace" "next" (&known)
  assert $ takes_unique_by "std::str::SplitWhitespace" "any" (&known)
  assert $ not takes_unique_by "SplitWhitespace" "map" (&known)
  assert $ not takes_unique_by "SplitWhitespace" "next_back" (&known)
  assert $ not takes_unique_by "Chars" "next" (&known)
  assert $ takes_unique_by "Vec" "push" (&known)
```
