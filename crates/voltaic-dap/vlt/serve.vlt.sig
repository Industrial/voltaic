# voltaic 2 signature sidecar — generated, do not edit
dap_command : &[String] -> Result<(), String> ! fail String + io + diverge @ args shared
adapter_of : &[String] -> Result<Vec<String>, String> ! fail String + io + diverge @ args shared
serve_with : &[String] -> Box<dyn Read + Send> -> &mut dyn Write -> Result<(), String> ! fail String + io @ adapter shared, input shared, output shared
pump : Box<dyn Read + Send> -> mpsc::Sender<Arrival> -> bool -> () ! diverge @ input shared, sender shared, from_client shared
relay : &mut Proxy -> mpsc::Receiver<Arrival> -> &mut dyn Write -> &mut dyn Write -> Result<(), String> ! fail String @ proxy shared, arrivals shared, backend shared, client shared
ADAPTER : &str
ADAPTER_VARIABLE : &str
Arrival.0 field
