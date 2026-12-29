# voltaic interface 1.0 — generated, do not edit
edition 4.0
admits : Ranged -> i128 -> bool @ it shared, value shared
ranged_types : &Program -> Vec<Ranged> @ program shared
ranged_type : &DataDecl -> Option<Ranged> ! none @ d shared
negated : &Expr -> &mut Store -> Ty @ e shared, store shared
ranged_literals : &Store -> &Outcome -> &[Ranged] -> Vec<RangedLiteral> @ store shared, outcome shared, table shared
Ranged.name field
Ranged.low field
Ranged.high field
Ranged.width field
Ranged.admits method
RangedLiteral.span field
RangedLiteral.owner field
hash vh1:39bb72b12261ac56e01a02475c167d7a3781143c04cbe38a95669420f85f6130 Ranged
hash vh1:828c1237317717555edf83f61fd5ccd97eaa879e695a8b7c8e196cfb77fb03ae Ranged::admits
hash vh1:3e8dae93ae74abcdc479d2ae8d6bea513b47d6171b64d664cde8f6716ece9b5e RangedLiteral
hash vh1:6cbe7d82a39c6bfdc1889f28747d89d29d83d9b50556b57df02c6a1d0a2098ab ranged_types
hash vh1:cee3806b5b802266ef4d97810e82acef2e86653f00ced19f8d3ff8ecfda3c457 ranged_type
hash vh1:1938a161c7a1c70e15d2786c658a4f90c01e6862eeadd5e2831b28b40631fb7b negated
hash vh1:7714f5418687a95468fa461da1b6e1a50b15638d564e3876e1eb1624836af7dd ranged_literals
