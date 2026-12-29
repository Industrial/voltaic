# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
MemberKind.Field variant 0
MemberKind.Method variant 0
MemberKind.Constant variant 0
hash vh1:bafba0166eec63194ff425c6a5b41fd3c86b21f6ed7198ba3f5e5dde0c05e028 MemberKind
hash vh1:b12c06e8d7c5b2921ca6e17a972d58e039b32f1509f5a572ecf22e124e5a7ed0 Member
hash vh1:beff301c61b355ab8e9bdd1e4e8a31e7c707d84cf55d833dc17d1ed71d3270f1 Requirement
hash vh1:b39f6e3fe1e1829b2dcf3ebd7666b118bdbff954a0e55f1e67775385660e548b Requirement::of_class
hash vh1:aedcd65aba5b9c606fbd40cf3eb2da03063fa5c8266b6dbf72a93398436bf877 Alias
hash vh1:fdbd7c913d6a5dd23cecf3876d4ecbfec0ac5e97b79ef3b1b8ae11f1491ff7fb Declarations
hash vh1:082882f3035254accb8c41bdd66a8d741bba32a55b946800cc892a1ed4a29e47 Declarations::alias
hash vh1:b87c56fe12655b02bedd2a457b2a7b8e629aeb0150db168731fc5426790f2096 Declarations::synonym
hash vh1:09a2b48d4f7a449b8b9b3ffc3849f3f1059eb49ff6329a31ff73e33d81348079 Declarations::field_at
hash vh1:b01b24348c6c2f0ad0abf67aec22e6e5043dc488f665d27ce700222e5a051490 Declarations::expand
hash vh1:245932e2ec72e712bb77390bd1e6530ce5de31973fb9fb58d9e8f1652186c8ba Declarations::is_higher_kinded
hash vh1:3c85d2eefc006ff9310e819af609f2df026cc451ab03eede478053b25aa40c86 Declarations::constructors_of
hash vh1:5ed24ae59f182aca2ded3008a5edbec3e3f1356b78bd58bb24b1a3918a739bf0 Declarations::knows
hash vh1:28ad8c82aaa251568b89718dc1b0cb98daab8c57fdc4f3d0129699eb60c8291e Declarations::member
hash vh1:41fa0ff0b01b74689bb1b416238a2179488ed2e4bb0ca331ff8ad40062a53577 Declarations::foreign_method_at
hash vh1:ad96e121d65ccdffc58d9e2c8ae49e16026df332fea2c86f2db2e7e03e110b9a Declarations::foreign_scheme
hash vh1:389e5c1a0f034d536c05496a9bae22f23b77dfc9e2e95b6ac1a5d77adf982ba6 Declarations::foreign_method
hash vh1:a3029a00790f632edb859b27e10876ba14f96143cab488e7bdb0283c66b98f26 Declarations::kind_of
hash vh1:f952470c5a354bf20961b816ffa7cc24dcc89a784f5e5c1e1a5956599594c979 Declarations::is_field
hash vh1:2fdece1d7bf7c6064430973943429397290209e5d5eefb75b0a29a931dd68177 Declarations::is_method
hash vh1:4244d075b45b912437259cb846019d7b91b810d6c4e92d40487a12dc295dcde4 Declarations::members_of
hash vh1:3d750a783a73b8c12ade566978ac0cedd19daf4470ce38d855869461f6c17ed6 Declarations::requires
hash vh1:9a64827b846176d8dea1c0b4847a4a44a2964f3b310032dd321920893fc56391 Declarations::satisfies
hash vh1:d10effb559283ab5e034dbefc09fc13be898b4530a4ff57a030ab10f73328d98 Declarations::missing
hash vh1:c51a611412e047858c9112606d8b7b2d4d2c21d11112ec6974b3ec29c57e0cfc Declarations::len
hash vh1:dc01b511aded4c6eda5686279d6bae0a0ead2115696da23126816d7cb827142c Declarations::is_empty
hash vh1:9f2a01b0519448c518af3684e6c8235cb5fa2ebbab7c7592b440e466a4d434b1 Declarations::empty
hash vh1:1bf52b4467d1234815e7ef519d97b5e4cd3c7499cf3ec25322989a9da3ebcd5d placed
hash vh1:e7d19e09636682c78562782c808be5a428751115cbfd13b1ec973112a24b9e28 collect_with
hash vh1:5b903663236f8cee329f11358715497678eec892527b84822da03a9bb6769c27 collect
