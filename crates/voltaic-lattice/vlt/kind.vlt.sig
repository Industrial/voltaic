# voltaic 2 signature sidecar — generated, do not edit
new : KindFault -> &str -> Span -> KindError @ fault shared, name shared, span shared
fmt : KindError -> &mut Formatter<'_> -> Result @ self shared, f shared
is_higher_kinded : &ClassDecl -> bool @ declared shared
constructor_variables : &Signature -> &[String] -> Vec<String> @ sig shared, kinded shared
check : &Program -> Vec<KindError> @ program shared
check_class : &ClassDecl -> Vec<KindError> @ declared shared
check_signature : &Signature -> &[String] -> Vec<KindError> @ sig shared, kinded shared
check_fields : &DataDecl -> Vec<KindError> @ held shared
check_uses : &[&TypeExpr] -> &str -> Vec<KindError> @ written shared, name shared
applies : &ClassDecl -> &str -> bool @ declared shared, parameter shared
methods_of : &ClassDecl -> Vec<&FnDecl> @ declared shared
takes_receiver : &FnDecl -> bool @ f shared
written_types : &Signature -> Vec<&TypeExpr> @ sig shared
is_applied : &str -> &str -> bool @ text shared, name shared
uses : &str -> &str -> Vec<Option<usize>> @ text shared, name shared
arity_at : &[char] -> usize -> usize @ chars shared, open shared
is_word : char -> bool @ c shared
KindError.fault field
KindError.name field
KindError.span field
KindError.new method
KindError.fmt method
