# Derives through a wrapper

A `derive` attribute that names traits, then `via` and one type, derives those traits for a
newtype by delegating to its field.
`COMPARISONS` are the traits a delegation compares through, `delegations` reads the
derives written with `via`, and `delegated` names the traits handled this way.

```voltaic
import voltaic_ast::{ConstructorFields, DataDecl}

import crate::binding::member_word
import crate::sink::{RUST_INDENT, pad}

pub(crate) const COMPARISONS : &[&str] = &["PartialEq", "Eq", "PartialOrd", "Ord", "Hash"]

pub(crate) delegations : &DataDecl -> Vec (String, String)
delegations d =
  mut found : Vec (String, String) = Vec::new ()
  mut it = d.leading.iter ()
  loop
    Some t = it.next () else break
    | voltaic_ast::via_derive t is Some parts && parts.1.len () == 1 =
      wrapper = &parts.1[0]
      mut each = parts.0.iter ()
      loop
        Some named = each.next () else break
        found.push (named.clone (), wrapper.clone ())
  found

pub(crate) delegated : &DataDecl -> Vec String
delegated d =
  mut out : Vec String = Vec::new ()
  mut it = (delegations d).into_iter ()
  loop
    Some pair = it.next () else break
    | COMPARISONS.contains (&pair.0.as_str ()) = out.extend (COMPARISONS.iter ().map (\c -> c.to_string ()))
    | _                                        = out.push pair.0
  out
```

`field_of` names the newtype's field, `method_of` the method a trait delegates, and
`emit_via` writes each delegating `impl`.

```voltaic
field_of : &DataDecl -> Option String
field_of d =
  only = d.constructors.first ()?
  | d.constructors.len () != 1                                             = None
  | &only.fields is ConstructorFields::Tuple types && types.len () == 1    = Some $ "0".to_string ()
  | &only.fields is ConstructorFields::Record fields && fields.len () == 1 = Some $ member_word $ &fields[0].name.text
  | _                                                                      = None

method_of : &str -> &str -> &str -> bool -> Option (String, String)
method_of named mine theirs canonical =
  | named is "PartialEq"               = Some ("fn eq(&self, other: &Self) -> bool".to_string (), format! \-> "{mine}.eq(&{theirs})")
  | named is "PartialOrd" && canonical = Some ("fn partial_cmp(&self, other: &Self) -> Option<std::cmp::Ordering>".to_string (), "Some(std::cmp::Ord::cmp(self, other))".to_string ())
  | named is "PartialOrd"              = Some ("fn partial_cmp(&self, other: &Self) -> Option<std::cmp::Ordering>".to_string (), format! \-> "{mine}.partial_cmp(&{theirs})")
  | named is "Ord"                     = Some ("fn cmp(&self, other: &Self) -> std::cmp::Ordering".to_string (), format! \-> "{mine}.cmp(&{theirs})")
  | named is "Hash"                    = Some ("fn hash<H: std::hash::Hasher>(&self, state: &mut H)".to_string (), format! \-> "std::hash::Hash::hash(&{mine}, state);")
  | named is "Debug" or "Display"      = Some ("fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result".to_string (), format! \-> "std::fmt::{named}::fmt(&{mine}, f)")
  | _                                  = None

pub(crate) emit_via : &mut Sink<'_> -> &DataDecl -> usize -> ()
emit_via out d indent =
  Some field = field_of d else return ()
  pairs     = delegations d
  name      = voltaic_ast::rust_word $ &d.name.text
  canonical = pairs.iter ().any (\p -> p.0 == "Ord")
  mut it = pairs.iter ()
  loop
    Some pair = it.next () else break
    mine   = format! \-> "{pair.1}(&self.{field})"
    theirs = format! \-> "{pair.1}(&other.{field})"
    path   = trait_path $ &pair.0
    out.push '\n'
    pad out indent
    | method_of (&pair.0) (&mine) (&theirs) canonical is Some shape =
      out.push_str (&format! \-> "impl {path} for {name} {{\n")
      pad out (indent + RUST_INDENT)
      out.push_str (&format! \-> "{shape.0} {{\n")
      pad out (indent + RUST_INDENT * 2)
      out.push_str (&format! \-> "{shape.1}\n")
      pad out (indent + RUST_INDENT)
      out.push_str "}}\n"
      pad out indent
      out.push_str "}}\n"
    | _                                                             = out.push_str (&format! \-> "impl {path} for {name} {{}}\n")
  ()

trait_path : &str -> String
trait_path named =
  | named is "Hash"               = "std::hash::Hash".to_string ()
  | named is "Debug" or "Display" = format! \-> "std::fmt::{named}"
  | _                             = named.to_string ()
```
