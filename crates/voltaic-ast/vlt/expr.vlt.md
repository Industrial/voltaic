# Expressions

`Expr` is every expression form, each variant with its span. The groups are calls and
member access (`Call`, `Field`, `Dot` for `.method x`, `Index`), operators (`Binary`,
`UserBinary`, `Unary`, `Section`, `Over`), literals and constructors (`Num`, `Quantity`,
`StrLit`, `StrInterp`, `Tuple`, `List`, `Record`, `BinaryBuild`, `Comprehension`), control
(`If`, `Case`, `Ladder` for a guard ladder, `Loop`, `For`, `Break`, `Continue`, `Return`,
`Try`), bindings and statements (`Binding`, `Assign`, `Item` for a local function, `Draw`
for `<-`), blocks (`Block`, `AsyncBlock`, `UnsafeBlock`, `TryBlock`, `BindBlock`, `Do`),
and Rust passed through (`RustHatch`, `MacroCall`, `MacroVerbatim`).

The methods on `Expr` are the questions every stage asks: `span`; `is_statement_form`, for
an expression that cannot stand as a value; `is_control_flow`; `comparison_chain`, which
reads `a < b < c` as its operands and operators; and `statement_blocks`, the blocks an
expression holds as statements.

```voltaic
import crate.Pattern
import crate.section.Section

@derive Debug Clone PartialEq Eq
pub data Expr
  = Call
    callee    (Box Expr)
    args      (Vec Expr)
    is_dollar bool
    span      Span
  | Field
    recv (Box Expr)
    name Ident
    span Span
  | Dot
    recv (Box Expr)
    name Ident
    args (Vec Expr)
    span Span
  | Index
    recv  (Box Expr)
    index (Box Expr)
    span  Span
  | Binary
    op   BinaryOp
    lhs  (Box Expr)
    rhs  (Box Expr)
    span Span
  | UserBinary
    spelling   Ident
    fixity     crate.Fixity
    precedence u8
    target     String
    lhs        (Box Expr)
    rhs        (Box Expr)
    span       Span
  | Over
    selector (Vec Ident)
    function (Box Expr)
    place    (Box Expr)
    span     Span
  | Unary
    op      UnaryOp
    operand (Box Expr)
    span    Span
  | Paren
    inner (Box Expr)
    span  Span
  | Path
    text String
    span Span
  | Lambda
    params  (Vec crate.Param)
    body    (Box Expr)
    is_move bool
    span    Span
  | MethodRef
    name Ident
    span Span
  | AsyncBlock
    body    crate.Block
    is_move bool
    span    Span
  | UnsafeBlock
    body crate.Block
    span Span
  | TryBlock
    body crate.Block
    span Span
  | BindBlock
    method crate.Ident
    body   crate.Block
    span   Span
  | Do
    body crate.Block
    form DoForm
    span Span
  | Ascribe
    inner (Box Expr)
    ty    TypeExpr
    span  Span
  | Cast
    inner (Box Expr)
    ty    TypeExpr
    span  Span
  | ModeAscribe
    inner (Box Expr)
    mode  Ident
    span  Span
  | Is
    inner   (Box Expr)
    pattern Pattern
    span    Span
  | StrLit
    value String
    span  Span
  | StrInterp
    parts (Vec crate.StrInterpPart)
    span  Span
  | Tuple
    items (Vec Expr)
    span  Span
  | ArrayRepeat
    value (Box Expr)
    count (Box Expr)
    span  Span
  | BinaryBuild
    fields (Vec BitValue)
    tail   (Option (Box Expr))
    span   Span
  | RawLit
    text String
    span Span
  | Record
    head   (Box Expr)
    fields (Vec FieldInit)
    base   (Option (Box Expr))
    span   Span
  | List
    items (Vec Expr)
    span  Span
  | Comprehension
    element    (Box Expr)
    qualifiers (Vec Qualifier)
    container  crate.Container
    parallel   bool
    span       Span
  | If
    condition   crate.Condition
    then_block  crate.Block
    r#otherwise (Option crate.Block)
    span        Span
  | Block
    label (Option String)
    body  crate.Block
    span  Span
  | Try
    inner (Box Expr)
    span  Span
  | Unit
    span Span
  | Section
    section Section
    span    Span
  | Case
    scrutinee (Box Expr)
    arms      (Vec CaseArm)
    span      Span
  | Ladder
    rows (Vec crate.Guard)
    span Span
  | Num
    text String
    span Span
  | Quantity
    value (Box Expr)
    unit  crate.UnitExpr
    span  Span
  | Bool
    value bool
    span  Span
  | Char
    value char
    span  Span
  | SelfField
    name Ident
    span Span
  | SelfType
    name Ident
    span Span
  | Ident Ident

  | Binding (Box crate.Binding)
  | Item
    item (Box crate.Item)
    span Span
  | Return
    value (Option (Box Expr))
    span  Span
  | Draw
    name  Ident
    value (Box Expr)
    span  Span
  | Await
    pattern (Option crate.Pattern)
    value   (Box Expr)
    span    Span
  | Assign
    target (Box Expr)
    op     (Option BinaryOp)
    value  (Box Expr)
    span   Span
  | For
    binder    Ident
    source    (Box Expr)
    body      crate.Block
    label     (Option String)
    cursor    (Option Ident)
    into_iter bool
    span      Span
  | Loop
    body  crate.Block
    label (Option String)
    span  Span
  | Break
    label (Option String)
    value (Option (Box Expr))
    span  Span
  | Continue
    label (Option String)
    span  Span
  | RustHatch
    code String
    span Span
  | MacroCall
    name String
    args (Vec Expr)
    span Span
  | MacroVerbatim
    name      String
    open      char
    body      String
    indented  bool
    body_span Span
    span      Span

  pub span : Span
  span =
    | it is Call { span, .. } or Field { span, .. } or Dot { span, .. } or Index { span, .. } or Binary { span, .. } or Unary { span, .. } or Paren { span, .. } or Path { span, .. } or Lambda { span, .. } or MethodRef { span, .. } or AsyncBlock { span, .. } or UnsafeBlock { span, .. } or TryBlock { span, .. } or BindBlock { span, .. } or Do { span, .. } or Ascribe { span, .. } or Cast { span, .. } or Is { span, .. } or ModeAscribe { span, .. } or StrLit { span, .. } or StrInterp { span, .. } or Tuple { span, .. } or ArrayRepeat { span, .. } or BinaryBuild { span, .. } or RawLit { span, .. } or Case { span, .. } or Ladder { span, .. } or Record { span, .. } or Expr.Section { span, .. } or Try { span, .. } or Item { span, .. } or If { span, .. } or Block { span, .. } or List { span, .. } or Comprehension { span, .. } or Num { span, .. } or Quantity { span, .. } or Bool { span, .. } or Char { span, .. } or SelfField { span, .. } or SelfType { span, .. } or Return { span, .. } or Draw { span, .. } or Await { span, .. } or Assign { span, .. } or For { span, .. } or Loop { span, .. } or Break { span, .. } or Continue { span, .. } or MacroCall { span, .. } or MacroVerbatim { span, .. } or RustHatch { span, .. } or UserBinary { span, .. } or Over { span, .. } or Unit { span } = *span
    | it is Ident i                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      = i.span
    | it is Binding b                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    = b.span

  pub is_statement_form : bool
  is_statement_form =
    own =
      | it is Binding _ or Item { .. } or Return { .. } or Draw { .. } or Await { .. } or Assign { .. } = true
      | _                                                                                                 = false
    own or it.is_control_flow!

  pub is_control_flow : bool
  is_control_flow =
    | it is If { .. } or For { .. } or Loop { .. } or Break { .. } or Continue { .. } = true
    | _                                                                                 = false

  pub comparison_chain : Option (&Expr, Vec (BinaryOp, &Expr))
  comparison_chain =
    | it is Expr.Binary { op = BinaryOp.And, lhs, rhs, .. } =
      | rhs.as_ref! is Expr.Binary { op = last, lhs = middle, rhs = right, .. } =
        last.compare_method!?
        'done
          found =
            | lhs.comparison_chain! is Some nested                                                             = nested
            | lhs.as_ref! is Expr.Binary { op, lhs = first, rhs = second, .. } and op.compare_method!.is_some! = (first.as_ref!, vec (*op, second.as_ref!))
            | _                                                                                                =
              break 'done None
          shared = found.1.last!.1
          | shared.span! != middle.span! or shared != middle.as_ref! = None
          | _                                                        =
            found.1.push (*last, right.as_ref!)
            Some found
      | _                                                                       = None
    | _                                                       = None

  pub statement_blocks : Vec (&crate.Block)
  statement_blocks =
    | it is If { then_block, r#otherwise, .. }                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      =
      | r#otherwise is Some other = [then_block, other] : Vec (&crate::Block)
      | r#otherwise is None       = [then_block] : Vec (&crate::Block)
    | it is For { body, .. } or Loop { body, .. }                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                   = [body] : Vec (&crate::Block)
    | it is Binding b                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                               = b.r#otherwise.iter!.collect!
    | it is Item { .. } or Call { .. } or Field { .. } or Dot { .. } or Index { .. } or Binary { .. } or Unary { .. } or Paren { .. } or Path { .. } or Lambda { .. } or MethodRef { .. } or AsyncBlock { .. } or UnsafeBlock { .. } or TryBlock { .. } or BindBlock { .. } or Do { .. } or Ascribe { .. } or Cast { .. } or Is { .. } or ModeAscribe { .. } or StrLit { .. } or StrInterp { .. } or Tuple { .. } or ArrayRepeat { .. } or BinaryBuild { .. } or RawLit { .. } or Record { .. } or List { .. } or Comprehension { .. } or Block { .. } or Try { .. } or Unit { .. } or Expr.Section { .. } or Case { .. } or Ladder { .. } or Num { .. } or Quantity { .. } or Bool { .. } or Char { .. } or SelfField { .. } or SelfType { .. } or Return { .. } or Draw { .. } or Await { .. } or Assign { .. } or Break { .. } or Continue { .. } or MacroCall { .. } or MacroVerbatim { .. } or RustHatch { .. } or UserBinary { .. } or Over { .. } or Ident _ = Vec.new!
```

