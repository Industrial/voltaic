# voltaic interface 1.0 — generated, do not edit
edition 4.0
imply_subject : &Ident -> &[String] -> &mut Expr -> () ! mut ? + diverge @ subject shared, bound shared, e shared
elide_subject : &Ident -> &[String] -> &mut Expr -> () ! mut ? + diverge @ subject shared, bound shared, e shared
is_member : &str -> &[String] -> bool @ name shared, bound shared
names_subject : &Expr -> &Ident -> bool @ __vlt_a0 shared, subject shared
is_name : &Expr -> bool @ __vlt_a0 shared
bang_unit : &[Expr] -> bool @ args shared
rewritten : &Ident -> &[String] -> bool -> &mut Expr -> () ! mut ? + diverge @ subject shared, bound shared, forward shared, e shared
hash vh1:1efb1154a8de2968dd81309f3ddcfda3cce9e373d8ea7bef9050479731b828d3 imply_subject
hash vh1:f40e17bff5b82536399d2f437d2ca79a7335e95237926ff0c1e379103f5f79b4 elide_subject
hash vh1:c3f15158d4e286d353cc2b334b4de73d3f12ec55887eb4f7b1e03b9b6857cb03 is_member
