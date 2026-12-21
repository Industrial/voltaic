# voltaic 2 signature sidecar — generated, do not edit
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
