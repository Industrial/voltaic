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

`Keyword::from_text` is one equation per reserved spelling and a final catch-all. Voltaic 4
reserves eighteen words, and with the boolean words `and` and `not` they are the twenty of
[doc 141 §9](<../../../docs/141 - Names, Records and Declarations.md#9-the-proposed-final-keyword-list-for-527>).

```voltaic
pub Keyword.from_text : &str -> Option Self
Keyword.from_text "type"   = Some Type
Keyword.from_text "class"  = Some Class
Keyword.from_text "module" = Some Module
Keyword.from_text "data"   = Some Data
Keyword.from_text "else"   = Some Else
Keyword.from_text "loop"   = Some Loop
Keyword.from_text "do"     = Some Do
Keyword.from_text "break"  = Some Break
Keyword.from_text "is"     = Some Is
Keyword.from_text "where"  = Some Where
Keyword.from_text "or"     = Some Or
Keyword.from_text "import" = Some Import
Keyword.from_text "pub"    = Some Pub
Keyword.from_text "Self"   = Some SelfType
Keyword.from_text "true"   = Some True
Keyword.from_text "false"  = Some False
Keyword.from_text "test"   = Some Test
Keyword.from_text "rust"   = Some Rust
Keyword.from_text _        = None
```

`Keyword::contextual` is every word that left the reserved list at #524–#527 but still
spells a construct somewhere. The lexer hands each one over as an identifier, so it is an
ordinary name wherever it is not that construct (`union = 1`, `fn = 2`), and the parser
reads it as the keyword only where its neighbours say it is one
(`voltaic_parser.contextual_keywords`). Most of these are retired 4.0 spellings that
`voltaic migrate` still reads; `retired` refuses them in exactly the positions the parser
reads them.

```voltaic
pub Keyword.contextual : &str -> Option Self
Keyword.contextual "mut"      = Some Mut
Keyword.contextual "const"    = Some Const
Keyword.contextual "static"   = Some Static
Keyword.contextual "impl"     = Some Impl
Keyword.contextual "instance" = Some Instance
Keyword.contextual "newtype"  = Some Newtype
Keyword.contextual "deriving" = Some Deriving
Keyword.contextual "errors"   = Some Errors
Keyword.contextual "with"     = Some With
Keyword.contextual "continue" = Some Continue
Keyword.contextual "return"   = Some Return
Keyword.contextual "given"    = Some Given
Keyword.contextual "as"       = Some As
Keyword.contextual "dyn"      = Some Dyn
Keyword.contextual "fn"       = Some Fn
Keyword.contextual "move"     = Some Move
Keyword.contextual "async"    = Some Async
Keyword.contextual "unsafe"   = Some Unsafe
Keyword.contextual "extern"   = Some Extern
Keyword.contextual "union"    = Some Union
Keyword.contextual _          = None
```

`BOOLEAN_WORDS` are the two keywords that are still lexed as names: `and` and `not` are read
by the parser from their operands (doc 139 §3.3), and reserving them would stop
`voltaic migrate` reading a 3.x binding that has one of their names. `CONTEXTUAL_WORDS` is
every word that is syntax somewhere and a name everywhere else: the words of
`Keyword::contextual`, then the ones the parser reads by their text alone. The highlighters
colour all of them, and `keyword_usage.rs` asserts both lists.

```voltaic
pub BOOLEAN_WORDS : &[&str] = &["and", "not"]
pub CONTEXTUAL_WORDS : &[&str] = &["mut", "const", "static", "impl", "instance", "newtype", "deriving", "errors", "with", "continue", "return", "given", "as", "dyn", "fn", "move", "async", "unsafe", "extern", "union", "from", "pattern", "infix", "infixl", "infixr", "over", "in", "ref", "unit", "par", "raw", "via"]

test "round trips every spelling"
  it = ["else", "do", "data", "module", "or", "loop", "Self", "true", "rust"].into_iter!
  loop
    Some word = it.next! else break
    kw = .expect "should be reserved" $ Keyword.from_text word
    assert_eq kw.text! word

test "round trips every contextual word"
  it = ["mut", "newtype", "deriving", "instance", "errors", "with", "continue", "return", "union", "fn"].into_iter!
  loop
    Some word = it.next! else break
    kw = .expect "should be contextual" $ Keyword.contextual word
    assert_eq kw.text! word
    assert (Keyword.from_text word).is_none! "{word} should not reserve"

test "leaves ordinary identifiers alone"
  it = ["self", "it", "main", "print", "iff", "switched", "island", "notable", "Selfish", "and", "use", "defer", "cond", "into", "derive", "mod", "unless", "catch", "switch", "withhold", "then", "otherwise", "until", "when", "not", "implements", "pure", "struct", "enum", "trait", "await", "guard", "if", "case", "of", "for", "in", "union", "static", "extern", "unsafe", "fn", "impl", "dyn", "continue", "return", "with"].into_iter!
  loop
    Some word = it.next! else break
    assert (Keyword.from_text word).is_none! "{word} should not reserve"
```
