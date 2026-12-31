# voltaic interface 1.0 — generated, do not edit
edition 4.0
called_closures : &Program -> &voltaic_lattice::Query -> Vec<Span> @ program shared, query shared
mutates_capture : &Expr -> &voltaic_lattice::Query -> bool @ closure shared, query shared
lent_handlers : &voltaic_lattice::Capabilities -> &voltaic_lattice::Query -> Vec<Span> @ capabilities shared, query shared
holed : &Expr -> bool @ e shared
hole_argument : &Expr -> bool @ __vlt_a0 shared
mutates_outside : &voltaic_lattice::Mutation -> Span -> &voltaic_lattice::Query -> bool @ used shared, closure shared, query shared
calls_binder : &Expr -> Span -> &voltaic_lattice::Query -> bool @ call shared, binder shared, query shared
arrays_of : &Program -> Vec<Span> @ program shared
array_site : &Expr -> &RefCell<Vec<Span>> -> () @ e shared, found shared
owned_literal : &Expr -> bool @ e shared
hash vh1:8a1a88125a0ab0398f2b4df42e2cd790134bd4cd17d447b3b09809c5a6196f38 called_closures
hash vh1:9e77ff27e5274ee75097c58c57ef6400730e7efa2d4d4109220389f46ede84d7 lent_handlers
hash vh1:6ba827b6a4e34e2b086493b2082a23e31de94b88b38c5206cc3e89558c91ea0c arrays_of
hash vh1:22e90280b557d669499895d58b4343c88f2232ce89dc082df85b7de611682d05 array_site
