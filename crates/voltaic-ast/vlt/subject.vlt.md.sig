# voltaic interface 1.0 — generated, do not edit
edition 4.0
imply_subject : &Ident -> &[String] -> &mut Expr -> () ! mut ? + diverge @ subject shared, bound shared, e shared
elide_subject : &Ident -> &[String] -> &mut Expr -> () ! mut ? + diverge @ subject shared, bound shared, e shared
is_member : &str -> &[String] -> bool @ name shared, bound shared
names_subject : &Expr -> &Ident -> bool @ __vlt_a0 shared, subject shared
is_name : &Expr -> bool @ __vlt_a0 shared
rewritten : &Ident -> &[String] -> bool -> &mut Expr -> () ! mut ? + diverge @ subject shared, bound shared, forward shared, e shared
hash vh1:866306bd5e4bca63cc7a3d2bc934acece927c0890692ed2403231487af7aaa70 imply_subject
hash vh1:2a65604dc65910c812a45a61d9ad7ae1accda1bd70a07d01dfa7e1caeb420c21 elide_subject
hash vh1:c3f15158d4e286d353cc2b334b4de73d3f12ec55887eb4f7b1e03b9b6857cb03 is_member
