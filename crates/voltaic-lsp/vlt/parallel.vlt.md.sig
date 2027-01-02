# voltaic interface 1.0 — generated, do not edit
edition 4.0
spans_in : &Uri -> &str -> Vec<(usize, usize)> @ uri shared, source owned
hints : &Uri -> &str -> Vec<Diagnostic> @ uri shared, source owned
actions : &str -> &Uri -> Range -> Vec<CodeActionOrCommand> @ source shared, uri shared, within shared
hash vh1:8351d72d6ef49dae530bb25d55bcbc9fc015343a4eb92d4030bdad057c7b360c hints
hash vh1:f4452bbf7f26837d57737db82dda7570eb130809c2b576aa4c0b29fe3e5fc41c actions
