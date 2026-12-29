# voltaic interface 1.0 — generated, do not edit
edition 4.0
is_keyword : &str -> bool @ word shared
is_word_char : char -> bool @ c shared
tokens : &str -> Vec<Tok> ! mut i + mut pending + mut word_spaced + diverge @ text shared
is_open : &Tok -> bool @ t shared
is_word : &Tok -> bool @ t shared
is_head : &Tok -> bool @ t shared
starts_arg : &[Tok] -> usize -> usize -> bool @ toks shared, k shared, hi shared
close_of : &[Tok] -> usize -> usize -> usize ! mut depth + mut i + diverge @ toks shared, open shared, hi owned
is_single : &[Tok] -> usize -> usize -> bool ! mut depth + mut i + diverge @ toks shared, lo shared, hi shared
render : &[Tok] -> usize -> usize -> String ! mut at + mut depth + mut i + mut k + diverge @ toks shared, lo shared, hi shared
juxtapose : &str -> String ! mut at + mut depth + mut i + mut k + mut pending + mut word_spaced + diverge @ text shared
matching : &[char] -> usize -> usize ! mut depth + mut i + diverge @ chars shared, open shared
split_args : &[char] -> usize -> usize -> Vec<String> ! mut depth + mut i + diverge @ chars shared, lo shared, hi shared
has_no_spelling : &str -> bool @ arg shared
wrapped : &str -> String ! mut depth + mut i + diverge @ s shared
is_head_word : &str -> bool @ word shared
spelled : &str -> String ! mut depth + mut i + mut j + diverge @ text shared
without_spaces : &str -> String @ text shared
juxtaposed : &str -> String ! mut at + mut depth + mut i + mut j + mut k + mut pending + mut word_spaced + diverge @ text shared
Tok.text field
Tok.spaced field
hash vh1:12d3d60c0b70586e956b242c4003c5a1410567cfb5e9b3b98d73799ab4594134 juxtapose
hash vh1:5f471c46a947d51eb8df63442cce3e6437f7674c39f974a96db97614a7d7405d spelled
hash vh1:a1032efb1e37f8f060f60e57a53120d5e708d19607c1090d4f48f0333b8779ec juxtaposed
