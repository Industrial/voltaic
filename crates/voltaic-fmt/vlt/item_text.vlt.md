# Declarations and equations

`item_text` prints one item and `item_text_led` the same with its comments above it,
dispatching on the item's kind.

```voltaic
import voltaic_ast.ConstructorFields
import voltaic_lexer.{Trivia, TriviaKind}

import crate.expr_text.expr_text
import crate.format.{ArityScope, merged_imports}
import crate.instance_text.{continues_its_line, instance_text, items_text, leading_lines, members_text, owned_signature, same_line, signature_line, visibility_text}
import crate.pattern_text.{pattern_argument, pattern_text}
import crate.stmt_text.{block_text, column_targets, comment_text, condition_text, indent_text, last_width, stmt_text, stmts_text, trivia_text}
import crate.type_text.{field_type, tree_text, written_type}

pub item_text : &Item -> usize -> &str -> String
item_text item indent source = item_text_led item (voltaic_ast.leading item) indent source

pub(crate) item_text_led : &Item -> &[Trivia] -> usize -> &str -> String
item_text_led item lead indent source =
  | item is Item.Data decl and not decl.derives.is_empty! =
    names : Vec (&str) = (decl.derives.iter!.map (d -> d.text.as_str!)).collect!
    mut moved          = decl.clone!
    moved.derives = Vec.new!
    mut led = lead.to_vec!
    led.push (Trivia kind: TriviaKind.Attribute text: (format "derive({(.join ", " names)})") span: (0, 0))
    item_text_led (&Item.Data moved) led.as_slice! indent source
  | _                                                     =
    out = leading_lines lead indent
    out.push_str (&indent_text indent)
    body =
      | item is Item.Fn decl                                 = fn_text decl indent source
      | item is Item.Data decl                               = data_text decl indent source
      | item is Item.Type decl                               =
        generics =
          | &decl.generics is Some written and not written.starts_with '<' = format " {written}"
          | _                                                              = decl.generics.clone!.unwrap_or_default!
        owner = decl.owner.as_ref!.map_or String.new! (o -> format " {o.text}")
        format "{(visibility_text (&decl.visibility))}type {decl.name.text}{generics}{owner} = {(written_type (&decl.ty) source)}"
      | item is Item.Class decl                              = class_text decl indent source
      | item is Item.Instance decl                           = instance_text decl indent source
      | item is Item.Errors decl                             = errors_text decl indent
      | item is Item.Test decl                               = format "test {decl.description}\n{(block_text (&decl.body) (indent + 1) source)}"
      | item is Item.Import decl                             =
        alias = decl.alias.as_ref!.map_or String.new! (name -> format " as {name.text}")
        format "{(visibility_text (&decl.visibility))}import {(import_path decl)}{alias}"
      | item is Item.Module decl                             =
        header = format "{(visibility_text (&decl.visibility))}module {decl.name.text}"
        | &decl.items is None       = header
        | &decl.items is Some items =
          merged = merged_imports items
          format "{header}\n{(items_text (&merged) (indent + 1) source)}"
      | item is Item.Const decl                              = const_text decl source
      | item is Item.InlineRust decl and indented_hatch decl = crate.expr_text.rust_hatch_text (&decl.code) indent
      | item is Item.InlineRust decl                         =
        body : String = (decl.code.lines!.map (line ->
          | line.trim!.is_empty! = String.from "\n"
          | _                    = format "{(indent_text (indent + 1))}{((line.replace "{{" "{{{{").replace "}}" "}}}}")}\n")).collect!
        format "rust \"\"\"\n{body}{(indent_text indent)}\"\"\""
      | item is Item.Extern decl                             =
        body : String = (decl.decls.iter!.map (d -> format "{(indent_text (indent + 1))}{(.trim source[d.span.0..d.span.1])}\n")).collect!
        format "extern {decl.abi}\n{(.trim_end body)}"
      | item is Item.PatternSynonym decl                     =
        params : Vec String = (decl.params.iter!.map (i -> i.text.clone!)).collect!
        spelled =
          | params.is_empty! = decl.name.text.clone!
          | _                = format "{decl.name.text} {(.join " " params)}"
        format "pattern {spelled} = {(pattern_text (&decl.body))}"
      | item is Item.OperatorDecl decl                       = format "{(.keyword decl.fixity)} {decl.precedence} {decl.spelling.text} = {decl.target}"
      | item is Item.UnitDecl decl                           =
        head = format "{(visibility_text (&decl.visibility))}unit {decl.name.text}"
        | &decl.definition is Some unit = format "{head} = {unit.text}"
        | _                             = head
    out.push_str (&body)
    out
```

