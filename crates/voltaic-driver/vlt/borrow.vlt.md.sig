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
hash vh1:24135cddbb58f1cd209253ca2d2ce71846ecb787cd33ee0031c9c281001786ef eligible
hash vh1:5b1bb2b7c5547fdcf5ee38f87e3125a0e9e7451b7d55ccd5520ecd8250572b6f tally_site
hash vh1:d148baca4f07fa6b8e5e9cafc33df41fd7c71f64581c59647b305f54ba582132 owned_types
hash vh1:bd178a80445aac6ac7214b34e790f4bf2a51e2a18a5f03a98b38044eba84ddd3 borrowable
hash vh1:301ca5211eabc999860619c69e75e493e85a946ea040b8cbad6d882720add997 mode_of
hash vh1:effa00e3c3ed8e12cf21ef7424941531a2cad388f7b96d94a30b08de5cdb62b3 apply
hash vh1:9a56e13e9542c7737a863fcafa8db440d9a7617aa9cf2b6a54c2c1f19c0bd0c2 deref_in
hash vh1:47409c28e835cb2c4c79e247dafe0f030826ef66d4d1965b95df2941f16eebab deref_site
hash vh1:0e1b3fa8ed1867f6575d3e3196dd10de27e5da61626cfacaf309d847d1ea5cfd borrow_site
hash vh1:de15a992b9b621a50e5a4e98d386145272f9297397090b0868f3a71413639283 mutable_bindings
hash vh1:3ebbbd62fee6ed90a10414aa8a68cb55e8fefc7e20787421cebd8a27e6ef114a make_mutable
hash vh1:ea618bf8654fb18a3da66c1fa173afa4e1ddc7e2bd9229a325f6cd6468d5284a bindings_of
hash vh1:1fd00df6ae12f9d85de4c9a4e05bf96d58229aff2f32edc7b90cf40c115de46d mark_pattern
hash vh1:76d517c8b24384a8a841a20f03ede3aa4c34733a4225c03a4f786dad0b9032e9 needs_mut
hash vh1:a703866ae10bd6302e2ac53186f902f89cdee07aa12195c4a7ed58024c8b3105 borrow_arguments
hash vh1:e9d50001355d41c88e2eddf59c1822805f22dcc7be5feb846ce52f79931e280a lent_spans
hash vh1:8139f049007197cc252c16ca700695f463f1e12f1dcdee9bc03fd5738a69cfe5 reached_by
hash vh1:3713f8c864bd29c33115b2c3669c4cfc676222e0f13612b8761c1b2416d8c95e PRIMITIVES
hash vh1:99de69ad5fbdeddb6895b9223b8ef398aaded437ea2ee3b5599d0e07e80e0fc7 inferring
hash vh1:0c02efb08114e0709db7ac8e4cc06c7c94a65ecd9a9ae5d05b34fa6c9e274562 written_borrows
hash vh1:d4420abf817566a4a1dc7e8fe1734ae7c8e1bc0370ff4ec50418a11ea1c33b75 written_muts
hash vh1:29cd55572dc24c666d69af88af8a1d42615ba44a82b17e92f5a7f678ce3b48b1 make_moving
hash vh1:bc7aa7139997699b26300abd811311a9b49232707ec7cd81c733ca9cd7eb605f owned_in
hash vh1:7ecb75f07c0553e0921bfa61c491c82b0edc69995a840c30f9c66816e73d1cbf closures_of
hash vh1:a270571ee98e7c6b038b2e73107669fbbb41cf57e4e8e9e5f60a69f1f8b86d68 implicit_marks
hash vh1:9053ac324cae6b016fc3cc2a247325512584eb4fc9039be1486a97e8886cc728 calls_of
hash vh1:8c469651208c714e1ca9252e0af63a0545aa0cfcda9001505a6a83d44315497b within
