# voltaic interface 1.0 — generated, do not edit
edition 4.0
find : Sidecar -> &str -> Option<&Published> ! none + diverge @ it shared, name shared
member : Sidecar -> &str -> &str -> Option<&Member> ! none + diverge @ it shared, owner shared, name shared
declares : Sidecar -> &str -> bool @ it shared, owner shared
len : Sidecar -> usize @ it shared
is_empty : Sidecar -> bool @ it shared
new : Sidecar
is_breaking : Change -> bool @ it shared
name : Change -> &String @ it shared
fmt : Change -> &mut Formatter<'_> -> Result @ it shared, f shared
read : &str -> Judgement ! mut depth + mut head + mut needs + mut previous + mut row + mut ty @ text shared
top_level_split : &str -> &str -> Option<(String, String)> ! none + mut depth + mut previous @ text shared, separator shared
mode_rank : &str -> u8 @ __vlt_a0 shared
narrows : &str -> &str -> bool ! diverge @ before shared, after shared
judgement_of : &crate::generate::Inferred -> &crate::driver::Outcome -> String ! mut index + mut rest + diverge @ definition shared, outcome shared
judgement_as : &crate::generate::Inferred -> &Ty -> String ! mut index + mut rest + diverge @ definition shared, typed shared
shown_binder : &str -> &str @ name owned
read_binder : &str -> String @ name shared
read_effect : &str -> String @ text shared
annotated : &Ty -> &crate::row::Row -> &str -> String ! mut index + mut rest + diverge @ typed shared, row shared, owner shared
marked : &crate::row::Row -> &str -> usize -> Option<String> ! none @ row shared, owner shared, index shared
parameter_text : &Ty -> Option<String> -> String @ param shared, mark shared
signature_of : &crate::generate::Inferred -> &crate::driver::Outcome -> Option<String> ! none + diverge @ definition shared, outcome shared
of_report : &Report -> &crate::driver::Outcome -> Sidecar ! mut index + mut rest + diverge @ found shared, outcome owned
head_text : &voltaic_ast::SignatureHead -> Option<String> ! none @ head shared
render_sidecar : &Sidecar -> String @ sidecar shared
render_hashes : &Sidecar -> String @ sidecar shared
render_body : &Sidecar -> String @ sidecar shared
clause_word : bool -> &str @ ensures shared
read_sidecar : &str -> Sidecar ! mut edition @ text shared
contract_line : &str -> Option<crate::promise::Stated> ! none @ line shared
refines_line : &str -> Option<Refines> ! none @ line shared
required_line : &str -> Option<Required> ! none @ line shared
compare : &Sidecar -> &Sidecar -> Vec<Change> ! diverge @ before shared, after shared
contract_changes : &Sidecar -> &Sidecar -> Vec<Change> ! diverge @ before shared, after shared
contract_change : &Sidecar -> &Sidecar -> &str -> bool -> Option<Change> ! none @ before shared, after shared, name shared, ensures shared
clauses_of : &Sidecar -> &str -> bool -> Vec<String> @ sidecar shared, name shared, ensures shared
shown_clauses : &[String] -> String @ every shared
unwritten : &Report -> &crate::driver::Outcome -> Vec<Unwritten> ! mut index + mut rest + diverge @ found shared, outcome owned
breaking : &[Change] -> usize @ every shared
HEADER : &str
LEGACY_HEADER : &str
INTERFACE_MAJOR : u32
INTERFACE_MINOR : u32
EDITION : &str
Published.name field
Published.judgement field
Member.owner field
Member.name field
Member.is_field field
Required.class_name field
Required.name field
Required.signature field
Refines.type_name field
Refines.predicate field
Refines.check field
VariantRow.owner field
VariantRow.name field
VariantRow.arity field
Sidecar.published field
Sidecar.members field
Sidecar.requirements field
Sidecar.refinements field
Sidecar.contracts field
Sidecar.lazies field
Sidecar.exports field
Sidecar.edition field
Sidecar.variants field
Sidecar.instances field
Sidecar.macros field
Sidecar.hashes field
Sidecar.find method
Sidecar.member method
Sidecar.declares method
Sidecar.len method
Sidecar.is_empty method
Sidecar.new method
Change.0 field
Change.name field
Change.before field
Change.after field
Change.clause field
Change.verb field
Change.breaking field
Change.is_breaking method
Change.name method
Change.fmt method
Judgement.ty field
Judgement.row field
Judgement.needs field
Judgement.modes field
Judgement.read method
Unwritten.name field
Unwritten.inferred field
Unwritten.signature field
Unwritten.span field
Change.Added variant 1
Change.Removed variant 1
Change.Widened variant 3
Change.Narrowed variant 3
Change.Contract variant 6
instance Display Change
hash vh1:16a5cc117db4dc7e805b378b8b664d65ef05c1652acfe8da086d8957e90e8418 HEADER
hash vh1:fe2240ce07badd9b44b92824deda4838c6117f36e09d68831db2b67867a9e66d LEGACY_HEADER
hash vh1:c0fc494af6cda34880a478935c48d8b21bd89aeced0d0084e6eefd3f03935293 INTERFACE_MAJOR
hash vh1:89ed19ea1dfeae603c7c93c6593c7365fb92f4f140b20ac6fc17a2062895e4ff INTERFACE_MINOR
hash vh1:0854b6100128d9495414bdec38a7e76ecd34feef8b3be14b884876c5743e7b6c EDITION
hash vh1:999ae7a23df1bfb385469a5b5abb5380656a7099e0b0cc8f3a398acf3417ab85 Published
hash vh1:4db3d36498ece9ae72b1b15e104271348351695b7c68ffa16eca402670e74ef5 Member
hash vh1:55298c8f0a80b40b0dc373813ca106b20a5a4fab7cc9f94ad442d0a4b1441e5e Required
hash vh1:0299e15193792918c4bc5d01eaa83d72f3959ef8d37f952ea454d86dee11d280 Refines
hash vh1:b051a9d5567350b9dfd81cd1fdffc20fa01134f62c0d6887737b8a4386d383bc VariantRow
hash vh1:7d5cf680bfa72e38f0bc83ac5b41a373dc3013af7bca51658e84120f0f05de9a Sidecar
hash vh1:58646d92baefca70846d2ed6c86a9276ff981e9f29b58041183c72696c840b0a Sidecar::find
hash vh1:d21b8a58038c3b204fb9273554a65d53592326b30d2b89230829a4d3be9be64c Sidecar::member
hash vh1:5e531d5531b7f8bbfa1e078d238b8bdb78bed75add5b1ea58b00d76de212d326 Sidecar::declares
hash vh1:bbf3bf61122783a4b9ebd5e620d332f8a3d18d2a17ebc4204d2ef02a998a720d Sidecar::len
hash vh1:d0498d2a944b8616279ff98b1ca80cb0666ba629ccb1aa3c83bb4034a9414f74 Sidecar::is_empty
hash vh1:0c5ca7cc445fd6a074f1b60da6619f21dc956d9f61dfcfcbdd26c2ed2c05620f Sidecar::new
hash vh1:9e3000fe0d7095d4fc236fb5d19ed318b84ca649807d1dc3fcf091446ebe0cd8 Change
hash vh1:f43d7e43d13a619618f5a71c1fb320d47cd1fea46a20ce139303efb511971860 Change::is_breaking
hash vh1:f8f137783c0318ddb35ce6851caaefdc63fd9f7d2586d8ec01be4b0deb8635df Change::name
hash vh1:7007c2379cd8002d9fb387b0f90aaa70854f07ef669407f498bbfd832d8304ef Judgement
hash vh1:f17f15e0c0caf4b4b0dbadd79c994085bafea42f9d3c8d1feaa93b8a0a4c8b32 Judgement::read
hash vh1:8ce7d7e794c054e9a6955830b4d9ce4764619332835c86d2edf7e2bf16c6a06c top_level_split
hash vh1:d90d04055daa526a9539914c330a754a808caeb150f86b763b8454a829dd42db narrows
hash vh1:24909cb01920e9f315fa4a0736c311fe87d072f15ca2c492650cd40defe22ed5 judgement_of
hash vh1:85f6bb01c325ec93b19f0e50fd9db7d1d1698783e2969b96a64e7f202040571f judgement_as
hash vh1:c53c67bc90c1ba29361c7ba26cb37f819028e83d82bea5ef6e5e3634762621be shown_binder
hash vh1:4c229e5cfcc85db9eb1bdf5c34fe3a7b5b6961d67194361f1ca2475155df7499 annotated
hash vh1:4ba35788fc1ca7bed53721ec086f2e313c11e8c577a551407ccc2f79a707ef1a signature_of
hash vh1:dc5f4293097d2adacf2eb73262e1f9673a0fe723c21800d01fa52bda44e5177e of_report
hash vh1:f0a1ae8acd8d048d9fbbdb5a62115c5da5bef60748857f32e1b3beb1d295a7e2 head_text
hash vh1:f3df4e43f188694363a8749d4f7b54eb154cfbde99b740b00acae5d5ce58774b render_sidecar
hash vh1:35e55e30358832d46e0fbfd0a15210af9e6f9e3adfabada6d9f5a010b8007dfa render_hashes
hash vh1:cff1bdd18da63e0f6f2a321f4b5011705c500bb910dc68fd51215bd700c2c142 render_body
hash vh1:def0afc95c163693a7c3d8e3aa5c421a5a236a645a90739ac9b902ca2d40226e read_sidecar
hash vh1:d23c2b801f25d8f916b6526fccd6fc182b220b813c87f0361b251c1427c43ca7 contract_line
hash vh1:91c7c3c52f6c9e7e7f87073eb516360f092ea7dede656894ad03d05ed1ab1f26 refines_line
hash vh1:4c307cc29be7cd93f064c7cf643a3ef9432d0294d3a1363e66577ef8c18527a4 required_line
hash vh1:8112256cc990e371f043ea80f41a0d047cfd17fba6874d807182e7a3f25b8c61 compare
hash vh1:13c6a9f68c9371133a1d57460536ebcf594ae878ee3ded9c6b0fcd76707fc09b Unwritten
hash vh1:e925fedcb26666f2859615046950a5348c7768162068f4787484a7628c5d52ba unwritten
hash vh1:dca278cf955c3e59a5625c851dddd9b2a582c4ec1a54b19efa855e9f78b927cf breaking
