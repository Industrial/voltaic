# Bounds moved into a `where` clause

The `headers` and `given_retired` rewrites move a bound out of a generic parameter list and into a `where` clause, which changes the text of the generated Rust and not what it means. This page is the gate for that one difference, which [`migrate`](migrate.vlt.md)'s exact comparison would refuse. It was split from that page to keep the generated `migrate.rs` under the line cap ([AGENTS.md](../../../AGENTS.md)).

```voltaic
import crate.migrate.{Gate, is_identifier, rust_tokens}
```

`bounds_hoisted` is `BoundsHoisted`: the Rust must be identical once every function's and
`impl`'s bounds are written one way, which `hoisted` does by reading the generic parameter
list and any `where` clause and writing the names alone in the list and every bound, one
predicate per bound, sorted, in the `where` clause. So `fn f<T: A + B>(x: T)` and
`fn f<T>(x: T) where T: B, T: A` read the same, and a changed bound does not
([doc 141 Q7](<../../../docs/141 - Names, Records and Declarations.md>)). The comparison
is over tokens with the layout dropped; `nesting` counts brackets, with the `>` of `->`
left out.

A bound clause synthesizes a function's parameters in the order its spine meets them,
which need not be the order a `given` list wrote. The order is observable only to a call
that names the parameters, `f::<X, Y>`, so for a function that is not published
(`published_before`: no `pub` ahead of the `fn` and its qualifiers) and that no such call
in the file names (`turbofished`), the names are compared sorted. A published function is
held to its order, since a caller in another crate may name it.

```voltaic
pub bounds_hoisted : &str -> &str -> Gate
bounds_hoisted before after =
  mine   = hoisted before
  theirs = hoisted after
  | (0..mine.len!.max theirs.len!).find (k -> mine.get (*k) != theirs.get (*k)) is Some at =
    from = at.saturating_sub 6
    upto = (at + 6).min theirs.len!
    near = (theirs.get (from..upto)).map_or String.new! (part -> part.join " ")
    Gate.Refused
      reason: format "the Rust differs by more than bounds moved into a `where` clause, near `{near}`"
  | _                                                                                      = Gate.Identical

pub(crate) hoisted : &str -> Vec String
hoisted text =
  tokens : Vec String = (((rust_tokens text).into_iter!.filter (token -> not token.trim!.is_empty!)).map (token -> token.to_string!)).collect!
  out : Vec String = Vec.new!
  i = 0
  loop
    | not (i < tokens.len!) =
      break

    | tokens[i] == "fn" or tokens[i] == "impl" =
      i = signature tokens.as_slice! i $ out
      ()
    | _                                        =
      out.push tokens[i].clone!
      i += 1
  out

signature : &[String] -> usize -> &mut Vec String -> usize
signature tokens at out = 'done
  published = published_before out
  out.push tokens[at].clone!
  i = at + 1
  | tokens[at] == "fn" =
    | not (i < tokens.len!) or not is_identifier (&tokens[i]) =
      break 'done i
    out.push tokens[i].clone!
    i += 1
  names : Vec String      = Vec.new!
  predicates : Vec String = Vec.new!
  | i < tokens.len! and tokens[i] == "<" =
    close = matching_angle tokens i
    params = (split_tokens (&tokens[i + 1..close]) ",").into_iter!
    loop
      Some param = params.next! else break
      | param.first!.is_some_and (word -> word == "const") or (colon_at $ param.as_slice!).is_none! =
        names.push (param.join " ")
        ()
      | _                                                                                           =
        colon = (colon_at $ param.as_slice!).unwrap_or 0
        names.push (param[0..colon].join " ")
        predicates.extend (bounds_of (&param[0..colon]) $ &param[colon + 1..param.len!])
    i = close + 1

  | tokens[at] == "fn" and not published and not turbofished tokens (&tokens[at + 1]) = names.sort!
  | not names.is_empty!                                                               =
    out.push $ String.from "<"
    out.push (names.join ",")
    out.push $ String.from ">"
  depth : i32 = 0
  loop
    | not (i < tokens.len!) or depth == 0 and (tokens[i] == "{{" or tokens[i] == ";") =
      break

    | depth == 0 and tokens[i] == "where" =
      end = clause_end tokens $ i + 1
      clauses = (split_tokens (&tokens[i + 1..end]) ",").into_iter!
      loop
        Some clause = clauses.next! else break
        | (colon_at $ clause.as_slice!) is Some colon = predicates.extend (bounds_of (&clause[0..colon]) $ &clause[colon + 1..clause.len!])
      i = end
      ()
    | _                                   =
      depth += nesting tokens i
      out.push tokens[i].clone!
      i += 1
  predicates.sort!
  predicates.dedup!
  | not predicates.is_empty! =
    out.push $ String.from "where"
    out.push (predicates.join ",")
  i

published_before : &[String] -> bool
published_before out = 'done
  k = out.len!
  loop
    | k == 0 =
      break 'done false
    word = out[k - 1].as_str!
    | word == "const" or word == "async" or word == "unsafe" or word == "extern" or word.starts_with '"' =
      k -= 1
    | _                                                                                                  =
      break 'done word == "pub" or word == ")"

turbofished : &[String] -> &str -> bool
turbofished tokens name = (0..tokens.len!).any (k -> tokens[k] == name and (token_is tokens (k + 1) "::" and token_is tokens (k + 2) "<" or token_is tokens (k + 1) ":" and token_is tokens (k + 2) ":" and token_is tokens (k + 3) "<"))

token_is : &[String] -> usize -> &str -> bool
token_is tokens k text = (tokens.get k).is_some_and (token -> token == text)

nesting : &[String] -> usize -> i32
nesting tokens i =
  token = tokens[i].as_str!
  | token == "(" or token == "[" or token == "<"                                      = 1
  | token == ")" or token == "]" or token == ">" and (i == 0 or tokens[i - 1] != "-") = -1
  | _                                                                                 = 0

matching_angle : &[String] -> usize -> usize
matching_angle tokens open = 'done
  depth : i32 = 0
  i           = open
  loop
    | not (i < tokens.len!) =
      break 'done tokens.len!
    depth += nesting tokens i
    | depth == 0 =
      break 'done i
    i += 1

clause_end : &[String] -> usize -> usize
clause_end tokens start = 'done
  depth : i32 = 0
  i           = start
  loop
    | not (i < tokens.len!) or depth == 0 and (tokens[i] == "{{" or tokens[i] == ";") =
      break 'done i
    depth += nesting tokens i
    i += 1

split_tokens : &[String] -> &str -> Vec (Vec String)
split_tokens tokens separator =
  parts : Vec (Vec String) = Vec.new!
  current : Vec String = Vec.new!
  depth : i32 = 0
  i = 0
  loop
    | not (i < tokens.len!) =
      break

    | depth == 0 and tokens[i] == separator =
      | not current.is_empty! = parts.push current.clone!
      current = Vec.new!
      i += 1
      ()
    | _                                     =
      depth += nesting tokens i
      current.push tokens[i].clone!
      i += 1
  | not current.is_empty! = parts.push current
  parts

colon_at : &[String] -> Option usize
colon_at tokens = 'done
  depth : i32 = 0
  i           = 0
  loop
    | not (i < tokens.len!) =
      break 'done None
    lone = tokens[i] == ":" and (i == 0 or tokens[i - 1] != ":") and (i + 1 >= tokens.len! or tokens[i + 1] != ":")
    | depth == 0 and lone =
      break 'done Some i
    depth += nesting tokens i
    i += 1

bounds_of : &[String] -> &[String] -> Vec String
bounds_of name bounds =
  bound            = name.join " "
  out : Vec String = Vec.new!
  it = (split_tokens bounds "+").into_iter!
  loop
    Some one = it.next! else break
    written = one.join " "
    out.push $ format "{bound}:{written}"
  out
```

