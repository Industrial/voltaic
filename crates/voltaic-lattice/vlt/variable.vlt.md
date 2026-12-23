# Type variables

A `Variable` is an unknown in the constraint store: a type Lattice has not yet decided.
The store hands them out in order, and unification binds each one to a type or to
another variable ([doc 92 §1.1](<../../../docs/92 - 94 - The Lattice Crate.md#11-one-crate-four-engines-one-solve-loop>)).

```voltaic
import std::fmt::{Display, Formatter, Result}
```

A variable is its index and nothing else, so two variables are equal exactly when they
were made by the same call. Variables order by index, which keeps every map keyed by
them deterministic.

```voltaic
@derive Debug Clone Copy PartialEq Eq Hash PartialOrd Ord
pub data Variable u32

  pub index : Self -> u32
  index = it.0

pub Variable::new : u32 -> Self
Variable::new index = Variable index
```

A variable prints as `?` and its index, the spelling diagnostics and `voltaic sig
--explain` use for an unknown.

```voltaic
instance Display Variable
  fmt : &Self -> &mut Formatter<'_> -> Result
  fmt it f = write! \-> f \-> "?{it.0}"

test "a variable prints as a question mark and its index"
  assert_eq! \-> (Variable::new 3).to_string () \-> "?3"

test "a variable reports the index it was made with"
  assert_eq! \-> (Variable::new 7).index () \-> 7

test "variables order by index"
  mut vs = vec! \-> Variable::new 2 \-> Variable::new 0 \-> Variable::new 1
  vs.sort ()
  assert_eq! \-> vs \-> vec! \-> Variable::new 0 \-> Variable::new 1 \-> Variable::new 2
```

