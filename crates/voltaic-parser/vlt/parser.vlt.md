# The parser state

This file holds `Parser`, the state every grammar rule reads and advances, with the rules
for items, functions, statements and guard ladders as its members. `parse`, the entry
point over a token slice, is in [`support`](support.vlt.md). The rules for the other
constructs are functions over `&mut Parser` in the sibling files.

```voltaic
import voltaic_ast.{Binding, Block, Condition, ConditionOperand, Expr, Fixity, FnDecl, Guard, Ident, Item, Program, SignatureHead, Stmt, TypeExpr, Visibility}
import voltaic_diag.Code
import voltaic_lexer.{Keyword, Span, Token, TokenKind, Trivia, TriviaKind}

import crate.ParseError
import crate.block.{arm_body, block_expr, check_callback_tails, control_flow, else_yields_a_value, fold_cursor_loops, ladder_condition, names_the_retired_if, retired_if, stmt, value_with_else}
import crate.datatype.{data_decl, errors_decl, generalise, retired_template}
import crate.expr.{parse_expr, parse_spine}
import crate.item.{binds_a_value, const_decl, declares_an_operator, extern_block, foreign_class_block, import_decl, module_decl, operator_decl, own_type_class_block, pattern_synonym, test_decl, type_alias, value_decl, visibility}
import crate.match_rows.{match_rows, one_scrutinee}
import crate.pattern.{head_patterns, pattern_test}
import crate.signature.{TypeStop, capture_type, clause, field_arrow, lend_names, signature_only, signature_receiverless, signature_unsigned, sole_equation_attributes}
import crate.token.{inline_rust, unbrace}
import crate.type_class.{class_decl, constraints, given_clause, instance_body, instance_decl, self_receiver}
import crate.where_clause.{ensures_clause, where_predicates}
```

