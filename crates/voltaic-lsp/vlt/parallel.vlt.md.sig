# voltaic interface 1.0 — generated, do not edit
edition 4.0
spans_in : &Uri -> &str -> Vec<(usize, usize)> @ uri shared, source owned
hints : &Uri -> &str -> Vec<Diagnostic> @ uri shared, source owned
actions : &str -> &Uri -> Range -> Vec<CodeActionOrCommand> @ source shared, uri shared, within shared
hash vh1:feef6560678a08ae87fb212ac83f1f9d5c355701c005ad096553cc88b16a0063 hints
hash vh1:ab18f753b0960826c60a919f112e1d04588234942ed49ec8f8b77a0380ab468b actions
