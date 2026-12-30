# voltaic interface 1.0 — generated, do not edit
edition 4.0
spans_in : &Uri -> &str -> Vec<(usize, usize)> @ uri shared, source owned
hints : &Uri -> &str -> Vec<Diagnostic> @ uri shared, source owned
actions : &str -> &Uri -> Range -> Vec<CodeActionOrCommand> @ source shared, uri shared, within shared
hash vh1:35bbfa39753420904887a8a5a0bb8c33fad78aa4a7712daab1595fb9acd5ee1d hints
hash vh1:43a53509427de9a7ad63c4ad8bc672c4f58528b8e573a5b9687259e62fc2e77b actions