`BitValue` is one field of a binary construction `<<v:16, …>>`: the value, its width in
bits and its byte order.

```voltaic
@derive Debug Clone PartialEq Eq
pub data BitValue
  pub value Expr
  pub width usize
  pub order crate.ByteOrder
  pub span  Span
```

`BinaryOp` is every built-in binary operator. `rust_text` and `voltaic_text` spell it,
`power` is its binding strength, and the broadcast operators `.+`, `.-`, `.*` and `./` map
to and from their scalar forms through `broadcast_of` and `is_broadcast`. `compare_method`,
`flipped` and `ascends` serve comparison chains and ranges.

```voltaic
@derive Debug Clone Copy PartialEq Eq
pub data BinaryOp
  = Add
  | Sub
  | Mul
  | Div
  | Rem
  | Eq
  | Ne
  | Lt
  | Gt
  | Le
  | Ge
  | And
  | Or
  | BitAnd
  | BitOr
  | BitXor
  | Shl
  | Shr
  | Range
  | RangeInclusive
  | Coalesce
  | Catch
  | Else
  | BroadcastAdd
  | BroadcastSub
  | BroadcastMul
  | BroadcastDiv

  pub rust_text : Self -> Option (&'static str)
  rust_text =
    | it is Coalesce or Catch or Else                                    = None
    | it is BroadcastAdd or BroadcastSub or BroadcastMul or BroadcastDiv = None
    | it is Add                                                          = Some "+"
    | it is Sub                                                          = Some "-"
    | it is Mul                                                          = Some "*"
    | it is Div                                                          = Some "/"
    | it is Rem                                                          = Some "%"
    | it is Eq                                                           = Some "=="
    | it is Ne                                                           = Some "!="
    | it is Lt                                                           = Some "<"
    | it is Gt                                                           = Some ">"
    | it is Le                                                           = Some "<="
    | it is Ge                                                           = Some ">="
    | it is And                                                          = Some "&&"
    | it is Or                                                           = Some "||"
    | it is BitAnd                                                       = Some "&"
    | it is BitOr                                                        = Some "|"
    | it is BitXor                                                       = Some "^"
    | it is Shl                                                          = Some "<<"
    | it is Shr                                                          = Some ">>"
    | it is Range                                                        = Some ".."
    | it is RangeInclusive                                               = Some "..="

  pub voltaic_text : Self -> &'static str
  voltaic_text =
    | it is Coalesce     = "??"
    | it is Catch        = "catch"
    | it is Else         = "else"
    | it is BroadcastAdd = ".+"
    | it is BroadcastSub = ".-"
    | it is BroadcastMul = ".*"
    | it is BroadcastDiv = "./"
    | it is other        =
      | other.rust_text! is Some text = text
      | other.rust_text! is None      = unreachable!

  pub power : Self -> u8
  power =
    | it is Coalesce or Catch or Else        = 3
    | it is Range or RangeInclusive          = 5
    | it is Or                               = 7
    | it is And                              = 9
    | it is Eq or Ne or Lt or Gt or Le or Ge = 11
    | it is BitOr                            = 13
    | it is BitXor                           = 15
    | it is BitAnd                           = 17
    | it is Shl or Shr                       = 19
    | it is Add or Sub                       = 21
    | it is Mul or Div or Rem                = 23
    | it is BroadcastAdd or BroadcastSub     = 21
    | it is BroadcastMul or BroadcastDiv     = 23

  pub broadcast_of : Self -> Option Self
  broadcast_of =
    | it is BroadcastAdd = Some Add
    | it is BroadcastSub = Some Sub
    | it is BroadcastMul = Some Mul
    | it is BroadcastDiv = Some Div
    | _                    = None

  pub is_broadcast : Self -> bool
  is_broadcast = it.broadcast_of!.is_some!

  pub is_range : Self -> bool
  is_range =
    | it is Range or RangeInclusive = true
    | _                               = false

  pub compare_method : Self -> Option (&'static str)
  compare_method =
    | it is Eq = Some "eq"
    | it is Ne = Some "ne"
    | it is Lt = Some "lt"
    | it is Gt = Some "gt"
    | it is Le = Some "le"
    | it is Ge = Some "ge"
    | _          = None

  pub flipped : Self -> Option Self
  flipped =
    | it is Eq = Some Eq
    | it is Ne = Some Ne
    | it is Lt = Some Gt
    | it is Gt = Some Lt
    | it is Le = Some Ge
    | it is Ge = Some Le
    | _          = None

  pub ascends : Self -> Option bool
  ascends =
    | it is Lt or Le = Some true
    | it is Gt or Ge = Some false
    | _                = None
```

