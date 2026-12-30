# Units of measure

A `unit` declaration names a base unit or defines one from others, and a number may then
carry a unit, `9.81 m/s²` ([doc 104](<../../../docs/104 - 106 - Units of Measure.md>)).
`UnitTable` is what the parser knows about a file's units: each declared name with its
dimension, the number of base units, and the dimensions measured values use. `used` lists
the dimensions the emitter must declare types for.

```voltaic
import voltaic_ast.{Dimension, Ident, TypeExpr, UnitDecl, UnitExpr, UnitFactor, Visibility, primitive_type}
import voltaic_lexer.{Span, Token, TokenKind, Trivia}

import crate.ParseError
import crate.signature.type_vars
import crate.token.token_text

@derive Debug Clone Default
pub(crate) data UnitTable
  entries  (Vec (String, Dimension))
  bases    usize
  measured (Vec Dimension)
  named    (Vec String)

  pub(crate) used : Vec Dimension
  used =
    found = it.dimensions!
    each = measured.iter!
    loop
      Some one = each.next! else break
      | not found.contains one = found.push one.clone!
    found

  pub(crate) measure : &mut Self -> &Dimension -> ()
  measure dimension =
    | not dimension.is_dimensionless! and not measured.contains dimension = measured.push dimension.clone!

  pub(crate) declared : &Self -> &str -> bool
  declared name = named.iter!.any (n -> n == name)

  pub(crate) remember : &mut Self -> &str -> ()
  remember name = named.push name.to_string!

  pub(crate) find : &Self -> &str -> Option (&Dimension)
  find name = (entries.iter!.find (e -> e.0 == name)).map (e -> &e.1)

  pub(crate) is_empty : bool
  is_empty = entries.is_empty!

  pub(crate) dimensions : Vec Dimension
  dimensions = (entries.iter!.map (e -> e.1.clone!)).collect!

  declare_base : &mut Self -> String -> ()
  declare_base name =
    | (it.find (&name)).is_some! = ()
    | _                            =
      entries.push (name.clone!, Dimension.base bases (&name))
      bases += 1

  declare : &mut Self -> String -> Dimension -> ()
  declare name dimension =
    | (it.find (&name)).is_some! = ()
    | _                            = entries.push (name, dimension)
```

`UnitTable::scan_from` reads every unit declaration from the tokens before parsing begins,
so a unit may be used above its declaration. It adds them to a table that `seeded` fills
with the units imported from other files, empty when there are none: those keep the base
indices their own file gave them, and this file's bases are numbered after them.

```voltaic
pub(crate) UnitTable.seeded : &[(String, Dimension)] -> UnitTable
UnitTable.seeded seeds =
  table = UnitTable.default!
  it = seeds.iter!
  loop
    Some seed = it.next! else break
    table.entries.push seed.clone!
    each = seed.1.powers.iter!
    loop
      Some power = each.next! else break
      table.bases = table.bases.max $ power.base + 1
  table

pub(crate) UnitTable.scan_from : UnitTable -> &[Token] -> UnitTable
UnitTable.scan_from seeded toks =
  table = seeded
  pending : Vec (String, usize) = Vec.new!
  depth : i32 = 0
  i = 0
  loop
    | i >= toks.len! =
      break
    kind = &toks[i].kind
    | kind is TokenKind.Indent             =
      depth += 1
    | kind is TokenKind.Dedent             =
      depth -= 1
    | depth == 0 and starts_an_item toks i =
      at = past_visibility toks i
      | declared_name toks at is Some name =
        | ends_a_line toks $ at + 2                                     = table.declare_base name
        | (toks.get (at + 2)).is_some_and (t -> t.kind == TokenKind.Eq) = pending.push (name, at + 3)
    | _                                    = ()
    i += 1
  progress = true
  loop
    | not progress =
      break
    progress = false
    mut waiting : Vec (String, usize) = Vec.new!
    it = pending.into_iter!
    loop
      Some entry = it.next! else break
      from  = entry.1.min $ toks.len!
      found = read (&toks[from..toks.len!]) $ table
      | found is Some reading and ends_a_line toks (entry.1 + reading.taken) =
        table.declare entry.0 reading.dimension
        progress = true
      | _                                                                    = waiting.push entry
    pending = waiting
  table

starts_an_item : &[Token] -> usize -> bool
starts_an_item toks i =
  | i == 0 = true
  | _      =
    | toks[i - 1].kind is TokenKind.Newline or TokenKind.Dedent = true
    | _                                                         = false

past_visibility : &[Token] -> usize -> usize
past_visibility toks i =
  | toks[i].kind != TokenKind.Kw Keyword.Pub                             = i
  | not (toks.get (i + 1)).is_some_and (t -> t.kind == TokenKind.LParen) = i + 1
  | _                                                                    =
    at = i + 2
    loop
      | at >= toks.len! or toks[at].kind == TokenKind.RParen =
        break
      at += 1
    at + 1

declared_name : &[Token] -> usize -> Option String
declared_name toks at =
  head = toks.get at
  | &head.kind is TokenKind.Ident word =
    | word != "unit" = None
    | _              =
      named = toks.get (at + 1)
      | &named.kind is TokenKind.Ident name = Some $ name.clone!
      | _                                   = None
  | _                                  = None

ends_a_line : &[Token] -> usize -> bool
ends_a_line toks at =
  | toks.get at is Some t =
    | t.kind is TokenKind.Newline or TokenKind.Eof or TokenKind.Dedent = true
    | _                                                                = false
  | _                     = true
```

