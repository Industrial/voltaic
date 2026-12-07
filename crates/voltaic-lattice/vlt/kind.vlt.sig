# voltaic 2 signature sidecar — generated, do not edit
new : KindFault -> &str -> Span -> KindError @ fault owned, name shared, span owned
fmt : KindError -> &mut Formatter<'_> -> Result @ self shared, f shared
is_higher_kinded : &ClassDecl -> bool ! mut count + mut depth + mut i @ declared shared
constructor_variables : &Signature -> &[String] -> Vec<String> @ sig shared, kinded shared
check : &Program -> Vec<KindError> ! mut count + mut depth + mut i @ program shared
check_class : &ClassDecl -> Vec<KindError> ! mut count + mut depth + mut i @ declared shared
check_signature : &Signature -> &[String] -> Vec<KindError> ! mut count + mut depth + mut i @ sig shared, kinded shared
check_fields : &DataDecl -> Vec<KindError> ! mut count + mut depth + mut i @ held shared
check_uses : &[&TypeExpr] -> &str -> Vec<KindError> ! mut count + mut depth + mut i @ written shared, name shared
applies : &ClassDecl -> &str -> bool ! mut count + mut depth + mut i @ declared shared, parameter shared
methods_of : &ClassDecl -> Vec<&FnDecl> @ declared shared
takes_receiver : &FnDecl -> bool @ f shared
written_types : &Signature -> Vec<&TypeExpr> @ sig shared
is_applied : &str -> &str -> bool ! mut count + mut depth + mut i @ text shared, name shared
uses : &str -> &str -> Vec<Option<usize>> ! mut count + mut depth + mut i @ text shared, name shared
arity_at : &[char] -> usize -> usize ! mut count + mut depth + mut i @ chars shared, open shared
is_word : char -> bool @ c shared
KindError.fault field
KindError.name field
KindError.span field
KindError.new method
KindError.fmt method
