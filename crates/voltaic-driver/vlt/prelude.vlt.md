# The prelude

Every program can use the `Monad` class, with its `Option` and `Result` instances,
without writing or importing them. Before 3.3 each file that wanted plain `do` over
`Option` or `Result` declared the class and both instances itself, and the copies were
identical. The owner reversed [`DECLINED.md`](<../../../docs/DECLINED.md>)'s refusal
of a prelude and of compiler-shipped instances on Industrial/voltaic#850.
[doc 103, Specialised Classes](<../../../docs/103 - 105 - Specialised Classes.md>) is the
design the class and its instances follow.

The prelude is Voltaic source, not a table inside the compiler. It is added to a program
the way a template imported from a sibling file is added (see [`publish`](publish.vlt.md)):
parsed past the end of the file, so no span it carries can collide with one the author
wrote, and erased before the Rust is written, so nothing of it reaches rustc.

`PRELUDE` is the whole text, and `PIECES` is the same text in three pieces: the class,
and one instance per constructor, each under the constructor's name.

```voltaic
pub const PRELUDE : &str = "class Monad m\n  pure : a -> m a\n  bind : m a -> (a -> m b) -> m b\n\n@voltaic::lowering statement\ninstance Monad Option\n  pure a = Some a\n\n  bind m f = f m?\n\n@voltaic::lowering statement\ninstance Monad (Result e)\n  pure a = Ok a\n\n  bind m f = f m?\n\n"

const PIECES : &[(&str, &str)] = &[("", "class Monad m\n  pure : a -> m a\n  bind : m a -> (a -> m b) -> m b\n\n"), ("Option", "@voltaic::lowering statement\ninstance Monad Option\n  pure a = Some a\n\n  bind m f = f m?\n\n"), ("Result", "@voltaic::lowering statement\ninstance Monad (Result e)\n  pure a = Ok a\n\n  bind m f = f m?\n\n")]
```

`wanted` decides whether a program gets the prelude. A program that declares or imports
anything named `Monad` does not: its own class shadows the prelude whole, instances and
all, so a file written before 3.3 compiles exactly as it did. Otherwise the program gets
it when it names `Monad`, or when it has a plain `do` and declares no class over a type
constructor of its own, since such a `do` could only have been refused before.

```voltaic
pub wanted : &Program -> bool
wanted program =
  | claimed_among $ program.items.as_slice () =
    return false
  shown = format! \-> "{program | ?}"
  | shown.contains "\"Monad\"" =
    return true
  shown.contains "form: Unresolved" && (crate::lowering::kinded_classes program).is_empty ()

pub(crate) claimed_among : &[Item] -> bool
claimed_among items = items.iter ().any claimed

claimed : &Item -> bool
claimed (Item::Class c) = c.name.text == "Monad"
claimed (Item::Data d) = d.name.text == "Monad"
claimed (Item::Type a) = a.name.text == "Monad"
claimed (Item::Import decl) = (crate::names::imported_names $ decl.path.as_str ()).iter ().any (\n -> n == "Monad") || decl.alias.as_ref ().is_some_and (\a -> a.text == "Monad")
claimed _ = false
```

`source_for` is the prelude text a program gets: the class, and each instance the
program does not write itself. A file may keep the prelude's class and give `Option` a
different instance, and its own is the one that counts.

```voltaic
pub source_for : &Program -> String
source_for program =
  mut out = String::new ()
  mut it = PIECES.iter ()
  loop
    Some piece = it.next () else break
    | piece.0.is_empty () || !program.items.iter ().any (\item -> instance_for item piece.0) = out.push_str piece.1
  out

instance_for : &Item -> &str -> bool
instance_for (Item::Instance block) target = block.target.head.text == target && block.r#class.as_ref ().is_some_and (\c -> c.head.text == "Monad")
instance_for _ _ = false
```

`extended` is the prelude added to a file's source and parsed with it. The sidecar and a
sibling's import read a file this way, so a template written over the prelude's class is
published and copied like one written over a class of the file's own.

```voltaic
pub extended : Program -> String -> (Program, String)
extended program source =
  | !wanted (&program) =
    return (program, source)
  text = format! \-> "{source}\n\n{(source_for $ &program)}"
  Ok parsed = voltaic_parser::parse_source $ &text else return (program, source)
  (parsed, text)

test "the prelude's pieces are the prelude"
  joined = (PIECES.iter ().map (\p -> p.1)).collect () : Vec (&str)
  assert_eq! \-> joined.concat () \-> PRELUDE.to_string ()
```
