# A name used as a unit and a type variable

VLT0141: one name as both a unit and a type variable.

After `f64` a declared unit wins, so the first `m` is metres. The second and third stand
where a type variable would, and one name has one meaning.

```voltaic
unit m

keep : f64 m -> m -> m
keep x y = y
```
