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
event : Proxy -> Value -> Vec<Outgoing> ! mut live + mut it @ it unique, message shared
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
hash vh1:d2747ab1284b25112d20801a6a47461888a1f164e6df689c17cae6473e026fb4 GENERATED
hash vh1:87d6f82ecd26edd711072ab8f24f82ce838d17d0684545194aa7871c89e5631c FIRST_SEQ
hash vh1:08580122b2ed2123f399ae3ce71f4316755aebd48c9713510b6304ddaa4ee547 STEP_LIMIT
hash vh1:f78698a8f981f163e063b1a0c3d17c55aea8b9e51bf9fcfdbbb5d04e0cb505eb Outgoing
hash vh1:da852aff9fc905634268c593413a5ac26cc6edec8853ddc7373607ae8f817562 Placement
hash vh1:47f902985a10be8ea84efa6de423ca7d475a748ef49ddf0da6b97849f88a32d1 Pending
hash vh1:f308063d5e065adc3c9687e26dfa89866c02684280fcc1445e0fdc11e53fb3a5 Place
hash vh1:5c68ef3a803ce13c2c8512f0cbe1ef8f3b33e12e9c8fec88781bbfc15121b9e2 Step
hash vh1:5b68569601d4d92ee7750e6ee3d5e0822818482ecb2730ab966b35cfe42529a5 Proxy
hash vh1:94f073f6ccb9c44f40f2ed490fc0c4cbceeaead637755cfe858c3da62137512b Proxy::add_root
hash vh1:668ceb352ab8a2212872086a170164eb6aeb8d87882f4f19d0de43485a6d3c9a Proxy::from_client
hash vh1:5c83454d225714a6ddd4f9142ad0caab0d2a6e449d6ccf6ef7336a0c1ca2d1a0 Proxy::from_backend
hash vh1:8582a48e25eb8c74673b25da160a68a1cd2e9366856ba046d92098d8dd9bfd01 Proxy::new
hash vh1:ba95093dccc40eed4eac206a138b91fd83c59ad9c11cacca9c42676f0ee6ccf5 refusal
hash vh1:6f06b87a60ade9f1eda9bdbfdadc07fcf0439c3dac70552721c504385005be50 object
