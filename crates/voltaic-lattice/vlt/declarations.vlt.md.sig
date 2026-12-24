# voltaic 2 signature sidecar — generated, do not edit
of_class : &ClassDecl -> Vec<Requirement> @ c shared
alias : Declarations -> &str -> Option<&Ty> ! none @ it shared, name shared
synonym : Declarations -> &str -> usize -> Option<&Alias> ! none @ it shared, name shared, arity shared
field_at : Declarations -> &str -> &str -> &[Ty] -> Option<Ty> ! none + mut at + mut quoted + diverge @ it shared, owner shared, name shared, args shared
expand : Declarations -> &Ty -> Ty ! mut quoted + diverge @ it shared, t shared
is_higher_kinded : Declarations -> &str -> bool @ it shared, class_name shared
constructors_of : Declarations -> &voltaic_ast::Signature -> Vec<String> @ it shared, sig owned
knows : Declarations -> &str -> bool @ it shared, name shared
member : Declarations -> &str -> &str -> Option<&Ty> ! none @ it shared, owner shared, name shared
foreign_method_at : Declarations -> &str -> &str -> &[Ty] -> Option<Ty> ! none @ it shared, owner shared, name shared, args shared
foreign_scheme : Declarations -> &str -> &str -> Option<&Ty> ! none @ it shared, owner shared, name shared
foreign_method : Declarations -> &str -> &str -> Option<&Ty> ! none @ it shared, owner shared, name shared
kind_of : Declarations -> &str -> &str -> Option<MemberKind> ! none @ it shared, owner shared, name shared
is_field : Declarations -> &str -> &str -> bool ! none @ it shared, owner shared, name shared
is_method : Declarations -> &str -> &str -> bool ! none @ it shared, owner shared, name shared
members_of : Declarations -> &str -> Vec<&Member> @ it shared, owner shared
requires : Declarations -> &str -> Vec<&Requirement> @ it shared, class_name shared
satisfies : Declarations -> &str -> &str -> bool @ it shared, owner shared, class_name shared
missing : Declarations -> &str -> &str -> Vec<String> @ it shared, owner shared, class_name shared
len : Declarations -> usize @ it shared
is_empty : Declarations -> bool @ it shared
empty : Declarations
placed : &Ty -> &[Ty] -> Option<Ty> ! none + mut at + diverge @ t shared, args shared
position_of : &str -> Option<usize> ! none @ name shared
is_beyond : &Ty -> &[Ty] -> bool @ t shared, args shared
hides : &str -> bool @ name shared
is_separator : char -> bool @ c shared
is_named : &str -> bool @ name shared
instantiated : &Ty -> &[String] -> &[Ty] -> Ty ! mut quoted + diverge @ t shared, generics shared, args shared
respelled : &str -> &[String] -> &[Ty] -> String ! mut quoted @ name shared, generics shared, args shared
respelled_word : &str -> bool -> &[String] -> &[Ty] -> String @ word shared, quoted shared, generics shared, args shared
expand_within : &Ty -> &Declarations -> Vec<String> -> Ty ! mut quoted + diverge @ t shared, known owned, seen shared
collect_with : &Program -> &Declarations -> Declarations @ program shared, imported shared
collect : &Program -> Declarations @ program shared
imported_probe : Declarations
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
Alias.params field
Declarations.members field
Declarations.requirements field
Declarations.types field
Declarations.aliases field
Declarations.kinded field
Declarations.fallible field
Declarations.refinements field
Declarations.external field
Declarations.contracts field
Declarations.conversions field
Declarations.dependencies field
Declarations.foreign field
Declarations.generics field
Declarations.implements field
Declarations.alias method
Declarations.synonym method
Declarations.field_at method
Declarations.expand method
Declarations.is_higher_kinded method
Declarations.constructors_of method
Declarations.knows method
Declarations.member method
Declarations.foreign_method_at method
Declarations.foreign_scheme method
Declarations.foreign_method method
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
