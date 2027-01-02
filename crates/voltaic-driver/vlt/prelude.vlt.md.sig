# voltaic 2 signature sidecar — generated, do not edit
wanted : &Program -> bool @ program shared
claimed_among : &[Item] -> bool @ items shared
claimed : &Item -> bool @ __vlt_a0 shared
source_for : &Program -> String @ program shared
instance_for : &Item -> &str -> bool @ __vlt_a0 shared, target shared
extended : Program -> String -> (Program, String) @ program owned, source owned
PRELUDE : &str
| class Monad m
|   pure : a -> m a
|   bind : m a -> (a -> m b) -> m b
|
| @voltaic::lowering statement
| instance Monad Option
|   pure a = Some a
|
|   bind m f = f m?
|
| @voltaic::lowering statement
| instance Monad (Result e)
|   pure a = Ok a
|
|   bind m f = f m?
