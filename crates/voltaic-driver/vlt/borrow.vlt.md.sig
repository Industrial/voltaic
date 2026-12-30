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
mutable_bindings : &Program -> &voltaic_lattice::Query -> Vec<Span> @ program shared, query shared
make_mutable : &mut Program -> Vec<Span> -> () ! mut at + mut f + mut id + diverge @ program shared, mutable owned
bindings_of : &Program -> Vec<(Span, Span, Span, bool)> @ program shared
mutable_parameters : &mut Program -> &[Span] -> () ! mut at + mut f + mut id + diverge @ program shared, mutable shared
mutable_in : &mut FnDecl -> &[Span] -> () ! mut at + mut f + mut id + diverge @ f unique, mutable shared
owns : &voltaic_ast::Param -> bool @ p shared
mark_pattern : &mut Pattern -> &[Span] -> () ! mut id + diverge @ p shared, mutable shared
uses_in : &Item -> Vec<voltaic_lattice::Mutation> @ item shared
binding_reached : &voltaic_lattice::Mutation -> &voltaic_lattice::Query -> &[Span] -> Option<Span> ! none @ used shared, query shared, arrays shared
reached_binder : &voltaic_lattice::Mutation -> &voltaic_lattice::Query -> Option<(Span, voltaic_lattice::Site)> ! none @ used shared, query shared
needs_mut : &voltaic_lattice::Mutation -> &Ty -> &voltaic_lattice::Query -> bool @ used shared, held owned, query shared
holds_value : &Ty -> bool @ t shared
takes_unique_self : &Ty -> &str -> &voltaic_lattice::Query -> bool @ receiver shared, method shared, query shared
borrow_arguments : &mut Program -> &Path -> &voltaic_lattice::Query -> () ! io + mut at + diverge @ program shared, from shared, query shared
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
written_muts : &mut Program -> &voltaic_lattice::Query -> Vec<Span> @ program shared, query shared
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
hash vh1:5981c43da8c90585876b7cebc63f0bf01acc7613fd6a48ab53dd9721ff7d8418 eligible
hash vh1:5b1bb2b7c5547fdcf5ee38f87e3125a0e9e7451b7d55ccd5520ecd8250572b6f tally_site
hash vh1:d148baca4f07fa6b8e5e9cafc33df41fd7c71f64581c59647b305f54ba582132 owned_types
hash vh1:bd178a80445aac6ac7214b34e790f4bf2a51e2a18a5f03a98b38044eba84ddd3 borrowable
hash vh1:301ca5211eabc999860619c69e75e493e85a946ea040b8cbad6d882720add997 mode_of
hash vh1:cfb589a2641a609495bf3d84b64cad4c1d9f8f8fdf438448b3eae61e3e8f0a18 apply
hash vh1:a3f003200ded4b13ace3ff716da4f1433b778b6c640fa5d84b24a96eaf8f27b1 deref_in
hash vh1:47409c28e835cb2c4c79e247dafe0f030826ef66d4d1965b95df2941f16eebab deref_site
hash vh1:0e1b3fa8ed1867f6575d3e3196dd10de27e5da61626cfacaf309d847d1ea5cfd borrow_site
hash vh1:de15a992b9b621a50e5a4e98d386145272f9297397090b0868f3a71413639283 mutable_bindings
hash vh1:8ebf6c891dde596106ec73f05b59d3966eda44dae7d62cb387dcddb23e27c433 make_mutable
hash vh1:a33eae0c8f754b87fb598784d43f9caddceb8311c72f52e3fd336154868e61ce bindings_of
hash vh1:1fd00df6ae12f9d85de4c9a4e05bf96d58229aff2f32edc7b90cf40c115de46d mark_pattern
hash vh1:76d517c8b24384a8a841a20f03ede3aa4c34733a4225c03a4f786dad0b9032e9 needs_mut
hash vh1:f3c0c97733e0f61044690478251744f033967dd4eb2cece3ada277e64a27a198 borrow_arguments
hash vh1:c93b1c6adbd12817de15f8f860f65fc1661805a59be455bc1f5d9a32f5f786a1 lent_spans
hash vh1:8139f049007197cc252c16ca700695f463f1e12f1dcdee9bc03fd5738a69cfe5 reached_by
hash vh1:3713f8c864bd29c33115b2c3669c4cfc676222e0f13612b8761c1b2416d8c95e PRIMITIVES
hash vh1:99de69ad5fbdeddb6895b9223b8ef398aaded437ea2ee3b5599d0e07e80e0fc7 inferring
hash vh1:5e9ed76b8201a839c96cc2ecb2df2d5cdcb2f0dc075b7a13eb4bac7f430d3b6e written_borrows
hash vh1:d5ca1f37790e27f3b91f27d3aa7fd9fa9607afaa1c9bd8925e4d9b715fbe0c73 written_muts
hash vh1:0dd6e0f450a06c099bf6d2c00cd7bff6543af3151a2f2dd5a2e0910029974596 make_moving
hash vh1:c0fe3e312443d91e2af54d3c282896b4a4dc038f44d726c9bc61efd2f4f94391 owned_in
hash vh1:122a13589657112dac989ff4f6253badf22966b572d7e899a2ced6d8c80a3aa6 closures_of
hash vh1:1247b9ba1bdfe0a9135807b30eb14d78039e2753bbe480d086cccda044a36b2a implicit_marks
hash vh1:a1e8f95af15fa03f4a68ea5be4074dde79fca7be33f72484447d03640b491983 calls_of
hash vh1:8c469651208c714e1ca9252e0af63a0545aa0cfcda9001505a6a83d44315497b within
