# parameter_stack

Doc 103 §6.3, run: the one admitted transformer stack, a `parameter` layer
over a statement-form base. `#[voltaic::lowering(parameter, mut, Result)]`
writes `Parse<a, Input, String>` as `fn(…, &mut Input) -> Result<a, String>`:
the state is the first argument after the element, and the rest are the
base's. Each row passes the state on and takes the base's `?`, so the first
`Err` ends the `do`, and the input stays where that row left it.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering parameter mut Result
instance Monad (Parse s e)
  pure a = Ok a

  bind m f = f m?

data Input
  text (Vec char)
  at   usize

next : Parse char Input String
next = \input ->
  | input.at >= input.text.len () =
    return Err $ "end of input".to_string ()
  c = input.text[input.at]
  input.at += 1
  Ok c

pair : Parse (char, char) Input String
pair = do
  a <- next
  next
  b <- next
  pure (a, b)

main : ()
main =
  mut input = Input {
    text = "a-b".chars ().collect (),
    at = 0,
  }
  println! \-> "{(pair (&mut input)) | ?}"
  println! \-> "{(pair (&mut input)) | ?}"
  ()
```
