# voltaic 2 signature sidecar — generated, do not edit
both : u64 -> u64
| pub both : Functor f => f u64 -> f u64
| both x = fmap id x