`class_text` prints a `class`. `clause_head` prints an equation's name and parameters,
with a refinement on a parameter in its implied form, and `clause_text` the whole equation:
`=` and a body on the same line when it fits, or guard rows below.

```voltaic
pub(crate) class_text : &ClassDecl -> usize -> &str -> String
class_text decl indent source =
  supers =
    | decl.supers.is_empty! = String.new!
    | _                     =
      names : Vec (&str) = (decl.supers.iter!.map (s -> s.text.as_str!)).collect!
      format "{(.join ", " names)} => "
  params : String = (decl.params.iter!.map (p -> format " {p.text}")).collect!
  vis             = visibility_text $ &decl.visibility
  marker =
    | decl.is_unsafe = "unsafe "
    | _              = ""
  header = format "{vis}{marker}class {supers}{decl.name.text}{params}"
  | decl.members.is_empty! = header
  | _                      = format "{header}\n{(members_text (&decl.members) (indent + 1) source)}"

pub(crate) clause_head : &Clause -> &str -> usize -> &str -> String
clause_head clause name indent source =
  head = name.to_string!
  it = clause.patterns.iter!.enumerate!
  loop
    Some pair = it.next! else break
    | implied_receiver pair.1 = ()
    | _                       =
      head.push ' '
      | clause.refinements.iter!.find (r -> r.param == pair.0) is Some refined = head.push_str (&format "({refined.name.text} where {(expr_text (&implied refined clause) 0 indent source)})")
      | _                                                                      = head.push_str (&pattern_argument pair.1)
  head

implied : &Refinement -> &Clause -> Expr
implied refined clause =
  bound : Vec String = (clause.patterns.iter!.flat_map Pattern.binders).collect!
  predicate          = refined.predicate.clone!
  voltaic_ast.elide_subject (&refined.name) bound.as_slice! (&mut predicate)
  predicate

pub(crate) clause_text : &Clause -> &str -> bool -> usize -> usize -> &str -> String
clause_text clause name signed width indent source =
  head    = clause_head clause name indent source
  gap     = " ".repeat (width.saturating_sub (head.chars!.count!))
  comment = (comment_text $ &clause.trailing).map_or String.new! (c -> format "  {c}")
  body =
    | &clause.body is ClauseBody.Guarded guards                                     = format "\n{(guards_text guards indent source)}"
    | &clause.body is ClauseBody.Plain block and on_the_eq_line block clause signed = format "{gap} = {(inline_body block indent source)}{comment}"
    | &clause.body is ClauseBody.Plain block                                        = format " ={comment}\n{(block_text block (indent + 1) source)}"
  wheres =
    | clause.wheres.is_empty! = String.new!
    | _                       = format "\n{(indent_text (indent + 1))}where\n{(stmts_text (&clause.wheres) (indent + 2) source)}"
  format "{head}{body}{wheres}"
```

`on_the_eq_line` decides whether a body stays on the `=` line, `guards_text` prints guard
rows, aligned, with `guard_row` and `guard_arm` for one row, and `inline_body` a body
written after the `=`. `broken_record` is a row whose value is a labelled record too long
for one line: its fields go one a line beneath its name, and beneath a row's `=` that
are read as the row's body, so a row other than the last starts the record on the line
under the `=`, as a binding's does (#515). The last row's fields end the ladder, so it
keeps the record on the row.

