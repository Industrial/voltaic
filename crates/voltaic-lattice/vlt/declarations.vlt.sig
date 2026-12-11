# voltaic 2 signature sidecar — generated, do not edit
of_class : &ClassDecl -> Vec<Requirement> @ c shared
alias : &str -> Declarations -> Option<&Ty> ! none @ name shared, it shared
expand : &Ty -> Declarations -> Ty @ t owned, it owned
is_higher_kinded : &str -> Declarations -> bool @ class_name shared, it shared
constructors_of : &voltaic_ast::Signature -> Declarations -> Vec<String> @ sig owned, it shared
knows : &str -> Declarations -> bool @ name shared, it shared
member : &str -> &str -> Declarations -> Option<&Ty> ! none @ owner shared, name shared, it shared
kind_of : &str -> &str -> Declarations -> Option<MemberKind> ! none @ owner shared, name shared, it shared
is_field : &str -> &str -> Declarations -> bool ! none @ owner shared, name shared, it shared
is_method : &str -> &str -> Declarations -> bool ! none @ owner shared, name shared, it shared
members_of : &str -> Declarations -> Vec<&Member> @ owner shared, it shared
requires : &str -> Declarations -> Vec<&Requirement> @ class_name shared, it shared
satisfies : &str -> &str -> Declarations -> bool ! none @ owner shared, class_name shared, it shared
missing : &str -> &str -> Declarations -> Vec<String> ! none @ owner shared, class_name shared, it shared
len : Declarations -> usize @ it shared
is_empty : Declarations -> bool @ it shared
empty : Declarations
expand_within : &Ty -> &Declarations -> Vec<String> -> Ty @ t shared, known owned, seen shared
collect : &Program -> Declarations @ program shared
Member.owner field
Member.name field
Member.ty field
Member.kind field
Requirement.class_name field
Requirement.name field
Requirement.head field
Requirement.defaulted field
Requirement.of_class method
Alias.name field
Alias.ty field
Declarations.members field
Declarations.requirements field
Declarations.types field
Declarations.aliases field
Declarations.kinded field
Declarations.fallible field
Declarations.alias method
Declarations.expand method
Declarations.is_higher_kinded method
Declarations.constructors_of method
Declarations.knows method
Declarations.member method
Declarations.kind_of method
Declarations.is_field method
Declarations.is_method method
Declarations.members_of method
Declarations.requires method
Declarations.satisfies method
Declarations.missing method
Declarations.len method
Declarations.is_empty method
Declarations.empty method
