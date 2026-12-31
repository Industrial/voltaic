# voltaic interface 1.0 — generated, do not edit
edition 4.0
dap_command : &[String] -> Result<(), String> ! fail String + io + diverge @ args shared
adapter_of : &[String] -> Result<Vec<String>, String> ! fail String + io + diverge @ args shared
serve_with : &[String] -> Box<dyn Read + Send> -> &mut dyn Write -> Result<(), String> ! fail String + io @ adapter shared, input shared, output shared
pump : Box<dyn Read + Send> -> mpsc::Sender<Arrival> -> bool -> () ! diverge @ input shared, sender shared, from_client shared
relay : &mut Proxy -> mpsc::Receiver<Arrival> -> &mut dyn Write -> &mut dyn Write -> Result<(), String> ! fail String @ proxy shared, arrivals shared, backend shared, client shared
ADAPTER : &str
ADAPTER_VARIABLE : &str
Arrival.0 field
Arrival.FromClient variant 1
Arrival.FromBackend variant 1
Arrival.Closed variant 0
hash vh1:73729af78d961811b921b498794c0e70bcecdc5d736022c7d8b53e2ea88d8549 ADAPTER
hash vh1:9a6f8f0bdad88330d3f17cb9e51203b8257ec9458e57b7f87909f192920b2098 ADAPTER_VARIABLE
hash vh1:c144e47ef7aa2b03444d1b45fd713edde6c9aec20384891657c2f5d9be07391d Arrival
hash vh1:e90bb055d2bd338f03847752c4621bc4691b2bfb482a0977159038216f3e6e9b dap_command
hash vh1:589dee75143d2e2a83f39c4df807a2a2d08d574b12850fd5dde3147b5c448def adapter_of
hash vh1:7fa3951156d980eb8b00bc1d1a8f8d68a72f75dc83058cc822919928661d469e serve_with
hash vh1:a177186e7b938e983c28a429effa09bf8a16da8daf8ad6398d7efae2933923a8 pump
hash vh1:fc6b67da0861d50de18e0383c63a2ae16dba52d700a2a4fa12d69cf9afdef519 relay
