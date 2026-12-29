# voltaic interface 1.0 — generated, do not edit
edition 4.0
legacy_interpolation : &str -> String ! mut depth + mut hashes + mut head_end + mut i + mut j + mut k + mut pos + mut stop + diverge @ source shared
at : &[char] -> usize -> char @ cs shared, i shared
is_ident : char -> bool @ c shared
push_range : &mut String -> &[char] -> usize -> usize -> () ! mut k + diverge @ out shared, cs shared, start shared, end shared
line_end : &[char] -> usize -> usize ! mut j + diverge @ cs shared, from shared
after_spaces : &[char] -> usize -> usize ! mut j + diverge @ cs shared, from shared
indent_from : &[char] -> usize -> usize ! mut j + diverge @ cs shared, from shared
line_start : &[char] -> usize -> usize ! mut j + diverge @ cs shared, from shared
skip_plain : &[char] -> usize -> usize ! mut j + diverge @ cs shared, from shared
find_end : &[char] -> usize -> Option<usize> ! none + mut depth + mut j + diverge @ cs shared, from shared
split_spec : &[char] -> Option<usize> ! none + mut depth + mut i + mut j + diverge @ cs shared
char_literal_end : &[char] -> usize -> Option<usize> ! none + mut j + diverge @ cs shared, from shared
quote_width : &[char] -> usize -> usize @ cs shared, from shared
string_end : &[char] -> usize -> usize -> Option<usize> ! none + mut depth + mut j + diverge @ cs shared, from shared, width shared
group_end : &[char] -> usize -> usize ! mut depth + mut j + diverge @ cs shared, from shared
indented_end : &[char] -> usize -> usize ! mut j + mut pos + diverge @ cs shared, from shared
body_text : &[char] -> String ! mut depth + mut hashes + mut head_end + mut i + mut j + mut k + mut pos + mut stop + diverge @ body shared
convert : &[char] -> String ! mut depth + mut hashes + mut head_end + mut i + mut j + mut k + mut pos + mut stop + diverge @ cs shared
hash vh1:03f9282c72e58d70ed0c54a6e025bbd2a3e1208aa0b9f0ff95e61a795ca79711 legacy_interpolation
