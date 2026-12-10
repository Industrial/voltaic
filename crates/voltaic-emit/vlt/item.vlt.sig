# voltaic 2 signature sidecar — generated, do not edit
without_unit_tail : &[Stmt] -> bool -> &[Stmt] @ stmts owned, tail shared
emit_body : &mut Sink<'_> -> &ClauseBody -> usize -> bool -> bool -> () @ out shared, body shared, indent shared, tail shared, joinable shared
emit_clauses : &mut Sink<'_> -> &FnDecl -> usize -> () @ out shared, f shared, base shared
emit_const : &mut Sink<'_> -> &ConstDecl -> usize -> () @ out shared, c shared, indent shared
emit_fn : &mut Sink<'_> -> &FnDecl -> usize -> () @ out shared, f shared, indent shared
emit_extern_block : &mut Sink<'_> -> &ExternBlock -> usize -> () @ out shared, e shared, indent shared
generics : &TypeApp -> &[Constraint] -> String @ target shared, constraints shared
emit_import : &mut Sink<'_> -> &ImportDecl -> usize -> () @ out shared, i shared, indent shared
emit_inline_rust : &mut Sink<'_> -> &InlineRust -> usize -> () @ out shared, r shared, indent shared
is_shareable : &Expr -> bool @ __vlt_a0 shared
emit : &mut Sink<'_> -> usize -> ?234 -> () ! mut index + mut name + mut written @ __vlt_a1 shared, __vlt_a2 shared, self shared
emit_item : &mut Sink<'_> -> &Item -> usize -> () ! mut index + mut name + mut written @ out shared, item shared, indent shared
emit : &mut Sink<'_> -> usize -> Item -> () ! mut index + mut name + mut written @ out owned, indent owned, self owned
emit : &mut Sink<'_> -> usize -> FnDecl -> () ! mut index + mut name + mut written @ out owned, indent owned, self owned
emit : &mut Sink<'_> -> usize -> DataDecl -> () ! mut index + mut name + mut written @ out owned, indent owned, self owned
emit : &mut Sink<'_> -> usize -> TypeAlias -> () ! mut index + mut name + mut written @ out owned, indent owned, self owned
emit : &mut Sink<'_> -> usize -> ClassDecl -> () ! mut index + mut name + mut written @ out owned, indent owned, self owned
emit : &mut Sink<'_> -> usize -> ClassMember -> () ! mut index + mut name + mut written @ out owned, indent owned, self owned
emit : &mut Sink<'_> -> usize -> InstanceDecl -> () ! mut index + mut name + mut written @ out owned, indent owned, self owned
emit : &mut Sink<'_> -> usize -> ErrorsDecl -> () ! mut index + mut name + mut written @ out owned, indent owned, self owned
emit : &mut Sink<'_> -> usize -> ImportDecl -> () ! mut index + mut name + mut written @ out owned, indent owned, self owned
emit : &mut Sink<'_> -> usize -> ModuleDecl -> () ! mut index + mut name + mut written @ out owned, indent owned, self owned
emit : &mut Sink<'_> -> usize -> ConstDecl -> () ! mut index + mut name + mut written @ out owned, indent owned, self owned
emit : &mut Sink<'_> -> usize -> InlineRust -> () ! mut index + mut name + mut written @ out owned, indent owned, self owned
emit : &mut Sink<'_> -> usize -> ExternBlock -> () ! mut index + mut name + mut written @ out owned, indent owned, self owned
emit_items : &mut Sink<'_> -> &[Item] -> usize -> () ! mut index + mut name + mut written @ out shared, items shared, indent shared
emit_module : &mut Sink<'_> -> &ModuleDecl -> usize -> () ! mut index + mut name + mut written @ out shared, m shared, indent shared
shared_const : &FnDecl -> Option<ConstDecl> ! none @ decl shared
arrow_at : &str -> Option<usize> ! none + mut depth + mut index @ text shared
voltaic_arrow : &str -> bool ! mut depth + mut index @ text shared
curried_arrow : &str -> bool ! none + mut depth + mut index @ text shared
param_type : &str -> String ! mut depth + mut index @ text shared
signature : &Signature -> usize -> String @ sig shared, indent shared
test_slug : &str -> String @ description shared
emit_tests_module : &mut Sink<'_> -> &[&TestDecl] -> usize -> () ! mut index + mut name @ out shared, tests shared, indent shared
emit_type_alias : &mut Sink<'_> -> &TypeAlias -> usize -> () @ out shared, a shared, indent shared
Item.emit method
FnDecl.emit method
DataDecl.emit method
TypeAlias.emit method
ClassDecl.emit method
ClassMember.emit method
InstanceDecl.emit method
ErrorsDecl.emit method
ImportDecl.emit method
ModuleDecl.emit method
ConstDecl.emit method
InlineRust.emit method
ExternBlock.emit method
Emit.emit requires &mut Sink<'_> -> usize -> &self -> ()
