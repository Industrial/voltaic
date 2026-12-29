# voltaic interface 1.0 — generated, do not edit
edition 4.0
pure : A -> M<A> @ __vlt_a0 shared
bind : M<A> -> (A -> M<B>) -> M<B> @ __vlt_a0 shared, __vlt_a1 shared
Wrapped.0 field
Monad.pure requires a -> m<a>
Monad.bind requires m<a> -> a -> m<b> -> m<b>
| class Monad m
|   pure : a -> m a
|   bind : m a -> (a -> m b) -> m b
