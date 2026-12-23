# Fallible values

`e else v` takes the value inside a `Result` or `Option`, or a fallback, and a `?` run
reaches through nested `Option`s. The file opens with `@!voltaic::propagate`, so a call to
a fallible function whose value is used propagates its failure with no `?` written, and
`~e` keeps one as a value instead. The program prints from each case; a `?` that escaped
to the wrong function would skip a line of output.
[Doc 03 §12](<../docs/03 - Voltaic Surface Design.md>) and
[doc 26](<../docs/26 - 28 - Catch, Optional Chaining and Try Blocks.md>) are the design.

```voltaic
@!voltaic::propagate
```

`Tag` is not `Clone`, so the chains below compile only because they borrow.

```voltaic
newtype Tag = Tag String

data Profile
  name     String
  tag      Tag
  nickname (Option String)

data User
  profile (Option Profile)
```

The fallible operation the rest use. The ascription names the parse's target type, and
`~` keeps each result as a value.

```voltaic
parse_it : &str -> Result i32 String
parse_it s =
  n = ~s.parse () : Result i32 core::num::ParseIntError
  ~n.map_err (\e -> e.to_string ())
```

`e else v` is the `Ok` value, or the fallback.

```voltaic
fallback : &str -> i32
fallback s = (parse_it s else 0)
```

The fallback can bind the error: `e else e -> e` is a lambda whose parameter is the `Err`
arm's pattern.

```voltaic
reason : &str -> String
reason s = (parse_text s else e -> e)

parse_text : &str -> Result String String
parse_text s = (parse_it s).map (\n -> n.to_string ())
```

A chain through optional fields, with `?` after each link inside a function that returns
`Option`. A field access moves, so each `&` keeps the field behind its reference. The
space in `? .profile` is required; `?.` written together is `VLT0117`.

```voltaic
first_name : &Option User -> Option (&String)
first_name u =
  profile = &u.as_ref ()? .profile
  Some $ &profile.as_ref ()? .name
```

The same chain ending on the field that is not `Clone`.

```voltaic
first_tag : &Option User -> Option (&Tag)
first_tag u =
  profile = &u.as_ref ()? .profile
  Some $ &profile.as_ref ()? .tag
```

Nested options are not flattened: a final field of type `Option String` yields
`Option (&Option String)`.

```voltaic
nickname_of : &Option User -> Option (&Option String)
nickname_of u =
  profile = &u.as_ref ()? .profile
  Some $ &profile.as_ref ()? .nickname
```

Under `propagate`, `a = parse_it x` propagates a failure and binds the `i32`.

```voltaic
attempt : &str -> &str -> Result i32 String
attempt x y =
  a = parse_it x
  b = parse_it y
  Ok $ a + b
```

`print_outcome` reports whether a result succeeded.

```voltaic
print_outcome : Result i32 String -> ()
print_outcome r = println! \-> "{(.is_ok r)}"
```

`failed_parse` fails, and returns its failure from itself. `after_a_failed_try` then
prints `reached`, which shows the failure stopped at `failed_parse`.

```voltaic
failed_parse : Result i32 String
failed_parse =
  a = (parse_it "no")?
  Ok a

after_a_failed_try : &'static str
after_a_failed_try =
  print_outcome failed_parse
  "reached"

describe_tag : &Tag -> &String
describe_tag t = &t.0

main : ()
main =
  println! \-> "{(fallback "12")}"
  println! \-> "{(fallback "no")}"
  println! \-> "{(reason "7")}"
  println! \-> "{(reason "no")}"

  u = Some (User {
    profile = Some (Profile {
      name = "ada".to_string (),
      tag = Tag $ "t1".to_string (),
      nickname = None,
    }),
  })
  empty = None : Option User

  println! \-> "{(.is_some (first_name (&u)))}"
  println! \-> "{(.is_some (first_name (&empty)))}"
  -- `u` is `Some` by construction, so these three unwraps cannot panic. Doc
  -- 03 §12.7's lint fires on the name alone — it has no types and so cannot
  -- know that — and the attribute is how an author says they do. It is
  -- consumed rather than emitted, so the generated Rust carries no trace of
  -- it and rustc never sees a `voltaic` it cannot resolve.
  @voltaic::allow unwrap
  println! \-> "{(describe_tag (.unwrap (first_tag (&u))))}"
  @voltaic::allow unwrap
  println! \-> "{(.is_none (.unwrap (nickname_of (&u))))}"

  @voltaic::allow unwrap
  println! \-> "{(.unwrap (attempt "1" "2"))}"
  println! \-> "{(.is_err (attempt "1" "no"))}"
  println! \-> "{(after_a_failed_try ())}"
  ()
```
