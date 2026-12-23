# one_shot_effect

#549, doc 125 §9: a one-shot effect. Inside a resumable `do`, a row that
calls an effect's operation does not call a handler: it suspends. The frame
is a variant of the state enum holding the values live there and the
request, so it is an ordinary value. Here every suspended frame is put on a
shelf, taken back off, and resumed exactly once with `resume`, which moves
the frame in and returns the frame of the next suspension. A state that is
not waiting for an answer is an ordinary state of #54, and `step` moves it on.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

class Ask
  ask : &Self -> String -> u64

@voltaic::lowering resumable derives "Clone Debug PartialEq"
instance Monad Survey
  pure a = a

  bind m f = f m

survey : u64 -> Survey u64
survey base = do
  years <- ask $ "age".to_string ()
  doubled : u64 = years * 2
  | doubled > 50 =
    extra <- ask $ format! \-> "why {doubled}"
    println! \-> "extra {extra}"
  | _            = println! \-> "no extra"
  last <- ask $ "last".to_string ()
  pure $ base + doubled + last

answer : &str -> u64
answer question =
  | question == "age"  = 30
  | question == "last" = 7
  | _                  = 1

main : ()
main =
  mut shelf : Vec Survey = Vec::new ()
  mut state = (survey 100).step ()
  mut stops : u64 = 0
  loop
    | state is Survey::Done value =
      println! \-> "done {value} after {stops} suspensions"
      break
    | state.pending ().is_none () =
      state := state.step ()
      continue
    Some question = state.pending () else break
    reply = answer question
    println! \-> "asked {question}, answering {reply}"
    shelf.push state
    Some stored = shelf.pop () else break
    state := resume stored reply
    stops += 1
  ()
```
