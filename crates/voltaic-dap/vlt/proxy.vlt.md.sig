# voltaic 2 signature sidecar — generated, do not edit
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
