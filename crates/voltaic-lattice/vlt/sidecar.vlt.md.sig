# voltaic interface 1.0 — generated, do not edit
edition 4.0
find : Sidecar -> &str -> Option<&Published> ! none + diverge @ it shared, name shared
member : Sidecar -> &str -> &str -> Option<&Member> ! none + diverge @ it shared, owner shared, name shared
declares : Sidecar -> &str -> bool @ it shared, owner shared
len : Sidecar -> usize @ it shared
is_empty : Sidecar -> bool @ it shared
new : Sidecar
is_breaking : Change -> bool @ it shared
name : Change -> &str @ it shared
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
hash vh1:807f907bcde1d6a7d65f897a601992263b0e370cbda7582d19742ce25fba4383 Change::name
hash vh1:7007c2379cd8002d9fb387b0f90aaa70854f07ef669407f498bbfd832d8304ef Judgement
hash vh1:4f25f799339b7b680808d129ef1e8622267cdbb5c4d44cec259647f93d16d945 Judgement::read
hash vh1:7eae2432283e34b84248f4a1e93ec56775cfaa7d71ad007b2e5a3d8aeccbd3e3 top_level_split
hash vh1:4486d7df823813fd6d7b61ff6a295f3b30a43819c6f0f020ca65cb56966d4636 narrows
hash vh1:39f8e0f9180e1b7c556fbbfecdee7e98dfb8e10b3440bcba6406e2d26881712a judgement_of
hash vh1:b4a50361b11894236a3dea0983f15394d3125b06399a41936b280aa4d3a56e34 judgement_as
hash vh1:c53c67bc90c1ba29361c7ba26cb37f819028e83d82bea5ef6e5e3634762621be shown_binder
hash vh1:13457b61739b332cc57f8f6c0af85ed9da7e4dd5bc9be42d86698ed0e798d7de annotated
hash vh1:7ac9f7fd22d7c6dfe31fbc2e73f69d6df09ad583f5219b12fe200350c2992032 signature_of
hash vh1:d1825f4fdf1ef0863001c70277e40f605793eea83e9968dd640d48afd1ad4b4a of_report
hash vh1:2bb68f98a921d8c122bb771bbd223273653ed5494a3337ea57b80d82ec0dc843 head_text
hash vh1:f3df4e43f188694363a8749d4f7b54eb154cfbde99b740b00acae5d5ce58774b render_sidecar
hash vh1:35e55e30358832d46e0fbfd0a15210af9e6f9e3adfabada6d9f5a010b8007dfa render_hashes
hash vh1:cff1bdd18da63e0f6f2a321f4b5011705c500bb910dc68fd51215bd700c2c142 render_body
hash vh1:e3a2d27398e4ee82543f19500e2e512f0c5ef77fc63fd7a9e1c694a1b0a23f91 read_sidecar
hash vh1:ce408121e153aa64cb75d5ced51afbebaadfaeed47bfde0eefa1b96574635c80 contract_line
hash vh1:0331888230edd0eeb68f43bf8c54f2507df26d3c0e671846f58e0d697e842a5a refines_line
hash vh1:eda7076cfc56864f4f9b89286615f62840d50d221334633ce081a63127945150 required_line
hash vh1:1d2dba51143b1f08b9bfe5410592fe3d7832ed19864ba24be3fac5659e5f7497 compare
hash vh1:13c6a9f68c9371133a1d57460536ebcf594ae878ee3ded9c6b0fcd76707fc09b Unwritten
hash vh1:c097f5a9b113ea567fe120fbfb05d7b5b8df45515daf87194d1b02d82fd8ced6 unwritten
hash vh1:dca278cf955c3e59a5625c851dddd9b2a582c4ec1a54b19efa855e9f78b927cf breaking
