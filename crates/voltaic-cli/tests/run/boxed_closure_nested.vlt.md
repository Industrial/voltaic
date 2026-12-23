# boxed_closure_nested

#305, run. An arrow in Rust's own spelling inside another type is not
refused: `dyn Fn(u8) -> u8` is a Rust type wherever it sits, so only an
arrow with no Rust spelling is VLT0136.

```voltaic
data Pipeline
  steps (Vec (Box (dyn Fn(u8) -> u8)))

run_all : &Pipeline -> u8 -> u8
run_all pipeline x = pipeline.steps.iter ().fold x (\acc f -> f acc)

main : ()
main =
  mut steps : Vec (Box (dyn Fn(u8) -> u8)) = Vec::new ()
  steps.push (Box::new $ \n -> n + 1)
  steps.push (Box::new $ \n -> n * 2)
  pipeline = Pipeline {
    steps,
  }
  println! \-> "{(run_all (&pipeline) 20)}"
  ()
```