`Parser` holds the tokens and a position, the errors collected so far, the operator
fixities declared in the file, the type whose members are being parsed, items queued by a
rule to follow the current one, argument labels to check, and the file's units. `run`
parses every item, recovering to the next item after an error so that one run reports
every independent mistake, then checks labels and callback tails and builds the
`Program`. The members below are, in order: items and functions with their signatures and
equations; blocks, statements, guard ladders and their scrutinee; and the token-level
primitives `peek`, `advance`, `check`, `expect` and friends. A statement queues items too,
when it declares a local `data` with a class block, and `statements` keeps those in the
body as the statements after it, where the type is, rather than letting them reach module
scope (#786).

```voltaic
pub(crate) data Parser
  toks &'a [Token]
  pos usize
  pub(crate) r#errors (Vec ParseError)
  pub(crate) fixities (std.collections.BTreeMap String (Fixity, u8, String))
  pub(crate) owner (Option String)
  pub(crate) bare_else bool
  pub(crate) legacy_data bool
  pub(crate) implicit_receiver bool
  pub(crate) member_owner (Option String)
  pub(crate) member_params (Vec String)
  pub(crate) queued (Vec Item)
  pub(crate) in_braces bool
  pub(crate) labels (Vec crate.label.LabelUse)
  pub(crate) units crate.unit.UnitTable

  pub(crate) run : mut Self -> usize -> Result Program (Vec ParseError)
  run src_len =
    it.units = crate.unit.UnitTable.scan_from (std.mem.take $ &mut it.units) toks
    items = it.program!
    | it.r#errors.is_empty! =
      probe = Program
        items: items.clone!
        span: (0, src_len)
        trailing: Vec.new!
        labels: Vec.new!
        units: Vec.new!
      it.r#errors.extend (check_callback_tails $ &probe)
      it.r#errors.extend (crate.label.check_labels items.as_slice! it.labels.as_slice!)

    | it.r#errors.is_empty! =
      trailing = it.eof_trivia!
      Ok (Program
        items: items
        span: (0, src_len)
        trailing: trailing
        labels: crate.label.arg_labels $ it.labels.as_slice!
        units: it.units.used!)
    | _                       = Err (it.r#errors.iter!.map (e -> crate.support.word_named toks e.clone!)).collect!

  pub(crate) rest : &Self -> &'a [Token]
  rest = &toks[pos.min toks.len!..it.toks.len!]

  program : Vec Item
  program =
    items = Vec.new!
    it.skip_separators!
    loop
      | not not it.at_eof! =
        break

      | it.item! is Ok found = items.push found
      | it.item! is Err e    =
        it.r#errors.push e
        it.recover_to_item!
      items.extend (queued.split_off 0)
      it.skip_separators!
    items

  pub(crate) items_until_dedent : Result (Vec Item) ParseError
  items_until_dedent =
    mut items = Vec.new!
    loop
      it.skip_separators!
      | it.check (&TokenKind.Dedent) or it.at_eof! =
        break

      | it.item! is Ok found = items.push found
      | it.item! is Err e    =
        it.r#errors.push e
        it.recover_to_item!
      items.extend (queued.split_off 0)
    (it.expect (&TokenKind.Dedent) "expected the module body to end")?
    Ok items

  pub(crate) item : &mut Self -> Result Item ParseError
  item =
    leading = it.peek_leading!
    start   = it.peek_span!.0
    marker  = visibility it
    | it.check (&TokenKind.Kw Keyword.Data) or it.check (&TokenKind.Kw Keyword.Newtype) or it.check (&TokenKind.Kw Keyword.Union) =
      decl = data_decl it leading start marker
      (it.newline_with_trailing "expected a line break after the declaration")?
      Ok $ Item.Data decl
    | it.check (&TokenKind.Kw Keyword.Type)                                                                                           =
      alias = type_alias it leading start marker
      (it.newline_with_trailing "expected a line break after the alias")?
      Ok $ Item.Type alias
    | it.check (&TokenKind.Kw Keyword.Const) or it.check (&TokenKind.Kw Keyword.Static)                                             =
      decl = const_decl it leading start marker
      (it.newline_with_trailing "expected a line break after the binding")?
      Ok $ Item.Const decl
    | it.check (&TokenKind.Kw Keyword.Import)                                                                                         =
      decl = import_decl it leading start marker
      (it.newline_with_trailing "expected a line break after the import")?
      Ok $ Item.Import decl
    | it.check (&TokenKind.Kw Keyword.Module)                                                                                         =
      decl = module_decl it leading start marker
      (it.newline_with_trailing "expected a line break after the module")?
      Ok $ Item.Module decl
    | it.check (&TokenKind.Kw Keyword.Test)                                                                                           =
      decl = test_decl it leading start
      (it.newline_with_trailing "expected a line break after the test")?
      Ok $ Item.Test decl
    | it.check (&TokenKind.Kw Keyword.Rust)                                                                                           =
      block = inline_rust it leading start
      (it.newline_with_trailing "expected a line break after the inline Rust")?
      Ok $ Item.InlineRust block
    | _                                                                                                                                 =
      word_is_pattern =
        | &it.peek!.kind is TokenKind.Ident text = text == "pattern"
        | _                                        = false
      names_a_constructor = (it.peek_at 1).is_some_and (t ->
        | &t.kind is TokenKind.Ident next = next.chars!.next!.is_some_and char.is_uppercase
        | _                               = false)
      | word_is_pattern and names_a_constructor     =
        decl = pattern_synonym it leading start
        Ok $ Item.PatternSynonym decl
      | declares_an_operator it                   =
        decl = operator_decl it leading start
        Ok $ Item.OperatorDecl decl
      | crate.unit.declares_a_unit it             = ~crate.unit.unit_item it leading start marker
      | it.check (&TokenKind.Kw Keyword.Deriving) =
        retired = retired_template it
        it.skip_separators!
        | it.at_eof! = Err retired
        | _            =
          it.r#errors.push retired
          ~it.item!
      | it.check (&TokenKind.Kw Keyword.Extern)   =
        block = extern_block it leading start
        Ok $ Item.Extern block
      | it.check (&TokenKind.Kw Keyword.Errors)   =
        decl = errors_decl it leading start marker
        (it.newline_with_trailing "expected a line break after the declaration")?
        Ok $ Item.Errors decl
      | _                                           =
        is_unsafe = it.check (&TokenKind.Kw Keyword.Unsafe) and (it.peek_at 1).is_some_and (t -> t.kind == TokenKind.Kw Keyword.Class or t.kind == TokenKind.Kw Keyword.Instance)
        | is_unsafe = it.advance!

        | it.check (&TokenKind.Kw Keyword.Class)    =
          mut decl = class_decl it leading start marker
          decl.is_unsafe = is_unsafe
          (it.newline_with_trailing "expected a line break after the class")?
          Ok $ Item.Class decl
        | it.check (&TokenKind.Kw Keyword.Instance) =
          mut decl = instance_decl it leading start
          decl.is_unsafe = is_unsafe
          (it.newline_with_trailing "expected a line break after the instance")?
          Ok $ Item.Instance decl
        | own_type_class_block it is Some refused   =
          loop
            | it.check (&TokenKind.Newline) or it.at_eof! =
              break
            it.advance!
          Err refused
        | foreign_class_block it                    =
          decl = instance_body it leading start
          (it.newline_with_trailing "expected a line break after the class block")?
          Ok $ Item.Instance decl
        | binds_a_value it                          =
          decl = value_decl it leading start marker
          (it.newline_with_trailing "expected a line break after the value")?
          Ok $ Item.Const decl
        | _                                           =
          mut decl = it.function (&[])
          decl.leading = leading
          decl.visibility = marker
          decl.span = (start, decl.span.1)
          Ok $ Item.Fn decl

  pub(crate) function : &[String] -> Result FnDecl ParseError
  function reserved =
    leading     = it.peek_leading!
    start       = it.peek_span!.0
    owner_local = it.owner_path!
    | owner_local.is_some! =
      it.advance!
      it.advance!
    owner = owner_local.as_ref!.map (o -> o.text.clone!)
    | not it.signed! =
      name  = it.peeked_name "expected a name to begin a declaration"
      found = ~it.unsigned_equations name leading start reserved false
      owner = None
      | &mut found is Ok decl =
        decl.owner = owner_local
      found
    | _                =
      name = it.ident "expected a name to begin a declaration"
      head = it.signature_head (&name)
      self_receiver $ &mut head
      found    = ~it.equations name.clone! leading start (&head) reserved true
      owner    = None
      mut decl = found?
      decl.owner = owner_local
      | decl.clauses.is_empty! =
        message = format "`{name.text}` has a signature and no equations; write its body, or delete the signature and let it be inferred"
        Err $ ParseError.r#with Code.EmptyBody message name.span
      | _                      = Ok decl

  pub(crate) where_function : Result FnDecl ParseError
  where_function =
    leading = it.peek_leading!
    start   = it.peek_span!.0
    | not it.signed! =
      name = it.peeked_name "expected a name to begin a declaration"
      ~it.unsigned_equations name leading start (&[]) true
    | _                =
      name = it.ident "expected a name to begin a declaration"
      head = it.signature_head (&name)
      ~it.equations name leading start (&head) (&[]) true

  pub(crate) owner_path : &Self -> Option Ident
  owner_path =
    | &it.peek!.kind is TokenKind.Ident text =
      | not text.chars!.next!.is_some_and char.is_uppercase or not (it.peek_at 1).is_some_and (t -> t.kind == TokenKind.ColonColon or t.kind == TokenKind.Dot and not t.ws_before) = None
      | _                                                                                                                                                                            =
        named =
          | (it.peek_at 2).map (t -> &t.kind) is Some (TokenKind.Ident _) = true
          | _                                                               = false
        | not named or (it.peek_at 3).is_some_and (t -> t.kind == TokenKind.ColonColon or t.kind == TokenKind.Dot and not t.ws_before) = None
        | _                                                                                                                              = Some (Ident text: text.clone! span: it.peek_span!)
    | _                                        = None

  pub(crate) skip_owner : &mut Self -> &str -> ()
  skip_owner name =
    | owner.clone! is Some owner_local =
      named =
        | &it.peek!.kind is TokenKind.Ident text = text == &owner_local
        | _                                        = false
      | not named or not (it.peek_at 1).is_some_and (t -> t.kind == TokenKind.ColonColon or t.kind == TokenKind.Dot and not t.ws_before) = ()
      | (it.peek_at 2).is_some_and (t -> t.kind == TokenKind.Ident name.to_string!)                                                      =
        it.advance!
        it.advance!
    | _                                     = ()

  pub(crate) check_type_name : bool
  check_type_name =
    | &it.peek!.kind is TokenKind.Ident text = text.chars!.next!.is_some_and char.is_uppercase
    | _                                        = false

  pub(crate) signed : &Self -> bool
  signed =
    | &it.peek!.kind is TokenKind.Ident _ = (it.peek_at 1).is_some_and (t -> t.kind == TokenKind.Colon)
    | _                                     = true

  pub(crate) peeked_name : &Self -> &str -> Result Ident ParseError
  peeked_name message =
    | &it.peek!.kind is TokenKind.Ident text = Ok (Ident text: text.clone! span: it.peek_span!)
    | _                                        = Err $ ParseError.r#with Code.ExpectedName message.to_string! it.peek_span!

  pub(crate) signature_head : &Ident -> Result SignatureHead ParseError
  signature_head name =
    binds_on_this_line = it.check (&TokenKind.Eq) and (it.peek_at 1).is_some_and (t -> t.kind != TokenKind.Newline)
    | binds_on_this_line =
      message = format "a module-scope binding needs `const` or `static` and a type: `const {name.text} : T = …`. Rust forbids `let` at module scope, and doc 03 §13.4 corrects doc 01 §4.3 accordingly"
      Err $ ParseError.r#with Code.ModuleScopeBinding message name.span
    | _                  =
      (it.expect (&TokenKind.Colon) "expected `:` after the name, to begin the signature")?
      binder = given_clause it
      bounds =
        | binder.is_some! = Vec.new!
        | _               = constraints it
      is_const   = it.eat_keyword Keyword.Const
      is_async   = it.eat_keyword Keyword.Async
      is_unsafe  = it.eat_keyword Keyword.Unsafe
      abi        = it.signature_abi!
      spine      = parse_spine it
      ensures    = ensures_clause it
      predicates = where_predicates it
      (it.newline_with_trailing "expected a line break after the signature")?
      Ok (SignatureHead
        types: spine
        bounds: bounds
        r#given: binder
        predicates: predicates
        ensures: ensures
        is_const: is_const
        is_async: is_async
        is_unsafe: is_unsafe
        abi: abi)

  pub(crate) signature_abi : &mut Self -> Result (Option String) ParseError
  signature_abi = 'done
    | not it.eat_keyword Keyword.Extern = Ok None
    | _                                   =
      abi =
        | &it.peek!.kind is TokenKind.Str { raw, .. } = unbrace raw
        | _                                             =
          break 'done Err $ ParseError.expected "expected an ABI string after `extern`, as in `extern \"C\"`" it.peek_span!
      it.advance!
      Ok $ Some abi

  pub(crate) equations : &mut Self -> Ident -> Vec Trivia -> usize -> &SignatureHead -> &[String] -> bool -> Result FnDecl ParseError
  equations name leading start head reserved ends_on_a_new_name =
    spine       = &head.types
    bounds      = &head.bounds
    mut clauses = Vec.new!
    mut ranges  = Vec.new!
    sig         = None
    'done
      loop
        it.skip_owner (&name.text)
        is_equation =
          | &it.peek!.kind is TokenKind.Ident _ = not (it.peek_at 1).is_some_and (t -> t.kind == TokenKind.Colon)
          | _                                     = false
        | not is_equation =
          break

        | declares_an_operator it =
          break
        same_name =
          | &it.peek!.kind is TokenKind.Ident text and text == &name.text = true
          | _                                                               = false
        | ends_on_a_new_name and not same_name =
          break
        equation_leading = it.peek_leading!
        again            = it.ident "expected the equation to repeat the name"
        | again.text != name.text =
          message = format "this equation defines `{again.text}`, but the signature above it is for `{name.text}`"
          break 'done Err $ ParseError.r#with Code.ExpectedName message again.span
        from         = it.position!
        headed       = head_patterns it
        row          = headed.0
        span         = (again.span.0, it.prev_span!.1)
        built        = signature_receiverless implicit_receiver spine (&row) span
        returns_unit = built.returns_unit!
        | sig.is_none! =
          sig = Some built
        mut equation = clause row (&name) returns_unit it
        equation.leading = equation_leading
        equation.refinements = headed.1
        clauses.push equation
        ranges.push (from, it.position!)
        it.skip_separators!
      (sole_equation_attributes $ &clauses)?
      (crate.unit.unit_variables it spine)?
      settled = sig.unwrap_or_else (-> signature_only spine (name.span.0, it.prev_span!.1))
      lend_names (&mut settled) (&clauses) (&ranges) it
      settled.r#given = head.r#given.clone!
      settled.predicates = head.predicates.clone!
      settled.ensures = head.ensures.clone!.map Box.new
      generalise (&mut settled) bounds reserved
      settled.is_const = head.is_const
      settled.is_async = head.is_async
      settled.is_unsafe = head.is_unsafe
      settled.abi = head.abi.clone!
      end      = it.prev_span!.1
      trailing = clauses.last!.and_then (c -> c.trailing.clone!)
      Ok (FnDecl
        name: name
        owner: None
        sig: settled
        clauses: clauses
        visibility: Visibility.Private
        span: (start, end)
        leading: leading
        trailing: trailing
        member: false
        class_block: None)

  pub(crate) unsigned_equations : &mut Self -> Ident -> Vec Trivia -> usize -> &[String] -> bool -> Result FnDecl ParseError
  unsigned_equations name leading start reserved ends_on_a_new_name = 'done
    | it.check (&TokenKind.Eq) and (it.peek_at 1).is_some_and (t -> t.kind != TokenKind.Newline) =
      message = format "a module-scope binding needs `const` or `static` and a type: `const {name.text} : T = …`. Rust forbids `let` at module scope, and doc 03 §13.4 corrects doc 01 §4.3 accordingly"
      Err $ ParseError.r#with Code.ModuleScopeBinding message name.span
    | _                                                                                              =
      mut clauses = Vec.new!
      mut ranges  = Vec.new!
      sig         = None
      loop
        it.skip_owner (&name.text)
        is_equation =
          | &it.peek!.kind is TokenKind.Ident _ = not (it.peek_at 1).is_some_and (t -> t.kind == TokenKind.Colon)
          | _                                     = false
        | not is_equation =
          break

        | declares_an_operator it =
          break
        same_name =
          | &it.peek!.kind is TokenKind.Ident text and text == &name.text = true
          | _                                                               = false
        | not same_name and (ends_on_a_new_name or not clauses.is_empty!) =
          break
        equation_leading =
          | clauses.is_empty! = Vec.new!
          | _                 = it.peek_leading!
        again = it.ident "expected the equation to repeat the name"
        | again.text != name.text =
          message = format "this equation defines `{again.text}`, but the one above it defines `{name.text}`"
          break 'done Err $ ParseError.r#with Code.ExpectedName message again.span
        from   = it.position!
        headed = head_patterns it
        row    = headed.0
        | it.check (&TokenKind.Eq) and (it.peek_at 1).is_some_and (t -> t.kind != TokenKind.Newline) and row.is_empty! and it.owner.is_none! =
          message = format "a module-scope binding needs `const` or `static` and a type: `const {name.text} : T = …`. Rust forbids `let` at module scope, and doc 03 §13.4 corrects doc 01 §4.3 accordingly"
          break 'done Err $ ParseError.r#with Code.ModuleScopeBinding message again.span
        built = signature_unsigned (&row) (again.span.0, it.prev_span!.1)
        | sig.is_none! =
          sig = Some built
        mut equation = clause row (&name) false it
        equation.leading = equation_leading
        equation.refinements = headed.1
        clauses.push equation
        ranges.push (from, it.position!)
        it.skip_separators!
      settled = sig.unwrap_or_else (-> signature_unsigned (&[]) (name.span.0, it.prev_span!.1))
      lend_names (&mut settled) (&clauses) (&ranges) it
      generalise (&mut settled) (&[]) reserved
      end      = it.prev_span!.1
      trailing = clauses.last!.and_then (c -> c.trailing.clone!)
      Ok (FnDecl
        name: name
        owner: None
        sig: settled
        clauses: clauses
        visibility: Visibility.Private
        span: (start, end)
        leading: leading
        trailing: trailing
        member: false
        class_block: None)

  pub(crate) statements : Result Block ParseError
  statements =
    start     = it.peek_span!.0
    mut stmts = Vec.new!
    loop
      it.skip_separators!
      | it.check (&TokenKind.Dedent) or it.at_eof! or it.check (&TokenKind.Kw Keyword.Where) =
        break

      from = queued.len!
      | stmt it is Ok found = stmts.push found
      | stmt it is Err e    =
        it.r#errors.push e
        it.recover_to_stmt!
      local = (queued.split_off from).into_iter!
      loop
        Some item = local.next! else break
        span = item.span!
        stmts.push (Stmt
          expr: Expr.Item item: (Box.new item) span: span
          span: span
          leading: Vec.new!
          trailing: None)
    stmts = fold_cursor_loops stmts it
    end   = it.prev_span!.1
    | not it.check (&TokenKind.Kw Keyword.Where) = it.expect (&TokenKind.Dedent) "expected the body to end"

    | stmts.is_empty! and it.r#errors.is_empty! = Err $ ParseError.r#with Code.EmptyBody "a declaration body must contain at least one statement" (start, start)
    | _                                           = Ok (Block stmts: stmts span: (start, end))

  pub(crate) indented_block : Code -> &str -> Result Block ParseError
  indented_block code message =
    (it.expect_with code (&TokenKind.Indent) message)?
    ~it.statements!

  pub(crate) statement_block : &str -> Result Block ParseError
  statement_block message =
    opening   = it.newline_with_trailing "expected a line break before the body"
    mut block = it.indented_block Code.EmptyBody message
    | opening is Some comment and not block.stmts.is_empty! = block.stmts[0].leading.insert 0 comment
    Ok block

  pub(crate) at_statement_end : bool
  at_statement_end = it.check (&TokenKind.Newline) or it.check (&TokenKind.Dedent) or it.at_eof!

  pub(crate) inline_body : &mut Self -> Result Block ParseError
  inline_body =
    start = it.peek_span!.0
    value = parse_expr it 0
    end   = it.prev_span!.1
    only  = Stmt expr: value span: (start, end) leading: Vec.new! trailing: None
    Ok (Block stmts: (vec only) span: (start, end))

  pub(crate) opens_a_guard_list : bool
  opens_a_guard_list = it.check (&TokenKind.Newline) and (it.peek_at 1).is_some_and (t -> t.kind == TokenKind.Indent) and (it.peek_at 2).is_some_and (t -> t.kind == TokenKind.Or)

  pub(crate) guards : Result (Vec Guard) ParseError
  guards =
    mut rows = Vec.new!
    'done
      loop
        it.skip_separators!
        | not it.check (&TokenKind.Or) =
          break
        start = it.peek_span!.0
        it.advance!
        | it.names_the_retired_catch_all! =
          message = "`otherwise` is no longer the catch-all arm of a guard ladder".to_string!
          break 'done Err $ ParseError.with_help Code.RetiredSpelling message "write `_`, which is the same wildcard a pattern row and a parameter pattern use. Row 99 wave 2 deleted the keyword: one spelling for one meaning" it.peek_span!
        cond =
          | it.is_wildcard! =
            it.advance!
            None
          | _                 = Some $ ladder_condition it
        (it.expect (&TokenKind.Eq) "expected `=` after a guard's condition")?
        body =
          | it.check (&TokenKind.Newline) =
            opened   = it.peek_span!.0
            indented = block_expr it None opened
            it.one_statement indented opened
          | _                               = it.inline_body!
        (it.newline_with_trailing "expected a line break after a guard's body")?
        rows.push (Guard condition: cond body: body span: (start, it.prev_span!.1))
      debug_assert (not rows.is_empty!) "`opens_a_guard_list` guarantees a first `|`"
      Ok rows

  tests_on_equals =
    depth : i32 = 0
    i           = 0
    equals      = 0
    'done
      loop
        Some tok = it.peek_at i else break
        | &tok.kind is TokenKind.Kw (Keyword.Is) and depth == 0                                   =
          break 'done false
        | &tok.kind is TokenKind.Eq and depth == 0                                                =
          equals += 1
        | &tok.kind is TokenKind.Comma and depth == 0                                             =
          break
        | &tok.kind is TokenKind.LParen or TokenKind.LBracket or TokenKind.LBrace                 =
          depth += 1
        | &tok.kind is TokenKind.RParen or TokenKind.RBracket or TokenKind.RBrace                 =
          depth -= 1
        | &tok.kind is TokenKind.Newline or TokenKind.Indent or TokenKind.Dedent or TokenKind.Eof =
          break
        | _                                                                                       = ()
        i += 1
      equals > 1

  pub(crate) is_wildcard : bool
  is_wildcard =
    | &it.peek!.kind is TokenKind.Ident text and text == "_" = true
    | _                                                        = false

  pub(crate) names_the_retired_catch_all : &Self -> bool
  names_the_retired_catch_all =
    | not (it.peek_at 1).is_some_and (t -> t.kind == TokenKind.Eq) = false
    | _                                                              =
      | &it.peek!.kind is TokenKind.Ident text and text == "otherwise" = true
      | _                                                                = false

  pub(crate) try_draw : Result (Option Expr) ParseError
  try_draw =
    | not it.check (&TokenKind.Kw Keyword.With) = Ok None
    | _                                           =
      start = it.peek_span!.0
      it.advance!
      name = it.ident "expected a name after `with`"
      (it.expect (&TokenKind.Eq) "expected `=` after a `with` binder — doc 30 §3.3")?
      value = Box.new $ parse_expr it 0
      Ok $ Some $ Expr.Draw name: name value: value span: (start, it.prev_span!.1)

  pub(crate) try_binding : &mut Self -> Result (Option Binding) ParseError
  try_binding =
    is_mut = it.check (&TokenKind.Kw Keyword.Mut)
    | not is_mut and not it.looks_like_a_binding! = Ok None
    | _                                             =
      start = it.peek_span!.0
      | is_mut = it.advance!
      bound = pattern_test it
      ty =
        | it.check (&TokenKind.Colon) =
          it.advance!
          Some $ field_arrow $ it.type_expr "expected a type after `:`"
        | _                             = None
      (it.expect (&TokenKind.Eq) "expected `=` in a binding")?
      valued = bound.is_irrefutable! and not it.opens_a_guard_list! and else_yields_a_value it
      value =
        | valued = value_with_else it
        | _      = it.value_or_ladder!
      fallback = it.else_tail!
      Ok $ Some $ Binding
        pattern: bound
        ty: ty
        value: value
        is_mut: is_mut
        r#otherwise: fallback
        span: (start, it.prev_span!.1)

  pub(crate) else_tail : Result (Option Block) ParseError
  else_tail =
    | not it.check (&TokenKind.Kw Keyword.Else) = Ok None
    | _                                           =
      it.advance!
      | it.check (&TokenKind.Newline) = (it.statement_block "expected an indented `else` body after the binding").map Some
      | _                               =
        start = it.peek_span!.0
        | it.check (&TokenKind.Kw Keyword.Return) =
          it.advance!
          value =
            | it.at_statement_end! = None
            | _                      = Some $ Box.new $ parse_expr it 0
          Ok $ Some $ it.one_statement (Expr.Return value: value span: (start, it.prev_span!.1)) start
        | (control_flow it)? is Some diverging    = Ok $ Some $ it.one_statement diverging start
        | _                                         = it.inline_body!.map Some

  pub(crate) one_statement : Expr -> usize -> Block
  one_statement expr start =
    end  = it.prev_span!.1
    only = Stmt expr: expr span: (start, end) leading: Vec.new! trailing: None
    Block
      stmts: vec only
      span: (start, end)

  pub(crate) value_or_ladder : &mut Self -> Result Expr ParseError
  value_or_ladder =
    | names_the_retired_if it    = Err $ retired_if it
    | not it.opens_a_guard_list! =
      outer     = it.bare_else
      bare_else = true
      parsed    = ~parse_expr it 0
      bare_else = outer
      parsed
    | _                            =
      it.advance!
      it.advance!
      found = it.ladder_from it.peek_leading!
      it.skip_separators!
      | not it.check (&TokenKind.Comma) = it.expect (&TokenKind.Dedent) "expected the ladder to end"
      Ok found

  pub(crate) ladder : Result Expr ParseError
  ladder = ~it.ladder_from Vec.new!

  ladder_from : &mut Self -> Vec Trivia -> Result Expr ParseError
  ladder_from first =
    rows : Vec (Option Condition, Block, usize, Vec Trivia) = Vec.new!
    heads : Vec (Option (Vec TokenKind)) = Vec.new!
    mut opening = Some first
    'done
      loop
        leading =
          | opening.take! is Some held = held
          | _                          = it.peek_leading!
        start = it.peek_span!.0
        (it.expect (&TokenKind.Or) "expected `|` to open a ladder row")?
        head_at = pos
        | it.tests_on_equals! =
          break 'done Err $ ParseError.r#with Code.ExpectedToken "a pattern test is written `scrutinee is pattern` — plan 60 moved it off `=`, which now means definition and nothing else".to_string! it.peek_span!

        | it.names_the_retired_catch_all! =
          message = "`otherwise` is no longer the catch-all arm of a guard ladder".to_string!
          break 'done Err $ ParseError.with_help Code.RetiredSpelling message "write `_`, which is the same wildcard a pattern row and a parameter pattern use. Row 99 wave 2 deleted the keyword: one spelling for one meaning" it.peek_span!
        cond =
          | it.is_wildcard! =
            it.advance!
            None
          | _                 = Some $ ladder_condition it
        heads.push (it.scrutinee_tokens head_at (&cond))
        closes = cond.is_none!
        (it.expect (&TokenKind.Eq) "expected `=` after a ladder row's condition")?
        inline = not it.check (&TokenKind.Newline)
        mut body =
          | inline =
            opened  = it.peek_span!.0
            written = arm_body it
            | written is Expr.Block { label = None, body = exit, .. } = exit
            | written is other                                        = it.one_statement other opened
          | _      = it.statement_block "expected an indented ladder row"
        skip =
          | it.check (&TokenKind.Newline) = 1
          | _                               = 0
        follows = not closes and (skip == 1 or not inline) and (it.peek_at skip).is_some_and (t -> t.kind == TokenKind.Or and not t.leading.iter!.any (l -> l.kind == TriviaKind.BlankLines))
        | follows and inline and it.peek!.trailing.is_some! and body.stmts.len! == 1 =
          body.stmts[0].trailing = it.peek!.trailing.clone!
        rows.push (cond, body, start, leading)
        | not follows =
          break

        | skip == 1 = it.advance!
      end = it.prev_span!.1
      | one_scrutinee heads $ rows = Ok $ match_rows rows end
      | _                          =
        fallback : Option Block = None
        chained : Option Expr   = None
        each = rows.into_iter!.enumerate!.rev!
        loop
          Some pair = each.next! else break
          at  = pair.0
          row = pair.1
          | row.0 is Some cond =
            built = Expr.If condition: cond then_block: row.1 r#otherwise: fallback.take! span: (row.2, end)
            | at == 0 =
              chained = Some built
              break
            only     = Stmt expr: built span: (row.2, end) leading: row.3 trailing: None
            fallback = Some $ Block stmts: (vec only) span: (row.2, end)
          | _                  =
            | at == 0 =
              break 'done Err $ ParseError.r#with Code.ExpectedToken "a ladder needs a row with a condition before its `_` row".to_string! (row.2, row.2 + 1)
            fallback = Some row.1
        Ok $ chained.expect "the first row has a condition, so the fold ends on an `if`"

  scrutinee_tokens : usize -> &Option Condition -> Option (Vec TokenKind)
  scrutinee_tokens from cond =
    | cond is Some held =
      | held.operands.first! is Some (ConditionOperand.Pattern { .. }) =
        depth : i32 = 0
        i           = from
        mut kinds   = Vec.new!
        'done
          loop
            | i >= toks.len! =
              break 'done None
            kind = &toks[i].kind
            | kind is TokenKind.Kw (Keyword.Is) and depth == 0                   =
              break 'done Some kinds
            | kind is TokenKind.LParen or TokenKind.LBracket or TokenKind.LBrace =
              depth += 1
            | kind is TokenKind.RParen or TokenKind.RBracket or TokenKind.RBrace =
              depth -= 1
            | _                                                                  = ()
            kinds.push kind.clone!
            i += 1
      | _                                                              = None
    | _                 = None

  looks_like_a_binding =
    | &it.peek!.kind is TokenKind.Ident _                                       =
      opener =
        | it.peek_at 1 is Some next =
          | next.kind is TokenKind.Eq or TokenKind.Colon or TokenKind.LBrace = true
          | _                                                                = false
        | _                           = false
      (opener or it.reaches_an_else_tail!) and it.reaches_a_binding_eq!
    | &it.peek!.kind is TokenKind.LParen or TokenKind.LBracket or TokenKind.Shl = it.reaches_a_binding_eq!
    | _                                                                           = false

  pub(crate) reaches_an_else_tail : bool
  reaches_an_else_tail =
    depth : i32 = 0
    i           = 0
    past_eq     = false
    'done
      loop
        Some tok = it.peek_at i else break
        | &tok.kind is TokenKind.Eq and depth == 0                                              =
          past_eq = true
        | &tok.kind is TokenKind.Kw (Keyword.Else) and depth == 0 and past_eq                   =
          break 'done true
        | &tok.kind is TokenKind.LParen or TokenKind.LBracket or TokenKind.LBrace               =
          depth += 1
        | &tok.kind is TokenKind.RParen or TokenKind.RBracket or TokenKind.RBrace               =
          depth -= 1
          | depth < 0 =
            break 'done false
        | &tok.kind is TokenKind.Eof                                                            =
          break 'done false
        | &tok.kind is TokenKind.Newline or TokenKind.Indent or TokenKind.Dedent and depth == 0 =
          break 'done false
        | _                                                                                     = ()
        i += 1
      false

  pub(crate) reaches_a_binding_eq : bool
  reaches_a_binding_eq =
    depth : i32 = 0
    i           = 0
    'done
      loop
        Some tok = it.peek_at i else break
        | &tok.kind is TokenKind.Eq and depth == 0                                              =
          break 'done true
        | &tok.kind is TokenKind.LParen or TokenKind.LBracket or TokenKind.LBrace               =
          depth += 1
        | &tok.kind is TokenKind.RParen or TokenKind.RBracket or TokenKind.RBrace               =
          depth -= 1
          | depth < 0 =
            break 'done false
        | &tok.kind is TokenKind.Eof                                                            =
          break 'done false
        | &tok.kind is TokenKind.Newline or TokenKind.Indent or TokenKind.Dedent and depth == 0 =
          break 'done false
        | _                                                                                     = ()
        i += 1
      false

  pub(crate) type_expr : &mut Self -> &str -> Result TypeExpr ParseError
  type_expr message = ~capture_type it message TypeStop.Greedy

  pub(crate) peek : &Self -> &'a Token
  peek = (toks.get pos).unwrap_or_else (-> toks.last!.expect "the token stream always contains at least Eof")

  pub(crate) peek_at : &Self -> usize -> Option (&'a Token)
  peek_at n = ~toks.get (pos + n)

  pub(crate) peek_span : Span
  peek_span = it.peek!.span

  pub(crate) starts_a_line : bool
  starts_a_line =
    | pos == 0                                                                              = true
    | &toks[pos - 1].kind is TokenKind.Newline or TokenKind.Indent or TokenKind.Dedent = true
    | _                                                                                          = false

  pub(crate) declares_data : &str -> bool
  declares_data name = (toks.windows 2).any (pair -> (pair[0].kind == TokenKind.Kw Keyword.Data or pair[0].kind == TokenKind.Kw Keyword.Newtype) and pair[1].kind == TokenKind.Ident name.to_string!)

  pub(crate) mentions_within : &str -> Span -> usize
  mentions_within name within = (toks.iter!.filter (t -> t.span.0 >= within.0 and t.span.1 <= within.1 and t.kind == TokenKind.Ident name.to_string!)).count!

  pub(crate) tokens : &[Token]
  tokens = toks

  pub(crate) rebound_first : &str -> Span -> bool
  rebound_first name within =
    wanted = TokenKind.Ident $ name.to_string!
    'done
      Some at = toks.iter!.position (t -> t.span.0 >= within.0 and t.span.1 <= within.1 and t.kind == wanted) else break 'done true
      after_mut = at > 0 and toks[at - 1].kind == TokenKind.Kw Keyword.Mut
      before_eq = (toks.get (at + 1)).is_some_and (t -> t.kind == TokenKind.Eq)
      after_mut or before_eq

  pub(crate) peek_leading : Vec Trivia
  peek_leading = it.peek!.leading.clone!

  pub(crate) prev_span : Span
  prev_span =
    | pos == 0 = (0, 0)
    | _             = toks[pos - 1].span

  pub(crate) at_eof : bool
  at_eof =
    | it.peek!.kind is TokenKind.Eof = true
    | _                                = false

  pub(crate) check : &TokenKind -> bool
  check kind = &it.peek!.kind == kind

  pub(crate) advance : ()
  advance =
    | not it.at_eof! =
      pos += 1

  pub(crate) expect : &TokenKind -> &str -> Result () ParseError
  expect kind message = ~it.expect_with Code.ExpectedToken kind message

  pub(crate) expect_with : Code -> &TokenKind -> &str -> Result () ParseError
  expect_with code kind message =
    | it.check kind =
      it.advance!
      Ok ()
    | _               = Err $ ParseError.r#with code message it.peek_span!

  pub(crate) eat_keyword : Keyword -> bool
  eat_keyword kw =
    | it.check (&TokenKind.Kw kw) =
      it.advance!
      true
    | _                             = false

  pub(crate) mentions : &str -> (usize, usize) -> bool
  mentions name range =
    i = range.0
    'done
      loop
        | not (i < range.1 and i < toks.len!) =
          break

        | &toks[i].kind is TokenKind.Ident text and text == name =
          break 'done true
        i += 1
      false

  pub(crate) position : usize
  position = pos

  pub(crate) rewind : usize -> ()
  rewind mark =
    pos = mark

  pub(crate) try_ident : &mut Self -> Option Ident
  try_ident =
    | &it.peek!.kind is TokenKind.Ident text =
      found = Ident text: text.clone! span: it.peek_span!
      it.advance!
      Some found
    | _                                        = None

  pub(crate) ident : &mut Self -> &str -> Result Ident ParseError
  ident message =
    | &it.peek!.kind is TokenKind.Ident text                                          =
      found = Ident text: text.clone! span: it.peek_span!
      it.advance!
      Ok found
    | &it.peek!.kind is TokenKind.Kw word and (Keyword.from_text word.text!).is_none! = Err $ crate.support.word_as_name (*word) it.peek_span!
    | _                                                                                 = Err $ ParseError.r#with Code.ExpectedName message it.peek_span!

  pub(crate) newline_with_trailing : &str -> Result (Option Trivia) ParseError
  newline_with_trailing message =
    | it.check (&TokenKind.Newline)                                       =
      trailing = it.peek!.trailing.clone!
      it.advance!
      Ok trailing
    | it.at_eof! or it.check (&TokenKind.Dedent) or it.just_dedented! = Ok None
    | _                                                                     = Err $ ParseError.expected message it.peek_span!

  pub(crate) just_dedented : bool
  just_dedented = ((pos.checked_sub 1).and_then (i -> toks.get i)).is_some_and (t -> t.kind == TokenKind.Dedent)

  pub(crate) skip_separators : ()
  skip_separators =
    loop
      | not it.check (&TokenKind.Newline) =
        break
      it.advance!

  pub(crate) skip_layout : ()
  skip_layout =
    loop
      | not (it.check (&TokenKind.Newline) or it.check (&TokenKind.Indent) or it.check (&TokenKind.Dedent)) =
        break
      it.advance!

  eof_trivia : Vec Trivia
  eof_trivia =
    | toks.last! is Some last =
      ends =
        | last.kind is TokenKind.Eof = true
        | _                          = false
      | not ends = Vec.new!
      | _        = last.leading.clone!
    | _                            = Vec.new!

  recover_to_item =
    depth : usize = 0
    running       = true
    loop
      | not running =
        break

      | &it.peek!.kind is TokenKind.Eof                    =
        running = false
      | &it.peek!.kind is TokenKind.Indent                 =
        depth += 1
        it.advance!
      | &it.peek!.kind is TokenKind.Dedent                 =
        depth = depth.saturating_sub 1
        it.advance!
      | &it.peek!.kind is TokenKind.Ident _ and depth == 0 =
        running = false
      | _                                                    = it.advance!

  recover_to_stmt =
    depth : usize = 0
    running       = true
    loop
      | not running =
        break

      | &it.peek!.kind is TokenKind.Eof                    =
        running = false
      | &it.peek!.kind is TokenKind.Newline and depth == 0 =
        it.advance!
        running = false
      | &it.peek!.kind is TokenKind.Dedent and depth == 0  =
        running = false
      | &it.peek!.kind is TokenKind.Indent                 =
        depth += 1
        it.advance!
      | &it.peek!.kind is TokenKind.Dedent                 =
        depth = depth.saturating_sub 1
        it.advance!
      | _                                                    = it.advance!
```

`Parser::new` starts at the first token with nothing declared.

```voltaic
pub(crate) Parser.new : &'a [Token] -> Self
Parser.new toks = Parser
  toks: toks
  pos: 0
  r#errors: Vec.new!
  fixities: std.collections.BTreeMap.new!
  owner: None
  bare_else: false
  legacy_data: false
  implicit_receiver: false
  member_owner: None
  member_params: Vec.new!
  queued: Vec.new!
  in_braces: false
  labels: Vec.new!
  units: crate.unit.UnitTable.default!
```