```voltaic
pub(crate) on_the_eq_line : &Block -> &Clause -> bool -> bool
on_the_eq_line block clause signed =
  | not signed and clause.patterns.is_empty! = false
  | block.stmts.as_slice! is [only]          =
    commented = only.trailing.is_some! and clause.trailing.is_some!
    only.leading.is_empty! and not commented and not only.expr.is_statement_form! and not opens_a_block (&only.expr)
  | _                                        = false

pub(crate) opens_a_block : &Expr -> bool
opens_a_block (Expr.Block { label = None, .. } or Expr.Ladder { .. } or Expr.Case { .. }) = true
opens_a_block _ = false

pub(crate) guards_text : &[Guard] -> usize -> &str -> String
guards_text guards indent source =
  pad = indent_text $ indent + 1
  tests : Vec String = (guards.iter!.map (r#guard ->
    | &r#guard.condition is Some condition = condition_text condition (indent + 1) source
    | &r#guard.condition is None           = String.from "_")).collect!
  width = (tests.iter!.map (t -> last_width t)).max!.unwrap_or 0
  count = guards.len!
  printed : Vec String = ((tests.iter!.zip guards).enumerate!.map (row ->
    pair = row.1
    gap  = " ".repeat (width - last_width pair.0)
    format "{pad}| {pair.0}{gap}{(guard_row (&pair.1.body) (row.0 + 1 == count) (indent + 1) source)}")).collect!
  printed.join "\n"

pub(crate) guard_row : &Block -> bool -> usize -> &str -> String
guard_row body last indent source =
  | bare_block body is Some inner         = format " =\n{(block_text inner (indent + 1) source)}"
  | broken_record body last indent source = format " =\n{(block_text body (indent + 1) source)}"
  | _                                     = format " = {(inline_body body indent source)}"

pub(crate) guard_arm : &Block -> bool -> usize -> &str -> String
guard_arm body last indent source =
  | bare_block body is Some inner                                     = format " =\n{(block_text inner (indent + 1) source)}"
  | broken_record body last indent source                             = format " =\n{(block_text body (indent + 1) source)}"
  | bare_block body is None and continues_its_line source body.span.0 = format " = {(inline_body body indent source)}"
  | _                                                                 = format " =\n{(block_text body (indent + 1) source)}"

pub(crate) broken_record : &Block -> bool -> usize -> &str -> bool
broken_record body last indent source =
  | last                           = false
  | body.stmts.as_slice! is [only] = crate.expr_text.labelled_record (&only.expr) and (inline_body body indent source).contains '\n'
  | _                              = false

pub(crate) bare_block : &Block -> Option (&Block)
bare_block block =
  | block.stmts.as_slice! is [only] =
    | &only.expr is Expr.Block { label = None, body, .. } and body.handler!.is_none! = Some body
    | _                                                                              = None
  | _                               = None

pub(crate) inline_body : &Block -> usize -> &str -> String
inline_body block indent source =
  pad = indent_text indent
  parts : Vec String = (block.stmts.iter!.map (stmt ->
    text = stmt_text stmt indent source
    ((text.strip_prefix (&pad)).unwrap_or (&text)).to_string!)).collect!
  parts.join "\n"
```

`const_text` prints a `const` or `static`, `constructor_text` and its helpers one
constructor, with `record_lines` for a record's fields one per line.

