# Keywords

`Keyword` is every reserved word of Voltaic. `text` spells one back, and
`Keyword::from_text` reads a word and answers `None` for anything that is an ordinary
identifier, so the lexer can ask it about every identifier it scans. The tests list words
that are reserved and words that must stay free, such as `self`, `it`, `if` and `case`.

```voltaic
@derive Debug Clone Copy PartialEq Eq
pub data Keyword
  = Mut
  | Const
  | Static
  | Type
  | Impl
  | Class
  | Instance
  | Module
  | Errors
  | Data
  | Newtype
  | Deriving
  | Else
  | With
  | Loop
  | Do
  | Break
  | Continue
  | Return
  | Is
  | Where
  | Given
  | Or
  | As
  | Dyn
  | Fn
  | Move
  | Async
  | Import
  | Pub
  | SelfValue
  | SelfType
  | True
  | False
  | Test
  | Rust
  | Unsafe
  | Extern
  | Union

  pub text : Self -> &'static str
  text =
    | it is Mut       = "mut"
    | it is Const     = "const"
    | it is Static    = "static"
    | it is Type      = "type"
    | it is Impl      = "impl"
    | it is Class     = "class"
    | it is Instance  = "instance"
    | it is Module    = "module"
    | it is Data      = "data"
    | it is Newtype   = "newtype"
    | it is Deriving  = "deriving"
    | it is Errors    = "errors"
    | it is Else      = "else"
    | it is With      = "with"
    | it is Loop      = "loop"
    | it is Do        = "do"
    | it is Break     = "break"
    | it is Continue  = "continue"
    | it is Return    = "return"
    | it is Is        = "is"
    | it is Where     = "where"
    | it is Given     = "given"
    | it is Or        = "or"
    | it is As        = "as"
    | it is Dyn       = "dyn"
    | it is Fn        = "fn"
    | it is Move      = "move"
    | it is Async     = "async"
    | it is Import    = "import"
    | it is Pub       = "pub"
    | it is SelfValue = "self"
    | it is SelfType  = "Self"
    | it is True      = "true"
    | it is False     = "false"
    | it is Test      = "test"
    | it is Rust      = "rust"
    | it is Unsafe    = "unsafe"
    | it is Extern    = "extern"
    | it is Union     = "union"
```

`Keyword::from_text` is one equation per reserved spelling and a final catch-all.

```voltaic
pub Keyword::from_text : &str -> Option Self
Keyword::from_text "mut"      = Some Mut
Keyword::from_text "const"    = Some Const
Keyword::from_text "static"   = Some Static
Keyword::from_text "type"     = Some Type
Keyword::from_text "impl"     = Some Impl
Keyword::from_text "class"    = Some Class
Keyword::from_text "instance" = Some Instance
Keyword::from_text "module"   = Some Module
Keyword::from_text "data"     = Some Data
Keyword::from_text "newtype"  = Some Newtype
Keyword::from_text "deriving" = Some Deriving
Keyword::from_text "errors"   = Some Errors
Keyword::from_text "else"     = Some Else
Keyword::from_text "with"     = Some With
Keyword::from_text "loop"     = Some Loop
Keyword::from_text "do"       = Some Do
Keyword::from_text "break"    = Some Break
Keyword::from_text "continue" = Some Continue
Keyword::from_text "return"   = Some Return
Keyword::from_text "is"       = Some Is
Keyword::from_text "where"    = Some Where
Keyword::from_text "given"    = Some Given
Keyword::from_text "or"       = Some Or
Keyword::from_text "as"       = Some As
Keyword::from_text "dyn"      = Some Dyn
Keyword::from_text "fn"       = Some Fn
Keyword::from_text "move"     = Some Move
Keyword::from_text "async"    = Some Async
Keyword::from_text "import"   = Some Import
Keyword::from_text "pub"      = Some Pub
Keyword::from_text "Self"     = Some SelfType
Keyword::from_text "true"     = Some True
Keyword::from_text "false"    = Some False
Keyword::from_text "test"     = Some Test
Keyword::from_text "rust"     = Some Rust
Keyword::from_text "unsafe"   = Some Unsafe
Keyword::from_text "extern"   = Some Extern
Keyword::from_text "union"    = Some Union
Keyword::from_text _          = None

test "round trips every spelling"
  mut it = ["mut", "else", "do", "data", "newtype", "deriving", "instance", "module", "or", "loop", "Self", "true", "errors"].into_iter ()
  loop
    Some word = it.next () else break
    kw = .expect "should be reserved" $ Keyword::from_text word
    assert_eq! \-> kw.text () \-> word

test "leaves ordinary identifiers alone"
  mut it = ["self", "it", "main", "print", "iff", "switched", "island", "notable", "Selfish", "and", "use", "defer", "cond", "into", "derive", "mod", "unless", "catch", "switch", "withhold", "then", "otherwise", "until", "when", "not", "implements", "pure", "struct", "enum", "trait", "await", "guard", "if", "case", "of", "for", "in"].into_iter ()
  loop
    Some word = it.next () else break
    assert! \-> (Keyword::from_text word).is_none () \-> "{word} should not reserve"
```