`Reading` is a unit expression read from tokens, with how many tokens it took. `read`
reads one, a product of declared units with integer or superscript powers.

```voltaic
@derive Debug Clone
pub(crate) data Reading
  factors   (Vec UnitFactor)
  dimension Dimension
  text      String
  span      Span
  taken     usize

  pub(crate) expr : &Self -> UnitExpr
  expr = UnitExpr
    text: it.text.clone!
    factors: it.factors.clone!
    dimension: it.dimension.clone!
    span: it.span

pub(crate) read : &[Token] -> &UnitTable -> Option Reading
read toks table =
  factors : Vec UnitFactor = Vec.new!
  dimension = Dimension.default!
  text = String.new!
  below = false
  i = 0
  loop
    Some tok = toks.get i else break
    TokenKind.Ident name = &tok.kind else break
    Some unit = table.find name else break
    mut exponent : i32 = 1
    text.push_str name
    i += 1
    | power_at toks i is Some found =
      exponent = found.0
      text.push_str (&found.1)
      i = found.2
    signed =
      | below = -exponent
      | _     = exponent
    factors.push (UnitFactor name: (Ident text: name.clone! span: tok.span) exponent: signed)
    scaled    = unit.raised signed
    dimension = dimension.times $ &scaled
    Some sep = toks.get i else break
    joins =
      | sep.kind is TokenKind.Slash or TokenKind.Star or TokenKind.MiddleDot = not sep.ws_before
      | _                                                                    = false
    continues = (toks.get (i + 1)).is_some_and (next -> not next.ws_before and named_unit next table)
    | not joins or not continues =
      break

    | sep.kind == TokenKind.Slash =
      below = true
    spelled = token_text $ &sep.kind
    text.push_str (&spelled)
    i += 1
  | factors.is_empty! = None
  | _                 = Some (Reading
    factors: factors
    dimension: dimension
    text: text
    span: (toks[0].span.0, toks[i - 1].span.1)
    taken: i)

named_unit : &Token -> &UnitTable -> bool
named_unit tok table =
  | &tok.kind is TokenKind.Ident name = (table.find name).is_some!
  | _                                 = false

power_at : &[Token] -> usize -> Option (i32, String, usize)
power_at toks at =
  tok = toks.get at
  | tok.ws_before = None
  | _             =
    | &tok.kind is TokenKind.Superscript text =
      value = superscript_value text
      Some (value, text.clone!, at + 1)
    | _                                       =
      | tok.kind != TokenKind.Caret = None
      | _                           =
        i           = at + 1
        mut spelled = "^".to_string!
        sign : i32  = 1
        | (toks.get i).is_some_and (t -> t.kind == TokenKind.Minus and not t.ws_before) =
          sign = -1
          spelled.push '-'
          i += 1
        digits_at = toks.get i
        | &digits_at.kind is TokenKind.Int digits =
          | digits_at.ws_before = None
          | _                   =
            parsed : Result i32 std.num.ParseIntError = digits.parse!
            | parsed is Ok value =
              spelled.push_str digits
              Some (sign * value, spelled, i + 1)
            | _                  = None
        | _                                       = None

superscript_value : &str -> Option i32
superscript_value text =
  sign : i32  = 1
  value : i32 = 0
  digits      = 0
  it = text.chars!.enumerate!
  loop
    Some pair = it.next! else break
    | pair.1 == '⁻' and pair.0 == 0 =
      sign = -1
      ()
    | _                             =
      digit = ("⁰¹²³⁴⁵⁶⁷⁸⁹".chars!.position (c -> c == pair.1))?
      value = value * 10 + digit as i32
      digits += 1
  | digits == 0 = None
  | _           = Some $ sign * value
```

