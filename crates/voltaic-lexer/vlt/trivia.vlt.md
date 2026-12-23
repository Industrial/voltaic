# Trivia

`Trivia` is what sits between tokens and is kept rather than thrown away: a comment, an
attribute or a run of blank lines, with its text and span. The predicates on it recognise
the attributes later stages act on: `@voltaic::opaque`, `@lazy`, `@lazy` on an import,
`@checked`, and `@voltaic::refine`, whose `check = …` argument `refine_check` reads.

```voltaic
import crate::Span

@derive Debug Clone PartialEq Eq
pub data Trivia
  pub kind TriviaKind
  pub text String
  pub span Span

  pub is_opaque : bool
  is_opaque = kind == TriviaKind::Attribute && text.trim () == "voltaic::opaque"

  pub is_lazy : bool
  is_lazy = kind == TriviaKind::Attribute && text.trim () == "lazy"

  pub is_lazy_import : bool
  is_lazy_import = kind == TriviaKind::Attribute && text.trim ().starts_with "lazy "

  pub refine_check : Option (&str)
  refine_check =
    | kind != TriviaKind::Attribute =
      return None
    rest  = (text.trim ().strip_prefix "voltaic::refine")?
    inner = ((rest.strip_prefix '(').and_then (\r -> r.strip_suffix ')'))?
    named = (inner.trim ().strip_prefix "check")?
    value = (named.trim_start ().strip_prefix '=')?
    Some $ value.trim ()

  pub is_checked_contract : bool
  is_checked_contract = kind == TriviaKind::Attribute && text.trim () == "checked"

  pub is_refine_hook : bool
  is_refine_hook = kind == TriviaKind::Attribute && (text.trim () == "voltaic::refine" || text.trim ().starts_with "voltaic::refine(")
```

`Trivia::comment` makes a comment or attribute and `Trivia::blank` a blank-line run.

```voltaic
pub(crate) Trivia::comment : TriviaKind -> String -> Span -> Self
Trivia::comment kind text span = Trivia {
  kind,
  text,
  span,
}

pub(crate) Trivia::blank : Span -> Self
Trivia::blank span = Trivia {
  kind = TriviaKind::BlankLines,
  text = String::new (),
  span,
}
```

`TriviaKind` is the kind of a trivium. `is_doc` is true for the two doc comment kinds.

```voltaic
@derive Debug Clone PartialEq Eq
pub data TriviaKind
  = LineComment
  | DocComment
  | InnerDocComment
  | FencedComment
  | Attribute
  | InnerAttribute
  | BlankLines

  pub is_doc : bool
  is_doc =
    | it is DocComment or InnerDocComment = true
    | _                                     = false
```
