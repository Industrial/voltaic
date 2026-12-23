# The guard ladder

A conditional is a ladder of `| condition = value` rows, and it stands wherever a value
does: as a function's body, as a binding's value, or bound and passed as an argument. A
row can be a pattern test, so matching needs no second construct.
[Doc 87 §5.7](<../docs/87 - Voltaic 2 Surface Design.md>) is the design.

`tier` is a ladder as a function's body.

```voltaic
tier : u64 -> &'static str
tier spend
  | spend > 10_000 = "gold"
  | spend > 1_000  = "silver"
  | _              = "basic"
```

The same ladder as a value, bound to a name. The dedent ends it, so no bracket or keyword
delimits it.

```voltaic
settled : u64 -> u64
settled n =
  adjusted =
    | n > 5 = n - 5
    | _     = n
  adjusted * 2
```

A pattern test as a row.

```voltaic
named : Option u64 -> &'static str
named held =
  shown =
    | held is Some _n = "some"
    | _               = "none"
  shown
```

Ladders nest through bindings: `outer` takes `inner`'s value as one of its arms.

```voltaic
graded : u64 -> u64 -> &'static str
graded spend floor =
  inner =
    | floor > 100 = "high"
    | _           = "low"
  outer =
    | spend > 1_000 = inner
    | _             = "small"
  outer
```

A ladder reaches an argument through a binding: `reported` binds `chosen` and passes it.

```voltaic
doubled : u64 -> u64
doubled n = n * 2

reported : u64 -> u64
reported n =
  chosen =
    | n > 100 = 100
    | _       = n
  doubled chosen

main : ()
main =
  println! \-> "{(tier 20_000)} {(tier 5_000)} {(tier 10)}"
  println! \-> "{(settled 9)} {(settled 2)}"
  println! \-> "{(named (Some 1))} {(named None)}"
  println! \-> "{(graded 2_000 500)} {(graded 2_000 1)} {(graded 1 1)}"
  println! \-> "{(reported 7)} {(reported 900)}"
  ()
```