`DoForm` records whether a `do` block's form has been decided, `CaseArm` is one arm of a
`case` with its pattern, optional type, guard, body and comments, and `FieldInit` one
`name = value` in a record, the value absent for the shorthand `name`.

```voltaic
@derive Debug Clone Copy PartialEq Eq
pub data DoForm
  = Unresolved
  | Statement

@derive Debug Clone PartialEq Eq
pub data CaseArm
  pub pattern  Pattern
  pub ty       (Option crate.TypeExpr)
  pub r#guard  (Option crate.Condition)
  pub body     Expr
  pub span     Span
  pub leading  (Vec voltaic_lexer.Trivia)
  pub trailing (Option voltaic_lexer.Trivia)

@derive Debug Clone PartialEq Eq
pub data FieldInit
  pub name  Ident
  pub value (Option Expr)
  pub span  Span
```

`Ident` is a name with its span. `StrInterpPart` is a piece of an interpolated string,
`TypeExpr` a type kept as its written text, since Voltaic writes types through to Rust
rather than modelling them, and `UnaryOp` a prefix operator with its Rust spelling.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Ident
  pub text String
  pub span Span

@derive Debug Clone PartialEq Eq
pub data StrInterpPart
  = Text String
  | Interp
    expr crate.Expr
    spec (Option String)

@derive Debug Clone PartialEq Eq
pub data TypeExpr
  pub text String
  pub span Span

@derive Debug Clone Copy PartialEq Eq
pub data UnaryOp
  = Neg
  | Not
  | Ref
  | RefMut
  | RawConst
  | RawMut
  | Deref
  | Reify

  pub rust_text : Self -> &'static str
  rust_text =
    | it is Neg      = "-"
    | it is Not      = "!"
    | it is Ref      = "&"
    | it is RefMut   = "&mut "
    | it is RawConst = "&raw const "
    | it is RawMut   = "&raw mut "
    | it is Deref    = "*"
    | it is Reify    = "~"
```
