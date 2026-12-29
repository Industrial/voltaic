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
is_held : &Expr -> &Sites -> bool @ e shared, sites shared
is_borrow : &Expr -> bool @ e shared
deref_in : &mut FnDecl -> &[String] -> () @ f shared, names shared
is_comparison : &BinaryOp -> bool @ op shared
deref_site : &mut Expr -> &[String] -> () ! mut ? @ e shared, names shared
deref_operand : &mut Expr -> &[String] -> () ! mut ? @ operand shared, names shared
borrow_site : &mut Expr -> &Sites -> () ! mut ? + mut b + mut binder + mut id + diverge @ e shared, sites shared
mutable_bindings : &Program -> &voltaic_lattice::Query -> Vec<Span> @ program shared, query shared
make_mutable : &mut Program -> Vec<Span> -> () ! mut at + mut f + mut id + diverge @ program shared, mutable owned
called_closures : &Program -> &voltaic_lattice::Query -> Vec<Span> @ program shared, query shared
mutates_capture : &Expr -> &voltaic_lattice::Query -> bool @ closure shared, query shared
mutates_outside : &voltaic_lattice::Mutation -> Span -> &voltaic_lattice::Query -> bool @ used shared, closure shared, query shared
calls_binder : &Expr -> Span -> &voltaic_lattice::Query -> bool @ call shared, binder shared, query shared
bindings_of : &Program -> Vec<(Span, Span, Span, bool)> @ program shared
mutable_parameters : &mut Program -> &[Span] -> () ! mut at + mut f + mut id + diverge @ program shared, mutable shared
mutable_in : &mut FnDecl -> &[Span] -> () ! mut at + mut f + mut id + diverge @ f unique, mutable shared
owns : &voltaic_ast::Param -> bool @ p shared
mark_pattern : &mut Pattern -> &[Span] -> () ! mut id + diverge @ p shared, mutable shared
uses_in : &Item -> Vec<voltaic_lattice::Mutation> @ item shared
binding_reached : &voltaic_lattice::Mutation -> &voltaic_lattice::Query -> Option<Span> ! none @ used shared, query shared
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
hash vh1:51a8c367a5fe1574a26682c847441c526221e44bc908ecc760ad77300f10d2cd eligible
hash vh1:5b1bb2b7c5547fdcf5ee38f87e3125a0e9e7451b7d55ccd5520ecd8250572b6f tally_site
hash vh1:d148baca4f07fa6b8e5e9cafc33df41fd7c71f64581c59647b305f54ba582132 owned_types
hash vh1:048a17cfa03405a66702067a2e49bb23c37f90711d0d8b2858e80dfca2699238 borrowable
hash vh1:d1c9caa32ac8498faeac73e9583225fa34e6792a79312c35b708f200ae465415 mode_of
hash vh1:069be01083a66b563732777868c076d6c3203445a226dba567b9627a5adccdd1 apply
hash vh1:fe25a945c3ecee1b7b338dc5b581c599d8034d0f625144dbf79f5c0adb21def5 deref_in
hash vh1:47409c28e835cb2c4c79e247dafe0f030826ef66d4d1965b95df2941f16eebab deref_site
hash vh1:7f5511c07351777acc9b138ed7ee14fc7aeb8e9ab1c7c9bcc3a6052a9a999081 borrow_site
hash vh1:08dbe816ae2ace95d58df786938bec425a3d63833bb8f47b79797431e75b3151 mutable_bindings
hash vh1:fc8357bdc70513ac922d44af9fb6f258de6739fa53ab71fcba75e3b89cdbc08b make_mutable
hash vh1:1fd00df6ae12f9d85de4c9a4e05bf96d58229aff2f32edc7b90cf40c115de46d mark_pattern
hash vh1:605dedc5edd95555b2cbdc609d9d5c520132702af6fab9ff8eed8a7062ea7120 borrow_arguments
hash vh1:86db217f9eb1fdf3dd15487d5d43287c2b796823e184e61520ef36fb48e3ebf3 lent_spans
hash vh1:3713f8c864bd29c33115b2c3669c4cfc676222e0f13612b8761c1b2416d8c95e PRIMITIVES
hash vh1:970d17db510612971fe4466c73d0a7d91212a489e7d166317c7d0de99db75164 inferring
hash vh1:9c9f11b1afdc84803d3f7178022203a16ce5b0e5d5a4de9d6f871c6a2314d870 written_borrows
hash vh1:8ac15275999bc557f56676d02dc02a90362b97d7ce19a9b4076d3998f48248f9 written_muts
hash vh1:058f9a1483597fabead2df833e42a84c28a94834e40f0d5cf7593f0a7f2530fe make_moving
hash vh1:0d7c16ec897b81cab005a93abf8680c3687ada1dbd1cc0500b775bb6321d5f31 owned_in
hash vh1:efe9acee64d3328667b93f456884aa8c4ef91375d4ec086413ce6c06b3e4905e closures_of
hash vh1:900edc94c78c239493274efef300919c1a13ec577ff3cf1941d33a238cf8f891 implicit_marks
hash vh1:74b46e288977f32e74cdc693971199a96a03a92b0cea3251f79957dc8a42943e calls_of
hash vh1:8c469651208c714e1ca9252e0af63a0545aa0cfcda9001505a6a83d44315497b within
