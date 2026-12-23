# generic

Every definition here is unsigned, and its only typed anchor is a member of
a generic `probe` type, an associated type of an impl, or a closure argument
(#45): `Wrapper<T>`'s field and method are imported with the struct's
variable by position and read at the receiver's arguments, `Countdown`'s
`next` returns `Option<Self::Item>` with `Item` taken from the impl, and
`apply`'s `impl Fn(u8) -> u8` is an arrow, so the call has a result. With
probe-0.1.0-61.vlt.sig in the cache each takes that type; without it each
stays a hole.

```voltaic
import probe::Wrapper

inside n = (Wrapper::wrap $ probe::parse n).inner

unwrapped n = (Wrapper::wrap $ probe::parse n).into_inner ()

ticked c = (probe::countdown c).next ()

stepped k = probe::apply (\x -> x) + k
```
