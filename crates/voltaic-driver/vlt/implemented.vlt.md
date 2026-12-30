# Instances reached through an implemented trait

A specialised call site names the type constructor it was instantiated at. An instance
may be declared for that constructor, or for a trait the constructor implements, which
the dependency sidecars record. This module resolves the second case, so
[`specialise`](specialise.vlt.md) finds the instance. [doc 112, Dependency Signatures](<../../../docs/112 - 114 - Dependency Signatures.md>) describes where the
`implements` rows come from.

`through` maps every slot of every site through `behind`.

```voltaic
import voltaic_ast.Span

pub STANDARD : &[&str] = &["std", "core", "alloc"]

pub through : Vec (Span, Vec (Option String)) -> &Program -> &[(String, String)] -> &[(String, String)] -> Vec (Span, Vec (Option String))
through sites program implements declared =
  | implements.is_empty! or declared.is_empty! = sites
  | _                                          =
    imports = crate.dependency.imported_paths program
    found   = Vec.new!
    it = sites.into_iter!
    loop
      Some site = it.next! else break
      mut slots : Vec (Option String) = Vec.new!
      it1 = site.1.into_iter!
      loop
        Some slot = it1.next! else break
        | slot is Some constructor = slots.push (Some $ behind (&constructor) program implements declared $ imports.as_slice!)
        | _                        = slots.push None
      found.push (site.0, slots)
    found
```

`behind` returns the constructor unchanged when an instance is declared for it.
Otherwise it looks for the declared instance targets that the constructor is recorded
as implementing, and returns the target when there is exactly one.

```voltaic
pub behind : &str -> &Program -> &[(String, String)] -> &[(String, String)] -> &[(String, String)] -> String
behind constructor program implements declared imports =
  | declared.iter!.any (d -> d.1 == constructor) = constructor.to_string!
  | _                                            =
    found : Vec (&str) = Vec.new!
    it = declared.iter!
    loop
      Some d = it.next! else break
      | not found.contains (&d.1.as_str!) and implements.iter!.any (row -> row.0 == constructor and names (&row.1) (&d.1) program imports) = found.push d.1.as_str!
    | found.len! == 1 = found[0].to_string!
    | _               = constructor.to_string!
```

`names` decides whether a recorded trait path and a declared target are the same,
through the program's imports. `same` compares two paths by family, treating `std`,
`core` and `alloc` as one, and by last segment.

```voltaic
names : &str -> &str -> &Program -> &[(String, String)] -> bool
names path name program imports =
  | imports.iter!.find (pair -> pair.1 == name) is Some pair = same (&pair.0) path
  | _                                                        = STANDARD.contains (&head_of path) and last_of path == name and not declares program name

pub same : &str -> &str -> bool
same left right = family_of left == family_of right and last_of left == last_of right

family_of : &str -> &str
family_of path =
  | STANDARD.contains (&head_of path) = "std"
  | _                                 = head_of path

head_of : &str -> &str
head_of path = (path.split "::").next!.unwrap_or path

pub last_of : &str -> &str
last_of path = (path.rsplit "::").next!.unwrap_or path

declares : &Program -> &str -> bool
declares program name = program.items.iter!.any (item -> declared_name item == Some name)

declared_name : &Item -> Option (&str)
declared_name (Item.Data d) = Some $ d.name.text.as_str!
declared_name (Item.Errors e) = Some $ e.name.text.as_str!
declared_name (Item.Type t) = Some $ t.name.text.as_str!
declared_name (Item.Class c) = Some $ c.name.text.as_str!
declared_name _ = None

test "a trait is the same under its defining path and its public one"
  assert $ same "core::future::future::Future" "std::future::Future"
  assert $ same "probe::shapes::Area" "probe::Area"
  assert $ not same "probe::Area" "other::Area"
  assert $ not same "std::future::Future" "std::future::IntoFuture"
```
