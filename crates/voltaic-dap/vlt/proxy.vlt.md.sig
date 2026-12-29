# voltaic interface 1.0 — generated, do not edit
edition 4.0
add_root : Proxy -> &Path -> () @ it unique, root shared
from_client : Proxy -> Value -> Vec<Outgoing> ! mut it @ it unique, message owned
from_backend : Proxy -> Value -> Vec<Outgoing> ! mut live + mut it @ it unique, message owned
configure : Proxy -> &Value -> () ! mut it @ it unique, message shared
seq : Proxy -> i64 ! mut it @ it unique
request : Proxy -> &str -> Value -> Pending -> Outgoing ! mut it @ it unique, command owned, arguments owned, pending_local shared
reply : Proxy -> &Value -> Value -> Outgoing ! mut it @ it unique, asked shared, body owned
breakpoints : Proxy -> Value -> Vec<Outgoing> ! mut it @ it unique, message shared
locations : Proxy -> &Value -> Value ! mut it @ it unique, message owned
reply_value : Proxy -> &Value -> Value -> Value ! mut it @ it unique, asked shared, body shared
begin_step : Proxy -> Value -> Vec<Outgoing> ! mut it @ it unique, message shared
response : Proxy -> Value -> Vec<Outgoing> ! mut live + mut it @ it unique, message owned
answered : Proxy -> Pending -> Value -> Vec<Outgoing> ! mut live + mut it @ it unique, pending_local shared, message shared
check_step : Proxy -> i64 -> &Value -> Vec<Outgoing> ! mut live + mut it @ it unique, thread owned, message shared
event : Proxy -> Value -> Vec<Outgoing> ! mut live + mut it @ it unique, message owned
stopped : Proxy -> i64 -> Value -> Vec<Outgoing> ! mut live + mut it @ it unique, thread owned, message shared
top_place : Proxy -> &Value -> Option<Place> ! none @ it unique, message shared
in_mapped_file : Proxy -> &Value -> bool @ it unique, message shared
frames : Proxy -> &mut Value -> () @ it unique, message shared
locate : Proxy -> &mut Value -> () @ it unique, frame shared
breakpoint_back : Proxy -> &mut Value -> () @ it unique, breakpoint shared
variables : Proxy -> &mut Value -> () @ it unique, message shared
new : Proxy
refusal : Code -> String -> String @ code shared, message shared
placement : &Mapped -> usize -> &str -> Placement @ found shared, line owned, shown shared
merged : &Value -> Vec<Placement> -> &[Value] -> Option<&Mapped> -> Value @ original shared, placements shared, returned shared, mapped shared
requested_lines : &Value -> Vec<(usize, Value)> @ message shared
is_voltaic : &Value -> bool @ message shared
by_instruction : &Value -> bool @ message shared
is_generated : &Value -> bool @ variable shared
source_path : &Value -> String @ message shared
source_object : &Path -> Value @ path shared
text_of : &Value -> &str -> String @ message shared, key shared
as_usize : u64 -> usize @ n shared
object : Vec<(&str, Value)> -> Value @ fields shared
GENERATED : &str
FIRST_SEQ : i64
STEP_LIMIT : usize
Outgoing.0 field
Placement.0 field
Pending.0 field
Pending.1 field
Place.path field
Place.line field
Place.name field
Step.command field
Step.origin field
Step.held field
Step.count field
Proxy.maps field
Proxy.show_generated field
Proxy.next_seq field
Proxy.pending field
Proxy.steps field
Proxy.add_root method
Proxy.from_client method
Proxy.from_backend method
Proxy.configure method
Proxy.seq method
Proxy.request method
Proxy.reply method
Proxy.breakpoints method
Proxy.locations method
Proxy.reply_value method
Proxy.begin_step method
Proxy.response method
Proxy.answered method
Proxy.check_step method
Proxy.event method
Proxy.stopped method
Proxy.top_place method
Proxy.in_mapped_file method
Proxy.frames method
Proxy.locate method
Proxy.breakpoint_back method
Proxy.variables method
Proxy.new method
Outgoing.ToClient variant 1
Outgoing.ToBackend variant 1
Placement.Placed variant 1
Placement.Refused variant 1
Pending.Breakpoints variant 2
Pending.StepStart variant 2
Pending.StepCheck variant 1
Pending.Swallow variant 0
hash vh1:fb2bd10f0e3ec92392ad6c17dc24ae90d73d4bbf0ac17673386be3bffee84738 GENERATED
hash vh1:a8549ac8823e9ced86917db636540edf8e8b37fdfa2ec03986de77a616d13753 FIRST_SEQ
hash vh1:82799920a4fd5120fda792f23fbf7bd266542fed9b0c1b4b8accdd808fc6e8e2 STEP_LIMIT
hash vh1:f78698a8f981f163e063b1a0c3d17c55aea8b9e51bf9fcfdbbb5d04e0cb505eb Outgoing
hash vh1:da852aff9fc905634268c593413a5ac26cc6edec8853ddc7373607ae8f817562 Placement
hash vh1:47f902985a10be8ea84efa6de423ca7d475a748ef49ddf0da6b97849f88a32d1 Pending
hash vh1:f308063d5e065adc3c9687e26dfa89866c02684280fcc1445e0fdc11e53fb3a5 Place
hash vh1:5c68ef3a803ce13c2c8512f0cbe1ef8f3b33e12e9c8fec88781bbfc15121b9e2 Step
hash vh1:5b68569601d4d92ee7750e6ee3d5e0822818482ecb2730ab966b35cfe42529a5 Proxy
hash vh1:deb83e1279f2e9814d738e316ca3967f3ea273792fe890fb7e4e6c153385f4bf Proxy::add_root
hash vh1:158f106f6829c08d7438afde4af24a98d7bd0452047068b9d9ece036c5f280e9 Proxy::from_client
hash vh1:f53d2f7f91c1c02d91bd6681644e65f8f53affae152ea160591be460749e3e37 Proxy::from_backend
hash vh1:5f6e2c3062d8ffc87b882b128f97720ad8cae50c08d9b6cbb1e39cd86e8eff5b Proxy::new
hash vh1:6e209ce26d7ce8da6d75d4912d5bcb3c874efb837654bdf7df573b1219cab69f refusal
hash vh1:1c5ccc91b627cbce933ab81d03153abbd1951ac1070e10e8e4045c59f683775d object
