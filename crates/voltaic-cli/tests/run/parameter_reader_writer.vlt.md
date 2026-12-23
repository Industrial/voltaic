# parameter_reader_writer

Doc 103 §6.3, run. `parameter, ref` passes the state as `&r`, which is a
reader; `parameter, mut` over a `Vec` is a writer whose `tell` the author
writes. A template copied at a `parameter` instance gains the state too,
and a call of it in a row passes the state on.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering parameter ref
instance Monad (Reader r)
  pure a = a

  bind m f = f m

@voltaic::lowering parameter mut
instance Monad (Writer w)
  pure a = a

  bind m f = f m

data Config
  scale u32
  name  String

ask : Reader (&r) r
ask = \r -> r

scaled : u32 -> Reader u32 Config
scaled n = do
  c <- ask
  pure $ n * c.scale

label : u32 -> Reader String Config
label n = do
  m <- scaled n
  c <- ask
  pure $ format! \-> "{c.name}={m}"

tell : w -> Writer () (Vec w)
tell w = \log -> log.push w

unit : Monad m => a -> m a
unit x = pure x

steps : Writer u32 (Vec String)
steps = do
  tell $ "start".to_string ()
  n <- unit 41
  tell $ "end".to_string ()
  pure $ n + 1

main : ()
main =
  config = Config {
    scale = 3,
    name = "x".to_string (),
  }
  println! \-> "{(label 2 (&config))}"
  mut log : Vec String = Vec::new ()
  n = steps $ &mut log
  println! \-> "{n} {log | ?}"
  ()
```