```voltaic
pub(crate) const_text : &ConstDecl -> &str -> String
const_text decl source =
  keyword =
    | decl.is_static = "static "
    | decl.inferred  = ""
    | _              = "const "
  value = expr_text (&decl.value) 0 0 source
  gap =
    | value.starts_with "  |" = "\n"
    | _                       = " "
  vis   = visibility_text $ &decl.visibility
  owner = decl.owner.as_ref!.map_or String.new! (o -> format " {o.text}")
  format "{vis}{keyword}{decl.name.text}{owner} : {(written_type (&decl.ty) source)} ={gap}{value}"

pub(crate) constructor_text : &Constructor -> usize -> &str -> String
constructor_text constructor indent source =
  head = constructor_head constructor indent source
  | &constructor.message is Some shown = format "{head} {shown}"
  | &constructor.message is None       = head

pub(crate) constructor_head : &Constructor -> usize -> &str -> String
constructor_head constructor indent source =
  | &constructor.fields is ConstructorFields.Unit          = constructor.name.text.clone!
  | &constructor.fields is ConstructorFields.Tuple types   =
    out = constructor.name.text.clone!
    | constructor.from = out.push_str " from"
    it = types.iter!.enumerate!
    loop
      Some pair = it.next! else break
      out.push ' '
      vis = (constructor.field_visibility.get pair.0).map_or String.new! visibility_text
      ty  = field_type pair.1 source
      | vis.is_empty! = out.push_str (&ty)
      | _             = out.push_str (&format "({vis}{ty})")
    out
  | &constructor.fields is ConstructorFields.Record fields =
    | fields.is_empty! = format "{constructor.name.text} {{}}"
    | _                = format "{constructor.name.text}\n{(record_lines constructor indent source)}"

pub(crate) record_lines : &Constructor -> usize -> &str -> String
record_lines constructor indent source =
  | &constructor.fields is ConstructorFields.Record fields =
    pad = indent_text $ indent + 1
    lines : Vec String = Vec.new!
    names : Vec String = (fields.iter!.map (f -> format "{(visibility_text (&f.visibility))}{f.name.text}")).collect!
    heads : Vec (Option usize) = ((fields.iter!.zip (&names)).map (row ->
      | row.0.leading.is_empty! = Some $ row.1.chars!.count!
      | _                       = None)).collect!
    targets = column_targets $ heads
    it = fields.iter!.enumerate!
    loop
      Some entry = it.next! else break
      field = entry.1
      it1 = (&field.leading).into_iter!
      loop
        Some trivium = it1.next! else break
        lines.push (trivia_text trivium (indent + 1))
      gap = " ".repeat (targets[entry.0].saturating_sub (names[entry.0].chars!.count!))
      lines.push (format "{pad}{names[entry.0]}{gap} {(field_type (&field.ty) source)}")
    lines.join "\n"
  | _                                                      = String.new!

pub(crate) headless_text : &Constructor -> usize -> &str -> String
headless_text constructor indent source =
  whole = constructor_text constructor indent source
  ((whole.strip_prefix constructor.name.text.as_str!).unwrap_or (&whole)).trim_start!.to_string!
```

`data_text` prints a `data` declaration, its constructors after `=` or, for a record, its
fields indented below. `errors_text` prints an `errors` block.

```voltaic
pub(crate) data_text : &DataDecl -> usize -> &str -> String
data_text decl indent source =
  | &decl.range is Some found =
    width = found.repr.as_ref!.map_or String.new! (r -> format " {r.text}")
    format "{(visibility_text (&decl.visibility))}data {decl.name.text} = {found.low}..={found.high}{width}"
  | _                         =
    body = data_body decl indent source
    | &decl.refinement is Some refined =
      predicate = expr_text (&refined.predicate) 0 indent source
      | body.split_once '\n' is Some halves = format "{halves.0} where {predicate}\n{halves.1}"
      | _                                   = format "{body} where {predicate}"
    | _                                = body

data_body : &DataDecl -> usize -> &str -> String
data_body decl indent source =
  keyword =
    | decl.is_union                             = "union"
    | decl.is_newtype and not spelled_data decl = "newtype"
    | _                                         = "data"
  pad = indent_text $ indent + 1
  marker =
    | decl.no_copy = "!Copy "
    | _            = ""
  bounds : Vec String = (decl.bounds.iter!.map (c -> format "{c.trait_name.text} {c.var.text}")).collect!
  context =
    | bounds.is_empty! = String.new!
    | _                = format "{(.join ", " bounds)} => "
  params : String = (decl.params.iter!.map (v -> format " {v.text}")).collect!
  header          = format "{(visibility_text (&decl.visibility))}{keyword} {marker}{context}{decl.name.text}{params}"
  | decl.constructors.as_slice! is [only] and headless only decl and &only.fields is ConstructorFields.Record fields and not fields.is_empty! = format "{header}\n{(record_lines only indent source)}"
  | decl.constructors.as_slice! is [only] and headless only decl                                                                              = format "{header} {(headless_text only indent source)}"
  | decl.constructors.as_slice! is [only] and same_line source decl.span.0 only.span.0                                                        = format "{header} = {(constructor_text only indent source)}"
  | decl.constructors.as_slice! is many                                                                                                       =
    printed : Vec String = (many.iter!.enumerate!.map (pair ->
      i           = pair.0
      constructor = pair.1
      lead =
        | i == 0 = '='
        | _      = '|'
      mut head = String.new!
      it = (&constructor.leading).into_iter!
      loop
        Some trivium = it.next! else break
        head.push_str (&trivia_text trivium (indent + 1))
        head.push '\n'
      format "{head}{pad}{lead} {(constructor_text constructor (indent + 1) source)}")).collect!
    format "{header}\n{(.join "\n" printed)}"

pub(crate) headless : &Constructor -> &DataDecl -> bool
headless only decl =
  commented = only.leading.iter!.any (t -> t.kind != TriviaKind.BlankLines)
  only.name.text == decl.name.text and (decl.params.is_empty! or not decl.bounds.is_empty!) and (not decl.is_newtype or spelled_data decl) and not (only.fields == ConstructorFields.Unit) and not commented

pub(crate) errors_text : &ErrorsDecl -> usize -> String
errors_text decl indent =
  pad    = indent_text $ indent + 1
  header = format "{(visibility_text (&decl.visibility))}errors {decl.name.text}"
  | decl.variants.is_empty! = header
  | _                       =
    heads : Vec String = (decl.variants.iter!.map (variant ->
      mut head =
        | variant.from =
          path = variant.fields.first!.map_or String.new! tree_text
          format "from {path} as {variant.name.text}"
        | _            = variant.name.text.clone!
      | not variant.from =
        it = (&variant.fields).into_iter!
        loop
          Some ty = it.next! else break
          head.push ' '
          head.push_str (&tree_text ty)
      head)).collect!
    width = (heads.iter!.map String.len).max!.unwrap_or 0
    rows : Vec String = ((heads.iter!.zip (&decl.variants)).map (row ->
      head    = row.0
      variant = row.1
      gap     = " ".repeat (width - head.len!)
      format "{pad}{head}{gap}  {variant.message}")).collect!
    format "{header}\n{(.join "\n" rows)}"
```

