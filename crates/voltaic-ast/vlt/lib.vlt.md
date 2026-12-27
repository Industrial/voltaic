# The syntax tree

`voltaic-ast` is the tree the parser builds and every later stage reads: the formatter, the
driver, Lattice and the emitters. It holds types and a few walks over them, and no stage's
logic. A `Program` is a list of [items](item.vlt.md); a function body is a
[block](block.vlt.md) of statements over [expressions](expr.vlt.md) and
[patterns](pattern.vlt.md). [`section`](section.vlt.md) and [`unit`](unit.vlt.md) are the
nodes for operator sections, comprehensions and units of measure; [`subject`](subject.vlt.md)
and [`where_deps`](where_deps.vlt.md) are walks the parser and the formatter share; and
[`rust_word`](rust_word.vlt.md) escapes a name that is a Rust keyword, and
[`std_macro`](std_macro.vlt.md) is the table of Rust's standard macros. Every node carries
its byte span. This file declares the modules and re-exports the whole surface, so a stage
names `voltaic_ast::Expr`.

```voltaic
@!voltaic::propagate

module block
module expr
module item
module pattern
module rust_word
module section
module std_macro
module subject
module unit
module where_deps

pub import block.{Binding, Block, Condition, ConditionOperand, HANDLER, Stmt}
pub import expr.{BinaryOp, BitValue, CaseArm, DoForm, Expr, FieldInit, Ident, StrInterpPart, TypeExpr, UnaryOp}
pub import item.{ArgLabel, ClassDecl, ClassMember, Clause, ClauseBody, ConstDecl, Constraint, Constructor, ConstructorFields, DataDecl, ErrorVariant, ErrorsDecl, ExternBlock, FieldDecl, Fixity, FnDecl, ForeignFn, Guard, INTEGER_WIDTHS, ImportDecl, InlineRust, InstanceDecl, IntRange, Item, ModuleDecl, OperatorDecl, Param, PatternSynonym, Program, Refinement, Signature, SignatureHead, TestDecl, TypeAlias, TypeApp, Visibility, integer_value, leading, primitive_type, via_derive, width_limits}
pub import pattern.{BinaryLowering, BitField, ByteOrder, Pattern, RecordPatternField, binary_lowering, bit_runs, literal_value, little_refusal, unsigned_bytes, unsigned_type}
pub import rust_word::rust_word
pub import section.{Container, Qualifier, Section}
pub import std_macro.{STD_MACROS, StdMacro, std_macro}
pub import subject.{elide_subject, imply_subject, is_member}
pub import unit.{Dimension, Power, UnitDecl, UnitExpr, UnitFactor, capital}
pub import voltaic_lexer.{Span, Trivia, TriviaKind}
pub import where_deps.{where_cycle, where_edges}
```
