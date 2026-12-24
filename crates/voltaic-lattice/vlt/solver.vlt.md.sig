# voltaic 2 signature sidecar — generated, do not edit
is_proved : Verdict -> bool @ it shared
is_settled : Verdict -> bool @ it shared
prove : Solver -> &[Predicate] -> &Predicate -> Verdict ! diverge @ it shared, held owned, goal owned
discover : Solver ! io
serves : Session -> &Solver -> bool @ it shared, solver_local shared
opening : Session -> &str @ it shared
prove : Session -> &[Predicate] -> &Predicate -> Verdict ! diverge @ it unique, held shared, goal shared
ask : Session -> &str -> Verdict ! io + mut opening + mut it + diverge @ it unique, script shared
stop : Session -> () ! diverge @ it unique
open : &Solver -> Session @ solver shared
open_bits : &Solver -> Session @ solver shared
drop : Session -> () ! diverge @ it unique
exchange : Running -> &str -> Duration -> Result<String, RecvTimeoutError> ! fail RecvTimeoutError @ it unique, sent shared, wait owned
start : &Solver -> Result<Running, String> ! fail String + io @ solver shared
forward : ChildStdout -> Sender<String> -> () @ output shared, answers shared
halt : Running -> () ! diverge @ running shared
verdict_of : &str -> Verdict @ answer shared
encode : &[Predicate] -> &Predicate -> String ! diverge @ held shared, goal shared
query : &[Predicate] -> &Predicate -> String ! diverge @ held shared, goal shared
bound_kind : &str -> Option<&str> ! none @ name shared
lowest : &str -> Term @ kind shared
highest : &str -> Term @ kind shared
fixed : &str -> Option<(String, String)> ! none @ kind shared
ranges : &[String] -> String @ kinds shared
fitted : &Fit -> String ! diverge @ fit shared
conjoined : Vec<String> -> String @ every shared
symbol : &str -> String @ name shared
function_symbol : &str -> String @ name shared
application : &Application -> String ! diverge @ call shared
literal : i64 -> String @ n shared
term : &Term -> String ! diverge @ t shared
relation : Comparison -> &str @ op shared
joined : &str -> &[Predicate] -> &str -> bool -> String ! diverge @ connective shared, every shared, empty shared, goal shared
compared : &Term -> Comparison -> &Term -> String ! diverge @ left shared, op shared, right shared
formula : &Predicate -> bool -> String ! diverge @ p shared, goal owned
encode_bits : &[Predicate] -> &Predicate -> u32 -> bool -> String ! diverge @ held shared, goal shared, width shared, signed shared
query_bits : &[Predicate] -> &Predicate -> u32 -> bool -> String ! diverge @ held shared, goal shared, width shared, signed shared
bits_fit : &Predicate -> u32 -> bool -> bool ! diverge @ p shared, width shared, signed shared
constants : &Predicate -> &mut Vec<i128> -> () ! diverge @ p shared, out shared
bits_constants : &Bits -> &mut Vec<i128> -> () @ b shared, out shared
bits_formula : &Predicate -> u32 -> bool -> String ! diverge @ p shared, width owned, signed owned
bits_joined : &str -> &[Predicate] -> &str -> u32 -> bool -> String ! diverge @ connective shared, every shared, empty shared, width shared, signed shared
bits_relation : Comparison -> bool -> &str @ op shared, signed shared
bits_term : &Bits -> u32 -> bool -> String @ b shared, width shared, signed shared
bits_operator : &str -> bool -> &str @ op shared, signed shared
masked : i128 -> u32 -> u128 @ value shared, width shared
SOLVER_VARIABLE : &str
DEFAULT_SOLVER : &str
TIMEOUT_MS : u64
GRACE_MS : u64
LOGIC : &str
LOGIC_BITS : &str
Verdict.0 field
Verdict.is_proved method
Verdict.is_settled method
Solver.program field
Solver.timeout_ms field
Solver.prove method
Solver.discover method
Session.solver field
Session.running field
Session.logic field
Session.serves method
Session.opening method
Session.prove method
Session.ask method
Session.stop method
Session.open method
Session.open_bits method
Session.drop method
Running.child field
Running.input field
Running.answers field
Running.exchange method
