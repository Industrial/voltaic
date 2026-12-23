# voltaic 2 signature sidecar — generated, do not edit
new : KindFault -> &str -> Span -> KindError @ fault owned, name shared, span owned
fmt : KindError -> &mut Formatter<'_> -> Result @ it shared, f shared
is_higher_kinded : &ClassDecl -> bool ! mut count + mut depth + mut i + diverge @ declared shared
class_arity : &ClassDecl -> Option<usize> ! none + mut count + mut depth + mut i + diverge @ declared shared
constructor_variables : &Signature -> &[String] -> Vec<String> @ sig shared, kinded shared
check : &Program -> Vec<KindError> ! mut count + mut depth + mut i + diverge @ program shared
check_class : &ClassDecl -> Vec<KindError> ! mut count + mut depth + mut i + diverge @ declared shared
check_signature : &Signature -> &[(String, usize)] -> Vec<KindError> ! mut count + mut depth + mut i + diverge @ sig shared, kinded shared
bound_arities : &Signature -> &str -> &[(String, usize)] -> Vec<usize> @ sig shared, name shared, kinded shared
applied_arities : &ClassDecl -> &str -> Vec<usize> ! mut count + mut depth + mut i + diverge @ declared shared, parameter shared
check_fields : &DataDecl -> Vec<KindError> ! mut count + mut depth + mut i + diverge @ held shared
is_record : &DataDecl -> bool @ held shared
wraps_data : &Program -> bool @ program shared
wrapped_parameters : &DataDecl -> Vec<String> @ held shared
check_uses : &[&TypeExpr] -> &str -> usize -> Vec<KindError> ! mut count + mut depth + mut i + diverge @ written shared, name shared, arity shared
applies : &ClassDecl -> &str -> bool ! mut count + mut depth + mut i + diverge @ declared shared, parameter shared
methods_of : &ClassDecl -> Vec<&FnDecl> @ declared shared
takes_receiver : &FnDecl -> bool @ f shared
written_types : &Signature -> Vec<&TypeExpr> @ sig shared
is_applied : &str -> &str -> bool ! mut count + mut depth + mut i + diverge @ text shared, name shared
uses : &str -> &str -> Vec<Option<usize>> ! mut count + mut depth + mut i + diverge @ text shared, name shared
arity_at : &[char] -> usize -> usize ! mut count + mut depth + mut i + diverge @ chars shared, open shared
is_word : char -> bool @ c shared
KindError.fault field
KindError.name field
KindError.span field
KindError.new method
KindError.fmt method
