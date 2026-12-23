# Deriving via a wrapper

`@derive Ord via Reverse` above a one-field `data` writes an impl that builds the wrapper
around a reference to the field and asks it, so an ordering such as "highest score first"
is written once, as a wrapper, and reused by every type that wants it. The impl is
`Reverse(&self.0).cmp(&Reverse(&other.0))`: a reference, so the field is never moved or
copied.

```voltaic
import std::cmp::Reverse
import std::fmt::Display
```

Scores sort highest first. Delegating any of `PartialEq`, `Eq`, `PartialOrd`, `Ord` and
`Hash` takes all five out of the derives computed for the type, so a derived comparison
never disagrees with a delegated one; `Debug`, `Clone` and `Copy` are still computed.

```voltaic
@derive PartialEq Eq PartialOrd Ord via Reverse
data Score u32
```

A record field is reached by its name: `Reverse(&self.at)`.

```voltaic
@derive PartialEq Eq PartialOrd Ord Hash via Reverse
data Deadline
  at u64
```

A wrapper declared in the program qualifies when its one field's type is its own type
parameter, so it can be built around a reference.

```voltaic
data Shouted a

instance given <A: Display> Display (Shouted A)
  fmt : &Self -> &mut std::fmt::Formatter<'_> -> std::fmt::Result
  fmt it f = write! \-> f \-> "{(it.0.to_string ().to_uppercase ())}!"

@derive Display via Shouted
data Greeting String

main : ()
main =
  mut scores = [Score 3, Score 10, Score 7]
  scores.sort ()
  shown : Vec String = (scores.iter ().map (\s -> s.0.to_string ())).collect ()
  joined             = shown.join " "
  println! \-> "{joined}"
  println! \-> "{(Score 1 > Score 2)}"
  soon = Deadline {
    at = 5,
  }
  late = Deadline {
    at = 9,
  }
  println! \-> "{(soon.max late).at}"
  hello = Greeting $ String::from "hello"
  println! \-> "{hello}"
  ()
```
