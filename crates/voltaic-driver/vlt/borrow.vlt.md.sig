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
hash vh1:cd572ded7c82b69cf8fb0a0ebfc95f8366f2bf931dd81f4164820e9900cbca81 eligible
hash vh1:5b1bb2b7c5547fdcf5ee38f87e3125a0e9e7451b7d55ccd5520ecd8250572b6f tally_site
hash vh1:d148baca4f07fa6b8e5e9cafc33df41fd7c71f64581c59647b305f54ba582132 owned_types
hash vh1:048a17cfa03405a66702067a2e49bb23c37f90711d0d8b2858e80dfca2699238 borrowable
hash vh1:d1c9caa32ac8498faeac73e9583225fa34e6792a79312c35b708f200ae465415 mode_of
hash vh1:b7ab7f8160b308ec3a95e1af236aab9f2e3fea0019cc1c314e7847eb5835865f apply
hash vh1:f731620c67c9c14421d965fdfd38c1e4d024216809f26e25160195e56579350b deref_in
hash vh1:47409c28e835cb2c4c79e247dafe0f030826ef66d4d1965b95df2941f16eebab deref_site
hash vh1:7f5511c07351777acc9b138ed7ee14fc7aeb8e9ab1c7c9bcc3a6052a9a999081 borrow_site
hash vh1:30d44e957c43817d2ea134b18fb0f91e311e5f952e195ae2468d22345626bc9e mutable_bindings
hash vh1:9c2b65942f1db4b0b2cd15656bd239d01467f61a2456b8d34228348d109a61e9 make_mutable
hash vh1:1fd00df6ae12f9d85de4c9a4e05bf96d58229aff2f32edc7b90cf40c115de46d mark_pattern
hash vh1:f39ec661550537004dbdfebcd605052d24b11225fd877dfd34f92afd398c44eb borrow_arguments
hash vh1:85ad16965cba1bf7c1c93b6f616eb5ae5542675e14546b373c43d30db9a248f5 lent_spans
hash vh1:3713f8c864bd29c33115b2c3669c4cfc676222e0f13612b8761c1b2416d8c95e PRIMITIVES
hash vh1:523a4670acd02a945eff3861fe3f15af33c967a4d31cda0e36b023a529011da1 inferring
hash vh1:3efeba6f2f2eecfe3c6d13e2171b082c0e96b12bbe70a52753d5dc2c8aa6edde written_borrows
hash vh1:b1d97f987bf904df745cab4fc4f43065e6606a4a25126319fb3fce6ed158d0ff written_muts
hash vh1:833309290e0f542875de4468c8ac565fdfc343d01694e771b8f03c454ed429f3 make_moving
hash vh1:cf417c98e4068876ad1262b622acab13e9feb126d5cada3138eca484d892c220 owned_in
hash vh1:8160271424986766b5ddda778c37846b7a9dc8d301972ff9d038a9ddf231b046 closures_of
hash vh1:31e3a2d5bce7dc72017a704e6c15e9fcbc73781cebd3209198f5d704f4cba613 implicit_marks
hash vh1:1f9214b1fb5fcfa21f83020c84c96da1c6857ed698b554621f340f49fcf65fe0 calls_of
hash vh1:8c469651208c714e1ca9252e0af63a0545aa0cfcda9001505a6a83d44315497b within
