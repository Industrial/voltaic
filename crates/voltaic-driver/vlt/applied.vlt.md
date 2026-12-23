# A type variable applied to arguments

A class over a type constructor mentions its variable applied, as in `f a`, which the
emitter spells `f<a>`. Rust has no such type, so specialisation rewrites these mentions
as text once it knows what `f` stands for. The functions here do the rewriting; each
scans a type's text for the variable at a word boundary followed by `<`.
[doc 103, Specialised Classes](<../../../docs/103 - 105 - Specialised Classes.md>) and [doc 115, Kinds Beyond One Argument](<../../../docs/115 - 117 - Kinds Beyond One Argument.md>) describe the lowerings that call them.

`unwrapped` replaces `f<T>` by `T`, recursively.

```voltaic
pub(crate) unwrapped : &str -> &str -> String
unwrapped text variable =
  chars : Vec char = text.chars ().collect ()
  wanted : Vec char = variable.chars ().collect ()
  width = wanted.len ()
  n = chars.len ()
  mut out = String::new ()
  mut i = 0
  loop
    | !(i < n) =
      break

    | names_at (chars.as_slice ()) i (wanted.as_slice ()) && i + width < n && chars[i + width] == '<' && closing (chars.as_slice ()) (i + width) is Some end =
      inner : String = chars[i + width + 1..end].iter ().collect ()
      out.push_str (&unwrapped (&inner) variable)
      i := end + 1
    | _                                                                                                                                                      =
      out.push chars[i]
      i += 1
  out
```

`applied_trait` replaces `f<T>` by `opening` followed by `T>`, where `opening` is the
start of a trait or type path that takes one argument.

```voltaic
pub(crate) applied_trait : &str -> &str -> &str -> String
applied_trait text variable opening =
  chars : Vec char = text.chars ().collect ()
  wanted : Vec char = variable.chars ().collect ()
  width = wanted.len ()
  n = chars.len ()
  mut out = String::new ()
  mut i = 0
  loop
    | !(i < n) =
      break

    | names_at (chars.as_slice ()) i (wanted.as_slice ()) && i + width < n && chars[i + width] == '<' && closing (chars.as_slice ()) (i + width) is Some end =
      inner : String = chars[i + width + 1..end].iter ().collect ()
      out.push_str opening
      out.push_str (&applied_trait (&inner) variable opening)
      out.push '>'
      i := end + 1
    | _                                                                                                                                                      =
      out.push chars[i]
      i += 1
  out
```

`applied` replaces `f<T>` by `head` applied to the fixed arguments in `rest` and then
`T`, which is the form for a constructor of more than one argument.

```voltaic
pub(crate) applied : &str -> &str -> &str -> &[String] -> String
applied text variable head rest =
  chars : Vec char = text.chars ().collect ()
  wanted : Vec char = variable.chars ().collect ()
  width = wanted.len ()
  n = chars.len ()
  mut out = String::new ()
  mut i = 0
  loop
    | !(i < n) =
      break

    | names_at (chars.as_slice ()) i (wanted.as_slice ()) && i + width < n && chars[i + width] == '<' && closing (chars.as_slice ()) (i + width) is Some end =
      inner : String = chars[i + width + 1..end].iter ().collect ()
      out.push_str head
      out.push '<'
      out.push_str (&applied (&inner) variable head rest)
      mut it = rest.into_iter ()
      loop
        Some r = it.next () else break
        out.push_str ", "
        out.push_str r
      out.push '>'
      i := end + 1
    | _                                                                                                                                                      =
      out.push chars[i]
      i += 1
  out
```

`names_at` is the word-boundary test the three share, and `closing` finds the `>` that
matches a `<`.

```voltaic
pub(crate) names_at : &[char] -> usize -> &[char] -> bool
names_at chars at wanted =
  width = wanted.len ()
  | at + width > chars.len () || &chars[at..at + width] != wanted =
    return false

  | at == 0 =
    return true
  before = chars[at - 1]
  !(before.is_alphanumeric () || before == '_' || before == ':' || before == '\'')

pub(crate) closing : &[char] -> usize -> Option usize
closing chars open =
  mut depth = 0
  mut at    = open
  n         = chars.len ()
  loop
    | !(at < n) =
      break
    c = chars[at]
    | c == '-' && at + 1 < n && chars[at + 1] == '>' =
      at += 2
      continue

    | c == '<' || c == '(' || c == '[' =
      depth += 1
    | c == '>' || c == ')' || c == ']' =
      depth -= 1
      | depth == 0 =
        return Some at
    at += 1
  None

test "a constructor applied to the class parameter is replaced, nested generics and arrows included"
  rest = vec! \-> "E".to_string ()
  assert_eq! \-> applied "M<(A, B)>" "M" "Result" $ &rest \-> "Result<(A, B), E>"
  assert_eq! \-> applied "impl FnOnce(A) -> M<B>" "M" "Option" $ &[] \-> "impl FnOnce(A) -> Option<B>"
  assert_eq! \-> applied "M<impl Fn(A) -> B>" "M" "Option" $ &[] \-> "Option<impl Fn(A) -> B>"
  assert_eq! \-> applied "M<M<A>>" "M" "Result" $ &rest \-> "Result<Result<A, E>, E>"

test "a name that only contains the class parameter is left alone"
  assert_eq! \-> applied "MyM<A>" "M" "Option" $ &[] \-> "MyM<A>"
  assert_eq! \-> applied "x::M<A>" "M" "Option" $ &[] \-> "x::M<A>"
  assert_eq! \-> applied "Vec<A>" "M" "Option" $ &[] \-> "Vec<A>"
```