A private function's parameters may be reordered when no call names them, and a published one may not:

```voltaic
test "a private function's parameters may be reordered when no call names them"
  written = "fn m<B, F: FnOnce(u8) -> B>(f: F) -> B {{\n    f(1)\n}}\n"
  spined  = "fn m<F, B>(f: F) -> B\nwhere\n    F: FnOnce(u8) -> B,\n{{\n    f(1)\n}}\n"
  assert (bounds_hoisted written spined).passed!
  public = "pub fn m<B, F: FnOnce(u8) -> B>(f: F) -> B {{\n    f(1)\n}}\n"
  assert $ not (bounds_hoisted public $ &format "pub {spined}").passed!
  named = "fn n() -> u8 {{\n    m::<u8, fn(u8) -> u8>(|x| x)\n}}\n"
  assert $ not (bounds_hoisted (&format "{written}{named}") $ &format "{spined}{named}").passed!

test "bounds moved into the where clause read the same, and a changed bound does not"
  inline  = "fn f<T: Display + Clone, const N: usize>(x: T) -> String {{\n    x.to_string()\n}}\n"
  hoisted = "fn f<T, const N: usize>(x: T) -> String\nwhere\n    T: Clone,\n    T: Display,\n{{\n    x.to_string()\n}}\n"
  assert $ (bounds_hoisted inline hoisted).passed!
  assert $ not (crate.migrate.compare inline hoisted).passed!
  weaker = "fn f<T, const N: usize>(x: T) -> String\nwhere\n    T: Display,\n{{\n    x.to_string()\n}}\n"
  assert $ not (bounds_hoisted inline weaker).passed!
  arrow   = "fn g<F: Fn(u8) -> u8>(f: F) -> u8 {{\n    f(1)\n}}\n"
  arrowed = "fn g<F>(f: F) -> u8\nwhere\n    F: Fn(u8) -> u8,\n{{\n    f(1)\n}}\n"
  assert (bounds_hoisted arrow arrowed).passed!
```
