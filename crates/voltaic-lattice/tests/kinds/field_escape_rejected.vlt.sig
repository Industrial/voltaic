# voltaic 2 signature sidecar — generated, do not edit
pure : A -> M<A> @ __vlt_a0 shared
bind : M<A> -> (A -> M<B>) -> M<B> @ __vlt_a0 shared, __vlt_a1 shared
Wrapped.inner field
Monad.pure requires a -> m<a>
Monad.bind requires m<a> -> a -> m<b> -> m<b>
| class Monad m
|   pure : a -> m<a>
|   bind : m<a> -> (a -> m<b>) -> m<b>
