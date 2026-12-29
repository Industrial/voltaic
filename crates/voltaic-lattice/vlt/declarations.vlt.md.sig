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
hash vh1:00c4887ccfd9605d2bf348563120fedeafa2c7a9dc660d458b2d445ee60193e9 Requirement::of_class
hash vh1:aedcd65aba5b9c606fbd40cf3eb2da03063fa5c8266b6dbf72a93398436bf877 Alias
hash vh1:fdbd7c913d6a5dd23cecf3876d4ecbfec0ac5e97b79ef3b1b8ae11f1491ff7fb Declarations
hash vh1:082882f3035254accb8c41bdd66a8d741bba32a55b946800cc892a1ed4a29e47 Declarations::alias
hash vh1:8071948b7b77da161c62da2730cdabebdb0d5563a9341b9e811d859b4fa2a286 Declarations::synonym
hash vh1:15709155a72a5506bf54fdb143e1c9f5034e1b2f455f07e49d4ac9375ee69a20 Declarations::field_at
hash vh1:b2d42ae3cdd9f98a9fb57331820cf61c37c07d43739b9443d05015da0f3de531 Declarations::expand
hash vh1:245932e2ec72e712bb77390bd1e6530ce5de31973fb9fb58d9e8f1652186c8ba Declarations::is_higher_kinded
hash vh1:3c85d2eefc006ff9310e819af609f2df026cc451ab03eede478053b25aa40c86 Declarations::constructors_of
hash vh1:5ed24ae59f182aca2ded3008a5edbec3e3f1356b78bd58bb24b1a3918a739bf0 Declarations::knows
hash vh1:25f6f31fdfef3cb9e921516b49362d60ca5f178b90129505b94a6dd36bc0e37e Declarations::member
hash vh1:baab7d8bfc4f19b2b4334f16e05332b6e67abcffc792db57782198ed87381b28 Declarations::foreign_method_at
hash vh1:848857a478d1c1421c2a11d6d866ab6c904dc2ab63ae5a58259608ddb8ae8b83 Declarations::foreign_scheme
hash vh1:b109e40bd64a5d12b2b9a6d677546e71835766f24de2d2ca52fd4811506ce85d Declarations::foreign_method
hash vh1:82b472daf681fc583583b2908c870cdea8b820c09fb72a950c2e38275b8ba1e3 Declarations::kind_of
hash vh1:292984b42c8aa25580c447bbdbfc03b0c0a0de4112695457df5b85fdbfd8eaa8 Declarations::is_field
hash vh1:e7623de3693f86a8ff9a677ab5a9aee9309e04a404cdc9b1136268c6dda9d279 Declarations::is_method
hash vh1:4244d075b45b912437259cb846019d7b91b810d6c4e92d40487a12dc295dcde4 Declarations::members_of
hash vh1:3d750a783a73b8c12ade566978ac0cedd19daf4470ce38d855869461f6c17ed6 Declarations::requires
hash vh1:774c5732471852d476ee714d7dda0e5c41fa17fcabf4676be741cb44185ec880 Declarations::satisfies
hash vh1:545455292f173616f8a17d2a1a8a4878a63880ecefc610ead1833de2c07ddc9e Declarations::missing
hash vh1:c51a611412e047858c9112606d8b7b2d4d2c21d11112ec6974b3ec29c57e0cfc Declarations::len
hash vh1:dc01b511aded4c6eda5686279d6bae0a0ead2115696da23126816d7cb827142c Declarations::is_empty
hash vh1:9f2a01b0519448c518af3684e6c8235cb5fa2ebbab7c7592b440e466a4d434b1 Declarations::empty
hash vh1:1bf52b4467d1234815e7ef519d97b5e4cd3c7499cf3ec25322989a9da3ebcd5d placed
hash vh1:12af8f8c82cfb438b09225baebab262967c72014eddd7cbfcdf3744604d103c8 collect_with
hash vh1:b6f01772cd34ddec129860080f8140ec8cc9cf93fbb0e466878ab71e4cd10864 collect
