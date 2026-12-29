# voltaic interface 1.0 — generated, do not edit
edition 4.0
rust_name : UnitDecl -> String @ it shared
is_dimensionless : Dimension -> bool @ it shared
times : Dimension -> &Dimension -> Dimension @ it shared, other shared
over : Dimension -> &Dimension -> Dimension @ it shared, other shared
raised : Dimension -> i32 -> Dimension @ it shared, by owned
rust_name : Dimension -> String @ it shared
base : usize -> &str -> Dimension @ index owned, name shared
combined : &[Power] -> &[Power] -> i32 -> Dimension ! mut powers @ left shared, right shared, sign shared
spelled : Power -> i32 -> String @ it shared, count shared
capital : &str -> String @ name shared
UnitDecl.name field
UnitDecl.definition field
UnitDecl.dimension field
UnitDecl.visibility field
UnitDecl.span field
UnitDecl.leading field
UnitDecl.rust_name method
UnitExpr.text field
UnitExpr.factors field
UnitExpr.dimension field
UnitExpr.span field
UnitFactor.name field
UnitFactor.exponent field
Dimension.powers field
Dimension.is_dimensionless method
Dimension.times method
Dimension.over method
Dimension.raised method
Dimension.rust_name method
Dimension.base method
Dimension.combined method
Power.base field
Power.name field
Power.exponent field
Power.spelled method
hash vh1:645a15412305a9d3e1ff9e7d0bccc965c0a3ec3a0c69e1b0aaf0075b3e5d7d2f UnitDecl
hash vh1:a9e969daf2e81be92cf9976813ab01f474f9980a89d9892441145d5eab63e732 UnitDecl::rust_name
hash vh1:39a0c8be1a688fcab593a82a94fbd38d6ea413bcaba4fad458c806ccd67fc032 UnitExpr
hash vh1:dba8e727187d8af39fe6360396e113788e97d1a2370ed5ac0237612f0b3266d4 UnitFactor
hash vh1:97317a69eb461b03f94e348e33a3621681575e8a72fce30946ac2ad21748b4af Dimension
hash vh1:543275b7cef83511c3faa351c1735fb421aae74a646ed933f8a2e7f2ced30870 Dimension::is_dimensionless
hash vh1:6c88a8ede96d97de1d0079671f1c8d11f93c67f496c8a309f703c9d23fac8dab Dimension::times
hash vh1:2319643a5006fd1852abd239626c29ef9cd12803a4acd26bb8670dc95286938f Dimension::over
hash vh1:1594e2585ba0afffc9dcdfcb854cc05b8e38e1eda863ee2a98dc3fd6324f33f7 Dimension::raised
hash vh1:3595f5ff2d289277075584d89464c372243ac2805fd2399c73cd14b2c633a929 Dimension::rust_name
hash vh1:992b3e785e529d1c43d9f2f31db0d0512a6558f695e663d479a63d69f64c2967 Dimension::base
hash vh1:37a5bed4f1391f98c4946f2d6ba32033504081140138c1fbe64d510f154c11a8 Dimension::combined
hash vh1:a01d6dde906ee60d5b71c01bdbd0af840957bf757bbf7a9c22181c1f0940b752 Power
hash vh1:7a55fb98b80fee6ae8c5a3defa0a09a013f529160aa87b525c0cd50644e02898 Power::spelled
hash vh1:28734b7b48945d6f68ba8c306254830cf401458277bd742ac7782474902b8592 capital
