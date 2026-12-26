# voltaic 2 signature sidecar — generated, do not edit
span : Item -> Span @ it shared
bounds : IntRange -> Option<(i128, i128)> ! none @ it shared
width : IntRange -> Option<String> ! none @ it shared
integer_value : &str -> Option<i128> ! none @ text shared
width_limits : &str -> Option<(i128, i128)> ! none @ name shared
plain : ClauseBody -> Option<&Block> ! none @ it shared
is_states : DataDecl -> bool @ it shared
phantoms : DataDecl -> Vec<String> @ it shared
mentions_word : &ConstructorFields -> &str -> bool @ fields shared, word shared
powers : Fixity -> u8 -> (u8, u8) @ it owned, precedence shared
keyword : Fixity -> &str @ it owned
from_keyword : &str -> Option<Fixity> ! none @ __vlt_a0 shared
leading : &Item -> &[Trivia] @ item shared
via_derive : &Trivia -> Option<(Vec<String>, Vec<String>)> ! none @ t shared
primitive_type : &str -> bool @ __vlt_a0 shared
returns_unit : Signature -> bool @ it shared
rust_text : TypeApp -> String @ it shared
vars : TypeApp -> Vec<&str> @ it shared
is_lifetime : &str -> bool @ text shared
is_var : &str -> bool @ text shared
rust_name : &str -> String @ text shared
rust_text : Visibility -> String @ it shared
INTEGER_WIDTHS : &[(&str, i128, i128)]
Program.items field
Program.span field
Program.trailing field
Program.labels field
Program.units field
ArgLabel.name field
ArgLabel.span field
Item.0 field
Item.span method
ClassDecl.name field
ClassDecl.params field
ClassDecl.supers field
ClassDecl.members field
ClassDecl.heads field
ClassDecl.visibility field
ClassDecl.is_unsafe field
ClassDecl.span field
ClassDecl.leading field
ClassMember.name field
ClassMember.generics field
ClassMember.value field
ClassMember.leading field
ClassMember.ty field
ClassMember.visibility field
ClassMember.0 field
Clause.patterns field
Clause.body field
Clause.wheres field
Clause.span field
Clause.trailing field
Clause.leading field
Clause.refinements field
IntRange.low field
IntRange.high field
IntRange.repr field
IntRange.span field
IntRange.bounds method
IntRange.width method
Refinement.param field
Refinement.name field
Refinement.predicate field
Refinement.span field
ClauseBody.0 field
ClauseBody.plain method
ConstDecl.name field
ConstDecl.owner field
ConstDecl.ty field
ConstDecl.value field
ConstDecl.is_static field
ConstDecl.inferred field
ConstDecl.visibility field
ConstDecl.span field
ConstDecl.leading field
Constraint.trait_name field
Constraint.var field
Constraint.span field
SignatureHead.types field
SignatureHead.bounds field
SignatureHead.r#given field
SignatureHead.predicates field
SignatureHead.ensures field
SignatureHead.is_const field
SignatureHead.is_async field
SignatureHead.is_unsafe field
SignatureHead.abi field
Constructor.name field
Constructor.fields field
Constructor.field_visibility field
Constructor.message field
Constructor.from field
Constructor.leading field
Constructor.span field
ConstructorFields.0 field
DataDecl.name field
DataDecl.generics field
DataDecl.constructors field
DataDecl.derives field
DataDecl.no_copy field
DataDecl.is_newtype field
DataDecl.is_union field
DataDecl.visibility field
DataDecl.span field
DataDecl.leading field
DataDecl.refinement field
DataDecl.params field
DataDecl.bounds field
DataDecl.range field
DataDecl.is_states method
DataDecl.phantoms method
ErrorVariant.name field
ErrorVariant.fields field
ErrorVariant.from field
ErrorVariant.message field
ErrorVariant.leading field
ErrorVariant.span field
ErrorsDecl.name field
ErrorsDecl.variants field
ErrorsDecl.visibility field
ErrorsDecl.inferred field
ErrorsDecl.span field
ErrorsDecl.leading field
ExternBlock.abi field
ExternBlock.decls field
ExternBlock.span field
ExternBlock.leading field
FieldDecl.name field
FieldDecl.ty field
FieldDecl.visibility field
FieldDecl.leading field
FieldDecl.span field
Fixity.powers method
Fixity.keyword method
Fixity.from_keyword method
FnDecl.name field
FnDecl.owner field
FnDecl.sig field
FnDecl.clauses field
FnDecl.visibility field
FnDecl.span field
FnDecl.leading field
FnDecl.trailing field
FnDecl.member field
FnDecl.class_block field
ForeignFn.name field
ForeignFn.sig field
ForeignFn.span field
ForeignFn.leading field
Guard.condition field
Guard.body field
Guard.span field
ImportDecl.path field
ImportDecl.alias field
ImportDecl.visibility field
ImportDecl.span field
ImportDecl.leading field
InlineRust.code field
InlineRust.span field
InlineRust.leading field
InstanceDecl.r#class field
InstanceDecl.target field
InstanceDecl.constraints field
InstanceDecl.r#given field
InstanceDecl.members field
InstanceDecl.is_unsafe field
InstanceDecl.span field
InstanceDecl.leading field
ModuleDecl.name field
ModuleDecl.items field
ModuleDecl.visibility field
ModuleDecl.span field
ModuleDecl.leading field
OperatorDecl.spelling field
OperatorDecl.fixity field
OperatorDecl.precedence field
OperatorDecl.target field
OperatorDecl.span field
OperatorDecl.leading field
Param.name field
Param.ty field
Param.span field
PatternSynonym.name field
PatternSynonym.params field
PatternSynonym.body field
PatternSynonym.span field
PatternSynonym.leading field
Signature.params field
Signature.ret field
Signature.generics field
Signature.bounds field
Signature.r#given field
Signature.predicates field
Signature.ensures field
Signature.is_const field
Signature.is_async field
Signature.is_unsafe field
Signature.abi field
Signature.span field
Signature.returns_unit method
TestDecl.description field
TestDecl.body field
TestDecl.span field
TestDecl.leading field
TypeAlias.name field
TypeAlias.generics field
TypeAlias.owner field
TypeAlias.ty field
TypeAlias.visibility field
TypeAlias.span field
TypeAlias.leading field
TypeApp.head field
TypeApp.args field
TypeApp.span field
TypeApp.rust_text method
TypeApp.vars method
TypeApp.is_lifetime method
TypeApp.is_var method
TypeApp.rust_name method
Visibility.0 field
Visibility.rust_text method
