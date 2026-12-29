# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
Verdict.Proved variant 0
Verdict.Refuted variant 0
Verdict.Unanswered variant 1
Verdict.Missing variant 1
instance Drop Session
hash vh1:7431b78382361713d86be2ce108c614090c5c43f48c1a5a82416dcf787f7fb2d SOLVER_VARIABLE
hash vh1:4f7ed81918f95da69c598b6c37321dad0cfe6acc78a7e7130117dd7e18ae659b DEFAULT_SOLVER
hash vh1:0f4589f118e0a09ef9c6ae5d68ba3f3896e681ab6f7add4073366296c7ffbecf TIMEOUT_MS
hash vh1:da46411c14278fa910c85f547fc114fa520989eea93b9bc9212bf098b010e04b GRACE_MS
hash vh1:317a27fdffefcf99e4d089a229a3e03c1085de57ba6870363e454f1b7a775caf LOGIC
hash vh1:c97acb2e476cfa7ca373e62f55734971bc37e43eef712c6c7ae8916aac749172 LOGIC_BITS
hash vh1:f141e2416696067381163aeb03e726a503fa3fdb370dc6cd6432360df82a6f3f Verdict
hash vh1:5dc0ce2a5e691acc85f9966a469a2459b808af9d5e173c46930b61c482542e58 Verdict::is_proved
hash vh1:b31ade5489529dee55dd2f99541f0212de8aac3eb6a32e20871651e2cb17a0fe Verdict::is_settled
hash vh1:67e62065de85e9895bb1b683d56a22843a1b519e4853cc2619a6b6c735d3ff33 Solver
hash vh1:6986ccdc24080b7cf321905ae48c63ee390783bb971ad8592dee3e7fcf493cf7 Solver::prove
hash vh1:bbce98ae85b34329730560695504b752460a4e8d13e3738d51bc1f4221e50546 Solver::discover
hash vh1:c10c50ce5f777e20a8cf6afda783aa3fd593996b22ed32fa57fe3f19a5020898 Session
hash vh1:4c09bb2edafa7c4dbd2118924918c9e43cd8b11e8257b628e76183370fe2a3e0 Session::serves
hash vh1:d4073d2e81a1f83d5ae86dc1110d71ecebfa131d5105be0a2ce1601ea8a8365b Session::opening
hash vh1:0dfd3a11d68ccfd9a0a5fa18baa2102c4eaba78c89585a033cc1c56fcfa5b4e2 Session::prove
hash vh1:a6eeed2b17fc40eab3209439c89ddd2b57fa44b2a9691441c1b5b7d3fe07b1cc Session::ask
hash vh1:7ffd6a3f12c4b78aedf5c6320e1f4cb4321433e8aa3204754e9c638ed4411192 Session::open
hash vh1:9fa7560418cca551a4821e9109a4ad84f6615da20683c64b5489eaa65c388f24 Session::open_bits
hash vh1:5e4afe2fc2fc979aa66a63c8c688b3b12eedd06c419219c2050bb667cc62568e encode
hash vh1:3ca3baf99c4b06e097af4ecc865bebe38dda888e55ef3ae9d7cece2d7025bacf query
hash vh1:5adbcfe030902295774f8c31aa2eb0c2e3e40be6d2f6a279c82db7eafa01cac5 bound_kind
hash vh1:d78f56725ba8a886e9c9eec48da89d5bc6493a9e405eaaf399355b8846b5b9b4 lowest
hash vh1:e0aa702b8dc7dd4d8dcf18975748a084df772d067ca724be6081bf0085d1de43 highest
hash vh1:9cdd4e47e64343f604a125021a60f56553b765ec7fdacda1662c8a45ca3a858d encode_bits
hash vh1:d235cce460f261124fb781124544dbf26e22be3248214d79ec4bf6416f2f3cf4 query_bits
hash vh1:1afee9d37941af1bb5e3822c6e6ea8778bd1acbef5f03a15354e523f73a96587 bits_fit