`numeric_type` and `measured_type` name the type of a measured value. `unit_item` and
`unit_decl` read a `unit` declaration, and the functions after them recognise a measured
literal or a unit word after a number. `unit_variables` checks the unit names in a
signature's types.

```voltaic
pub(crate) numeric_type : &str -> bool
numeric_type word = primitive_type word and word != "bool" and word != "char" and word != "str"

pub(crate) measured_type : &str -> &Dimension -> String
measured_type numeric dimension =
  | dimension.is_dimensionless! = numeric.to_string!
  | _                           = format "{dimension.rust_name!} {numeric}"

skip : &mut Parser -> usize -> ()
skip p count =
  each = (0..count).into_iter!
  loop
    Some _step = each.next! else break
    p.advance!

pub(crate) unit_item : &mut Parser -> Vec Trivia -> usize -> Visibility -> Result Item ParseError
unit_item p leading start visibility =
  decl = unit_decl p leading start visibility
  (p.newline_with_trailing "expected a line break after the unit")?
  Ok $ Item.UnitDecl decl

unit_decl : &mut Parser -> Vec Trivia -> usize -> Visibility -> Result UnitDecl ParseError
unit_decl p leading start visibility =
  p.advance!
  name = p.ident "expected the unit's name"
  'done
    | p.units.declared (&name.text) = Err $ ParseError.r#with Code.UnitShape (format "`{name.text}` is declared as a unit twice") name.span
    | _                             =
      | (p.units.find (&name.text)).cloned! is Some dimension =
        definition =
          | p.check (&TokenKind.Eq) =
            p.advance!
            Some reading = read p.rest! $ &p.units else break 'done Err $ ParseError.with_help Code.UnitShape "expected a unit expression after `=`" "a derived unit is a product of declared units, written without spaces: `unit N = kg·m/s²`, or `unit N = kg*m/s^2`" p.peek_span!
            skip p reading.taken
            Some $ reading.expr!
          | _                       = None
        p.units.remember (&name.text)
        Ok (UnitDecl
          name: name
          definition: definition
          dimension: dimension
          visibility: visibility
          span: (start, p.prev_span!.1)
          leading: leading)
      | _                                                     =
        message =
          | undeclared p is Some missing = format "`{name.text}` is derived from `{missing}`, which is not a declared unit"
          | _                            = format "`{name.text}` cannot be read as a unit here"
        loop
          | p.check (&TokenKind.Newline) or p.at_eof! =
            break
          p.advance!
        Err $ ParseError.with_help Code.UnitShape message "a unit is declared at the left margin of a file, as `unit m`, or derived from units declared there, as `unit N = kg·m/s²`" name.span

pub(crate) declares_a_unit : &Parser -> bool
declares_a_unit p =
  | &p.peek!.kind is TokenKind.Ident word =
    | word != "unit" = false
    | _              =
      | p.peek_at 1 is Some named =
        | &named.kind is TokenKind.Ident name =
          | p.peek_at 2 is Some after =
            | after.kind is TokenKind.Newline or TokenKind.Eof or TokenKind.Dedent = true
            | after.kind is TokenKind.Eq                                           = (p.units.find name).is_some! or unit_marked p
            | _                                                                    = false
          | _                         = true
        | _                                   = false
      | _                         = false
  | _                                     = false

unit_marked : &Parser -> bool
unit_marked p =
  k = 3
  'done
    loop
      Some tok = p.peek_at k else break
      | tok.kind is TokenKind.Newline or TokenKind.Eof             =
        break
      | tok.kind is TokenKind.MiddleDot or TokenKind.Superscript _ =
        break 'done true
      | _                                                          = ()
      k += 1
    false

undeclared : &Parser -> Option String
undeclared p =
  k = 0
  'done
    loop
      Some tok = p.peek_at k else break
      | tok.kind is TokenKind.Newline or TokenKind.Eof                     =
        break
      | &tok.kind is TokenKind.Ident name and (p.units.find name).is_none! =
        break 'done Some $ name.clone!
      | _                                                                  = ()
      k += 1
    None

pub(crate) measured_literal : &mut Parser -> Expr -> Expr
measured_literal p number =
  | p.units.is_empty! or not p.peek!.ws_before = number
  | _                                          =
    | (read p.rest! $ &p.units) is Some reading =
      skip p reading.taken
      p.units.measure (&reading.dimension)
      span = (number.span!.0, reading.span.1)
      Expr.Quantity
        value: Box.new number
        unit: reading.expr!
        span: span
    | _                                         = number

pub(crate) measured_word : &mut Parser -> Option String
measured_word p =
  | p.units.is_empty! = None
  | _                 =
    | &p.peek!.kind is TokenKind.Ident numeric =
      | not numeric_type numeric = None
      | _                        =
        next = p.peek_at 1
        | not next.ws_before = None
        | _                  =
          word    = numeric.clone!
          rest    = p.rest!
          reading = (read (&rest[1..rest.len!]) $ &p.units)?
          p.advance!
          skip p reading.taken
          p.units.measure (&reading.dimension)
          Some $ measured_type (&word) $ &reading.dimension
    | _                                        = None

pub(crate) unit_variables : &Parser -> &[TypeExpr] -> Result () ParseError
unit_variables p types = 'done
  | p.units.is_empty! = Ok ()
  | _                 =
    it = types.iter!
    loop
      Some ty = it.next! else break
      it1 = (type_vars $ &[ty.text.as_str!]).into_iter!
      loop
        Some var = it1.next! else break
        | (p.units.find (&var)).is_some! =
          message = format "`{var}` is declared as a unit, so it cannot also be a type variable"
          break 'done Err $ ParseError.with_help Code.UnitShape message "a unit is written after a numeric type, as in `f64 {var}`. Rename the type variable: one name has one meaning" ty.span
    Ok ()

test "a quotient reads as one unit"
  toks      = (voltaic_lexer.lex "m/s²\n").expect "should lex"
  mut table = UnitTable.default!
  table.declare_base "m".to_string!
  table.declare_base "s".to_string!
  reading = (read (&toks) $ &table).expect "should read"
  assert_eq reading.dimension.rust_name! "MPerS2"
  assert_eq reading.text "m/s²"
  assert_eq reading.taken 4

test "the ascii spelling reads as the same unit"
  toks      = (voltaic_lexer.lex "m/s^2\n").expect "should lex"
  mut table = UnitTable.default!
  table.declare_base "m".to_string!
  table.declare_base "s".to_string!
  reading = (read (&toks) $ &table).expect "should read"
  assert_eq reading.dimension.rust_name! "MPerS2"
  assert_eq reading.text "m/s^2"

test "a spaced operator ends the unit"
  toks      = (voltaic_lexer.lex "m / s\n").expect "should lex"
  mut table = UnitTable.default!
  table.declare_base "m".to_string!
  table.declare_base "s".to_string!
  reading = (read (&toks) $ &table).expect "should read"
  assert_eq reading.taken 1

test "a derived unit is found ahead of its use"
  toks  = (voltaic_lexer.lex "unit N = kg·m/s²\nunit kg\nunit m\nunit s\n").expect "should lex"
  table = UnitTable.scan_from UnitTable.default! $ &toks
  found = (table.find "N").expect "N is declared"
  assert_eq found.rust_name! "KgMPerS2"

test "an equation named unit is not a declaration"
  toks  = (voltaic_lexer.lex "unit x = pure x\n").expect "should lex"
  table = UnitTable.scan_from UnitTable.default! $ &toks
  assert $ table.is_empty!

test "a negative superscript is a power"
  assert_eq (superscript_value "⁻¹") (Some $ -1)
  assert_eq (superscript_value "²") (Some 2)
  assert_eq (superscript_value "⁻") None
```
