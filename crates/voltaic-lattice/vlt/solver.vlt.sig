# voltaic 2 signature sidecar — generated, do not edit
is_proved : Verdict -> bool @ it shared
is_settled : Verdict -> bool @ it shared
prove : Solver -> &[Predicate] -> &Predicate -> Verdict ! diverge @ it shared, held owned, goal owned
discover : Solver ! io
serves : Session -> &Solver -> bool @ it shared, solver shared
prove : Session -> &[Predicate] -> &Predicate -> Verdict ! diverge @ it shared, held shared, goal shared
ask : Session -> &str -> Verdict ! io + mut opening + mut it + diverge @ it unique, script shared
stop : Session -> () ! diverge @ it shared
open : &Solver -> Session @ solver shared
drop : Session -> () ! diverge @ it shared
exchange : Running -> &str -> Duration -> Result<String, RecvTimeoutError> ! fail RecvTimeoutError @ it shared, sent shared, wait owned
start : &Solver -> Result<Running, String> ! fail String + io @ solver shared
forward : ChildStdout -> Sender<String> -> () @ output shared, answers shared
halt : Running -> () ! diverge @ running shared
verdict_of : &str -> Verdict @ answer shared
encode : &[Predicate] -> &Predicate -> String ! diverge @ held shared, goal shared
query : &[Predicate] -> &Predicate -> String ! diverge @ held shared, goal shared
symbol : &str -> String @ name shared
function_symbol : &str -> String @ name shared
application : &Application -> String ! diverge @ call shared
literal : i64 -> String @ n shared
term : &Term -> String ! diverge @ t shared
relation : Comparison -> &str @ op shared
joined : &str -> &[Predicate] -> &str -> String ! diverge @ connective shared, every shared, empty shared
formula : &Predicate -> String ! diverge @ p shared
SOLVER_VARIABLE : &str
DEFAULT_SOLVER : &str
TIMEOUT_MS : u64
GRACE_MS : u64
LOGIC : &str
Verdict.0 field
Verdict.is_proved method
Verdict.is_settled method
Solver.program field
Solver.timeout_ms field
Solver.prove method
Solver.discover method
Session.solver field
Session.running field
Session.serves method
Session.prove method
Session.ask method
Session.stop method
Session.open method
Session.drop method
Running.child field
Running.input field
Running.answers field
Running.exchange method
