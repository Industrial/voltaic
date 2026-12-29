# voltaic interface 1.0 — generated, do not edit
edition 4.0
move_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal @ path shared, text shared
without_move : &str -> &[voltaic_ast::Span] -> String @ text shared, found shared
keyword_before : &str -> usize -> Option<std::ops::Range<usize>> ! none @ text shared, start shared
MOVE : Rewrite
hash vh1:b6e9898983452ef1b3a0dd639bc25123bad6374de55fc885e6020fdf5956c2aa MOVE
