# voltaic 2 signature sidecar — generated, do not edit
is_proved : Verdict -> bool @ self shared
prove : &[Predicate] -> &Predicate -> Solver -> Verdict @ held shared, goal shared, self shared
ask : &str -> Solver -> Verdict ! io @ script shared, self shared
discover : Solver ! io
verdict_of : &str -> Verdict @ answer shared
encode : &[Predicate] -> &Predicate -> String @ held shared, goal shared
symbol : &str -> String @ name shared
literal : i64 -> String @ n shared
term : &Term -> String @ t shared
relation : Comparison -> &str @ op shared
joined : &str -> &[Predicate] -> &str -> String @ connective shared, every shared, empty shared
formula : &Predicate -> String @ p shared
SOLVER_VARIABLE : &str
DEFAULT_SOLVER : &str
TIMEOUT_MS : u64
GRACE_MS : u64
Verdict.0 field
Verdict.is_proved method
Solver.program field
Solver.timeout_ms field
Solver.prove method
Solver.ask method
Solver.discover method
