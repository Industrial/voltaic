# voltaic interface 1.0 — generated, do not edit
edition 4.0
candidates : &Program -> Vec<(String, usize, Span)> @ program shared
eligible : &mut Program -> Vec<Span> @ program shared
tally_site : &mut Expr -> &Counts -> () ! mut ? @ e shared, counts shared
tally_mention : &mut Expr -> &Counts -> () ! mut ? @ e shared, counts shared
tally_call : &mut Expr -> &Counts -> () ! mut ? @ e shared, counts shared
owned_types : &Program -> Vec<String> @ program shared
borrowable : &str -> &[String] -> bool @ text shared, owned shared
mode_of : &[(String, Mode)] -> &str -> Mode @ modes shared, binder shared
apply : &mut Program -> Vec<(String, Vec<bool>)> -> () ! mut ? @ program shared, rows owned
held_of : &Item -> &[(String, Vec<bool>)] -> Vec<String> @ item shared, rows shared
is_held : &Expr -> &Sites -> bool @ __vlt_a0 shared, sites shared
is_borrow : &Expr -> bool @ e shared
deref_in : &mut FnDecl -> &[String] -> () @ f shared, names shared
is_comparison : &BinaryOp -> bool @ op shared
deref_site : &mut Expr -> &[String] -> () ! mut ? @ e shared, names shared
deref_operand : &mut Expr -> &[String] -> () ! mut ? @ operand shared, names shared
borrow_site : &mut Expr -> &Sites -> () ! mut ? + mut b + mut binder + mut id + diverge @ e shared, sites shared
mutable_bindings : &Program -> &Path -> &voltaic_lattice::Query -> &[Span] -> Vec<Span> @ program shared, from shared, query shared, lent shared
make_mutable : &mut Program -> Vec<Span> -> () ! mut at + mut f + mut id + diverge @ program shared, mutable owned
bindings_of : &Program -> Vec<(Span, Span, Span, bool)> @ program shared
mutable_parameters : &mut Program -> &[Span] -> () ! mut at + mut f + mut id + diverge @ program shared, mutable shared
mutable_in : &mut FnDecl -> &[Span] -> () ! mut at + mut f + mut id + diverge @ f unique, mutable shared
owns : &voltaic_ast::Param -> bool @ p shared
mark_pattern : &mut Pattern -> &[Span] -> () ! mut id + diverge @ p shared, mutable shared
uses_in : &Item -> Vec<voltaic_lattice::Mutation> @ item shared
binding_reached : &voltaic_lattice::Mutation -> &voltaic_lattice::Query -> &crate::mutable::Evidence -> Option<Span> ! none @ used shared, query shared, evidence shared
reached_binder : &voltaic_lattice::Mutation -> &voltaic_lattice::Query -> Option<(Span, voltaic_lattice::Site)> ! none @ used shared, query shared
holds_value : &Ty -> bool @ t shared
borrow_arguments : &mut Program -> &Path -> &voltaic_lattice::Query -> Vec<Span> ! io + mut at + diverge @ program shared, from shared, query shared
lent_mutably : &mut Program -> &[(Span, bool)] -> &voltaic_lattice::Query -> Vec<Span> @ program shared, lent shared, query shared
lent_binder : &str -> usize -> &voltaic_lattice::Query -> Option<Span> ! none @ name shared, at shared, query shared
lent_spans : &mut Program -> &Path -> &voltaic_lattice::Query -> Vec<(Span, bool)> ! io + mut at + diverge @ program shared, from shared, query shared
lend : &mut Program -> Vec<(Span, bool)> -> () @ program shared, lent owned
lent_in : &Expr -> &Program -> &Path -> &voltaic_lattice::Query -> Vec<(Span, bool)> ! io + mut at + diverge @ call shared, program owned, from owned, query owned
lent_from : &[Expr] -> Vec<Option<Ty>> -> &voltaic_lattice::Query -> Vec<(Span, bool)> @ args shared, params shared, query shared
parameters_of : &str -> &Program -> &Path -> &voltaic_lattice::Query -> Vec<Option<Ty>> ! io + mut at + diverge @ name owned, program owned, from owned, query shared
sibling_parameters : &str -> &Program -> &Path -> Vec<Option<Ty>> ! io + mut at + diverge @ name shared, program shared, from shared
method_parameters : &str -> Span -> &voltaic_lattice::Query -> Vec<Option<Ty>> ! mut at + diverge @ name shared, span shared, query shared
readable_parameters : &Ty -> bool -> Vec<Option<Ty>> ! mut at + diverge @ arrow shared, receiver shared
lent_as : &Expr -> &Option<Ty> -> &voltaic_lattice::Query -> Option<(bool, bool)> ! none @ arg shared, param shared, query shared
place_root : &Expr -> Option<&voltaic_ast::Ident> ! none @ __vlt_a0 shared
reached_by : &voltaic_ast::Ident -> &voltaic_lattice::Query -> Option<voltaic_lattice::Local> ! none @ root shared, query shared
signed : &voltaic_lattice::Local -> &voltaic_lattice::Query -> bool @ local shared, query shared
bound_type : &Expr -> &voltaic_lattice::Local -> &voltaic_lattice::Query -> Option<Ty> ! none @ __vlt_a0 shared, local shared, query shared
plain : &Ty -> &[String] -> bool ! diverge @ t shared, variables shared
same_or_coerced : &Ty -> &Ty -> bool ! diverge @ referent shared, seen shared
fits : &Ty -> &Ty -> bool ! diverge @ wanted shared, seen shared
is_hole : &Ty -> bool @ t shared
only_argument : &Ty -> Option<Ty> ! none @ t shared
short_name : &Ty -> String @ t shared
inferring : &Path -> &str -> Option<(Program, voltaic_lattice::Query)> ! none + mut found + mut outcome + mut published @ path shared, text shared
written_borrows : &mut Program -> &Path -> &voltaic_lattice::Query -> Vec<(Span, Vec<(Span, Span)>)> ! io + mut at + diverge @ program owned, from owned, query owned
in_signed : Span -> &voltaic_lattice::Query -> bool @ at shared, query shared
takes_arguments : &Ty -> bool @ t shared
written_in : &Expr -> &Program -> &Path -> &voltaic_lattice::Query -> Vec<(Span, Span)> ! io + mut at + diverge @ call shared, program shared, from shared, query shared
written_muts : &mut Program -> &Path -> &voltaic_lattice::Query -> Vec<Span> ! io + mut at + diverge @ program shared, from shared, query shared
make_moving : &mut Program -> Vec<Span> -> () @ program shared, moving owned
owned_in : &Expr -> Vec<(String, Span)> @ e shared
closures_of : &Program -> Vec<Expr> @ program shared
implicit_marks : &Path -> &str -> Vec<(usize, String, &'static str)> ! io + mut at + mut found + mut outcome + mut published + diverge @ path shared, source owned
on_source : &str -> &str -> usize -> usize @ text shared, source shared, at shared
calls_of : &Program -> Vec<Expr> @ program shared
within : Span -> Span -> bool @ inner shared, outer shared
PRIMITIVES : &[&str]
Counts.names field
Counts.arities field
Counts.found field
Sites.rows field
Sites.held field
Sites.mutable field
Sites.lent field
Sites.bound field
Sites.moving field
Sites.owned field
Sites.closures field
hash vh1:06ff331df29e5517858ff4f0f8d1e8e4b4b2619308d0a703a0b4333e7e2227d8 Counts
hash vh1:0ed4ad3c7f4e1fab4ea5631dd2586acfbecf821eb0b726ae57351f6085762e41 Sites
hash vh1:2ff131d3fc06905903dbac1e10a5b662d2b161c197ea9fc99a8c04c4237718e9 eligible
hash vh1:5b1bb2b7c5547fdcf5ee38f87e3125a0e9e7451b7d55ccd5520ecd8250572b6f tally_site
hash vh1:d148baca4f07fa6b8e5e9cafc33df41fd7c71f64581c59647b305f54ba582132 owned_types
hash vh1:bd178a80445aac6ac7214b34e790f4bf2a51e2a18a5f03a98b38044eba84ddd3 borrowable
hash vh1:301ca5211eabc999860619c69e75e493e85a946ea040b8cbad6d882720add997 mode_of
hash vh1:1ce9f29570fbf58c0b1f93cfb16cf5fa5bb3458123d84b9d092d524a39fbeacc apply
hash vh1:c88d2712e94ef5414aec6e46c241f265ff1566a3104b58b322045cd4d76f87b3 deref_in
hash vh1:47409c28e835cb2c4c79e247dafe0f030826ef66d4d1965b95df2941f16eebab deref_site
hash vh1:0e1b3fa8ed1867f6575d3e3196dd10de27e5da61626cfacaf309d847d1ea5cfd borrow_site
hash vh1:1d8d67dc958b0fdc7709aa59997bb348815c2fbc5a90007942ae8a5c50e9403d mutable_bindings
hash vh1:da72a91951ed745764db782ac8994caecf7b594a09ccb3e4c88d07dc7f99bbb4 make_mutable
hash vh1:bddb82f33497f8c76fd167cc7f08ab2fd1ed000cb6ecd8a790b8478a8953d34c bindings_of
hash vh1:1fd00df6ae12f9d85de4c9a4e05bf96d58229aff2f32edc7b90cf40c115de46d mark_pattern
hash vh1:80f3c0455a5c1047054b6c4ee3dacfbfe4988fb60a0bb3112205cc635b440872 holds_value
hash vh1:d833f0cebc993ab604556ffd08a6df8927e442e9861249476dc8b3ecb4ea572b borrow_arguments
hash vh1:5f35190dde91562df038e8a3bfe9a04b9b8c98ddfc8b5ba8cf031e44e3137cf1 lent_mutably
hash vh1:a0b6125037f3039a46dad698714c3b3a014bfa362a24509fab3a969ecd94c61d lent_spans
hash vh1:8139f049007197cc252c16ca700695f463f1e12f1dcdee9bc03fd5738a69cfe5 reached_by
hash vh1:1dd6118dcad640c2b4ab05ea55b0dc3744aada809988ccfba0ba5cca19c1962c PRIMITIVES
hash vh1:99de69ad5fbdeddb6895b9223b8ef398aaded437ea2ee3b5599d0e07e80e0fc7 inferring
hash vh1:c3a8941737c9cae6e4d63a42ec2e24ee5e2630ad1ee189899aa61fea4b581968 written_borrows
hash vh1:52fc81ce20b70d04a9d05f834d56ed16d0c6c9cf289a824b1daa09726bb828a0 written_muts
hash vh1:d35e4425887f6546d73deaab977a7cb860d8745434c5dee2358f4dc3bcfc0148 make_moving
hash vh1:145cc96cec5852e3fb4fac15c3abf8c44626c6eed85302722e8f80b22fef07c7 owned_in
hash vh1:4ca626a4353309b43dbafe2f5c1ec7a70f60bf05d97594f5e64a8fbaa8546bff closures_of
hash vh1:d53f35f6299b061b5736401e595e3c7be7ac40e5fca6fd98cac4a8c98fab3e50 implicit_marks
hash vh1:480c50b38ae8561886c752053d0ce5ac664c7ab1ce5e80ef6d6dc13cfef786b7 calls_of
hash vh1:8c469651208c714e1ca9252e0af63a0545aa0cfcda9001505a6a83d44315497b within
