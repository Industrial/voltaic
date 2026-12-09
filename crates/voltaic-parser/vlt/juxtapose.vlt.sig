# voltaic 2 signature sidecar — generated, do not edit
is_keyword : &str -> bool @ word shared
is_word_char : char -> bool @ c shared
tokens : &str -> Vec<Tok> ! mut i + mut pending + mut word_spaced @ text shared
is_open : &Tok -> bool @ t shared
is_word : &Tok -> bool @ t shared
is_head : &Tok -> bool @ t shared
starts_arg : &Vec<Tok> -> usize -> usize -> bool @ toks shared, k shared, hi shared
close_of : &Vec<Tok> -> usize -> usize -> usize ! mut depth + mut i @ toks shared, open shared, hi owned
is_single : &Vec<Tok> -> usize -> usize -> bool ! mut depth + mut i @ toks shared, lo shared, hi shared
render : &Vec<Tok> -> usize -> usize -> String ! mut depth + mut i + mut k @ toks shared, lo shared, hi shared
juxtapose : &str -> String ! mut depth + mut i + mut k + mut pending + mut word_spaced @ text shared
Tok.text field
Tok.spaced field
