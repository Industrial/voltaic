# The parser state

This file holds `Parser`, the state every grammar rule reads and advances, with the rules
for items, functions, statements and guard ladders as its members, and `parse`, the entry
point over a token slice. The rules for the other constructs are functions over
`&mut Parser` in the sibling files.

```voltaic
@!voltaic::propagate

import voltaic_ast::{Binding, Block, Condition, ConditionOperand, Expr, Fixity, FnDecl, Guard, Ident, Item, Program, SignatureHead, Stmt, TypeExpr, Visibility}
import voltaic_diag::Code
import voltaic_lexer::{Keyword, Span, Token, TokenKind, Trivia, TriviaKind}

import crate::ParseError
import crate::block::{arm_body, block_expr, check_callback_tails, control_flow, else_yields_a_value, fold_cursor_loops, ladder_condition, names_the_retired_if, retired_if, stmt, value_with_else}
import crate::datatype::{data_decl, errors_decl, generalise, retired_template}
import crate::expr::{parse_expr, parse_spine}
import crate::item::{binds_a_value, const_decl, declares_an_operator, extern_block, import_decl, module_decl, operator_decl, own_type_class_block, pattern_synonym, test_decl, type_alias, value_decl, visibility}
import crate::match_rows::{match_rows, one_scrutinee}
import crate::pattern::{head_patterns, pattern_test}
import crate::signature::{TypeStop, capture_type, clause, lend_names, signature_only, signature_receiverless, signature_unsigned, sole_equation_attributes}
import crate::support::{MAX_NESTING, nesting_depth, reserved_prefix_uses, retired_self_uses}
import crate::token::{inline_rust, unbrace}
import crate::type_class::{class_decl, constraints, given_clause, instance_decl, self_receiver}
import crate::where_clause::{ensures_clause, where_predicates}
```

`parse` refuses input that nests brackets past `MAX_NESTING` or uses a reserved
`__vlt_` name or the retired `self` keyword, then runs a `Parser`. `parse_legacy` parses
the older `data` spelling, for `voltaic migrate`.

```voltaic
pub parse : &[Token] -> usize -> Result Program (Vec ParseError)
parse toks src_len =
  deepest = nesting_depth toks
  | deepest > MAX_NESTING =
    message = format! \-> "this input nests brackets {deepest} deep, and the limit is {MAX_NESTING}: deeper than that overflows the parser's stack"
    return Err $ vec! \-> ParseError {
      code = Code::NestingTooDeep,
      message,
      span = (0, 0),
      help = None,
    }
  mut reserved = reserved_prefix_uses toks
  reserved.extend (retired_self_uses toks)
  | !reserved.is_empty () =
    return Err reserved
  .run src_len $ Parser::new toks

pub parse_legacy : &[Token] -> usize -> Result Program (Vec ParseError)
parse_legacy toks src_len =
  mut parser = Parser::new toks
  parser.legacy_data := true
  ~parser.run src_len
```

`Parser` holds the tokens and a position, the errors collected so far, the operator
fixities declared in the file, the type whose members are being parsed, items queued by a
rule to follow the current one, argument labels to check, and the file's units. `run`
parses every item, recovering to the next item after an error so that one run reports
every independent mistake, then checks labels and callback tails and builds the
`Program`. The members below are, in order: items and functions with their signatures and
equations; blocks, statements, guard ladders and their scrutinee; and the token-level
primitives `peek`, `advance`, `check`, `expect` and friends.

