# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
KindFault.Arity variant 0
KindFault.ArityTwo variant 0
KindFault.Bare variant 0
KindFault.Beyond variant 0
KindFault.FieldEscape variant 0
KindFault.ReceiverMember variant 0
KindFault.ManyParameters variant 0
KindFault.Undecided variant 0
instance Display KindError
hash vh1:ea0453e2bc075fd2e7f8133a5a130dbe88b8dea023bbfaaf8e2af9a873e251ee KindFault
hash vh1:1d053a2ea3f99a31585ef6ec08d0db006a3adf3fa7858225afebda0909c659c3 KindError
hash vh1:6d05cd1c3246982bbbda2e507ecbc29c57ddeb903b0c7573f52390d782b8da59 is_higher_kinded
hash vh1:0a01691824f3e175bd8f9764e6065ad75aad0ca17b9da0e5d395db6155ca96f1 class_arity
hash vh1:8da5a9a4a9d24d27ed8d8b516e8a0783a46535849d1088bea05fc9f5f8ef9680 constructor_variables
hash vh1:0eb0d1ca198fdeb965a58f4f125b9ee9589aea2fc2954af45754c895e43e1116 check
hash vh1:5a5d9dff85c74007ea68fb328b0d57ea009e68745d1c8307df3c11f4f1937207 wraps_data
hash vh1:0d4a7973f6d2f2f8212790210b93dec3f7d60aa133a2f017e7963d19636b4f69 wrapped_parameters
