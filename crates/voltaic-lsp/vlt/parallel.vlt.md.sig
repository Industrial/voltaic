# voltaic interface 1.0 — generated, do not edit
edition 4.0
spans_in : &Uri -> &str -> Vec<(usize, usize)> @ uri shared, source owned
hints : &Uri -> &str -> Vec<Diagnostic> @ uri shared, source owned
actions : &str -> &Uri -> Range -> Vec<CodeActionOrCommand> @ source shared, uri shared, within shared
hash vh1:8351d72d6ef49dae530bb25d55bcbc9fc015343a4eb92d4030bdad057c7b360c hints
hash vh1:ef65ec6348317d3fbae94eb8f6f0a15b7575ef65c488cfcd3a59555cbaa50a96 actions