```voltaic
pub(crate) data Parser
  toks &'a [Token]
  pos usize
  pub(crate) r#errors (Vec ParseError)
  pub(crate) fixities (std::collections::BTreeMap String (Fixity, u8, String))
  pub(crate) owner (Option String)
  pub(crate) bare_else bool
  pub(crate) legacy_data bool
  pub(crate) implicit_receiver bool
  pub(crate) member_owner (Option String)
  pub(crate) member_params (Vec String)
  pub(crate) queued (Vec Item)
  pub(crate) in_braces bool
  pub(crate) labels (Vec crate::label::LabelUse)
  pub(crate) units crate::unit::UnitTable

  pub(crate) run : mut Self -> usize -> Result Program (Vec ParseError)
  run src_len =
    it.units := crate::unit::UnitTable::scan toks
    items = it.program ()
    | it.r#errors.is_empty () =
      probe = Program {
        items = items.clone (),
        span = (0, src_len),
        trailing = Vec::new (),
        labels = Vec::new (),
        units = Vec::new (),
      }
      it.r#errors.extend (check_callback_tails $ &probe)
      it.r#errors.extend (crate::label::check_labels (items.as_slice ()) (it.labels.as_slice ()))

    | it.r#errors.is_empty () =
      trailing = it.eof_trivia ()
      return Ok (Program {
        items,
        span = (0, src_len),
        trailing,
        labels = crate::label::arg_labels $ it.labels.as_slice (),
        units = it.units.used (),
      })
    Err it.r#errors

  pub(crate) rest : &Self -> &'a [Token]
  rest = &toks[pos.min (toks.len ())..it.toks.len ()]

  program : Vec Item
  program =
    mut items = Vec::new ()
    it.skip_separators ()
    loop
      | !!it.at_eof () =
        break

      | it.item () is Ok found = items.push found
      | it.item () is Err e    =
        it.r#errors.push e
        it.recover_to_item ()
      items.extend (queued.split_off 0)
      it.skip_separators ()
    items

  pub(crate) items_until_dedent : Result (Vec Item) ParseError
  items_until_dedent =
    mut items = Vec::new ()
    loop
      it.skip_separators ()
      | it.check (&TokenKind::Dedent) || it.at_eof () =
        break

      | it.item () is Ok found = items.push found
      | it.item () is Err e    =
        it.r#errors.push e
        it.recover_to_item ()
      items.extend (queued.split_off 0)
    (it.expect (&TokenKind::Dedent) "expected the module body to end")?
    Ok items

  pub(crate) item : &mut Self -> Result Item ParseError
  item =
    leading = it.peek_leading ()
    start   = it.peek_span ().0
    marker  = visibility it
    | it.check (&TokenKind::Kw Keyword::Data) || it.check (&TokenKind::Kw Keyword::Newtype) || it.check (&TokenKind::Kw Keyword::Union) =
      decl = data_decl it leading start marker
      (it.newline_with_trailing "expected a line break after the declaration")?
      return Ok $ Item::Data decl

    | it.check (&TokenKind::Kw Keyword::Type) =
      alias = type_alias it leading start marker
      (it.newline_with_trailing "expected a line break after the alias")?
      return Ok $ Item::Type alias

    | it.check (&TokenKind::Kw Keyword::Const) || it.check (&TokenKind::Kw Keyword::Static) =
      decl = const_decl it leading start marker
      (it.newline_with_trailing "expected a line break after the binding")?
      return Ok $ Item::Const decl

    | it.check (&TokenKind::Kw Keyword::Import) =
      decl = import_decl it leading start marker
      (it.newline_with_trailing "expected a line break after the import")?
      return Ok $ Item::Import decl

    | it.check (&TokenKind::Kw Keyword::Module) =
      decl = module_decl it leading start marker
      (it.newline_with_trailing "expected a line break after the module")?
      return Ok $ Item::Module decl

    | it.check (&TokenKind::Kw Keyword::Test) =
      decl = test_decl it leading start
      (it.newline_with_trailing "expected a line break after the test")?
      return Ok $ Item::Test decl

    | it.check (&TokenKind::Kw Keyword::Rust) =
      block = inline_rust it leading start
      (it.newline_with_trailing "expected a line break after the inline Rust")?
      return Ok $ Item::InlineRust block
    word_is_pattern =
      | &it.peek ().kind is TokenKind::Ident text = text == "pattern"
      | _                                           = false
    names_a_constructor = (it.peek_at 1).is_some_and (\t ->
      | &t.kind is TokenKind::Ident next = next.chars ().next ().is_some_and char::is_uppercase
      | _                                = false)
    | word_is_pattern && names_a_constructor =
      decl = pattern_synonym it leading start
      return Ok $ Item::PatternSynonym decl

    | declares_an_operator it =
      decl = operator_decl it leading start
      return Ok $ Item::OperatorDecl decl

    | crate::unit::declares_a_unit it =
      return ~crate::unit::unit_item it leading start marker

    | it.check (&TokenKind::Kw Keyword::Deriving) =
      retired = retired_template it
      it.skip_separators ()
      | it.at_eof () =
        return Err retired
      it.r#errors.push retired
      return ~it.item ()

    | it.check (&TokenKind::Kw Keyword::Extern) =
      block = extern_block it leading start
      return Ok $ Item::Extern block

    | it.check (&TokenKind::Kw Keyword::Errors) =
      decl = errors_decl it leading start marker
      (it.newline_with_trailing "expected a line break after the declaration")?
      return Ok $ Item::Errors decl
    is_unsafe = it.check (&TokenKind::Kw Keyword::Unsafe) && (it.peek_at 1).is_some_and (\t -> t.kind == TokenKind::Kw Keyword::Class || t.kind == TokenKind::Kw Keyword::Instance)
    | is_unsafe = it.advance ()

    | it.check (&TokenKind::Kw Keyword::Class) =
      mut decl = class_decl it leading start marker
      decl.is_unsafe := is_unsafe
      (it.newline_with_trailing "expected a line break after the class")?
      return Ok $ Item::Class decl

    | it.check (&TokenKind::Kw Keyword::Instance) =
      mut decl = instance_decl it leading start
      decl.is_unsafe := is_unsafe
      (it.newline_with_trailing "expected a line break after the instance")?
      return Ok $ Item::Instance decl

    | own_type_class_block it is Some refused =
      loop
        | it.check (&TokenKind::Newline) || it.at_eof () =
          break
        it.advance ()
      return Err refused

    | binds_a_value it =
      decl = (value_decl it leading start marker)?
      (it.newline_with_trailing "expected a line break after the value")?
      return Ok $ Item::Const decl
    mut decl = it.function (&[])
    decl.leading := leading
    decl.visibility := marker
    decl.span := (start, decl.span.1)
    Ok $ Item::Fn decl

  pub(crate) function : &[String] -> Result FnDecl ParseError
  function reserved =
    leading     = it.peek_leading ()
    start       = it.peek_span ().0
    owner_local = it.owner_path ()
    | owner_local.is_some () =
      it.advance ()
      it.advance ()
    owner := owner_local.as_ref ().map (\o -> o.text.clone ())
    | !it.signed () =
      name      = it.peeked_name "expected a name to begin a declaration"
      mut found = ~it.unsigned_equations name leading start reserved false
      owner := None
      | &mut found is Ok decl =
        decl.owner := owner_local
      return found
    name     = it.ident "expected a name to begin a declaration"
    mut head = it.signature_head (&name)
    self_receiver $ &mut head
    found = ~it.equations (name.clone ()) leading start (&head) reserved true
    owner := None
    mut decl = found?
    decl.owner := owner_local
    | decl.clauses.is_empty () =
      message = format! \-> "`{name.text}` has a signature and no equations; write its body, or delete the signature and let it be inferred"
      return Err $ ParseError::r#with Code::EmptyBody message name.span
    Ok decl

  pub(crate) where_function : Result FnDecl ParseError
  where_function =
    leading = it.peek_leading ()
    start   = it.peek_span ().0
    | !it.signed () =
      name = it.peeked_name "expected a name to begin a declaration"
      return ~it.unsigned_equations name leading start (&[]) true
    name = it.ident "expected a name to begin a declaration"
    head = it.signature_head (&name)
    ~it.equations name leading start (&head) (&[]) true

  pub(crate) owner_path : &Self -> Option Ident
  owner_path =
    TokenKind::Ident text = &it.peek ().kind else return None
    | !text.chars ().next ().is_some_and char::is_uppercase =
      return None

    | !(it.peek_at 1).is_some_and (\t -> t.kind == TokenKind::ColonColon || t.kind == TokenKind::Dot && !t.ws_before) =
      return None
    named =
      | (it.peek_at 2).map (\t -> &t.kind) is Some (TokenKind::Ident _) = true
      | _                                                                 = false
    | !named =
      return None

    | (it.peek_at 3).is_some_and (\t -> t.kind == TokenKind::ColonColon || t.kind == TokenKind::Dot && !t.ws_before) =
      return None
    Some (Ident {
      text = text.clone (),
      span = it.peek_span (),
    })

  pub(crate) skip_owner : &mut Self -> &str -> ()
  skip_owner name =
    Some owner_local = owner.clone () else return ()
    named =
      | &it.peek ().kind is TokenKind::Ident text = text == &owner_local
      | _                                           = false
    | !named || !(it.peek_at 1).is_some_and (\t -> t.kind == TokenKind::ColonColon || t.kind == TokenKind::Dot && !t.ws_before) =
      return ()

    | (it.peek_at 2).is_some_and (\t -> t.kind == TokenKind::Ident (name.to_string ())) =
      it.advance ()
      it.advance ()
    ()

  pub(crate) check_type_name : bool
  check_type_name =
    | &it.peek ().kind is TokenKind::Ident text = text.chars ().next ().is_some_and char::is_uppercase
    | _                                           = false

  pub(crate) signed : &Self -> bool
  signed =
    | &it.peek ().kind is TokenKind::Ident _ = (it.peek_at 1).is_some_and (\t -> t.kind == TokenKind::Colon)
    | _                                        = true

  pub(crate) peeked_name : &Self -> &str -> Result Ident ParseError
  peeked_name message =
    | &it.peek ().kind is TokenKind::Ident text = Ok (Ident {
      text = text.clone (),
      span = it.peek_span (),
    })
    | _                                           = Err $ ParseError::r#with Code::ExpectedName (message.to_string ()) (it.peek_span ())

  pub(crate) signature_head : &Ident -> Result SignatureHead ParseError
  signature_head name =
    binds_on_this_line = it.check (&TokenKind::Eq) && (it.peek_at 1).is_some_and (\t -> t.kind != TokenKind::Newline)
    | binds_on_this_line =
      message = format! \-> "a module-scope binding needs `const` or `static` and a type: `const {name.text} : T = …`. Rust forbids `let` at module scope, and doc 03 §13.4 corrects doc 01 §4.3 accordingly"
      return Err $ ParseError::r#with Code::ModuleScopeBinding message name.span
    (it.expect (&TokenKind::Colon) "expected `:` after the name, to begin the signature")?
    binder = given_clause it
    bounds =
      | binder.is_some () = Vec::new ()
      | _                 = constraints it
    is_const   = it.eat_keyword Keyword::Const
    is_async   = it.eat_keyword Keyword::Async
    is_unsafe  = it.eat_keyword Keyword::Unsafe
    abi        = it.signature_abi ()
    spine      = parse_spine it
    ensures    = (ensures_clause it)?
    predicates = where_predicates it
    (it.newline_with_trailing "expected a line break after the signature")?
    Ok (SignatureHead {
      types = spine,
      bounds,
      r#given = binder,
      predicates,
      ensures,
      is_const,
      is_async,
      is_unsafe,
      abi,
    })

  pub(crate) signature_abi : &mut Self -> Result (Option String) ParseError
  signature_abi =
    | !it.eat_keyword Keyword::Extern =
      return Ok None
    abi =
      | &it.peek ().kind is TokenKind::Str { raw, .. } = unbrace raw
      | _                                                =
        return Err $ ParseError::expected "expected an ABI string after `extern`, as in `extern \"C\"`" (it.peek_span ())
    it.advance ()
    Ok $ Some abi

  pub(crate) equations : &mut Self -> Ident -> Vec Trivia -> usize -> &SignatureHead -> &[String] -> bool -> Result FnDecl ParseError
  equations name leading start head reserved ends_on_a_new_name =
    spine       = &head.types
    bounds      = &head.bounds
    mut clauses = Vec::new ()
    mut ranges  = Vec::new ()
    mut sig     = None
    loop
      it.skip_owner (&name.text)
      is_equation =
        | &it.peek ().kind is TokenKind::Ident _ = !(it.peek_at 1).is_some_and (\t -> t.kind == TokenKind::Colon)
        | _                                        = false
      | !is_equation =
        break

      | declares_an_operator it =
        break
      same_name =
        | &it.peek ().kind is TokenKind::Ident text && text == &name.text = true
        | _                                                                 = false
      | ends_on_a_new_name && !same_name =
        break
      equation_leading = it.peek_leading ()
      again            = it.ident "expected the equation to repeat the name"
      | again.text != name.text =
        message = format! \-> "this equation defines `{again.text}`, but the signature above it is for `{name.text}`"
        return Err $ ParseError::r#with Code::ExpectedName message again.span
      from         = it.position ()
      headed       = head_patterns it
      row          = headed.0
      span         = (again.span.0, it.prev_span ().1)
      built        = signature_receiverless implicit_receiver spine (&row) span
      returns_unit = built.returns_unit ()
      | sig.is_none () =
        sig := Some built
      mut equation = clause row (&name) returns_unit it
      equation.leading := equation_leading
      equation.refinements := headed.1
      clauses.push equation
      ranges.push (from, it.position ())
      it.skip_separators ()
    (sole_equation_attributes $ &clauses)?
    (crate::unit::unit_variables it spine)?
    mut settled = sig.unwrap_or_else (\-> signature_only spine (name.span.0, it.prev_span ().1))
    lend_names (&mut settled) (&clauses) (&ranges) it
    settled.r#given := head.r#given.clone ()
    settled.predicates := head.predicates.clone ()
    settled.ensures := head.ensures.clone ().map Box::new
    generalise (&mut settled) bounds reserved
    settled.is_const := head.is_const
    settled.is_async := head.is_async
    settled.is_unsafe := head.is_unsafe
    settled.abi := head.abi.clone ()
    end      = it.prev_span ().1
    trailing = clauses.last ().and_then (\c -> c.trailing.clone ())
    Ok (FnDecl {
      name,
      owner = None,
      sig = settled,
      clauses,
      visibility = Visibility::Private,
      span = (start, end),
      leading,
      trailing,
      member = false,
      class_block = None,
    })

  pub(crate) unsigned_equations : &mut Self -> Ident -> Vec Trivia -> usize -> &[String] -> bool -> Result FnDecl ParseError
  unsigned_equations name leading start reserved ends_on_a_new_name =
    | it.check (&TokenKind::Eq) && (it.peek_at 1).is_some_and (\t -> t.kind != TokenKind::Newline) =
      message = format! \-> "a module-scope binding needs `const` or `static` and a type: `const {name.text} : T = …`. Rust forbids `let` at module scope, and doc 03 §13.4 corrects doc 01 §4.3 accordingly"
      return Err $ ParseError::r#with Code::ModuleScopeBinding message name.span
    mut clauses = Vec::new ()
    mut ranges  = Vec::new ()
    mut sig     = None
    loop
      it.skip_owner (&name.text)
      is_equation =
        | &it.peek ().kind is TokenKind::Ident _ = !(it.peek_at 1).is_some_and (\t -> t.kind == TokenKind::Colon)
        | _                                        = false
      | !is_equation =
        break

      | declares_an_operator it =
        break
      same_name =
        | &it.peek ().kind is TokenKind::Ident text && text == &name.text = true
        | _                                                                 = false
      | !same_name && (ends_on_a_new_name || !clauses.is_empty ()) =
        break
      equation_leading =
        | clauses.is_empty () = Vec::new ()
        | _                   = it.peek_leading ()
      again = it.ident "expected the equation to repeat the name"
      | again.text != name.text =
        message = format! \-> "this equation defines `{again.text}`, but the one above it defines `{name.text}`"
        return Err $ ParseError::r#with Code::ExpectedName message again.span
      from   = it.position ()
      headed = head_patterns it
      row    = headed.0
      | it.check (&TokenKind::Eq) && (it.peek_at 1).is_some_and (\t -> t.kind != TokenKind::Newline) && row.is_empty () && it.owner.is_none () =
        message = format! \-> "a module-scope binding needs `const` or `static` and a type: `const {name.text} : T = …`. Rust forbids `let` at module scope, and doc 03 §13.4 corrects doc 01 §4.3 accordingly"
        return Err $ ParseError::r#with Code::ModuleScopeBinding message again.span
      built = signature_unsigned (&row) (again.span.0, it.prev_span ().1)
      | sig.is_none () =
        sig := Some built
      mut equation = clause row (&name) false it
      equation.leading := equation_leading
      equation.refinements := headed.1
      clauses.push equation
      ranges.push (from, it.position ())
      it.skip_separators ()
    mut settled = sig.unwrap_or_else (\-> signature_unsigned (&[]) (name.span.0, it.prev_span ().1))
    lend_names (&mut settled) (&clauses) (&ranges) it
    generalise (&mut settled) (&[]) reserved
    end      = it.prev_span ().1
    trailing = clauses.last ().and_then (\c -> c.trailing.clone ())
    Ok (FnDecl {
      name,
      owner = None,
      sig = settled,
      clauses,
      visibility = Visibility::Private,
      span = (start, end),
      leading,
      trailing,
      member = false,
      class_block = None,
    })

  pub(crate) statements : Result Block ParseError
  statements =
    start     = it.peek_span ().0
    mut stmts = Vec::new ()
    loop
      it.skip_separators ()
      | it.check (&TokenKind::Dedent) || it.at_eof () || it.check (&TokenKind::Kw Keyword::Where) =
        break

      | stmt it is Ok found = stmts.push found
      | stmt it is Err e    =
        it.r#errors.push e
        it.recover_to_stmt ()
    stmts := fold_cursor_loops stmts it
    end = it.prev_span ().1
    | !it.check (&TokenKind::Kw Keyword::Where) = it.expect (&TokenKind::Dedent) "expected the body to end"

    | stmts.is_empty () && it.r#errors.is_empty () =
      return Err $ ParseError::r#with Code::EmptyBody "a declaration body must contain at least one statement" (start, start)
    Ok (Block {
      stmts,
      span = (start, end),
    })

  pub(crate) indented_block : Code -> &str -> Result Block ParseError
  indented_block code message =
    (it.expect_with code (&TokenKind::Indent) message)?
    ~it.statements ()

  pub(crate) statement_block : &str -> Result Block ParseError
  statement_block message =
    opening   = it.newline_with_trailing "expected a line break before the body"
    mut block = it.indented_block Code::EmptyBody message
    | opening is Some comment && !block.stmts.is_empty () = block.stmts[0].leading.insert 0 comment
    Ok block

  pub(crate) at_statement_end : bool
  at_statement_end = it.check (&TokenKind::Newline) || it.check (&TokenKind::Dedent) || it.at_eof ()

  pub(crate) inline_body : &mut Self -> Result Block ParseError
  inline_body =
    start = it.peek_span ().0
    value = parse_expr it 0
    end   = it.prev_span ().1
    only = Stmt {
      expr = value,
      span = (start, end),
      leading = Vec::new (),
      trailing = None,
    }
    Ok (Block {
      stmts = vec! \-> only,
      span = (start, end),
    })

  pub(crate) opens_a_guard_list : bool
  opens_a_guard_list = it.check (&TokenKind::Newline) && (it.peek_at 1).is_some_and (\t -> t.kind == TokenKind::Indent) && (it.peek_at 2).is_some_and (\t -> t.kind == TokenKind::Or)

  pub(crate) guards : Result (Vec Guard) ParseError
  guards =
    mut rows = Vec::new ()
    loop
      it.skip_separators ()
      | !it.check (&TokenKind::Or) =
        break
      start = it.peek_span ().0
      it.advance ()
      | it.names_the_retired_catch_all () =
        message = "`otherwise` is no longer the catch-all arm of a guard ladder".to_string ()
        return Err $ ParseError::with_help Code::RetiredSpelling message "write `_`, which is the same wildcard a pattern row and a parameter pattern use. Row 99 wave 2 deleted the keyword: one spelling for one meaning" (it.peek_span ())
      cond =
        | it.is_wildcard () =
          it.advance ()
          None
        | _                   = Some $ ladder_condition it
      (it.expect (&TokenKind::Eq) "expected `=` after a guard's condition")?
      body =
        | it.check (&TokenKind::Newline) =
          opened   = it.peek_span ().0
          indented = block_expr it None opened
          it.one_statement indented opened
        | _                                = it.inline_body ()
      (it.newline_with_trailing "expected a line break after a guard's body")?
      rows.push (Guard {
        condition = cond,
        body,
        span = (start, it.prev_span ().1),
      })
    debug_assert! \-> !rows.is_empty () \-> "`opens_a_guard_list` guarantees a first `|`"
    Ok rows

  tests_on_equals =
    mut depth : i32 = 0
    mut i           = 0
    mut equals      = 0
    loop
      Some tok = it.peek_at i else break
      | &tok.kind is TokenKind::Kw (Keyword::Is) && depth == 0                                      =
        return false
      | &tok.kind is TokenKind::Eq && depth == 0                                                    =
        equals += 1
      | &tok.kind is TokenKind::Comma && depth == 0                                                 =
        break
      | &tok.kind is TokenKind::LParen or TokenKind::LBracket or TokenKind::LBrace                  =
        depth += 1
      | &tok.kind is TokenKind::RParen or TokenKind::RBracket or TokenKind::RBrace                  =
        depth -= 1
      | &tok.kind is TokenKind::Newline or TokenKind::Indent or TokenKind::Dedent or TokenKind::Eof =
        break
      | _                                                                                           = ()
      i += 1
    equals > 1

  pub(crate) is_wildcard : bool
  is_wildcard =
    | &it.peek ().kind is TokenKind::Ident text && text == "_" = true
    | _                                                          = false

  pub(crate) names_the_retired_catch_all : &Self -> bool
  names_the_retired_catch_all =
    | !(it.peek_at 1).is_some_and (\t -> t.kind == TokenKind::Eq) =
      return false

    | &it.peek ().kind is TokenKind::Ident text && text == "otherwise" = true
    | _                                                                  = false

  pub(crate) try_draw : Result (Option Expr) ParseError
  try_draw =
    | !it.check (&TokenKind::Kw Keyword::With) =
      return Ok None
    start = it.peek_span ().0
    it.advance ()
    name = it.ident "expected a name after `with`"
    (it.expect (&TokenKind::Eq) "expected `=` after a `with` binder — doc 30 §3.3")?
    value = Box::new $ parse_expr it 0
    Ok $ Some $ Expr::Draw {
      name,
      value,
      span = (start, it.prev_span ().1),
    }

  pub(crate) try_binding : &mut Self -> Result (Option Binding) ParseError
  try_binding =
    is_mut = it.check (&TokenKind::Kw Keyword::Mut)
    | !is_mut && !it.looks_like_a_binding () =
      return Ok None
    start = it.peek_span ().0
    | is_mut = it.advance ()
    bound = pattern_test it
    ty =
      | it.check (&TokenKind::Colon) =
        it.advance ()
        Some $ it.type_expr "expected a type after `:`"
      | _                              = None
    (it.expect (&TokenKind::Eq) "expected `=` in a binding")?
    valued = bound.is_irrefutable () && !it.opens_a_guard_list () && else_yields_a_value it
    value =
      | valued = (value_with_else it)?
      | _      = it.value_or_ladder ()
    fallback = it.else_tail ()
    Ok $ Some $ Binding {
      pattern = bound,
      ty,
      value,
      is_mut,
      r#otherwise = fallback,
      span = (start, it.prev_span ().1),
    }

  pub(crate) else_tail : Result (Option Block) ParseError
  else_tail =
    | !it.check (&TokenKind::Kw Keyword::Else) =
      return Ok None
    it.advance ()
    | it.check (&TokenKind::Newline) =
      return (it.statement_block "expected an indented `else` body after the binding").map Some
    start = it.peek_span ().0
    | it.check (&TokenKind::Kw Keyword::Return) =
      it.advance ()
      value =
        | it.at_statement_end () = None
        | _                        = Some $ Box::new $ parse_expr it 0
      return Ok $ Some $ it.one_statement (Expr::Return {
        value,
        span = (start, it.prev_span ().1),
      }) start

    | (control_flow it)? is Some diverging =
      return Ok $ Some $ it.one_statement diverging start
    it.inline_body ().map Some

  pub(crate) one_statement : Expr -> usize -> Block
  one_statement expr start =
    end = it.prev_span ().1
    only = Stmt {
      expr,
      span = (start, end),
      leading = Vec::new (),
      trailing = None,
    }
    Block {
      stmts = vec! \-> only,
      span = (start, end),
    }

  pub(crate) value_or_ladder : &mut Self -> Result Expr ParseError
  value_or_ladder =
    | names_the_retired_if it =
      return Err $ retired_if it

    | !it.opens_a_guard_list () =
      outer = bare_else
      bare_else := true
      parsed = ~parse_expr it 0
      bare_else := outer
      return parsed
    it.advance ()
    it.advance ()
    found = it.ladder_from (it.peek_leading ())
    it.skip_separators ()
    | !it.check (&TokenKind::Comma) = (it.expect (&TokenKind::Dedent) "expected the ladder to end")?
    Ok found

  pub(crate) ladder : Result Expr ParseError
  ladder = ~it.ladder_from (Vec::new ())

  ladder_from : &mut Self -> Vec Trivia -> Result Expr ParseError
  ladder_from first =
    mut rows : Vec (Option Condition, Block, usize, Vec Trivia) = Vec::new ()
    mut heads : Vec (Option (Vec TokenKind)) = Vec::new ()
    mut opening = Some first
    loop
      leading =
        | opening.take () is Some held = held
        | _                            = it.peek_leading ()
      start = it.peek_span ().0
      (it.expect (&TokenKind::Or) "expected `|` to open a ladder row")?
      head_at = pos
      | it.tests_on_equals () =
        return Err $ ParseError::r#with Code::ExpectedToken ("a pattern test is written `scrutinee is pattern` — plan 60 moved it off `=`, which now means definition and nothing else".to_string ()) (it.peek_span ())

      | it.names_the_retired_catch_all () =
        message = "`otherwise` is no longer the catch-all arm of a guard ladder".to_string ()
        return Err $ ParseError::with_help Code::RetiredSpelling message "write `_`, which is the same wildcard a pattern row and a parameter pattern use. Row 99 wave 2 deleted the keyword: one spelling for one meaning" (it.peek_span ())
      cond =
        | it.is_wildcard () =
          it.advance ()
          None
        | _                   = Some $ ladder_condition it
      heads.push (it.scrutinee_tokens head_at (&cond))
      closes = cond.is_none ()
      (it.expect (&TokenKind::Eq) "expected `=` after a ladder row's condition")?
      inline = !it.check (&TokenKind::Newline)
      mut body =
        | inline =
          opened  = it.peek_span ().0
          written = arm_body it
          | written is Expr::Block { label = None, body = exit, .. } = exit
          | written is other                                         = it.one_statement other opened
        | _      = it.statement_block "expected an indented ladder row"
      skip =
        | it.check (&TokenKind::Newline) = 1
        | _                                = 0
      follows = !closes && (skip == 1 || !inline) && (it.peek_at skip).is_some_and (\t -> t.kind == TokenKind::Or && !t.leading.iter ().any (\l -> l.kind == TriviaKind::BlankLines))
      | follows && inline && it.peek ().trailing.is_some () && body.stmts.len () == 1 =
        body.stmts[0].trailing := it.peek ().trailing.clone ()
      rows.push (cond, body, start, leading)
      | !follows =
        break

      | skip == 1 = it.advance ()
    end = it.prev_span ().1
    | one_scrutinee (&heads) $ &rows =
      return Ok $ match_rows rows end
    mut fallback : Option Block = None
    mut chained : Option Expr   = None
    mut each = rows.into_iter ().enumerate ().rev ()
    loop
      Some pair = each.next () else break
      at  = pair.0
      row = pair.1
      Some cond = row.0 else
        | at == 0 =
          return Err $ ParseError::r#with Code::ExpectedToken ("a ladder needs a row with a condition before its `_` row".to_string ()) (row.2, row.2 + 1)
        fallback := Some row.1
        continue
      built = Expr::If {
        condition = cond,
        then_block = row.1,
        r#otherwise = fallback.take (),
        span = (row.2, end),
      }
      | at == 0 =
        chained := Some built
        break
      only = Stmt {
        expr = built,
        span = (row.2, end),
        leading = row.3,
        trailing = None,
      }
      fallback := Some $ Block {
        stmts = vec! \-> only,
        span = (row.2, end),
      }
    Ok $ chained.expect "the first row has a condition, so the fold ends on an `if`"

  scrutinee_tokens : usize -> &Option Condition -> Option (Vec TokenKind)
  scrutinee_tokens from cond =
    Some held = cond else return None
    Some (ConditionOperand::Pattern { .. }) = held.operands.first () else return None
    mut depth : i32 = 0
    mut i           = from
    mut kinds       = Vec::new ()
    loop
      | i >= toks.len () =
        return None
      kind = &toks[i].kind
      | kind is TokenKind::Kw (Keyword::Is) && depth == 0                     =
        return Some kinds
      | kind is TokenKind::LParen or TokenKind::LBracket or TokenKind::LBrace =
        depth += 1
      | kind is TokenKind::RParen or TokenKind::RBracket or TokenKind::RBrace =
        depth -= 1
      | _                                                                     = ()
      kinds.push (kind.clone ())
      i += 1

  looks_like_a_binding =
    | &it.peek ().kind is TokenKind::Ident _                                         =
      opener =
        | it.peek_at 1 is Some next =
          | next.kind is TokenKind::Eq or TokenKind::Colon or TokenKind::LBrace = true
          | _                                                                   = false
        | _                           = false
      (opener || it.reaches_an_else_tail ()) && it.reaches_a_binding_eq ()
    | &it.peek ().kind is TokenKind::LParen or TokenKind::LBracket or TokenKind::Shl = it.reaches_a_binding_eq ()
    | _                                                                                = false

  pub(crate) reaches_an_else_tail : bool
  reaches_an_else_tail =
    mut depth : i32 = 0
    mut i           = 0
    mut past_eq     = false
    loop
      Some tok = it.peek_at i else break
      | &tok.kind is TokenKind::Eq && depth == 0                                                =
        past_eq := true
      | &tok.kind is TokenKind::Kw (Keyword::Else) && depth == 0 && past_eq                     =
        return true
      | &tok.kind is TokenKind::LParen or TokenKind::LBracket or TokenKind::LBrace              =
        depth += 1
      | &tok.kind is TokenKind::RParen or TokenKind::RBracket or TokenKind::RBrace              =
        depth -= 1
        | depth < 0 =
          return false
      | &tok.kind is TokenKind::Eof                                                             =
        return false
      | &tok.kind is TokenKind::Newline or TokenKind::Indent or TokenKind::Dedent && depth == 0 =
        return false
      | _                                                                                       = ()
      i += 1
    false

  pub(crate) reaches_a_binding_eq : bool
  reaches_a_binding_eq =
    mut depth : i32 = 0
    mut i           = 0
    loop
      Some tok = it.peek_at i else break
      | &tok.kind is TokenKind::Eq && depth == 0                                                =
        return true
      | &tok.kind is TokenKind::LParen or TokenKind::LBracket or TokenKind::LBrace              =
        depth += 1
      | &tok.kind is TokenKind::RParen or TokenKind::RBracket or TokenKind::RBrace              =
        depth -= 1
        | depth < 0 =
          return false
      | &tok.kind is TokenKind::Eof                                                             =
        return false
      | &tok.kind is TokenKind::Newline or TokenKind::Indent or TokenKind::Dedent && depth == 0 =
        return false
      | _                                                                                       = ()
      i += 1
    false

  pub(crate) type_expr : &mut Self -> &str -> Result TypeExpr ParseError
  type_expr message = ~capture_type it message TypeStop::Greedy

  pub(crate) peek : &Self -> &'a Token
  peek = (toks.get pos).unwrap_or_else (\-> toks.last ().expect "the token stream always contains at least Eof")

  pub(crate) peek_at : &Self -> usize -> Option (&'a Token)
  peek_at n = ~toks.get (pos + n)

  pub(crate) peek_span : Span
  peek_span = it.peek ().span

  pub(crate) starts_a_line : bool
  starts_a_line =
    | pos == 0                                                                                 = true
    | &toks[pos - 1].kind is TokenKind::Newline or TokenKind::Indent or TokenKind::Dedent = true
    | _                                                                                             = false

  pub(crate) declares_data : &str -> bool
  declares_data name = (toks.windows 2).any (\pair -> (pair[0].kind == TokenKind::Kw Keyword::Data || pair[0].kind == TokenKind::Kw Keyword::Newtype) && pair[1].kind == TokenKind::Ident (name.to_string ()))

  pub(crate) mentions_within : &str -> Span -> usize
  mentions_within name within = (toks.iter ().filter (\t -> t.span.0 >= within.0 && t.span.1 <= within.1 && t.kind == TokenKind::Ident (name.to_string ()))).count ()

  pub(crate) rebound_first : &str -> Span -> bool
  rebound_first name within =
    wanted = TokenKind::Ident $ name.to_string ()
    Some at = toks.iter ().position (\t -> t.span.0 >= within.0 && t.span.1 <= within.1 && t.kind == wanted) else return true
    after_mut = at > 0 && toks[at - 1].kind == TokenKind::Kw Keyword::Mut
    before_eq = (toks.get (at + 1)).is_some_and (\t -> t.kind == TokenKind::Eq)
    after_mut || before_eq

  pub(crate) peek_leading : Vec Trivia
  peek_leading = it.peek ().leading.clone ()

  pub(crate) prev_span : Span
  prev_span =
    | pos == 0 =
      return (0, 0)
    toks[pos - 1].span

  pub(crate) at_eof : bool
  at_eof =
    | it.peek ().kind is TokenKind::Eof = true
    | _                                   = false

  pub(crate) check : &TokenKind -> bool
  check kind = &it.peek ().kind == kind

  pub(crate) advance : ()
  advance =
    | !it.at_eof () =
      pos += 1
    ()

  pub(crate) expect : &TokenKind -> &str -> Result () ParseError
  expect kind message = ~it.expect_with Code::ExpectedToken kind message

  pub(crate) expect_with : Code -> &TokenKind -> &str -> Result () ParseError
  expect_with code kind message =
    | it.check kind =
      it.advance ()
      return Ok ()
    Err $ ParseError::r#with code message (it.peek_span ())

  pub(crate) eat_keyword : Keyword -> bool
  eat_keyword kw =
    | it.check (&TokenKind::Kw kw) =
      it.advance ()
      return true
    false

  pub(crate) mentions : &str -> (usize, usize) -> bool
  mentions name range =
    mut i = range.0
    loop
      | !(i < range.1 && i < toks.len ()) =
        break

      | &toks[i].kind is TokenKind::Ident text && text == name =
        return true
      i += 1
    false

  pub(crate) position : usize
  position = pos

  pub(crate) rewind : usize -> ()
  rewind mark =
    pos := mark
    ()

  pub(crate) try_ident : &mut Self -> Option Ident
  try_ident =
    | &it.peek ().kind is TokenKind::Ident text =
      found = Ident {
        text = text.clone (),
        span = it.peek_span (),
      }
      it.advance ()
      return Some found
    None

  pub(crate) ident : &mut Self -> &str -> Result Ident ParseError
  ident message =
    | &it.peek ().kind is TokenKind::Ident text =
      found = Ident {
        text = text.clone (),
        span = it.peek_span (),
      }
      it.advance ()
      return Ok found
    Err $ ParseError::r#with Code::ExpectedName message (it.peek_span ())

  pub(crate) newline_with_trailing : &str -> Result (Option Trivia) ParseError
  newline_with_trailing message =
    | it.check (&TokenKind::Newline) =
      trailing = it.peek ().trailing.clone ()
      it.advance ()
      return Ok trailing

    | it.at_eof () || it.check (&TokenKind::Dedent) || it.just_dedented () =
      return Ok None
    Err $ ParseError::expected message (it.peek_span ())

  pub(crate) just_dedented : bool
  just_dedented = ((pos.checked_sub 1).and_then (\i -> toks.get i)).is_some_and (\t -> t.kind == TokenKind::Dedent)

  pub(crate) skip_separators : ()
  skip_separators =
    loop
      | !it.check (&TokenKind::Newline) =
        break
      it.advance ()
    ()

  pub(crate) skip_layout : ()
  skip_layout =
    loop
      | !(it.check (&TokenKind::Newline) || it.check (&TokenKind::Indent) || it.check (&TokenKind::Dedent)) =
        break
      it.advance ()
    ()

  eof_trivia : Vec Trivia
  eof_trivia =
    Some last = toks.last () else return Vec::new ()
    ends =
      | last.kind is TokenKind::Eof = true
      | _                           = false
    | !ends =
      return Vec::new ()
    last.leading.clone ()

  recover_to_item =
    mut depth : usize = 0
    mut running       = true
    loop
      | !running =
        break

      | &it.peek ().kind is TokenKind::Eof                   =
        running := false
      | &it.peek ().kind is TokenKind::Indent                =
        depth += 1
        it.advance ()
      | &it.peek ().kind is TokenKind::Dedent                =
        depth := depth.saturating_sub 1
        it.advance ()
      | &it.peek ().kind is TokenKind::Ident _ && depth == 0 =
        running := false
      | _                                                      = it.advance ()
    ()

  recover_to_stmt =
    mut depth : usize = 0
    mut running       = true
    loop
      | !running =
        break

      | &it.peek ().kind is TokenKind::Eof                   =
        running := false
      | &it.peek ().kind is TokenKind::Newline && depth == 0 =
        it.advance ()
        running := false
      | &it.peek ().kind is TokenKind::Dedent && depth == 0  =
        running := false
      | &it.peek ().kind is TokenKind::Indent                =
        depth += 1
        it.advance ()
      | &it.peek ().kind is TokenKind::Dedent                =
        depth := depth.saturating_sub 1
        it.advance ()
      | _                                                      = it.advance ()
    ()
```

`Parser::new` starts at the first token with nothing declared.

```voltaic
pub(crate) Parser::new : &'a [Token] -> Self
Parser::new toks = Parser {
  toks,
  pos = 0,
  r#errors = Vec::new (),
  fixities = std::collections::BTreeMap::new (),
  owner = None,
  bare_else = false,
  legacy_data = false,
  implicit_receiver = false,
  member_owner = None,
  member_params = Vec::new (),
  queued = Vec::new (),
  in_braces = false,
  labels = Vec::new (),
  units = crate::unit::UnitTable::default (),
}
```
