# A chain continued past a closure argument, in the 4.0 spelling

The same refusal as [`chain_past_a_closure`](chain_past_a_closure.vlt.md) when the link
after the closure is a no-argument `!` call. `.collect!` glued to the bracketed lambda is a
call of that lambda, so it would have become part of `map`'s argument,
`xs.into_iter().map((|x| x * 2).collect())`, which only rustc refused (#783). A closure has
no methods either, so the parser refuses it as `VLT0115`.

```voltaic
doubled : Vec u32 -> Vec u32
doubled xs = xs.into_iter!.map (x -> x * 2).collect!
```