`expanded_clauses` gives the equations to print. A single equation whose body is a ladder
of rows that each test a parameter against a pattern is printed as one equation per row,
which `ladder_equations` builds, unless the caller asked to keep ladders. The helpers
between check that each row is a plain pattern test and that the rewrite loses no binding.

```voltaic
pub(crate) expanded_clauses : &FnDecl -> &str -> Vec Clause
expanded_clauses decl source =
  | crate.format.ArityScope.keeps_ladders!                                       = decl.clauses.clone!
  | decl.clauses.as_slice! is [only] and (ladder_equations only source).is_some! = (ladder_equations only source).unwrap_or_default!
  | _                                                                            = decl.clauses.clone!

pub(crate) test_of : &Guard -> Option (String, Pattern)
test_of row =
  | &row.condition is Some condition =
    | condition.operands.as_slice! is [ConditionOperand.Pattern { pattern, source }] = named_test pattern source
    | _                                                                              = None
  | _                                = None

pub(crate) named_test : &Pattern -> &Expr -> Option (String, Pattern)
named_test pattern (Expr.Ident ident) = Some (ident.text.clone!, pattern.clone!)
named_test _ _ = None

is_path_binding : &Pattern -> bool
is_path_binding (Pattern.Binding ident) = ident.text.contains "::"
is_path_binding _ = false

has_record : &Pattern -> bool
has_record pattern =
  | pattern is Pattern.Record { .. }                                                                                                = true
  | pattern is Pattern.Apply { args = items, .. } or Pattern.Tuple { items, .. } or Pattern.Slice { items, .. } or Pattern.Or items = items.iter!.any has_record
  | pattern is Pattern.As { inner, .. }                                                                                             = has_record inner
  | _                                                                                                                               = false

pub(crate) binds : &Pattern -> &str -> bool
binds (Pattern.Binding ident) name = ident.text == name
binds _ _ = false

pub(crate) words : &str -> Vec String
words text =
  spaced : String    = (text.chars!.map word_char).collect!
  parts : Vec String = (spaced.split_whitespace!.map (w -> w.to_string!)).collect!
  parts

pub(crate) word_char : char -> char
word_char c =
  | c.is_alphanumeric! or c == '_' = c
  | _                              = ' '

pub(crate) mentions : &str -> &str -> bool
mentions text name = (words text).iter!.any (w -> w.as_str! == name)

pub(crate) unused_binding : &Pattern -> &str -> bool
unused_binding (Pattern.Binding ident) text = not mentions text (&ident.text)
unused_binding _ _ = false

pub(crate) is_wildcard : &Pattern -> bool
is_wildcard (Pattern.Wildcard _) = true
is_wildcard _ = false

is_binary : &Pattern -> bool
is_binary (Pattern.Binary { .. }) = true
is_binary _ = false

pub(crate) is_ident : &Expr -> bool
is_ident (Expr.Ident _) = true
is_ident _ = false

pub(crate) clause_rows : &Clause -> Option (Vec Guard)
clause_rows clause =
  | &clause.body is ClauseBody.Guarded rows = Some $ rows.clone!
  | &clause.body is ClauseBody.Plain block  =
    | block.stmts.as_slice! is [only] =
      | &only.expr is Expr.Ladder { rows, .. } and only.leading.is_empty! and only.trailing.is_none!                                 = Some $ rows.clone!
      | &only.expr is Expr.Case { scrutinee, arms, .. } and only.leading.is_empty! and only.trailing.is_none! and is_ident scrutinee =
        rows : Vec Guard = Vec.new!
        'done
          it = arms.iter!.enumerate!
          loop
            Some pair = it.next! else break
            arm = pair.1
            | arm.ty.is_some! or arm.r#guard.is_some! or not arm.leading.is_empty! or arm.trailing.is_some! =
              break 'done None
            wildcard = is_wildcard (&arm.pattern) and pair.0 > 0 and pair.0 + 1 == arms.len!
            shown =
              | wildcard = None
              | _        = Some (Condition
                operands: vec (ConditionOperand.Pattern pattern: arm.pattern.clone! source: (**scrutinee).clone!))
            at = arm.body.span!
            rows.push (Guard
              condition: shown
              body: Block
                stmts: vec (Stmt expr: arm.body.clone! span: at leading: Vec.new! trailing: None)
                span: at
              span: arm.span)
          Some rows
      | _                                                                                                                            = None
    | _                               = None

pub(crate) ladder_equations : &Clause -> &str -> Option (Vec Clause)
ladder_equations clause source =
  rows = clause_rows clause
  | not clause.wheres.is_empty! or not clause.refinements.is_empty! or rows.len! < 2 = None
  | _                                                                                =
    first = test_of $ &rows[0]
    at = clause.patterns.iter!.position (p -> binds p $ &first.0)
    last = rows.len! - 1
    others : Vec String = Vec.new!
    it0 = clause.patterns.iter!.enumerate!
    loop
      Some pair = it0.next! else break
      | pair.0 != at = others.extend (words $ &pattern_text pair.1)
    out : Vec Clause = Vec.new!
    'done
      it = rows.iter!.enumerate!
      loop
        Some pair = it.next! else break
        row = pair.1
        | (block_text (&row.body) 0 source).contains '\n' or mentions (&block_text (&row.body) 0 source) (&first.0) =
          break 'done None
        mut next = clause.clone!
        | pair.0 > 0 =
          next.leading = Vec.new!
          next.trailing = None
        next.body = ClauseBody.Plain $ row.body.clone!
        | pair.0 == last and row.condition.is_some! =
          break 'done None
        | pair.0 == last                            =
          next.patterns[at] = Pattern.Wildcard row.span
        | _                                         =
          found = test_of row
          | found.0 != first.0 or uneven_or (&found.1) or is_binary (&found.1) or is_path_binding (&found.1) or has_record (&found.1) or (words $ &pattern_text (&found.1)).iter!.any (w -> others.contains w) =
            break 'done None
          next.patterns[at] = found.1
        body_text = block_text (&row.body) 0 source
        jt = clause.patterns.iter!.enumerate!
        loop
          Some q = jt.next! else break
          | q.0 != at and unused_binding q.1 (&body_text) =
            next.patterns[q.0] = Pattern.Wildcard row.span
        out.push next
      Some out
```

