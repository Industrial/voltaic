# voltaic interface 1.0 — generated, do not edit
edition 4.0
operations : &Program -> Vec<Operation> @ program shared
suspended : Expr -> Span -> &[Operation] -> &mut Prepared -> Expr ! mut out @ row owned, at owned, operations shared, ready shared
suspends : &ClassMember -> &[Suspension] -> bool @ __vlt_a0 shared, suspensions shared
paused : &[Suspension] -> &Stmt -> Option<&Suspension> ! none @ suspensions shared, stmt shared
named : &str -> Span -> Ident @ text shared, span owned
request_row : &Stmt -> Stmt ! mut bound @ stmt shared
answer_row : &Stmt -> Stmt ! mut bound + mut out @ stmt shared
kinds : &[Suspension] -> Span -> Vec<&Suspension> @ suspensions shared, within shared
keep : Span -> CaseArm @ at owned
resumption : &FnDecl -> &[(String, Vec<String>, Block)] -> &str -> FnDecl ! mut out @ step shared, waiting shared, answer shared
pending : &str -> &[(String, Vec<String>, Block)] -> &str -> Span -> Item @ owner shared, waiting shared, request shared, at owned
named_resume : &Item -> bool @ __vlt_a0 shared
keyword : &mut Program -> Vec<Span> @ program shared
resume_site : &mut Expr -> &RefCell<Vec<Span>> -> () ! mut ? @ e shared, sites shared
resumed_site : &mut Expr -> &RefCell<Vec<(String, Span)>> -> () @ e shared, found shared
double_resumes : &Program -> &[Span] -> Vec<Unresolved> ! mut spent + diverge @ program shared, sites shared
merge : &mut Vec<(String, Span)> -> Vec<(String, Span)> -> () @ into shared, more shared
spent_block : &Block -> Vec<(String, Span)> -> &[Span] -> &mut Vec<Unresolved> -> Vec<(String, Span)> ! mut spent + diverge @ block shared, before shared, sites shared, open shared
spent_expr : &Expr -> Vec<(String, Span)> -> &[Span] -> &mut Vec<Unresolved> -> Vec<(String, Span)> ! mut spent + diverge @ e shared, before owned, sites owned, open owned
RESUME : &str
PENDING : &str
REQUEST : &str
ANSWER : &str
WAITING : &str
Operation.name field
Operation.request field
Operation.answer field
Suspension.span field
Suspension.operation field
Suspension.request field
Suspension.answer field
Prepared.checkpoints field
Prepared.suspensions field
Prepared.resumes field
hash vh1:b0a2a95b8eb8ff27646da1b3fd0b52d2e144a7c52cfb2f17988c2d66711d04f7 RESUME
hash vh1:b13943d3318be4a9972f0b89e758ffd054a9c8048b68242b6a2717dc7b292868 PENDING
hash vh1:9ccce33118d0442834ad6ee8effeefec79952d5dd68eb21ac3ac4f10af4a0556 REQUEST
hash vh1:68bf4a9f76504eac015a17d1330c5525c36400edd27dc152a2b68783bef33608 ANSWER
hash vh1:de715fc1640c054353ce59a225a32f92971d61733fc2f182544102c73e13d400 WAITING
hash vh1:0b685720a1c285437af918e3809365f3f75d57612ce600bd74af62a0070fe354 Operation
hash vh1:16082b420da81515142697468034ccc65693d7ea1030eb3f02ff04eb3741d1da Suspension
hash vh1:a8cbf95ef807f7bd61b78f11a2d1c37b7b3e8b43039c38147aa2b845137a68e9 Prepared
hash vh1:7911079075e3a969a38bfb3c8a998240b24210d7289a7b44ee253fffcc531ce6 operations
hash vh1:d739ff57d8b8403173c68f55474073409afc77a1f89cfd3a96d70a6239b74ef2 suspended
hash vh1:78f20f0951286fbd10f2e8052e6d4e2d5ff503dde6ed9801947e811c2402391c suspends
hash vh1:4a67e4646bec089a1031fa2cdea364c8d4f1961a744e9396f6518093fa692287 paused
hash vh1:d9bb74b0bc4c1a813c2e8094dbe7b8d05debc3b46dd0a37308a350c4b86bc133 request_row
hash vh1:7c418e321532f085e9a085cf017746b0e10308947f108970f63be92e234ad5aa answer_row
hash vh1:ec14f366c83e2422f43da471dd10727437f58cdf8c8fde31ab393e11debe050b kinds
hash vh1:b997c5c2f6e48dfe03aef2578da0a08082338ce24693be15a439e2c774d0dcce keep
hash vh1:2a7c33793b24086a49f0086277d92161e7cbf9e6f70fc11f2c3e51eed8dc154d resumption
hash vh1:2667dc2dc582980c9114690be1976fcae6f23ba740ebac110d82af959bc275e8 pending
hash vh1:c9853556e435776389a047aea33c46643a1c3bffe00589e9995d1d6ee57bfb2e keyword
hash vh1:8c3fe6744ae1968dfd4ab08f520b5f018b6c87bf3bc324ac374a7ef368cba964 resume_site
hash vh1:3525c0c4c58a9ceb3cd24ce06bc03c57083a9187026d3ce7e3e2b96c438acf66 resumed_site
hash vh1:7e870c984afe02b66af868cea64dcac08a208ba3874da3aa621aad201bfd7ece double_resumes
