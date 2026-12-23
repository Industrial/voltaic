# Partial application

A call with fewer arguments than its function's signature takes is a closure of the rest:
`add 1` is `|b| add(1, b)`. The signature states the arity, so the compiler knows when a
call is short; a saturated call such as `add 1 2` stays one call. The program prints each
result, and a partial application that captured the wrong argument prints a different
number. [Doc 50](<../docs/50 - 56 - Currying.md>) is the design.

```voltaic
add : i32 -> i32 -> i32
add a b = a + b
```

A saturated call is one call, with no closure.

```voltaic
saturated : i32
saturated = add 1 2
```

One argument of two, bound to a `where` local and then called. The local has no
signature, so its call `inc 5` is emitted as a plain call, and the closure takes its
missing parameters in one flat list.

```voltaic
one_of_two : i32
one_of_two = inc 5
  where
    inc = add 1
```

One argument of three leaves two parameters for the closure to bind.

```voltaic
tagged : &str -> i32 -> i32 -> String
tagged tag a b = "{tag} {a} {b}"

one_of_three : String
one_of_three = two 2 3
  where
    two = tagged "sum"
```

`$` is application at a lower precedence and nothing more, so `add 1 $ 2` is the one call
`add 1 2`, with no closure.

```voltaic
through_dollar : i32
through_dollar = add 1 $ 2
```

`op` is a `where` local with no signature, so the compiler cannot tell whether its call is
short and emits it as a call; rustc judges it, and here it is saturated.

```voltaic
applied : i32
applied = op 7 8
  where
    op = add
```

A Rust path such as `String::from` is passed as a function and never curried, since its
arity is unknown. A path in value position is already a `fn` item, which `map` accepts.

```voltaic
joined : String
joined = (["a", "b"].into_iter ().map String::from).collect ()
```

An operator section and a partial application share one lowering, so both write a closure
of the same shape, without `move`.

```voltaic
sectioned : i32
sectioned = ([1, 2].into_iter ().map (+ 1)).sum ()

partial : i32
partial = ([1, 2].into_iter ().map (add 1)).sum ()

main : ()
main =
  println! \-> "{(saturated ())}"
  println! \-> "{(one_of_two ())}"
  println! \-> "{(one_of_three ())}"
  println! \-> "{(through_dollar ())}"
  println! \-> "{(applied ())}"
  println! \-> "{(joined ())}"
  println! \-> "{(sectioned ())}"
  println! \-> "{(partial ())}"
  ()
```
