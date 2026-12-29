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
hash vh1:9f87751a87b9c47f9498cb60e6272778b008e1e53fae2fcc3cc407889d3ecbe8 juxtapose
hash vh1:d4f73f61e28eac96ed97fa1423ef48225a2f9c1d7cf53399e2339c7c2db9ff44 spelled
hash vh1:d5863433c4120d59839037ced1d72de3d7b219435f21cdd5cd83255d1487086f juxtaposed