`fn_text` prints a function: its signature line, then each equation.

```voltaic
pub(crate) fn_text : &FnDecl -> usize -> &str -> String
fn_text decl indent source =
  clauses = expanded_clauses decl source
  pad = indent_text indent
  lines : Vec String = Vec.new!
  vis = visibility_text $ &decl.visibility
  | signature_line decl source is Some signature =
    lines.push (owned_signature decl signature)
    vis = String.new!
  signed = (signature_line decl source).is_some!
  heads : Vec (Option usize) = (clauses.iter!.map (clause ->
    | not clause.leading.is_empty!                                                  = None
    | &clause.body is ClauseBody.Plain block and on_the_eq_line block clause signed = Some $ (clause_head clause (&head_name decl clause source) indent source).chars!.count!
    | _                                                                             = None)).collect!
  targets = column_targets $ heads
  it = clauses.iter!.enumerate!
  loop
    Some pair = it.next! else break
    clause = pair.1
    it1 = (&clause.leading).into_iter!
    loop
      Some trivium = it1.next! else break
      lines.push (trivia_text trivium 0)
    lines.push (format "{vis}{(clause_text clause (&head_name decl clause source) signed targets[pair.0] indent source)}")
    vis = String.new!
  lines.join (&format "\n{pad}")
```

