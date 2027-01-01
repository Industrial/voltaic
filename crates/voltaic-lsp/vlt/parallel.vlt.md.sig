# voltaic interface 1.0 — generated, do not edit
edition 4.0
spans_in : &Uri -> &str -> Vec<(usize, usize)> @ uri shared, source owned
hints : &Uri -> &str -> Vec<Diagnostic> @ uri shared, source owned
actions : &str -> &Uri -> Range -> Vec<CodeActionOrCommand> @ source shared, uri shared, within shared
hash vh1:8351d72d6ef49dae530bb25d55bcbc9fc015343a4eb92d4030bdad057c7b360c hints
hash vh1:a24754dbeb2fe69bbe232d1959a2601729fe17f7c9913b9d4ba19e81a01b1935 actions
