# voltaic interface 1.0 — generated, do not edit
edition 4.0
rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal + mut now + mut rounds + diverge @ _path shared, text shared
pass : &str -> Result<String, Refusal> ! fail Refusal + diverge @ text shared
respellable : &MacroScope -> &Expr -> &str -> bool @ scope shared, e shared, text shared
arrowed : &str -> &str -> Span -> bool @ text shared, name shared, span shared
laid_out : &str -> &[Expr] -> Span -> bool @ text shared, args shared, span shared
below : &str -> &Expr -> bool @ text shared, arg shared
respelled : &str -> &[Expr] -> String ! diverge @ text shared, calls shared
strictly_inside : Span -> Span -> bool @ inner shared, outer shared
spelled_call : &str -> &Expr -> &[Expr] -> String ! diverge @ text shared, e shared, calls shared
spelled_within : &str -> Span -> &[Expr] -> String ! diverge @ text owned, span shared, calls owned
atomic : &Expr -> bool ! diverge @ __vlt_a0 shared
MACRO_CALL : Rewrite
hash vh1:21fb30ec92aca267db30e00269b176e467ae652f6e6e7dbfd540f0d4c535fd71 MACRO_CALL