`head_name` is an equation's head as that equation wrote it: an owned function's
equations each keep `Type.name` or `Type::name`, whichever the source had there, and not
the signature's spelling, because fmt keeps the spelling it is given and the `dotted`
rewrite is what respells ([doc 141 §1](<../../../docs/141 - Names, Records and Declarations.md#11-the-40-spelling>)).
A clause's span starts at its first parameter, so the head is read from the line before it.

```voltaic
head_name : &FnDecl -> &Clause -> &str -> String
head_name decl clause source =
  | &decl.owner is Some owner =
    spelled = format "{owner.text}.{decl.name.text}"
    before  = &source[0..clause.span.0]
    line    = (before.rfind '\n').map_or 0 (i -> i + 1)
    | before[line..before.len!].contains (&spelled) = spelled
    | _                                             = format "{owner.text}::{decl.name.text}"
  | _                         = decl.name.text.clone!
```

The declarations Voltaic 4 spells differently keep the spelling they were written in
([doc 138 §3.4](<../../../docs/138 - Voltaic 4 Plan of Plans.md#34-phase-2--the-additive-window>)).
`import_path` writes an import's path with `.` when the source did
([doc 141 §1](<../../../docs/141 - Names, Records and Declarations.md#11-the-40-spelling>)),
`indented_hatch` is a `rust` block written as an indented body rather than a string,
and `spelled_data` a newtype written `data Meters f64`
([doc 141 §5](<../../../docs/141 - Names, Records and Declarations.md>)), which prints
headless as any single-constructor `data` does. `uneven_or` is a pattern whose
alternatives bind different names, `| x is Some 0 or b`: as a ladder row that is rustc's
`E0408` on the row ([doc 139 §3.1](<../../../docs/139 - Voltaic 4 Tokens.md#31-the-40-spelling-and-the-grammar>)),
so the ladder is printed as written rather than as equations that would move the error.

```voltaic
pub(crate) import_path : &ImportDecl -> String
import_path decl =
  written = ArityScope.written decl.span
  | not written.contains "::" and written.contains '.' = decl.path.replace "::" "."
  | _                                                  = decl.path.clone!

indented_hatch : &InlineRust -> bool
indented_hatch decl =
  written = ArityScope.written decl.span
  (written.trim_start!.strip_prefix "rust").is_some_and (rest -> not rest.trim_start!.starts_with "\"\"\"")

pub(crate) spelled_data : &DataDecl -> bool
spelled_data decl =
  written = ArityScope.written decl.span
  first   = written.split_whitespace!.find (w -> *w == "data" or *w == "newtype")
  decl.is_newtype and first == Some "data"

uneven_or : &Pattern -> bool
uneven_or pattern =
  | pattern is Pattern.Or alts =
    seen : Option (Vec String) = None
    'done
      it = alts.iter!
      loop
        Some alt = it.next! else break
        mut names : Vec String = alt.binders!
        names.sort!
        | seen.as_ref!.is_some_and (before -> *before != names) =
          break 'done true
        seen = Some names
      false
  | _                          = false
```

A member of a class block under its type that takes the receiver is written without it:
the parser adds the receiver `it` and reads each bare field through it
([doc 141 §4](<../../../docs/141 - Names, Records and Declarations.md#41-the-40-spelling>)).
The receiver it adds has the span of the token it was put before, so `implied_receiver`
finds it by its text, which is not `it`, and `clause_head` leaves it out.

```voltaic
pub(crate) implied_receiver : &Pattern -> bool
implied_receiver (Pattern.Binding ident) = ArityScope.in_block! and ident.text == "it" and ArityScope.written ident.span != "it"
implied_receiver _ = false
```
